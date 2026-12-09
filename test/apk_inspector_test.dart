import 'dart:math';
import 'dart:typed_data';

import 'package:Aisupass/features/apk/data/apk_inspector.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

const String _apk = '/data/app/base.apk';
const String _pkg = 'com.example.app';

Future<pigeon.ShellExecResult> _noop(String command, int timeoutMs) async =>
    pigeon.ShellExecResult(
      exitCode: 0,
      stdout: '',
      stderr: '',
      durationMs: 0,
      timedOut: false,
    );

class _MemoryFiles extends DeviceFileDatasource {
  _MemoryFiles(this.apkBytes) : super(exec: _noop);

  final Uint8List apkBytes;
  final Map<String, Uint8List> written = <String, Uint8List>{};

  @override
  Future<int?> sizeOf(String path) async =>
      path == _apk ? apkBytes.length : null;

  @override
  Future<Uint8List?> readRange(String path, int offset, int length) async {
    if (path != _apk || offset < 0 || offset >= apkBytes.length) return null;
    final int end = min(offset + length, apkBytes.length);
    return Uint8List.sublistView(apkBytes, offset, end);
  }

  @override
  Future<Uint8List?> readRangeFast(String path, int offset, int length) =>
      readRange(path, offset, length);

  @override
  Future<void> writeFile(String path, Uint8List bytes) async {
    written[path] = bytes;
  }
}

Uint8List _zip(Map<String, List<int>> files) {
  final Archive archive = Archive();
  for (final MapEntry<String, List<int>> entry in files.entries) {
    archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

ApkInspector _inspector(Uint8List apk, {bool packageKnown = true}) =>
    ApkInspector(
      files: _MemoryFiles(apk),
      exec: (String command, int timeoutMs) async {
        if (command.startsWith('pm path') && packageKnown) {
          return pigeon.ShellExecResult(
            exitCode: 0,
            stdout: 'package:$_apk\n',
            stderr: '',
            durationMs: 1,
            timedOut: false,
          );
        }
        return pigeon.ShellExecResult(
          exitCode: 1,
          stdout: '',
          stderr: 'not found',
          durationMs: 1,
          timedOut: false,
        );
      },
    );

void main() {
  test('classifies a Unity APK and lists dex, libs and markers', () async {
    final Uint8List apk = _zip(<String, List<int>>{
      'classes.dex': <int>[1, 2, 3, 4],
      'lib/arm64-v8a/libil2cpp.so': <int>[5, 6, 7],
      'assets/bin/Data/Managed/Metadata/global-metadata.dat': <int>[8, 9],
      'META-INF/CERT.RSA': <int>[1],
      'res/layout/activity_main.xml': <int>[2],
    });
    final Map<String, Object?> result = await _inspector(apk)
        .inspect(package: _pkg);

    expect(result['classification'], 'unity-il2cpp');
    expect(result['packer'], isEmpty);
    final List<Object?> reports = result['apks']! as List<Object?>;
    final Map<String, Object?> report = reports.single as Map<String, Object?>;
    expect((report['dex']! as List<Object?>), hasLength(1));
    expect(report['signatureFiles'], 1);
    expect((report['abiCounts'] as Map<String, Object?>)['arm64-v8a'], 1);
    expect((report['markers']! as List<Object?>), contains('unity'));
  });

  test('flags known packers and skips layer advice', () async {
    final Uint8List apk = _zip(<String, List<int>>{
      'classes.dex': <int>[1],
      'lib/arm64-v8a/libjiagu.so': <int>[2],
    });
    final Map<String, Object?> result = await _inspector(apk)
        .inspect(package: _pkg);

    expect(result['classification'], 'packed');
    expect(result['packer'], contains('libjiagu'));
    expect('${result['next']}', contains('packer'));
  });

  test('filter lists matching entry names only', () async {
    final Uint8List apk = _zip(<String, List<int>>{
      'classes.dex': <int>[1],
      'assets/index.android.bundle': <int>[2],
    });
    final Map<String, Object?> result = await _inspector(apk)
        .inspect(package: _pkg, filter: 'bundle');

    final Map<String, Object?> report =
        (result['apks']! as List<Object?>).single as Map<String, Object?>;
    expect(report['matchingEntries'], <String>['assets/index.android.bundle']);
    expect(result['classification'], 'react-native');
  });

  test('extractEntry writes the requested bytes to the target path', () async {
    final Uint8List apk = _zip(<String, List<int>>{
      'classes.dex': <int>[10, 20, 30],
    });
    final _MemoryFiles files = _MemoryFiles(apk);
    final ApkInspector inspector = ApkInspector(
      files: files,
      exec: (String c, int t) async {
        return pigeon.ShellExecResult(
          exitCode: 0,
          stdout: 'package:$_apk\n',
          stderr: '',
          durationMs: 1,
          timedOut: false,
        );
      },
    );

    final Map<String, Object?> result = await inspector.extractEntry(
      package: _pkg,
      entry: 'classes.dex',
      outputPath: '/data/local/tmp/classes.dex',
    );
    expect(result['bytes'], 3);
    expect(files.written['/data/local/tmp/classes.dex'], <int>[10, 20, 30]);
  });

  test('missing entry reports close candidates instead of guessing', () async {
    final Uint8List apk = _zip(<String, List<int>>{
      'assets/index.android.bundle': <int>[1],
    });
    expect(
      () => _inspector(apk).extractEntry(package: _pkg, entry: 'bundle'),
      throwsA(
        isA<ApkInspectorException>()
            .having(
              (ApkInspectorException e) => e.code,
              'code',
              'entryNotFound',
            )
            .having(
              (ApkInspectorException e) => e.detail,
              'detail',
              contains('index.android.bundle'),
            ),
      ),
    );
  });
}
