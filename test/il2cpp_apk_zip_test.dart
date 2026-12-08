import 'dart:math';
import 'dart:typed_data';

import 'package:Aisupass/features/il2cpp/data/datasources/apk_zip_reader.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

ApkZipReader _readerFor(Uint8List bytes) => ApkZipReader(
  path: '/data/app/base.apk',
  sizeOf: (String path) async => bytes.length,
  readRange: (String path, int offset, int length) async {
    if (offset < 0 || offset >= bytes.length) return null;
    final int end = min(offset + length, bytes.length);
    return Uint8List.sublistView(bytes, offset, end);
  },
);

Uint8List _zip(Map<String, List<int>> files) {
  final Archive archive = Archive();
  for (final MapEntry<String, List<int>> entry in files.entries) {
    archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  test('reads a deflated entry out of an APK central directory', () async {
    final Uint8List metadata = Uint8List.fromList(
      List<int>.generate(4096, (int i) => i % 251),
    );
    final Uint8List apk = _zip(<String, List<int>>{
      'assets/bin/Data/Managed/Metadata/global-metadata.dat': metadata,
      'lib/arm64-v8a/libil2cpp.so': utf8Bytes('<elf placeholder>'),
    });
    final ApkZipReader reader = _readerFor(apk);

    final ApkZipEntry? entry = await reader.find(
      'assets/bin/Data/Managed/Metadata/global-metadata.dat',
    );
    expect(entry, isNotNull);
    final Uint8List out = await reader.readEntry(entry!);
    expect(out.length, metadata.length);
    expect(out.sublist(0, 16), metadata.sublist(0, 16));
    expect(out.sublist(4000), metadata.sublist(4000));
  });

  test('missing entries return null instead of throwing', () async {
    final Uint8List apk = _zip(<String, List<int>>{
      'lib/armeabi-v7a/libil2cpp.so': <int>[1, 2, 3],
    });
    final ApkZipReader reader = _readerFor(apk);
    expect(await reader.find('lib/arm64-v8a/libil2cpp.so'), isNull);
    expect(await reader.find('lib/armeabi-v7a/libil2cpp.so'), isNotNull);
  });

  test('rejects a file that is not a ZIP archive', () async {
    final ApkZipReader reader = _readerFor(Uint8List(1024));
    expect(
      () => reader.entries(),
      throwsA(
        isA<ApkZipException>().having(
          (ApkZipException e) => e.code,
          'code',
          'apkNoZipEnd',
        ),
      ),
    );
  });
}

List<int> utf8Bytes(String value) => value.codeUnits;
