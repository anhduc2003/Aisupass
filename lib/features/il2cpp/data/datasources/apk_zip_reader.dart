import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// 从设备上的 APK 按范围读取 ZIP 条目，不把整个 APK 拉进内存。
///
/// APK 可能是 split（libil2cpp.so 常在 config.arm64_v8a.apk），所以每次
/// 读取都要显式给出归档路径；同一个 reader 只负责一个文件。
class ApkZipReader {
  ApkZipReader({
    required this.path,
    required this.sizeOf,
    required this.readRange,
  });

  final String path;
  final Future<int?> Function(String path) sizeOf;
  final Future<Uint8List?> Function(String path, int offset, int length)
  readRange;

  static const int _chunk = 8 * 1024 * 1024;
  static const int _maxUncompressed = 128 * 1024 * 1024;

  int? _archiveSize;
  List<ApkZipEntry>? _entries;

  /// 归档大小；读不到返回 null。
  Future<int?> archiveSize() async => _archiveSize ??= await sizeOf(path);

  /// 中央目录里的所有条目（缓存）。
  Future<List<ApkZipEntry>> entries() async {
    final List<ApkZipEntry>? cached = _entries;
    if (cached != null) return cached;
    final int? size = await archiveSize();
    if (size == null || size < 22) {
      throw const ApkZipException('apkUnreadable');
    }
    final int tailLength = size < 70000 ? size : 70000;
    final Uint8List? tail = await readRange(
      path,
      size - tailLength,
      tailLength,
    );
    if (tail == null) throw const ApkZipException('apkTailUnreadable');
    final int eocd = _findEndOfCentralDirectory(tail);
    if (eocd < 0) throw const ApkZipException('apkNoZipEnd');
    final ByteData tailData = ByteData.sublistView(tail);

    int entryCount = tailData.getUint16(eocd + 10, Endian.little);
    int directorySize = tailData.getUint32(eocd + 12, Endian.little);
    int directoryOffset = tailData.getUint32(eocd + 16, Endian.little);

    // ZIP64：条目数或偏移溢出时从 ZIP64 EOCD 再读一次。
    if (entryCount == 0xFFFF ||
        directorySize == 0xFFFFFFFF ||
        directoryOffset == 0xFFFFFFFF) {
      final int locator = _findSignature(
        tail,
        eocd,
        0x07064b50,
      ); // ZIP64 EOCD locator
      if (locator < 0 || locator + 20 > tail.length) {
        throw const ApkZipException('apkZip64Missing');
      }
      final ByteData locatorData = ByteData.sublistView(tail);
      final int zip64Offset = locatorData.getUint64(locator + 8, Endian.little);
      final Uint8List? record = await readRange(path, zip64Offset, 56);
      if (record == null || record.length < 56) {
        throw const ApkZipException('apkZip64Unreadable');
      }
      final ByteData recordData = ByteData.sublistView(record);
      if (recordData.getUint32(0, Endian.little) != 0x06064b50) {
        throw const ApkZipException('apkZip64BadSignature');
      }
      entryCount = recordData.getUint64(32, Endian.little);
      directorySize = recordData.getUint64(40, Endian.little);
      directoryOffset = recordData.getUint64(48, Endian.little);
    }

    if (entryCount <= 0 ||
        entryCount > 400000 ||
        directorySize <= 0 ||
        directoryOffset < 0 ||
        directoryOffset + directorySize > size) {
      throw const ApkZipException('apkCentralDirectoryInvalid');
    }

    final Uint8List? directory = await _readConcat(
      directoryOffset,
      directorySize,
    );
    if (directory == null) {
      throw const ApkZipException('apkCentralDirectoryUnreadable');
    }
    final List<ApkZipEntry> entries = _parseCentralDirectory(directory);
    _entries = entries;
    return entries;
  }

  /// 按后缀找条目；多个匹配时优先完整路径以 `librarySuffix` 结尾的那个。
  Future<ApkZipEntry?> find(String nameSuffix) async {
    final List<ApkZipEntry> all = await entries();
    for (final ApkZipEntry entry in all) {
      if (entry.name == nameSuffix || entry.name.endsWith('/$nameSuffix')) {
        return entry;
      }
    }
    return null;
  }

  /// 解压一个条目；超过 [maxBytes] 直接报错而不是悄悄截断。
  Future<Uint8List> readEntry(
    ApkZipEntry entry, {
    int maxBytes = _maxUncompressed,
  }) async {
    if (entry.uncompressedSize > maxBytes) {
      throw ApkZipException(
        'apkEntryTooLarge',
        detail: '${entry.uncompressedSize}',
      );
    }
    if (entry.isEncrypted) {
      throw const ApkZipException('apkEntryEncrypted');
    }
    final Uint8List? header = await readRange(
      path,
      entry.localHeaderOffset,
      30,
    );
    if (header == null || header.length < 30) {
      throw const ApkZipException('apkLocalHeaderUnreadable');
    }
    final ByteData headerData = ByteData.sublistView(header);
    if (headerData.getUint32(0, Endian.little) != 0x04034b50) {
      throw const ApkZipException('apkLocalHeaderBadSignature');
    }
    final int nameLength = headerData.getUint16(26, Endian.little);
    final int extraLength = headerData.getUint16(28, Endian.little);
    final int dataOffset =
        entry.localHeaderOffset + 30 + nameLength + extraLength;
    final Uint8List? compressed = await _readConcat(
      dataOffset,
      entry.compressedSize,
    );
    if (compressed == null) {
      throw const ApkZipException('apkEntryUnreadable');
    }
    Uint8List out;
    if (entry.compressionMethod == 0) {
      out = compressed;
    } else if (entry.compressionMethod == 8) {
      try {
        out = Uint8List.fromList(ZLibCodec(raw: true).decode(compressed));
      } catch (error) {
        throw ApkZipException('apkInflateFailed', detail: '$error');
      }
    } else {
      throw ApkZipException(
        'apkUnsupportedCompression',
        detail: '${entry.compressionMethod}',
      );
    }
    if (out.length > maxBytes) {
      throw ApkZipException('apkEntryTooLarge', detail: '${out.length}');
    }
    if (entry.uncompressedSize > 0 && out.length != entry.uncompressedSize) {
      throw ApkZipException(
        'apkSizeMismatch',
        detail: '${out.length}/${entry.uncompressedSize}',
      );
    }
    return out;
  }

  Future<Uint8List?> _readConcat(int offset, int length) async {
    if (length <= 0) return Uint8List(0);
    final BytesBuilder builder = BytesBuilder(copy: false);
    int read = 0;
    while (read < length) {
      final int want = length - read > _chunk ? _chunk : length - read;
      final Uint8List? part = await readRange(path, offset + read, want);
      if (part == null || part.isEmpty) return null;
      builder.add(part);
      read += part.length;
      if (part.length < want) break;
    }
    final Uint8List bytes = builder.takeBytes();
    return bytes.length == length ? bytes : null;
  }

  static int _findEndOfCentralDirectory(Uint8List tail) {
    for (int i = tail.length - 22; i >= 0; i--) {
      if (tail[i] == 0x50 &&
          tail[i + 1] == 0x4b &&
          tail[i + 2] == 0x05 &&
          tail[i + 3] == 0x06) {
        return i;
      }
    }
    return -1;
  }

  static int _findSignature(Uint8List bytes, int before, int signature) {
    for (int i = before - 4; i >= 0; i--) {
      final int value =
          bytes[i] |
          (bytes[i + 1] << 8) |
          (bytes[i + 2] << 16) |
          (bytes[i + 3] << 24);
      if (value == signature) return i;
    }
    return -1;
  }

  static List<ApkZipEntry> _parseCentralDirectory(Uint8List directory) {
    final List<ApkZipEntry> entries = <ApkZipEntry>[];
    final ByteData data = ByteData.sublistView(directory);
    int cursor = 0;
    while (cursor + 46 <= directory.length) {
      if (data.getUint32(cursor, Endian.little) != 0x02014b50) break;
      final int flags = data.getUint16(cursor + 8, Endian.little);
      final int method = data.getUint16(cursor + 10, Endian.little);
      int compressedSize = data.getUint32(cursor + 20, Endian.little);
      int uncompressedSize = data.getUint32(cursor + 24, Endian.little);
      final int nameLength = data.getUint16(cursor + 28, Endian.little);
      final int extraLength = data.getUint16(cursor + 30, Endian.little);
      final int commentLength = data.getUint16(cursor + 32, Endian.little);
      int localHeaderOffset = data.getUint32(cursor + 42, Endian.little);
      final int nameStart = cursor + 46;
      final int extraStart = nameStart + nameLength;
      if (extraStart + extraLength > directory.length) break;
      final String name = utf8.decode(
        directory.sublist(nameStart, extraStart),
        allowMalformed: true,
      );

      if (compressedSize == 0xFFFFFFFF ||
          uncompressedSize == 0xFFFFFFFF ||
          localHeaderOffset == 0xFFFFFFFF) {
        final (int, int, int) zip64 = _readZip64Extra(
          directory,
          extraStart,
          extraLength,
          uncompressedSize == 0xFFFFFFFF,
          compressedSize == 0xFFFFFFFF,
          localHeaderOffset == 0xFFFFFFFF,
        );
        if (uncompressedSize == 0xFFFFFFFF) uncompressedSize = zip64.$1;
        if (compressedSize == 0xFFFFFFFF) compressedSize = zip64.$2;
        if (localHeaderOffset == 0xFFFFFFFF) localHeaderOffset = zip64.$3;
      }

      entries.add(
        ApkZipEntry(
          name: name,
          compressionMethod: method,
          compressedSize: compressedSize,
          uncompressedSize: uncompressedSize,
          localHeaderOffset: localHeaderOffset,
          isEncrypted: (flags & 0x1) == 1,
        ),
      );
      cursor = extraStart + extraLength + commentLength;
    }
    return entries;
  }

  static (int, int, int) _readZip64Extra(
    Uint8List directory,
    int start,
    int length,
    bool wantUncompressed,
    bool wantCompressed,
    bool wantOffset,
  ) {
    int cursor = start;
    final int end = start + length;
    final ByteData data = ByteData.sublistView(directory);
    while (cursor + 4 <= end) {
      final int id = data.getUint16(cursor, Endian.little);
      final int size = data.getUint16(cursor + 2, Endian.little);
      final int body = cursor + 4;
      if (body + size > end) break;
      if (id == 0x0001) {
        int at = body;
        int uncompressed = 0;
        int compressed = 0;
        int offset = 0;
        if (wantUncompressed && at + 8 <= body + size) {
          uncompressed = data.getUint64(at, Endian.little);
          at += 8;
        }
        if (wantCompressed && at + 8 <= body + size) {
          compressed = data.getUint64(at, Endian.little);
          at += 8;
        }
        if (wantOffset && at + 8 <= body + size) {
          offset = data.getUint64(at, Endian.little);
          at += 8;
        }
        return (uncompressed, compressed, offset);
      }
      cursor = body + size;
    }
    return (0, 0, 0);
  }
}

/// APK 中央目录里的一条记录。
class ApkZipEntry {
  const ApkZipEntry({
    required this.name,
    required this.compressionMethod,
    required this.compressedSize,
    required this.uncompressedSize,
    required this.localHeaderOffset,
    required this.isEncrypted,
  });

  final String name;
  final int compressionMethod;
  final int compressedSize;
  final int uncompressedSize;
  final int localHeaderOffset;
  final bool isEncrypted;
}

/// APK 读取失败。
class ApkZipException implements Exception {
  const ApkZipException(this.code, {this.detail});

  final String code;
  final String? detail;

  @override
  String toString() => detail == null ? code : '$code: $detail';
}
