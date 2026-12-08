import 'dart:math';
import 'dart:typed_data';

import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/il2cpp/data/il2cpp_analyzer.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/il2cpp_fixture.dart';

Future<pigeon.ShellExecResult> _noop(String command, int timeoutMs) async =>
    pigeon.ShellExecResult(
      exitCode: 0,
      stdout: '',
      stderr: '',
      durationMs: 0,
      timedOut: false,
    );

class _MemoryFiles extends DeviceFileDatasource {
  _MemoryFiles(this.files) : super(exec: _noop);

  final Map<String, Uint8List> files;

  @override
  Future<int?> sizeOf(String path) async => files[path]?.length;

  @override
  Future<Uint8List?> readRange(String path, int offset, int length) async {
    final Uint8List? bytes = files[path];
    if (bytes == null || offset < 0 || offset >= bytes.length) return null;
    final int end = min(offset + length, bytes.length);
    return Uint8List.sublistView(bytes, offset, end);
  }
}

/// 一个能通过 ELF 头解析的最小 AArch64 文件。
Uint8List _minimalElf() {
  final Uint8List bytes = Uint8List(0x140);
  final ByteData data = ByteData.sublistView(bytes);
  bytes.setRange(0, 4, <int>[0x7f, 0x45, 0x4c, 0x46]);
  bytes[4] = 2; // ELF64
  bytes[5] = 1; // little endian
  bytes[6] = 1; // version
  data.setUint16(16, 3, Endian.little); // ET_DYN
  data.setUint16(18, 0xB7, Endian.little); // AArch64
  data.setUint32(20, 1, Endian.little);
  data.setUint64(24, 0x100, Endian.little); // entry
  data.setUint64(32, 64, Endian.little); // phoff
  data.setUint64(40, 0, Endian.little); // shoff
  data.setUint16(52, 64, Endian.little); // ehsize
  data.setUint16(54, 56, Endian.little); // phentsize
  data.setUint16(56, 1, Endian.little); // phnum
  data.setUint16(60, 64, Endian.little); // shentsize
  data.setUint16(62, 0, Endian.little); // shnum
  // PT_LOAD program header.
  final int ph = 64;
  data.setUint32(ph, 1, Endian.little);
  data.setUint32(ph + 4, 5, Endian.little);
  data.setUint64(ph + 8, 0, Endian.little);
  data.setUint64(ph + 16, 0, Endian.little);
  data.setUint64(ph + 24, 0, Endian.little);
  data.setUint64(ph + 32, bytes.length, Endian.little);
  data.setUint64(ph + 40, bytes.length, Endian.little);
  data.setUint64(ph + 48, 0x1000, Endian.little);
  for (int i = 0; i < 8; i++) {
    data.setUint32(0x100 + i * 4, 0xd503201f, Endian.little); // nop
  }
  return bytes;
}

Uint8List _zip(Map<String, List<int>> files) {
  final Archive archive = Archive();
  for (final MapEntry<String, List<int>> entry in files.entries) {
    archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Il2CppAnalyzer _analyzer({String package = 'com.example.game'}) {
  const String apk = '/data/app/base.apk';
  final Uint8List apkBytes = _zip(<String, List<int>>{
    'assets/bin/Data/Managed/Metadata/global-metadata.dat':
        buildIl2CppMetadata(),
    'lib/arm64-v8a/libil2cpp.so': _minimalElf(),
  });
  return Il2CppAnalyzer(
    files: _MemoryFiles(<String, Uint8List>{apk: apkBytes}),
    exec: (String command, int timeoutMs) async {
      if (command.startsWith('pm list packages')) {
        return pigeon.ShellExecResult(
          exitCode: 0,
          stdout: 'package:$apk=$package\n',
          stderr: '',
          durationMs: 1,
          timedOut: false,
        );
      }
      if (command.startsWith('pm path')) {
        return pigeon.ShellExecResult(
          exitCode: 0,
          stdout: 'package:$apk\n',
          stderr: '',
          durationMs: 1,
          timedOut: false,
        );
      }
      return pigeon.ShellExecResult(
        exitCode: 0,
        stdout: '',
        stderr: '',
        durationMs: 1,
        timedOut: false,
      );
    },
  );
}

void main() {
  test('probe extracts metadata and lib from a device APK', () async {
    final Il2CppAnalyzer analyzer = _analyzer();
    final Map<String, Object?> result = await analyzer.probe(
      'com.example.game',
    );

    expect(result['unity'], isTrue);
    final Map<String, Object?> metadata =
        result['metadata']! as Map<String, Object?>;
    expect(metadata['types'], 1);
    expect(metadata['methods'], 1);
    final Map<String, Object?> lib = result['lib']! as Map<String, Object?>;
    expect(lib['entry'], 'lib/arm64-v8a/libil2cpp.so');
    expect(analyzer.lastPackage, 'com.example.game');
  });

  test('dump, search and string literals reuse the cached metadata', () async {
    final Il2CppAnalyzer analyzer = _analyzer();
    await analyzer.probe('com.example.game');

    final Map<String, Object?> dump = await analyzer.dump(
      filter: 'Player',
      includeFields: true,
    );
    expect(dump['matched'], 1);
    expect(
      analyzer.sessionSnapshot('com.example.game')!['hasMetadata'],
      isTrue,
    );

    final Map<String, Object?> search = await analyzer.search(query: 'updat');
    expect(search['matched'], 1);

    final Map<String, Object?> strings = await analyzer.metadataStrings();
    expect(strings['values'], <String>['hello il2cpp']);
  });

  test('disassembles libil2cpp code by virtual address', () async {
    final Il2CppAnalyzer analyzer = _analyzer();
    await analyzer.probe('com.example.game');

    final Map<String, Object?> result = await analyzer.disassemble(
      address: '0x100',
      count: 4,
    );
    expect(result['words'], 4);
    expect((result['lines'] as List<Object?>).length, 4);
    expect('${(result['lines'] as List<Object?>).first}', contains('nop'));

    final Map<String, Object?> symbols = await analyzer.elfSymbols();
    expect(symbols['stripped'], isTrue);
  });
}
