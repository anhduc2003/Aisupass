import 'dart:typed_data';

import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/binary/domain/models/arm64.dart';
import 'package:Aisupass/features/binary/domain/models/binary_info.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/apk_zip_reader.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/app_catalog.dart';
import 'package:Aisupass/features/il2cpp/domain/models/il2cpp_elf.dart';
import 'package:Aisupass/features/il2cpp/domain/models/il2cpp_metadata.dart';

/// IL2CPP 分析失败：code 给界面/工具选文案。
class Il2CppException implements Exception {
  const Il2CppException(this.code, {this.detail});

  final String code;
  final String? detail;

  @override
  String toString() => detail == null ? code : '$code: $detail';
}

/// 一个包的分析会话：APK 路径、解析好的元数据与按需加载的 libil2cpp.so。
class Il2CppSession {
  Il2CppSession({required this.package, required this.apks});

  final String package;
  final List<String> apks;
  Il2CppMetadata? metadata;
  String? metadataApk;
  String? libApk;
  String? libEntryName;
  int libCompressedSize = 0;
  int libUncompressedSize = 0;
  Uint8List? libBytes;
  Il2CppElf? elf;
}

/// 设备侧 IL2CPP 分析：列应用、找 libil2cpp.so / global-metadata.dat、
/// 解压后解析元数据，并按需反汇编。
///
/// 所有文件都从 APK 里按 ZIP 条目范围读取，不要求应用目录可写，也不整包
/// 下载；split APK 会逐个扫描。
class Il2CppAnalyzer {
  Il2CppAnalyzer({required this.files, required this.exec, this.catalog});

  final DeviceFileDatasource files;
  final ShellExec exec;

  /// 原生应用目录；桌面或测试环境没有时退回 pm 列表。
  final AppCatalog? catalog;

  static const String metadataEntry =
      'assets/bin/Data/Managed/Metadata/global-metadata.dat';
  static const List<String> libSuffixes = <String>[
    'lib/arm64-v8a/libil2cpp.so',
    'lib/armeabi-v7a/libil2cpp.so',
    'lib/x86_64/libil2cpp.so',
    'lib/x86/libil2cpp.so',
  ];

  final Map<String, Il2CppSession> _sessions = <String, Il2CppSession>{};
  String? _lastPackage;

  String? get lastPackage => _lastPackage;

  /// 界面/工具选中的包；不触发探测，只记录后续默认值。
  void selectPackage(String package) {
    final String value = package.trim();
    if (value.isNotEmpty) _lastPackage = value;
  }

  /// 用户取消选择：工具不再沿用上一次分析的包。
  void clearPackage() => _lastPackage = null;

  /// 第三方应用列表（pm list packages -3 -f）。
  Future<Map<String, Object?>> listApps({
    String query = '',
    int limit = 80,
  }) async {
    final AppCatalog? catalog = this.catalog;
    if (catalog != null) {
      try {
        final List<InstalledApp> apps = await catalog.listApps();
        if (apps.isNotEmpty) {
          final String needle = query.trim().toLowerCase();
          final List<Map<String, Object?>> matched = <Map<String, Object?>>[
            for (final InstalledApp app in apps)
              if (needle.isEmpty ||
                  app.package.toLowerCase().contains(needle) ||
                  app.label.toLowerCase().contains(needle))
                <String, Object?>{
                  'package': app.package,
                  'label': app.label,
                  if (app.versionName.isNotEmpty)
                    'versionName': app.versionName,
                },
          ];
          return <String, Object?>{
            'count': matched.length,
            'returned': matched.length > limit
                ? limit.clamp(1, 300)
                : matched.length,
            'apps': matched.take(limit.clamp(1, 300)).toList(growable: false),
            'next': <String>[
              'Call il2cpp_probe with a package to check libil2cpp.so and '
                  'global-metadata.dat.',
            ],
          };
        }
      } catch (_) {
        // 通道不可用时继续走 pm 兜底。
      }
    }
    final pigeonResult = await exec(
      'pm list packages -3 -f 2>/dev/null',
      30000,
    );
    if (pigeonResult.exitCode != 0 || pigeonResult.stdout.trim().isEmpty) {
      throw Il2CppException(
        'pmFailed',
        detail: pigeonResult.stderr.trim().isEmpty
            ? 'exit ${pigeonResult.exitCode}'
            : pigeonResult.stderr.trim(),
      );
    }
    final String needle = query.trim().toLowerCase();
    final List<Map<String, Object?>> apps = <Map<String, Object?>>[];
    final RegExp pattern = RegExp(r'^package:(.+)=(.+)$');
    for (final String raw in pigeonResult.stdout.split('\n')) {
      final RegExpMatch? match = pattern.firstMatch(raw.trim());
      if (match == null) continue;
      final String apk = match.group(1)!;
      final String pkg = match.group(2)!;
      if (needle.isNotEmpty &&
          !pkg.toLowerCase().contains(needle) &&
          !apk.toLowerCase().contains(needle)) {
        continue;
      }
      apps.add(<String, Object?>{'package': pkg, 'apk': apk});
    }
    apps.sort(
      (Map<String, Object?> a, Map<String, Object?> b) =>
          '${a['package']}'.compareTo('${b['package']}'),
    );
    final int total = apps.length;
    final List<Map<String, Object?>> capped = apps
        .take(limit.clamp(1, 300))
        .toList(growable: false);
    return <String, Object?>{
      'count': total,
      'returned': capped.length,
      'apps': capped,
      'next': <String>[
        'Call il2cpp_probe with a package to check libil2cpp.so and '
            'global-metadata.dat.',
      ],
    };
  }

  /// 探测一个包：APK 路径、Unity 版本、元数据统计。
  Future<Map<String, Object?>> probe(String package) async {
    final String pkg = package.trim();
    if (pkg.isEmpty) {
      throw const Il2CppException('packageRequired');
    }
    final String uid = (await exec('id -u', 10000)).stdout.trim();
    final List<String> apks = await _apkPaths(pkg);
    if (apks.isEmpty) {
      throw Il2CppException('packageNotInstalled', detail: pkg);
    }
    final Il2CppSession session = Il2CppSession(package: pkg, apks: apks);
    final List<Map<String, Object?>> apkInfo = <Map<String, Object?>>[];

    for (final String apk in apks) {
      ApkZipReader reader;
      try {
        reader = _readerFor(apk);
      } catch (error) {
        apkInfo.add(<String, Object?>{'apk': apk, 'error': '$error'});
        continue;
      }
      List<ApkZipEntry> entries;
      try {
        entries = await reader.entries();
      } catch (error) {
        apkInfo.add(<String, Object?>{'apk': apk, 'error': '$error'});
        continue;
      }
      final Map<String, Object?> info = <String, Object?>{
        'apk': apk,
        'entries': entries.length,
      };
      ApkZipEntry? metadataEntryFound;
      ApkZipEntry? libEntryFound;
      for (final ApkZipEntry entry in entries) {
        if (entry.name.endsWith(metadataEntry)) metadataEntryFound = entry;
        for (final String suffix in libSuffixes) {
          if (entry.name.endsWith(suffix)) {
            libEntryFound ??= entry;
          }
        }
      }
      if (metadataEntryFound != null) {
        info['metadataEntry'] = metadataEntryFound.name;
        info['metadataBytes'] = metadataEntryFound.uncompressedSize;
        session.metadataApk ??= apk;
      }
      if (libEntryFound != null) {
        info['libEntry'] = libEntryFound.name;
        info['libUncompressedBytes'] = libEntryFound.uncompressedSize;
        if (session.libApk == null) {
          session.libApk = apk;
          session.libEntryName = libEntryFound.name;
          session.libCompressedSize = libEntryFound.compressedSize;
          session.libUncompressedSize = libEntryFound.uncompressedSize;
        }
      }
      apkInfo.add(info);
    }

    if (session.metadataApk == null) {
      _sessions[pkg] = session;
      _lastPackage = pkg;
      final List<String> apkErrors = <String>[
        for (final Map<String, Object?> info in apkInfo)
          if (info['error'] != null) '${info['error']}',
      ];
      final bool allApkFailed =
          apkInfo.isNotEmpty && apkErrors.length == apkInfo.length;
      return <String, Object?>{
        'package': pkg,
        'uid': uid,
        'apks': apkInfo,
        'unity': session.libApk != null,
        'metadata': null,
        'error': allApkFailed ? 'apkUnreadable' : 'metadataNotFound',
        if (apkErrors.isNotEmpty) 'apkError': apkErrors.first,
        'hint': allApkFailed
            ? 'Could not read the APK. The app needs root (or a shell that '
                  'can read /data/app) and a working base64/dd on the device. '
                  'Check the command channel first, then retry.'
            : session.libApk != null
            ? 'libil2cpp.so exists but global-metadata.dat was not found in '
                  'the APK; the build may embed metadata differently (Unity '
                  '2021+ can still keep it in assets, check assets/bin/Data).'
            : 'Neither libil2cpp.so nor global-metadata.dat was found; this '
                  'may not be a Unity IL2CPP build.',
      };
    }

    final Uint8List metadataBytes = await _readMetadata(session);
    try {
      session.metadata = Il2CppMetadata.parse(metadataBytes);
    } on Il2CppMetadataException catch (error) {
      // 加密或自定义头：给出可继续操作的线索，而不是只报错。
      final String preview = Il2CppMetadata.printableStrings(
        metadataBytes,
        limit: 25,
      ).join(' | ');
      _sessions[pkg] = session;
      _lastPackage = pkg;
      return <String, Object?>{
        'package': pkg,
        'apks': apkInfo,
        'unity': true,
        'metadata': null,
        'error': error.code,
        if (error.detail != null) 'detail': error.detail,
        'metadataBytes': metadataBytes.length,
        'magicHex': metadataBytes.length >= 4
            ? '0x${ByteData.sublistView(metadataBytes).getUint32(0, Endian.little).toRadixString(16)}'
            : null,
        'printableStrings': preview.isEmpty ? null : preview,
        'hint':
            'Metadata header does not match a known Unity version; it may '
            'be encrypted or protected. Use il2cpp_metadata_strings and '
            'il2cpp_elf_symbols to look for custom loaders/decryptors in '
            'libil2cpp.so.',
      };
    }

    _sessions[pkg] = session;
    _lastPackage = pkg;
    return <String, Object?>{
      'package': pkg,
      'uid': uid,
      'apks': apkInfo,
      'unity': true,
      'metadata': session.metadata!.summary(),
      'lib': <String, Object?>{
        'entry': session.libEntryName,
        'apk': session.libApk,
        'compressedBytes': session.libCompressedSize,
        'uncompressedBytes': session.libUncompressedSize,
      },
      'next': <String>[
        'Call il2cpp_dump with a filter (e.g. "Player" or a namespace) to see '
            'types, methods and fields.',
        'Call il2cpp_search to find a class or method by name.',
        'Call il2cpp_elf_symbols to look for il2cpp_* exports, then '
            'il2cpp_disassemble with a symbol name or address.',
      ],
    };
  }

  /// 元数据 dump，可按类型名过滤。
  Future<Map<String, Object?>> dump({
    String package = '',
    String filter = '',
    int limit = 150,
    bool includeFields = false,
  }) async {
    final Il2CppSession session = await _requireSession(package);
    final Il2CppMetadata metadata = session.metadata!;
    return <String, Object?>{
      'package': session.package,
      'metadata': metadata.summary(),
      ...metadata.dump(
        filter: filter,
        limit: limit,
        includeFields: includeFields,
      ),
    };
  }

  /// 在类型名/方法名里搜索。
  Future<Map<String, Object?>> search({
    String package = '',
    required String query,
    int limit = 60,
  }) async {
    final Il2CppSession session = await _requireSession(package);
    return <String, Object?>{
      'package': session.package,
      ...session.metadata!.search(query, limit: limit),
    };
  }

  /// 字符串字面量；元数据解不开时退回可打印字符串扫描。
  Future<Map<String, Object?>> metadataStrings({
    String package = '',
    String query = '',
    int limit = 80,
  }) async {
    final Il2CppSession session = await _requireSession(
      package,
      allowRaw: true,
    );
    final Il2CppMetadata? metadata = session.metadata;
    if (metadata != null) {
      final List<String> values = metadata.stringLiterals(
        query: query,
        limit: limit,
      );
      return <String, Object?>{
        'package': session.package,
        'source': 'stringLiteral',
        'count': values.length,
        'values': values,
      };
    }
    final Uint8List bytes = await _readMetadata(session);
    final List<String> values = Il2CppMetadata.printableStrings(
      bytes,
      query: query,
      limit: limit,
    );
    return <String, Object?>{
      'package': session.package,
      'source': 'printableScan',
      'encrypted': true,
      'count': values.length,
      'values': values,
    };
  }

  /// libil2cpp.so 里的函数符号（常用于找 il2cpp_* 导出）。
  Future<Map<String, Object?>> elfSymbols({
    String package = '',
    String query = 'il2cpp',
    int limit = 60,
  }) async {
    final Il2CppSession session = await _requireSession(
      package,
      allowRaw: true,
    );
    final Il2CppElf elf = await _requireElf(session);
    final List<ElfSymbol> symbols = elf.functionsMatching(
      query,
      limit: limit.clamp(1, 300),
    );
    final List<Map<String, Object?>> results = <Map<String, Object?>>[
      for (final ElfSymbol symbol in symbols)
        <String, Object?>{
          'name': symbol.name,
          'vaddr': '0x${symbol.value.toRadixString(16)}',
          'size': symbol.size,
        },
    ];
    final bool stripped = elf.symbols.isEmpty;
    return <String, Object?>{
      'package': session.package,
      'lib': session.libEntryName,
      'symbolCount': elf.symbols.length,
      'stripped': stripped,
      'count': results.length,
      'symbols': results,
      if (stripped)
        'hint':
            'The library has no symbol table; use il2cpp_dump to get '
            'metadata names and il2cpp_disassemble with a raw address, or '
            'artifact tools with strings/xrefs.',
    };
  }

  /// 反汇编 libil2cpp.so 的一段代码。
  Future<Map<String, Object?>> disassemble({
    String package = '',
    String symbol = '',
    String address = '',
    int count = 60,
  }) async {
    final Il2CppSession session = await _requireSession(
      package,
      allowRaw: true,
    );
    final Il2CppElf elf = await _requireElf(session);
    int? vaddr;
    String label = '';
    if (symbol.trim().isNotEmpty) {
      final ElfSymbol? found = elf.findFunction(symbol.trim());
      if (found == null) {
        throw Il2CppException('symbolNotFound', detail: symbol.trim());
      }
      vaddr = found.value;
      label = found.name;
    } else if (address.trim().isNotEmpty) {
      vaddr = int.tryParse(address.trim().replaceFirst('0x', ''), radix: 16);
    }
    if (vaddr == null) {
      throw const Il2CppException('symbolOrAddressRequired');
    }
    final int safeCount = count.clamp(1, 600);
    final Uint8List? code = elf.codeAt(vaddr, safeCount * 4);
    if (code == null) {
      throw Il2CppException(
        'addressNotMapped',
        detail: '0x${vaddr.toRadixString(16)}',
      );
    }
    final List<String> lines = <String>[];
    for (int i = 0; i < code.length ~/ 4; i++) {
      final int word = readWord(code, i * 4);
      final int at = vaddr + i * 4;
      lines.add(
        '0x${at.toRadixString(16).padLeft(8, '0')}: '
        '${word.toUnsigned(32).toRadixString(16).padLeft(8, '0')}  '
        '${disassembleWord(at, word)}',
      );
    }
    return <String, Object?>{
      'package': session.package,
      'lib': session.libEntryName,
      'address': '0x${vaddr.toRadixString(16)}',
      if (label.isNotEmpty) 'symbol': label,
      'fileOffset': elf.vaddrToOffset(vaddr),
      'words': lines.length,
      'lines': lines,
      'next': <String>[
        'When a line shows .word the instruction is outside the decoder '
            'subset; read raw bytes with artifact tools before patching.',
      ],
    };
  }

  Future<List<String>> _apkPaths(String package) async {
    final result = await exec('pm path $package 2>/dev/null', 30000);
    if (result.exitCode != 0) {
      throw Il2CppException(
        'pmPathFailed',
        detail: result.stderr.trim().isEmpty
            ? 'exit ${result.exitCode}'
            : result.stderr.trim(),
      );
    }
    final List<String> paths = <String>[];
    for (final String line in result.stdout.split('\n')) {
      final String trimmed = line.trim();
      if (!trimmed.startsWith('package:')) continue;
      final String path = trimmed.substring('package:'.length);
      if (path.startsWith('/') && !paths.contains(path)) paths.add(path);
    }
    return paths;
  }

  ApkZipReader _readerFor(String apk) =>
      ApkZipReader(path: apk, sizeOf: files.sizeOf, readRange: files.readRange);

  Future<Uint8List> _readMetadata(Il2CppSession session) async {
    final String apk = session.metadataApk!;
    final ApkZipReader reader = _readerFor(apk);
    final ApkZipEntry? entry = await reader.find(metadataEntry);
    if (entry == null) {
      throw const Il2CppException('metadataEntryMissing');
    }
    try {
      return await reader.readEntry(entry, maxBytes: 96 * 1024 * 1024);
    } on ApkZipException catch (error) {
      throw Il2CppException(error.code, detail: error.detail);
    }
  }

  Future<Il2CppElf> _requireElf(Il2CppSession session) async {
    if (session.elf != null) return session.elf!;
    if (session.libApk == null || session.libEntryName == null) {
      throw Il2CppException('libil2cppMissing', detail: session.package);
    }
    final ApkZipReader reader = _readerFor(session.libApk!);
    final String suffix = session.libEntryName!;
    final ApkZipEntry? entry = await reader.find(suffix);
    if (entry == null) {
      throw const Il2CppException('libEntryMissing');
    }
    Uint8List bytes;
    try {
      bytes = await reader.readEntry(entry, maxBytes: 160 * 1024 * 1024);
    } on ApkZipException catch (error) {
      throw Il2CppException(error.code, detail: error.detail);
    }
    final Il2CppElf? elf = Il2CppElf.parse(bytes);
    if (elf == null) {
      throw const Il2CppException('libNotElf');
    }
    session.libBytes = bytes;
    session.elf = elf;
    return elf;
  }

  Future<Il2CppSession> _requireSession(
    String package, {
    bool allowRaw = false,
  }) async {
    String pkg = package.trim();
    if (pkg.isEmpty) pkg = _lastPackage ?? '';
    if (pkg.isEmpty) {
      throw const Il2CppException(
        'noPackage',
        detail: 'Call il2cpp_apps and il2cpp_probe first, or pass package.',
      );
    }
    Il2CppSession? session = _sessions[pkg];
    if (session == null || (!allowRaw && session.metadata == null)) {
      await probe(pkg);
      session = _sessions[pkg];
    }
    if (session == null) {
      throw Il2CppException('probeFailed', detail: pkg);
    }
    if (!allowRaw && session.metadata == null) {
      throw Il2CppException(
        'metadataUnavailable',
        detail: session.metadataApk == null
            ? 'global-metadata.dat not found'
            : 'metadata parse failed',
      );
    }
    _lastPackage = pkg;
    return session;
  }

  /// 供界面显示：当前会话的元数据是否已经解析。
  Map<String, Object?>? sessionSnapshot(String package) {
    final Il2CppSession? session = _sessions[package];
    if (session == null) return null;
    return <String, Object?>{
      'package': session.package,
      'apks': session.apks,
      'hasMetadata': session.metadata != null,
      'hasLib': session.libApk != null,
      if (session.metadata != null) 'metadata': session.metadata!.summary(),
      if (session.libEntryName != null) 'libEntry': session.libEntryName,
    };
  }
}
