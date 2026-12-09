import 'dart:typed_data';

import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/apk_zip_reader.dart';

/// APK 检查失败。
class ApkInspectorException implements Exception {
  const ApkInspectorException(this.code, {this.detail});

  final String code;
  final String? detail;

  @override
  String toString() => detail == null ? code : '$code: $detail';
}

/// 通用 APK 检查与解包：分类、找 dex/native/资源、识别常见加固，再按需取文件。
///
/// 和 IL2CPP 分析共用 ZIP 范围读取，不需要整包下载，也不要求应用目录可写。
class ApkInspector {
  ApkInspector({required this.files, required this.exec});

  final DeviceFileDatasource files;
  final ShellExec exec;

  static const List<String> packerMarkers = <String>[
    'libjiagu',
    'libexec',
    'libshell',
    'libdexhelper',
    'libmobisec',
    'libnesec',
    'libkwscmm',
    'libappprotect',
    'libsgmain',
    'libsgsecuritybody',
    'libtup',
    'libprotectclass',
    'libsecshell',
    'libchaosvmp',
    'libddog',
    'libfdog',
    'libnqshield',
    'libbaiduprotect',
    'libapkprotect',
    'libspa',
    'libegis',
  ];

  /// 探测并分类一个包（或直接给 APK 路径）。
  Future<Map<String, Object?>> inspect({
    String package = '',
    String apkPath = '',
    String filter = '',
    int entryLimit = 200,
  }) async {
    final String pkg = package.trim();
    final String direct = apkPath.trim();
    final List<String> apks = direct.isNotEmpty
        ? <String>[direct]
        : await _apkPaths(pkg);
    if (apks.isEmpty) {
      throw ApkInspectorException(
        'apkNotFound',
        detail: pkg.isEmpty ? 'pass package or apkPath' : pkg,
      );
    }
    final String needle = filter.trim().toLowerCase();
    final List<Map<String, Object?>> reports = <Map<String, Object?>>[];
    final Set<String> allMarkers = <String>{};
    final Set<String> packers = <String>{};

    for (final String apk in apks) {
      final ApkZipReader reader = ApkZipReader(
        path: apk,
        sizeOf: files.sizeOf,
        readRange: (String path, int offset, int length) async {
          final Uint8List? fast = await files.readRangeFast(
            path,
            offset,
            length,
          );
          if (fast != null && fast.isNotEmpty) return fast;
          return files.readRange(path, offset, length);
        },
      );
      List<ApkZipEntry> entries;
      try {
        entries = await reader.entries();
      } on ApkZipException catch (error) {
        reports.add(<String, Object?>{
          'apk': apk,
          'error': error.code,
          if (error.detail != null) 'detail': error.detail,
        });
        continue;
      }

      final List<Map<String, Object?>> dex = <Map<String, Object?>>[];
      final Map<String, int> abiCounts = <String, int>{};
      final List<Map<String, Object?>> nativeLibs = <Map<String, Object?>>[];
      final List<String> interesting = <String>[];
      final List<String> markers = <String>[];
      final Set<String> apkPackers = <String>{};
      int signatures = 0;

      for (final ApkZipEntry entry in entries) {
        final String name = entry.name;
        final String lower = name.toLowerCase();
        if (lower.startsWith('meta-inf/') &&
            (lower.endsWith('.rsa') ||
                lower.endsWith('.dsa') ||
                lower.endsWith('.ec'))) {
          signatures += 1;
        }
        if (RegExp(r'^classes\d*\.dex$').hasMatch(name)) {
          dex.add(<String, Object?>{
            'name': name,
            'bytes': entry.uncompressedSize,
          });
        }
        if (lower.startsWith('lib/') && lower.endsWith('.so')) {
          final List<String> parts = name.split('/');
          final String abi = parts.length >= 3 ? parts[1] : '';
          abiCounts[abi] = (abiCounts[abi] ?? 0) + 1;
          if (nativeLibs.length < 80) {
            nativeLibs.add(<String, Object?>{
              'name': name,
              'bytes': entry.uncompressedSize,
            });
          }
          for (final String marker in packerMarkers) {
            if (lower.contains(marker)) {
              apkPackers.add(marker);
            }
          }
        }
        if (lower.startsWith('assets/')) {
          if (lower.contains('flutter_assets')) markers.add('flutter');
          if (lower.contains('index.android.bundle')) {
            markers.add('react-native');
          }
          if (lower.contains('bin/data')) markers.add('unity');
          if (lower.contains('/www/')) markers.add('cordova');
          for (final String marker in packerMarkers) {
            if (lower.contains(marker)) apkPackers.add(marker);
          }
        }
        if (lower.endsWith('libil2cpp.so') ||
            lower.endsWith('libunity.so') ||
            lower.endsWith('libflutter.so') ||
            lower.endsWith('libhermes.so')) {
          markers.add('native');
        }
        if (needle.isNotEmpty &&
            lower.contains(needle) &&
            interesting.length < 80) {
          interesting.add(name);
        }
      }

      final String classification = _classify(entries, markers, apkPackers);
      allMarkers.addAll(markers);
      packers.addAll(apkPackers);
      reports.add(<String, Object?>{
        'apk': apk,
        'entries': entries.length,
        'bytes': await reader.archiveSize(),
        'dex': dex,
        'nativeLibs': nativeLibs,
        'abiCounts': abiCounts,
        'signatureFiles': signatures,
        'markers': markers.toSet().toList(growable: false),
        'packer': apkPackers.toList(growable: false),
        'classification': classification,
        if (needle.isNotEmpty) 'matchingEntries': interesting,
      });
    }

    final String classification = _summarizeClassification(reports);
    return <String, Object?>{
      if (pkg.isNotEmpty) 'package': pkg,
      'apks': reports,
      'classification': classification,
      'packer': packers.toList(growable: false),
      'next': _nextSteps(classification, packers),
    };
  }

  /// 从 APK 里取出一个条目写到设备路径；返回写入结果。
  Future<Map<String, Object?>> extractEntry({
    String package = '',
    String apkPath = '',
    required String entry,
    String outputPath = '',
  }) async {
    final String wanted = entry.trim();
    if (wanted.isEmpty) {
      throw const ApkInspectorException('entryRequired');
    }
    final List<String> apks = apkPath.trim().isNotEmpty
        ? <String>[apkPath.trim()]
        : await _apkPaths(package.trim());
    if (apks.isEmpty) {
      throw const ApkInspectorException('apkNotFound');
    }
    for (final String apk in apks) {
      final ApkZipReader reader = ApkZipReader(
        path: apk,
        sizeOf: files.sizeOf,
        readRange: (String path, int offset, int length) async {
          final Uint8List? fast = await files.readRangeFast(
            path,
            offset,
            length,
          );
          if (fast != null && fast.isNotEmpty) return fast;
          return files.readRange(path, offset, length);
        },
      );
      final ApkZipEntry? found = await reader.find(wanted);
      if (found == null) continue;
      final Uint8List bytes = await reader.readEntry(
        found,
        maxBytes: 160 * 1024 * 1024,
      );
      final String name = found.name.split('/').last;
      final String target = outputPath.trim().isEmpty
          ? '/data/local/tmp/$name'
          : outputPath.trim();
      await files.writeFile(target, bytes);
      return <String, Object?>{
        'apk': apk,
        'entry': found.name,
        'output': target,
        'bytes': bytes.length,
        'next': <String>[
          'Use artifact_probe/file_strings on $target, or device_tool_run when '
              'the device already has the matching tool.',
        ],
      };
    }
    // 找不到时给出接近的候选，避免模型猜路径。
    final List<String> candidates = <String>[];
    for (final String apk in apks) {
      final ApkZipReader reader = ApkZipReader(
        path: apk,
        sizeOf: files.sizeOf,
        readRange: files.readRange,
      );
      for (final ApkZipEntry item in await reader.entries()) {
        if (item.name.toLowerCase().contains(wanted.toLowerCase()) &&
            candidates.length < 8) {
          candidates.add(item.name);
        }
      }
    }
    throw ApkInspectorException(
      'entryNotFound',
      detail: candidates.isEmpty ? wanted : 'try: ${candidates.join(', ')}',
    );
  }

  /// 把 base APK 复制到可写目录，方便 apktool/jadx 之类工具处理。
  Future<Map<String, Object?>> copyApk({
    required String package,
    String outputPath = '',
  }) async {
    final List<String> apks = await _apkPaths(package.trim());
    if (apks.isEmpty) {
      throw ApkInspectorException('apkNotFound', detail: package);
    }
    final String source = apks.first;
    final String target = outputPath.trim().isEmpty
        ? '/data/local/tmp/${package.trim().replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_')}.apk'
        : outputPath.trim();
    final String safeSource = DeviceFileDatasource.checkPath(source);
    final String safeTarget = DeviceFileDatasource.checkPath(target);
    final result = await SuShell(exec: exec).run(
      "cp -f '$safeSource' '$safeTarget' && stat -c %s '$safeTarget'",
      timeoutMs: 120000,
    );
    if (result.exitCode != 0) {
      throw ApkInspectorException(
        'copyFailed',
        detail: '${result.stdout}${result.stderr}'.trim(),
      );
    }
    return <String, Object?>{
      'package': package,
      'source': source,
      'output': target,
      'bytes': int.tryParse(result.stdout.trim()),
      'next': <String>[
        'Point device_tool_run/apktool at this path, or extract single entries '
            'with apk_extract.',
      ],
    };
  }

  Future<List<String>> _apkPaths(String package) async {
    if (package.isEmpty) return const <String>[];
    final result = await exec('pm path $package 2>/dev/null', 30000);
    if (result.exitCode != 0) {
      throw ApkInspectorException(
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

  static String _classify(
    List<ApkZipEntry> entries,
    List<String> markers,
    Set<String> packers,
  ) {
    if (packers.isNotEmpty) return 'packed';
    bool has(String suffix) =>
        entries.any((ApkZipEntry e) => e.name.toLowerCase().endsWith(suffix));
    if (has('libil2cpp.so') || markers.contains('unity')) return 'unity-il2cpp';
    if (has('libflutter.so') || markers.contains('flutter')) return 'flutter';
    if (markers.contains('react-native') || has('libhermes.so')) {
      return 'react-native';
    }
    if (markers.contains('cordova')) return 'cordova';
    if (entries.any((ApkZipEntry e) => e.name.endsWith('.so'))) return 'native';
    return 'java-dex';
  }

  static String _summarizeClassification(List<Map<String, Object?>> reports) {
    final Set<String> kinds = <String>{
      for (final Map<String, Object?> report in reports)
        if (report['classification'] is String)
          report['classification']! as String,
    };
    if (kinds.isEmpty) return 'unknown';
    if (kinds.contains('packed')) return 'packed';
    return kinds.first;
  }

  static List<String> _nextSteps(String classification, Set<String> packers) {
    if (packers.isNotEmpty) {
      return <String>[
        'A packer marker was found (${packers.join(', ')}). Dumping or editing '
            'the real dex/native code usually fails first; look for the '
            'unpacked dex in memory with Frida or the packer-specific loader '
            'before patching. Say this limitation out loud.',
        'apk_extract the matching .so and run artifact_probe/file_strings to '
            'confirm which protection it is.',
      ];
    }
    switch (classification) {
      case 'unity-il2cpp':
        return <String>[
          'Use il2cpp_probe with the package to dump metadata; apk_extract '
              'libil2cpp.so only when you need disassembly.',
          'Patch at the IL2CPP metadata/native layer, not dex.',
        ];
      case 'flutter':
        return <String>[
          'Dart AOT lives in libapp.so; apk_extract it and use file_strings/'
              'artifact tools. Do not expect readable Dart in classes.dex.',
        ];
      case 'react-native':
        return <String>[
          'apk_extract assets/index.android.bundle (or libhermes.so) and search '
              'it with file_strings; the JS bundle is the edit surface.',
        ];
      default:
        return <String>[
          'apk_extract classes*.dex for artifact tools, or copy the APK with '
              'apk_copy and use device_tool_run (apktool/jadx) when the device '
              'already has them.',
        ];
    }
  }
}
