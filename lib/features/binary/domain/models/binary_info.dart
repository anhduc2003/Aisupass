import 'dart:math';
import 'dart:typed_data';

/// ELF 文件头里与「这是什么库」有关的部分。
class ElfHeader {
  const ElfHeader({
    required this.is64,
    required this.littleEndian,
    required this.type,
    required this.machine,
    required this.entry,
    required this.sectionOffset,
    required this.sectionEntrySize,
    required this.sectionCount,
    required this.sectionNameIndex,
    this.programOffset = 0,
    this.programEntrySize = 0,
    this.programCount = 0,
  });

  final bool is64;
  final bool littleEndian;
  final int type;
  final int machine;
  final int entry;
  final int sectionOffset;
  final int sectionEntrySize;
  final int sectionCount;
  final int sectionNameIndex;

  /// 程序头表的位置与数量，用来在文件偏移和虚拟地址之间换算。
  final int programOffset;
  final int programEntrySize;
  final int programCount;

  String get machineName => switch (machine) {
    0x03 => 'x86',
    0x08 => 'mips',
    0x28 => 'arm',
    0x3e => 'x86_64',
    0xb7 => 'aarch64',
    0xf3 => 'riscv',
    _ => 'machine 0x${machine.toRadixString(16)}',
  };

  String get typeName => switch (type) {
    1 => 'relocatable',
    2 => 'executable',
    3 => 'shared object',
    4 => 'core',
    _ => 'type $type',
  };
}

/// 解析 ELF 头；不是 ELF 时返回 null。
ElfHeader? parseElfHeader(Uint8List bytes) {
  if (bytes.length < 0x34) return null;
  if (bytes[0] != 0x7f ||
      bytes[1] != 0x45 ||
      bytes[2] != 0x4c ||
      bytes[3] != 0x46) {
    return null;
  }
  final bool is64 = bytes[4] == 2;
  final bool littleEndian = bytes[5] != 2;
  final ByteData data = ByteData.sublistView(bytes);
  int read16(int offset) => littleEndian
      ? data.getUint16(offset, Endian.little)
      : data.getUint16(offset, Endian.big);
  int read32(int offset) => littleEndian
      ? data.getUint32(offset, Endian.little)
      : data.getUint32(offset, Endian.big);
  int read64(int offset) => littleEndian
      ? data.getUint64(offset, Endian.little)
      : data.getUint64(offset, Endian.big);

  final int type = read16(0x10);
  final int machine = read16(0x12);
  if (!is64) {
    return ElfHeader(
      is64: false,
      littleEndian: littleEndian,
      type: type,
      machine: machine,
      entry: read32(0x18),
      sectionOffset: read32(0x20),
      sectionEntrySize: read16(0x2e),
      sectionCount: read16(0x30),
      sectionNameIndex: read16(0x32),
      programOffset: read32(0x1c),
      programEntrySize: read16(0x2a),
      programCount: read16(0x2c),
    );
  }
  if (bytes.length < 0x40) return null;
  return ElfHeader(
    is64: true,
    littleEndian: littleEndian,
    type: type,
    machine: machine,
    entry: read64(0x18),
    sectionOffset: read64(0x28),
    sectionEntrySize: read16(0x3a),
    sectionCount: read16(0x3c),
    sectionNameIndex: read16(0x3e),
    programOffset: read64(0x20),
    programEntrySize: read16(0x36),
    programCount: read16(0x38),
  );
}

/// 程序头：只关心 PT_LOAD 的偏移/地址映射。
class ElfProgramHeader {
  const ElfProgramHeader({
    required this.type,
    required this.offset,
    required this.vaddr,
    required this.fileSize,
    required this.memSize,
    required this.flags,
  });

  final int type;
  final int offset;
  final int vaddr;
  final int fileSize;
  final int memSize;
  final int flags;

  bool get isLoad => type == 1;
  bool get isExecutable => isLoad && (flags & 1) != 0;
  bool get isWritable => isLoad && (flags & 2) != 0;
}

/// 解析程序头表；条数按上限截断。
List<ElfProgramHeader> parseProgramHeaders(Uint8List table, ElfHeader header) {
  const int maxEntries = 128;
  final int count = min(header.programCount, maxEntries);
  final int entrySize = header.programEntrySize;
  if (count <= 0 || entrySize <= 0) return const <ElfProgramHeader>[];
  final ByteData data = ByteData.sublistView(table);
  int r32(int o) => header.littleEndian
      ? data.getUint32(o, Endian.little)
      : data.getUint32(o, Endian.big);
  int r64(int o) => header.littleEndian
      ? data.getUint64(o, Endian.little)
      : data.getUint64(o, Endian.big);
  final List<ElfProgramHeader> headers = <ElfProgramHeader>[];
  for (int i = 0; i < count; i++) {
    final int base = i * entrySize;
    if (base + entrySize > table.length) break;
    headers.add(
      ElfProgramHeader(
        type: r32(base),
        flags: r32(base + 4),
        offset: header.is64 ? r64(base + 0x08) : r32(base + 0x04),
        vaddr: header.is64 ? r64(base + 0x10) : r32(base + 0x08),
        fileSize: header.is64 ? r64(base + 0x20) : r32(base + 0x10),
        memSize: header.is64 ? r64(base + 0x28) : r32(base + 0x14),
      ),
    );
  }
  return headers;
}

/// 文件偏移 → 虚拟地址；不在任何 PT_LOAD 里返回 null。
int? fileOffsetToVaddr(List<ElfProgramHeader> headers, int fileOffset) {
  for (final ElfProgramHeader header in headers) {
    if (!header.isLoad) continue;
    if (fileOffset >= header.offset &&
        fileOffset < header.offset + header.fileSize) {
      return header.vaddr + (fileOffset - header.offset);
    }
  }
  return null;
}

/// 虚拟地址 → 文件偏移；不在任何 PT_LOAD 里返回 null。
int? vaddrToFileOffset(List<ElfProgramHeader> headers, int vaddr) {
  for (final ElfProgramHeader header in headers) {
    if (!header.isLoad) continue;
    if (vaddr >= header.vaddr && vaddr < header.vaddr + header.fileSize) {
      return header.offset + (vaddr - header.vaddr);
    }
  }
  return null;
}

/// 一个 section 头。
class ElfSection {
  const ElfSection({
    required this.nameIndex,
    required this.type,
    required this.addr,
    required this.offset,
    required this.size,
    required this.link,
    required this.entrySize,
    this.name = '',
  });

  final int nameIndex;
  final int type;

  /// 该 section 在内存里的虚拟地址；映射文件偏移与地址时要用。
  final int addr;
  final int offset;
  final int size;
  final int link;
  final int entrySize;
  final String name;

  bool get isSymbolTable => type == 2 || type == 11;
}

/// 解析 section 头表；数量按 ELF 头给的上限截断，避免损坏文件把内存吃光。
List<ElfSection> parseSectionHeaders(Uint8List table, ElfHeader header) {
  const int maxSections = 512;
  final int count = min(header.sectionCount, maxSections);
  final int entrySize = header.sectionEntrySize;
  if (entrySize < (header.is64 ? 0x40 : 0x28)) return const <ElfSection>[];
  final List<ElfSection> sections = <ElfSection>[];
  final ByteData data = ByteData.sublistView(table);
  int r32(int o) => header.littleEndian
      ? data.getUint32(o, Endian.little)
      : data.getUint32(o, Endian.big);
  int r64(int o) => header.littleEndian
      ? data.getUint64(o, Endian.little)
      : data.getUint64(o, Endian.big);

  for (int i = 0; i < count; i++) {
    final int base = i * entrySize;
    if (base + entrySize > table.length) break;
    sections.add(
      ElfSection(
        nameIndex: r32(base),
        type: r32(base + 4),
        addr: header.is64 ? r64(base + 0x10) : r32(base + 0x0c),
        offset: header.is64 ? r64(base + 0x18) : r32(base + 0x10),
        size: header.is64 ? r64(base + 0x20) : r32(base + 0x14),
        link: r32(base + (header.is64 ? 0x28 : 0x18)),
        entrySize: header.is64 ? r64(base + 0x38) : r32(base + 0x24),
      ),
    );
  }
  return sections;
}

/// 用 shstrtab 的内容补上 section 名字。
List<ElfSection> nameSections(List<ElfSection> sections, Uint8List shstrtab) {
  final String table = String.fromCharCodes(shstrtab);
  return sections
      .map(
        (ElfSection section) => ElfSection(
          nameIndex: section.nameIndex,
          type: section.type,
          addr: section.addr,
          offset: section.offset,
          size: section.size,
          link: section.link,
          entrySize: section.entrySize,
          name: _cString(table, section.nameIndex),
        ),
      )
      .toList(growable: false);
}

/// 动态符号表里的一个符号；[value] 是运行期地址，静态分析时主要看名字。
class ElfSymbol {
  const ElfSymbol({
    required this.name,
    required this.value,
    required this.size,
    required this.info,
  });

  final String name;
  final int value;
  final int size;
  final int info;

  String get kind => switch (info & 0xf) {
    1 => 'object',
    2 => 'function',
    3 => 'section',
    4 => 'file',
    _ => 'other',
  };
}

/// 解析 `SHT_DYNSYM` / `SHT_SYMTAB` 与它引用的字符串表。
List<ElfSymbol> parseSymbols(
  Uint8List table,
  Uint8List strings, {
  required bool is64,
  required bool littleEndian,
  int limit = 5000,
}) {
  final String names = String.fromCharCodes(strings);
  final ByteData data = ByteData.sublistView(table);
  int r32(int o) => littleEndian
      ? data.getUint32(o, Endian.little)
      : data.getUint32(o, Endian.big);
  int r64(int o) => littleEndian
      ? data.getUint64(o, Endian.little)
      : data.getUint64(o, Endian.big);

  final int entrySize = is64 ? 24 : 16;
  final List<ElfSymbol> symbols = <ElfSymbol>[];
  for (int base = 0; base + entrySize <= table.length; base += entrySize) {
    final int nameIndex = r32(base);
    final int value = is64 ? r64(base + 8) : r32(base + 4);
    final int size = is64 ? r64(base + 16) : r32(base + 8);
    final int info = table[base + (is64 ? 4 : 12)];
    final String name = _cString(names, nameIndex);
    if (name.isEmpty) continue;
    symbols.add(ElfSymbol(name: name, value: value, size: size, info: info));
    if (symbols.length >= limit) break;
  }
  return symbols;
}

/// 从字符串表里取一个以 0 结尾的名字。
String _cString(String table, int index) {
  if (index < 0 || index >= table.length) return '';
  int end = index;
  while (end < table.length && table.codeUnitAt(end) != 0) {
    end++;
  }
  return table.substring(index, end);
}

/// Lua 文件头信息：源码还是字节码、版本、字节序。
class LuaInfo {
  const LuaInfo({
    required this.isBytecode,
    required this.version,
    required this.isLuaJit,
    this.endianness = '',
  });

  final bool isBytecode;
  final String version;
  final bool isLuaJit;
  final String endianness;

  String get summary => isLuaJit
      ? 'LuaJIT bytecode'
      : isBytecode
      ? 'Lua $version bytecode'
      : 'Lua $version source';
}

/// 识别 Lua 源码（可能是 `--` 注释开头）与各版本字节码。
LuaInfo? parseLuaHeader(Uint8List head) {
  if (head.length >= 3 &&
      head[0] == 0x1b &&
      head[1] == 0x4c &&
      head[2] == 0x4a) {
    // "\x1bLJ" + version byte
    final int v = head.length > 3 ? head[3] : 0;
    return LuaInfo(isBytecode: true, version: 'JIT$v', isLuaJit: true);
  }
  if (head.isNotEmpty &&
      head[0] == 0x1b &&
      head.length >= 5 &&
      head[1] == 0x4c) {
    final int version = head[4];
    return LuaInfo(
      isBytecode: true,
      version: '5.${version - 0x50}',
      isLuaJit: false,
      endianness: head.length > 5 && head[5] == 1 ? 'little' : 'big',
    );
  }
  // 源码识别：前 512 字节里出现典型的 Lua 关键字即可。
  final String text = String.fromCharCodes(head.take(512));
  if (RegExp(
    r'(^|\n)\s*(local\s+function|function\s+[\w.:]+|--\[\[|#!/usr/bin/lua)',
  ).hasMatch(text)) {
    return const LuaInfo(isBytecode: false, version: 'source', isLuaJit: false);
  }
  return null;
}

/// 头部魔数 → 一句可读的类型判断；认不出就返回空串。
String detectMagic(List<int> head) {
  if (head.length >= 4 && head[0] == 0x7f && head[1] == 0x45) return 'elf';
  if (head.length >= 3 && head[0] == 0x1b && head[1] == 0x4c) return 'lua';
  if (head.length >= 4 && head[0] == 0x50 && head[1] == 0x4b) return 'zip';
  if (head.length >= 2 && head[0] == 0x1f && head[1] == 0x8b) return 'gzip';
  if (head.length >= 2 &&
      head[0] == 0x78 &&
      (head[1] == 0x01 ||
          head[1] == 0x5e ||
          head[1] == 0x9c ||
          head[1] == 0xda)) {
    return 'zlib';
  }
  if (head.length >= 4 &&
      head[0] == 0x64 &&
      head[1] == 0x65 &&
      head[2] == 0x78) {
    return 'dex';
  }
  if (head.length >= 4 &&
      head[0] == 0xfd &&
      head[1] == 0x37 &&
      head[2] == 0x7a &&
      head[3] == 0x58) {
    return 'xz';
  }
  return '';
}

/// 香农熵（0..8）；越高越像压缩/加密数据。
double shannonEntropy(List<int> bytes) {
  if (bytes.isEmpty) return 0;
  final List<int> counts = List<int>.filled(256, 0);
  for (final int byte in bytes) {
    counts[byte & 0xff]++;
  }
  double entropy = 0;
  final double total = bytes.length.toDouble();
  for (final int count in counts) {
    if (count == 0) continue;
    final double p = count / total;
    entropy -= p * (log(p) / ln2);
  }
  return entropy;
}

/// 十六进制串 → 字节；非法输入返回 null。
Uint8List? parseHexBytes(String hex) {
  final String cleaned = hex.replaceAll(RegExp(r'\s'), '').replaceAll('0x', '');
  if (cleaned.isEmpty || cleaned.length.isOdd) return null;
  if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(cleaned)) return null;
  final Uint8List out = Uint8List(cleaned.length ~/ 2);
  for (int i = 0; i < out.length; i++) {
    out[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

/// 字节 → 空格分隔的十六进制。
String toHex(List<int> bytes) =>
    bytes.map((int b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

/// 十六进制 + ASCII 视图，用于给模型看一小段原始数据。
String hexDump(List<int> bytes, {int baseOffset = 0, int width = 16}) {
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < bytes.length; i += width) {
    final int end = i + width > bytes.length ? bytes.length : i + width;
    final String offset = (baseOffset + i).toRadixString(16).padLeft(8, '0');
    final List<int> row = bytes.sublist(i, end);
    final String hex = row
        .map((int b) => b.toRadixString(16).padLeft(2, '0'))
        .join(' ');
    final String ascii = row
        .map((int b) => b >= 0x20 && b < 0x7f ? String.fromCharCode(b) : '.')
        .join();
    out.writeln('$offset  ${hex.padRight(width * 3 - 1)}  $ascii');
  }
  return out.toString();
}
