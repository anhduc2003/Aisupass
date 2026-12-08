import 'dart:typed_data';

import 'package:Aisupass/features/binary/domain/models/binary_info.dart';

/// 内存里的 libil2cpp.so 视图：节表、程序头与符号表，供反汇编与符号查找。
class Il2CppElf {
  Il2CppElf._(
    this.bytes,
    this.header,
    this.sections,
    this.programs,
    this.symbols,
  );

  final Uint8List bytes;
  final ElfHeader header;
  final List<ElfSection> sections;
  final List<ElfProgramHeader> programs;
  final List<ElfSymbol> symbols;

  static Il2CppElf? parse(Uint8List bytes) {
    if (bytes.length < 0x40) return null;
    final ElfHeader? header = parseElfHeader(
      Uint8List.sublistView(
        bytes,
        0,
        bytes.length < 0x40 ? bytes.length : 0x40,
      ),
    );
    if (header == null) return null;

    List<ElfProgramHeader> programs = const <ElfProgramHeader>[];
    if (header.programCount > 0 && header.programEntrySize > 0) {
      final int count = header.programCount > 128 ? 128 : header.programCount;
      final int start = header.programOffset;
      final int end = start + header.programEntrySize * count;
      if (start >= 0 && end <= bytes.length) {
        programs = parseProgramHeaders(
          Uint8List.sublistView(bytes, start, end),
          header,
        );
      }
    }

    List<ElfSection> sections = const <ElfSection>[];
    if (header.sectionCount > 0 && header.sectionEntrySize > 0) {
      final int count = header.sectionCount > 512 ? 512 : header.sectionCount;
      final int start = header.sectionOffset;
      final int end = start + header.sectionEntrySize * count;
      if (start >= 0 && end <= bytes.length) {
        sections = parseSectionHeaders(
          Uint8List.sublistView(bytes, start, end),
          header,
        );
        if (header.sectionNameIndex < sections.length) {
          final ElfSection names = sections[header.sectionNameIndex];
          if (names.offset >= 0 && names.offset + names.size <= bytes.length) {
            sections = nameSections(
              sections,
              Uint8List.sublistView(
                bytes,
                names.offset,
                names.offset + names.size,
              ),
            );
          }
        }
      }
    }

    final List<ElfSymbol> symbols = <ElfSymbol>[];
    for (final ElfSection section in sections) {
      if (!section.isSymbolTable || section.entrySize == 0) continue;
      if (section.link >= sections.length) continue;
      final ElfSection strings = sections[section.link];
      if (section.offset < 0 ||
          section.offset + section.size > bytes.length ||
          strings.offset < 0 ||
          strings.offset + strings.size > bytes.length) {
        continue;
      }
      symbols.addAll(
        parseSymbols(
          Uint8List.sublistView(
            bytes,
            section.offset,
            section.offset + section.size,
          ),
          Uint8List.sublistView(
            bytes,
            strings.offset,
            strings.offset + strings.size,
          ),
          is64: header.is64,
          littleEndian: header.littleEndian,
          limit: 40000,
        ),
      );
    }

    return Il2CppElf._(bytes, header, sections, programs, symbols);
  }

  /// 虚拟地址 → 文件偏移。
  int? vaddrToOffset(int vaddr) {
    if (programs.isNotEmpty) {
      return vaddrToFileOffset(programs, vaddr);
    }
    for (final ElfSection section in sections) {
      if (section.addr <= vaddr &&
          vaddr < section.addr + section.size &&
          section.size > 0) {
        return section.offset + (vaddr - section.addr);
      }
    }
    return null;
  }

  /// 文件偏移 → 虚拟地址。
  int? offsetToVaddr(int offset) {
    if (programs.isNotEmpty) {
      return fileOffsetToVaddr(programs, offset);
    }
    for (final ElfSection section in sections) {
      if (section.offset <= offset &&
          offset < section.offset + section.size &&
          section.size > 0) {
        return section.addr + (offset - section.offset);
      }
    }
    return null;
  }

  List<ElfSymbol> functionsMatching(String query, {int limit = 50}) {
    final String needle = query.trim().toLowerCase();
    final List<ElfSymbol> found = <ElfSymbol>[];
    for (final ElfSymbol symbol in symbols) {
      if (symbol.kind != 'function') continue;
      if (needle.isNotEmpty && !symbol.name.toLowerCase().contains(needle)) {
        continue;
      }
      found.add(symbol);
      if (found.length >= limit) break;
    }
    return found;
  }

  ElfSymbol? findFunction(String name) {
    final String needle = name.trim();
    for (final ElfSymbol symbol in symbols) {
      if (symbol.kind == 'function' && symbol.name == needle) return symbol;
    }
    for (final ElfSymbol symbol in symbols) {
      if (symbol.kind == 'function' &&
          symbol.name.toLowerCase() == needle.toLowerCase()) {
        return symbol;
      }
    }
    return null;
  }

  /// 读取 [vaddr] 起的一段代码字节。
  Uint8List? codeAt(int vaddr, int length) {
    final int? offset = vaddrToOffset(vaddr);
    if (offset == null || offset < 0 || offset + length > bytes.length) {
      return null;
    }
    return Uint8List.sublistView(bytes, offset, offset + length);
  }
}
