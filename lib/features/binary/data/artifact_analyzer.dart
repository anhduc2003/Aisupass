import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:Aisupass/features/binary/domain/models/ai_shell.dart';
import 'package:Aisupass/features/binary/domain/models/arm64.dart';
import 'package:Aisupass/features/binary/domain/models/artifact_codecs.dart';
import 'package:Aisupass/features/binary/domain/models/binary_info.dart';

/// 把「设备上的一个文件」变成结构化结论，AI 与界面共用同一套事实。
///
/// 每个结果都带 `next`：告诉调用方下一步最省事的检查，避免模型在
/// `logcat`/`grep` 之间来回瞎逛。
class ArtifactAnalyzer {
  const ArtifactAnalyzer({required this.files});

  final DeviceFileDatasource files;

  Future<Map<String, Object?>> probe(String path) async {
    final int? size = await files.sizeOf(path);
    if (size == null) {
      return <String, Object?>{
        'path': path,
        'exists': false,
        'next': <String>[
          'File is missing or unreadable as root. List the directory with '
              'device_dir_list and pick a real path before retrying.',
        ],
      };
    }
    final Uint8List head = await files.readRange(path, 0, 4096) ?? Uint8List(0);
    final Map<String, Object?> result = <String, Object?>{
      'path': path,
      'exists': true,
      'size': size,
      'magic': detectMagic(head),
      'entropy': double.parse(
        shannonEntropy(head.take(4096).toList()).toStringAsFixed(2),
      ),
      'headHex': hexDump(head.take(64).toList(), width: 16),
      'hint': suggestDecode(head),
    };

    final ElfHeader? elf = parseElfHeader(head);
    if (elf != null) {
      result['elf'] = <String, Object?>{
        'class': elf.is64 ? 'ELF64' : 'ELF32',
        'endian': elf.littleEndian ? 'little' : 'big',
        'machine': elf.machineName,
        'type': elf.typeName,
        'entry': '0x${elf.entry.toRadixString(16)}',
        'sections': elf.sectionCount,
      };
      result['next'] = <String>[
        'Call elf_sections to see .text/.data/.dynsym offsets, then '
            'elf_symbols with a filter (e.g. "lua", "decrypt", "xxtea") to '
            'find the routine that matters.',
        'Use file_strings with the same filter to read literals around that '
            'routine; offsets from symbols point straight at the code.',
      ];
    } else {
      final LuaInfo? lua = parseLuaHeader(head);
      if (lua != null) {
        result['lua'] = <String, Object?>{
          'summary': lua.summary,
          'bytecode': lua.isBytecode,
          'endian': lua.endianness,
        };
        result['next'] = lua.isBytecode
            ? <String>[
                'Bytecode is readable: file_strings lists constants, and '
                    'text_read/binary_hex_read inspect the header.',
                'If the user wants source back, say plainly that this needs a '
                    'decompiler; do not invent decompiled code.',
              ]
            : <String>[
                'Source text: text_read returns it and text_write saves an '
                    'edited copy after a backup.',
              ];
      } else if (result['magic'] == 'zlib' || result['magic'] == 'gzip') {
        result['next'] = <String>[
          'Call artifact_decode with scheme ${result['magic']} to unpack it.',
        ];
      } else {
        result['next'] = <String>[
          'Not a recognised container. If entropy is above 7.5 it is probably '
              'encrypted: call artifact_decode with scheme auto, and if that '
              'fails try xxtea with the key you found via file_strings.',
          'file_strings with filter "xxtea|decrypt|key" usually reveals the '
              'scheme the app uses.',
        ];
      }
    }
    return result;
  }

  Future<Map<String, Object?>> sections(String path) async {
    final _ElfView? view = await _readElf(path);
    if (view == null) {
      return <String, Object?>{'path': path, 'elf': false};
    }
    return <String, Object?>{
      'path': path,
      'elf': true,
      'machine': view.header.machineName,
      'type': view.header.typeName,
      'sections': view.sections
          .map(
            (ElfSection s) => <String, Object?>{
              'name': s.name,
              'type': s.type,
              'offset': s.offset,
              'size': s.size,
              'symbols': s.isSymbolTable,
            },
          )
          .toList(growable: false),
    };
  }

  Future<Map<String, Object?>> symbols(
    String path, {
    String filter = '',
    int limit = 200,
  }) async {
    final _ElfView? view = await _readElf(path);
    if (view == null) return <String, Object?>{'path': path, 'elf': false};
    final List<Map<String, Object?>> found = <Map<String, Object?>>[];
    for (final ElfSection section in view.sections.where(
      (ElfSection s) => s.isSymbolTable && s.size > 0,
    )) {
      if (section.link >= view.sections.length) continue;
      final ElfSection strings = view.sections[section.link];
      final Uint8List? table = await files.readRange(
        path,
        section.offset,
        min(section.size, 8 * 1024 * 1024),
      );
      final Uint8List? strtab = await files.readRange(
        path,
        strings.offset,
        min(strings.size, 8 * 1024 * 1024),
      );
      if (table == null || strtab == null) continue;
      final List<ElfSymbol> parsed = parseSymbols(
        table,
        strtab,
        is64: view.header.is64,
        littleEndian: view.header.littleEndian,
        limit: 20000,
      );
      final String needle = filter.trim().toLowerCase();
      for (final ElfSymbol symbol in parsed) {
        if (needle.isNotEmpty && !symbol.name.toLowerCase().contains(needle)) {
          continue;
        }
        found.add(<String, Object?>{
          'name': symbol.name,
          'kind': symbol.kind,
          'addr': '0x${symbol.value.toRadixString(16)}',
          'size': symbol.size,
          'section': section.name,
        });
        if (found.length >= limit) break;
      }
      if (found.length >= limit) break;
    }
    return <String, Object?>{
      'path': path,
      'filter': filter,
      'count': found.length,
      'symbols': found,
      'next': found.isEmpty
          ? <String>[
              'No matching symbols. The library may be stripped or the name '
                  'obfuscated; switch to file_strings with the same filter.',
            ]
          : <String>[
              'binary_hex_read at (addr - load_base) is NOT reliable on '
                  'shared objects; use the section offset from elf_sections '
                  'and file_strings around the same name instead.',
            ],
    };
  }

  Future<Map<String, Object?>> strings(
    String path, {
    String pattern = '',
    int minLength = 6,
    int limit = 200,
  }) async {
    final List<String> lines = await files.scanStrings(
      path,
      pattern: pattern,
      minLength: minLength,
      limit: limit,
    );
    return <String, Object?>{
      'path': path,
      'pattern': pattern,
      'count': lines.length,
      'strings': lines,
      'next': lines.isEmpty
          ? <String>[
              'Nothing matched. Widen the pattern or lower minLength; if the '
                  'whole file is high-entropy, decode it first.',
            ]
          : <String>[
              'Refine with a narrower pattern before running another scan; '
                  'quote the exact hits you rely on.',
            ],
    };
  }

  Future<Map<String, Object?>> hexRead(
    String path, {
    int offset = 0,
    int length = 256,
  }) async {
    final int safeLength = length.clamp(1, 65536);
    final Uint8List? bytes = await files.readRange(path, offset, safeLength);
    if (bytes == null) {
      return <String, Object?>{'path': path, 'error': 'read failed'};
    }
    return <String, Object?>{
      'path': path,
      'offset': offset,
      'length': bytes.length,
      'hex': hexDump(bytes, baseOffset: offset),
      'bytesHex': toHex(bytes.take(64).toList()),
    };
  }

  Future<Map<String, Object?>> patch(
    String path, {
    required int offset,
    required String bytes,
    bool backup = true,
  }) async {
    final Uint8List? raw = parseHexBytes(bytes);
    if (raw == null || raw.isEmpty) {
      return <String, Object?>{
        'path': path,
        'patched': false,
        'error': 'bytes must be an even-length hex string, e.g. "90 90"',
      };
    }
    final String backupPath = await files.writeRange(
      path,
      offset,
      raw,
      backup: backup,
    );
    final Uint8List? check = await files.readRange(path, offset, raw.length);
    final bool ok =
        check != null && check.length == raw.length && _same(check, raw);
    return <String, Object?>{
      'path': path,
      'patched': ok,
      'offset': offset,
      'wrote': toHex(raw),
      'readBack': check == null ? null : toHex(check),
      'backup': backupPath,
      'next': ok
          ? <String>[
              'Patch verified by read-back. Tell the user which file changed '
                  'and where the backup is; do not claim runtime behaviour '
                  'without running the app.',
            ]
          : <String>[
              'Read-back differs — stop and report the failure instead of '
                  'patching again blindly.',
            ],
    };
  }

  Future<Map<String, Object?>> readText(
    String path, {
    int offset = 0,
    int maxBytes = 65536,
  }) async {
    final Uint8List? bytes = await files.readRange(path, offset, maxBytes);
    if (bytes == null) {
      return <String, Object?>{'path': path, 'error': 'read failed'};
    }
    return <String, Object?>{
      'path': path,
      'offset': offset,
      'bytes': bytes.length,
      'text': utf8.decode(bytes, allowMalformed: true),
    };
  }

  Future<Map<String, Object?>> writeText(
    String path,
    String content, {
    bool backup = true,
  }) async {
    final Uint8List bytes = Uint8List.fromList(utf8.encode(content));
    String backupPath = '';
    final int? size = await files.sizeOf(path);
    if (backup && size != null) {
      final Uint8List? old = await files.readRange(path, 0, size);
      if (old != null) {
        backupPath = '$path.aisupass.bak';
        await files.writeFile(backupPath, old);
      }
    }
    await files.writeFile(path, bytes);
    final int? after = await files.sizeOf(path);
    return <String, Object?>{
      'path': path,
      'written': bytes.length,
      'sizeAfter': after,
      'backup': backupPath,
      'next': <String>[
        'Re-read with text_read to confirm the edit landed; keep the backup '
            'path in the report.',
      ],
    };
  }

  Future<Map<String, Object?>> decode(
    String path, {
    String scheme = 'auto',
    String key = '',
    String iv = '',
    String outPath = '',
  }) async {
    final ({Uint8List bytes, bool truncated})? file = await files.readFile(
      path,
    );
    if (file == null) {
      return <String, Object?>{'path': path, 'decoded': false};
    }
    final DecodeOutcome? outcome = decodeArtifact(
      file.bytes,
      scheme: scheme,
      key: key,
      iv: iv,
    );
    if (outcome == null) {
      return <String, Object?>{
        'path': path,
        'decoded': false,
        'scheme': scheme,
        'next': <String>[
          'That scheme did not produce readable output. Find the real key or '
              'algorithm first: file_strings with "xxtea|decrypt|aes|cipher" '
              'on the app .so, then pass it as key (hex allowed).',
          'Do not guess more than two schemes in a row; report what was tried.',
        ],
      };
    }
    final String target = outPath.trim().isEmpty
        ? '$path.aisupass.decoded'
        : outPath.trim();
    await files.writeFile(target, outcome.data);
    final Uint8List head = outcome.data.take(96).toList().isEmpty
        ? Uint8List(0)
        : Uint8List.fromList(outcome.data.take(96).toList());
    return <String, Object?>{
      'path': path,
      'decoded': true,
      'scheme': outcome.scheme,
      'keyUsed': outcome.keyUsed,
      'inputBytes': file.bytes.length,
      'truncated': file.truncated,
      'outputPath': target,
      'outputBytes': outcome.data.length,
      'magic': detectMagic(head),
      'entropy': double.parse(
        shannonEntropy(outcome.data.take(4096).toList()).toStringAsFixed(2),
      ),
      'preview': _textPreview(outcome.data),
      'next': <String>[
        'Probe the output file (file_probe) before trusting it, then read the '
            'strings that explain the logic.',
      ],
    };
  }

  /// 扫描可打印字符串并给出**文件偏移**：后续算虚拟地址、找交叉引用都要它。
  Future<Map<String, Object?>> stringsWithOffsets(
    String path, {
    String pattern = '',
    int minLength = 6,
    int limit = 100,
  }) async {
    final int? size = await files.sizeOf(path);
    if (size == null) {
      return <String, Object?>{'path': path, 'exists': false};
    }
    final int cap = min(size, 64 * 1024 * 1024);
    const int chunkSize = 1024 * 1024;
    final RegExp filter = pattern.trim().isEmpty
        ? RegExp('.{%d,}'.replaceFirst('%d', '$minLength'))
        : RegExp(pattern, caseSensitive: false);
    final List<Map<String, Object?>> hits = <Map<String, Object?>>[];
    final StringBuffer carry = StringBuffer();
    for (
      int offset = 0;
      offset < cap && hits.length < limit;
      offset += chunkSize
    ) {
      final int length = min(chunkSize, cap - offset);
      final Uint8List? chunk = await files.readRange(path, offset, length);
      if (chunk == null) break;
      final String text = String.fromCharCodes(chunk);
      final String window = '${carry.toString()}$text';
      final int windowStart = offset - carry.length;
      final RegExpMatch? match = filter.firstMatch(window);
      if (match != null) {
        for (final RegExpMatch found in filter.allMatches(window)) {
          final String value = found.group(0) ?? '';
          if (value.length < minLength) continue;
          hits.add(<String, Object?>{
            'offset': windowStart + found.start,
            'text': value.length > 200 ? value.substring(0, 200) : value,
          });
          if (hits.length >= limit) break;
        }
      }
      // 保留最后一小段，避免把跨块的字符串截断。
      final int keep = window.length > 64 ? 64 : window.length;
      carry
        ..clear()
        ..write(window.substring(window.length - keep));
    }
    return <String, Object?>{
      'path': path,
      'scannedBytes': cap,
      'truncated': size > cap,
      'count': hits.length,
      'strings': hits,
    };
  }

  /// 找到取某段字符串的代码（ADRP+ADD），并给出所属函数入口。
  ///
  /// 这是「从按钮文案定位到函数」的正路：strip 过的库没有符号，但取字符串的
  /// 指令序列还在，落在哪个函数的序言之后也能量出来。
  Future<Map<String, Object?>> stringXrefs(
    String path, {
    required String needle,
    int limit = 20,
  }) async {
    final _ElfView? view = await _readElf(path);
    if (view == null) {
      return <String, Object?>{'path': path, 'elf': false};
    }
    final ElfSection? text = _textSection(view.sections);
    if (text == null) {
      return <String, Object?>{
        'path': path,
        'error': 'no .text section',
        'sections': view.sections.map((ElfSection s) => s.name).toList(),
      };
    }
    final Map<String, Object?> found = await stringsWithOffsets(
      path,
      pattern: needle,
      limit: 5,
    );
    final List<Map<String, Object?>> strings =
        ((found['strings'] as List<Object?>?) ?? const <Object?>[])
            .cast<Map<String, Object?>>();
    if (strings.isEmpty) {
      return <String, Object?>{
        'path': path,
        'needle': needle,
        'found': false,
        'next': <String>[
          'String not present. Try a shorter fragment (button label may be '
              'split or upper-cased), or scan with file_strings first.',
        ],
      };
    }
    final Uint8List? textBytes = await files.readRange(
      path,
      text.offset,
      min(text.size, 16 * 1024 * 1024),
    );
    if (textBytes == null) {
      return <String, Object?>{'path': path, 'error': 'text read failed'};
    }
    final List<int> starts = scanFunctionStarts(textBytes, text.addr);
    final List<Map<String, Object?>> refs = <Map<String, Object?>>[];
    for (final Map<String, Object?> hit in strings) {
      final int fileOffset = hit['offset'] as int;
      final int? vaddr = fileOffsetToVaddr(view.programs, fileOffset);
      if (vaddr == null) continue;
      for (final Arm64Ref ref in findAdrpAddRefs(textBytes, text.addr, vaddr)) {
        if (refs.length >= limit) break;
        final int codeFileOffset = text.offset + (ref.address - text.addr);
        final int? functionStart = nearestFunctionStart(starts, ref.address);
        refs.add(<String, Object?>{
          'stringOffset': fileOffset,
          'stringVaddr': '0x${vaddr.toRadixString(16)}',
          'codeVaddr': '0x${ref.address.toRadixString(16)}',
          'codeFileOffset': codeFileOffset,
          'functionVaddr': functionStart == null
              ? null
              : '0x${functionStart.toRadixString(16)}',
          'functionFileOffset': functionStart == null
              ? null
              : text.offset + (functionStart - text.addr),
        });
      }
    }
    return <String, Object?>{
      'path': path,
      'needle': needle,
      'strings': strings,
      'textSection': <String, Object?>{
        'vaddr': '0x${text.addr.toRadixString(16)}',
        'offset': text.offset,
        'size': text.size,
      },
      'xrefs': refs,
      'next': refs.isEmpty
          ? <String>[
              'No ADRP+ADD reference to this string. It may be loaded as a '
                  'literal (adrp+ldr) or built at runtime; fall back to '
                  'arm64_functions and inspect the most-called functions.',
            ]
          : <String>[
              'Open binary_hex_read at functionFileOffset (or codeFileOffset) '
                  'and confirm the instruction sequence before patching.',
              'Patch a NOP (bytes 1f 20 03 d5) only after read-back confirms '
                  'the bytes at that offset match what you expect.',
            ],
    };
  }

  /// 函数入口与调用次数：strip 掉符号后判断「谁是核心逻辑」的近似办法。
  Future<Map<String, Object?>> arm64Functions(
    String path, {
    int limit = 40,
  }) async {
    final _ElfView? view = await _readElf(path);
    if (view == null) return <String, Object?>{'path': path, 'elf': false};
    if (view.header.machineName != 'aarch64') {
      return <String, Object?>{
        'path': path,
        'error': 'not aarch64 (${view.header.machineName})',
      };
    }
    final ElfSection? text = _textSection(view.sections);
    if (text == null) {
      return <String, Object?>{'path': path, 'error': 'no .text section'};
    }
    final Uint8List? bytes = await files.readRange(
      path,
      text.offset,
      min(text.size, 16 * 1024 * 1024),
    );
    if (bytes == null) {
      return <String, Object?>{'path': path, 'error': 'text read failed'};
    }
    final List<int> starts = scanFunctionStarts(bytes, text.addr);
    final List<({int target, int calls})> calls = countCallTargets(
      bytes,
      text.addr,
      limit: limit,
    );
    return <String, Object?>{
      'path': path,
      'text': <String, Object?>{
        'vaddr': '0x${text.addr.toRadixString(16)}',
        'offset': text.offset,
        'size': text.size,
      },
      'functions': starts.length,
      'firstFunctions': starts
          .take(limit)
          .map(
            (int start) => <String, Object?>{
              'vaddr': '0x${start.toRadixString(16)}',
              'fileOffset': text.offset + (start - text.addr),
            },
          )
          .toList(growable: false),
      'mostCalled': calls
          .map(
            (({int target, int calls}) item) => <String, Object?>{
              'vaddr': '0x${item.target.toRadixString(16)}',
              'fileOffset': text.offset + (item.target - text.addr),
              'calls': item.calls,
            },
          )
          .toList(growable: false),
    };
  }

  /// 反汇编一段代码：按文件偏移读 4 字节指令，地址用 program header 换算。
  Future<Map<String, Object?>> disassemble(
    String path, {
    int offset = 0,
    int count = 60,
  }) async {
    final int safeCount = count.clamp(1, 2000);
    final Uint8List? bytes = await files.readRange(path, offset, safeCount * 4);
    if (bytes == null) {
      return <String, Object?>{'path': path, 'error': 'read failed'};
    }
    final _ElfView? view = await _readElf(path);
    int address = offset;
    if (view != null) {
      final int? vaddr = fileOffsetToVaddr(view.programs, offset);
      if (vaddr != null) address = vaddr;
    }
    final List<String> lines = <String>[];
    final int words = bytes.length ~/ 4;
    for (int i = 0; i < words; i++) {
      final int word = readWord(bytes, i * 4);
      final int at = address + i * 4;
      lines.add(
        '0x${at.toRadixString(16).padLeft(8, '0')}: '
        '${word.toUnsigned(32).toRadixString(16).padLeft(8, '0')}  '
        '${disassembleWord(at, word)}',
      );
    }
    return <String, Object?>{
      'path': path,
      'offset': offset,
      'address': '0x${address.toRadixString(16)}',
      'words': words,
      'lines': lines,
      'next': <String>[
        'Unknown .word lines mean the instruction is outside the decoder '
            'subset; read raw bytes with binary_hex_read before patching.',
      ],
    };
  }

  /// 重定位表摘要：动态导入（JUMP_SLOT/GLOB_DAT）常常直接暴露库在用什么。
  Future<Map<String, Object?>> relocations(String path) async {
    final _ElfView? view = await _readElf(path);
    if (view == null) return <String, Object?>{'path': path, 'elf': false};
    final List<Map<String, Object?>> imports = <Map<String, Object?>>[];
    int total = 0;
    for (final ElfSection section in view.sections.where(
      (ElfSection s) => s.type == 4, // SHT_RELA
    )) {
      final Uint8List? table = await files.readRange(
        path,
        section.offset,
        min(section.size, 8 * 1024 * 1024),
      );
      if (table == null || section.link >= view.sections.length) continue;
      final ElfSection symbols = view.sections[section.link];
      final Uint8List? symtab = await files.readRange(
        path,
        symbols.offset,
        min(symbols.size, 8 * 1024 * 1024),
      );
      final ElfSection? strtabSection = symbols.link < view.sections.length
          ? view.sections[symbols.link]
          : null;
      final Uint8List? strtab = strtabSection == null
          ? null
          : await files.readRange(
              path,
              strtabSection.offset,
              min(strtabSection.size, 8 * 1024 * 1024),
            );
      if (symtab == null || strtab == null) continue;
      final List<ElfSymbol> symbolsList = parseSymbols(
        symtab,
        strtab,
        is64: view.header.is64,
        littleEndian: view.header.littleEndian,
        limit: 20000,
      );
      final int entrySize = view.header.is64 ? 24 : 12;
      for (int base = 0; base + entrySize <= table.length; base += entrySize) {
        total++;
        final int rOffset = view.header.is64
            ? ByteData.sublistView(table).getUint64(
                base,
                view.header.littleEndian ? Endian.little : Endian.big,
              )
            : ByteData.sublistView(table).getUint32(
                base,
                view.header.littleEndian ? Endian.little : Endian.big,
              );
        final int rInfo = view.header.is64
            ? ByteData.sublistView(table).getUint64(
                base + 8,
                view.header.littleEndian ? Endian.little : Endian.big,
              )
            : ByteData.sublistView(table).getUint32(
                base + 4,
                view.header.littleEndian ? Endian.little : Endian.big,
              );
        final int symIndex = view.header.is64 ? (rInfo >> 32) : (rInfo >> 8);
        final int type = view.header.is64
            ? (rInfo & 0xffffffff)
            : (rInfo & 0xff);
        if (symIndex <= 0 || symIndex >= symbolsList.length) continue;
        if (type != 1025 && type != 1026) continue; // JUMP_SLOT / GLOB_DAT
        imports.add(<String, Object?>{
          'name': symbolsList[symIndex].name,
          'type': type == 1025 ? 'jump_slot' : 'glob_dat',
          'where': '0x${rOffset.toRadixString(16)}',
        });
        if (imports.length >= 500) break;
      }
    }
    return <String, Object?>{
      'path': path,
      'relocations': total,
      'imports': imports,
      'next': <String>[
        'Imports expose the runtime API this library uses (ptrace, fork, '
            'stat, open…). Use them to explain behaviour instead of guessing.',
      ],
    };
  }

  /// 设备上可用的外部工具（radare2/gdb/lldb/clang/apktool/luac/nsenter/lsof…）。
  Future<Map<String, Object?>> toolchains() async {
    final Map<String, String> tools = await files.probeTools();
    return <String, Object?>{
      'tools': tools.map(
        (String tool, String path) =>
            MapEntry<String, bool>(tool, path.isNotEmpty),
      ),
      'paths': tools,
      'bundledInApp': <String>[
        'artifact_probe',
        'elf_sections',
        'elf_symbols',
        'elf_relocations',
        'elf_string_xrefs',
        'arm64_functions',
        'arm64_disassemble',
        'arm64_assemble',
        'file_strings',
        'binary_hex_read',
        'binary_patch',
        'artifact_decode',
        'device_lsof',
        'device_mounts',
        'device_python',
      ],
    };
  }

  Future<Map<String, Object?>> runTool(
    String tool,
    List<String> arguments, {
    int timeoutMs = 120000,
  }) => files.runTool(tool, arguments, timeoutMs: timeoutMs);

  Future<Map<String, Object?>> openBy(String path) => files.openBy(path);

  Future<Map<String, Object?>> mounts(String path) => files.mounts(path);

  /// 汇编一段补丁代码；逐行给出结果，写不出的行保留错误而不是猜字节。
  Map<String, Object?> assemble(int address, List<String> lines) {
    final List<Map<String, Object?>> results = <Map<String, Object?>>[];
    final List<int> bytes = <int>[];
    int at = address;
    for (final String line in lines) {
      try {
        final int word = assembleAarch64(at, line);
        bytes.addAll(<int>[
          word & 0xff,
          (word >> 8) & 0xff,
          (word >> 16) & 0xff,
          (word >> 24) & 0xff,
        ]);
        results.add(<String, Object?>{
          'line': line,
          'address': '0x${at.toRadixString(16)}',
          'word': '0x${word.toUnsigned(32).toRadixString(16).padLeft(8, '0')}',
        });
        at += 4;
      } catch (error) {
        results.add(<String, Object?>{'line': line, 'error': '$error'});
      }
    }
    return <String, Object?>{
      'address': '0x${address.toRadixString(16)}',
      'bytes': bytes
          .map((int b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' '),
      'lines': results,
      'next': <String>[
        'Feed `bytes` to binary_patch at the same file offset; verify with '
            'arm64_disassemble after the read-back.',
      ],
    };
  }

  /// AI 的持久 shell：一个进程里保留 cd/env，命令之间不用重复设置。
  Future<Map<String, Object?>> aiShellStart() => files.aiShellStart();

  Future<Map<String, Object?>> aiShellRun(
    String command, {
    int waitMs = 1500,
  }) => files.aiShellRun(command, waitMs: waitMs);

  Future<Map<String, Object?>> aiShellRead(int offset) =>
      files.aiShellRead(offset);

  Future<Map<String, Object?>> aiShellStop() => files.aiShellStop();

  /// 检查一组工具；缺的可以用 Termux 官方包管理器补齐（需用户明确要求）。
  ///
  /// 不做任意 URL 下载：二进制只从系统包管理器或已集成路径来，来源可查。
  Future<Map<String, Object?>> toolchainEnsure(
    List<String> tools, {
    bool install = false,
  }) async {
    Map<String, String> probe = await files.probeTools();
    final Map<String, Object?> before = <String, Object?>{
      for (final String tool in tools) tool: (probe[tool] ?? '').isNotEmpty,
    };
    final List<String> missing = tools
        .where((String tool) => (probe[tool] ?? '').isEmpty)
        .toList(growable: false);
    if (missing.isEmpty || !install) {
      return <String, Object?>{
        'before': before,
        'missing': missing,
        'installed': const <String>[],
        'installSkipped': install ? false : true,
        'next': missing.isEmpty
            ? <String>['All requested tools are available; call them directly.']
            : <String>[
                'Missing tools are not bundled. Call toolchain_ensure with '
                    'install=true only when the user agreed to install them '
                    'through Termux.',
              ],
      };
    }
    final bool termux = await files.termuxAvailable();
    if (!termux) {
      return <String, Object?>{
        'before': before,
        'missing': missing,
        'installed': const <String>[],
        'reason': 'termuxMissing',
        'next': <String>[
          'Termux is not installed. Ask the user once to install Termux from '
              'F-Droid, then retry. Never download or install APKs yourself.',
        ],
      };
    }
    final List<Map<String, Object?>> attempts = <Map<String, Object?>>[];
    final List<String> installed = <String>[];
    final Set<String> packages = <String>{};
    for (final String tool in missing) {
      final String? package = termuxPackages[tool];
      if (package == null) {
        attempts.add(<String, Object?>{
          'tool': tool,
          'installed': false,
          'reason': 'noPackage',
        });
        continue;
      }
      if (!packages.add(package)) continue;
      final Map<String, Object?> result = await files.termuxInstall(package);
      attempts.add(<String, Object?>{
        'tool': tool,
        'package': package,
        'installed': result['installed'] == true,
        'output': result['output'],
      });
    }
    probe = await files.probeTools();
    for (final String tool in missing) {
      if ((probe[tool] ?? '').isNotEmpty) installed.add(tool);
    }
    return <String, Object?>{
      'before': before,
      'missing': missing,
      'attempts': attempts,
      'installed': installed,
      'after': <String, Object?>{
        for (final String tool in tools) tool: (probe[tool] ?? '').isNotEmpty,
      },
      'next': <String>[
        'Call device_toolchains again before use; only report tools that now '
            'have a real path.',
      ],
    };
  }

  /// Java / C++ / Rust 工具链的实际版本：只报机器上读到的，不猜。
  Future<Map<String, Object?>> languageToolchains() async {
    final Map<String, String> probe = await files.probeTools();
    final Map<String, String> extra = <String, String>{
      'java': 'java',
      'javac': 'javac',
      'clang++': 'clang++',
      'g++': 'g++',
      'cmake': 'cmake',
      'make': 'make',
      'cargo': 'cargo',
      'rustc': 'rustc',
      'gradle': 'gradle',
    };
    final StringBuffer script = StringBuffer();
    extra.forEach((String tool, String command) {
      script.writeln('echo "::$tool"');
      script.writeln('command -v $command 2>/dev/null | head -n 1');
      script.writeln('$command --version 2>&1 | head -n 1');
    });
    final pigeon.ShellExecResult result = await files.runRaw(script.toString());
    final Map<String, Map<String, Object?>> tools =
        <String, Map<String, Object?>>{};
    String current = '';
    final Map<String, List<String>> lines = <String, List<String>>{};
    for (final String line in result.stdout.split('\n')) {
      final String text = line.trim();
      if (text.startsWith('::')) {
        current = text.substring(2);
        lines[current] = <String>[];
      } else if (current.isNotEmpty && text.isNotEmpty) {
        lines[current]!.add(text);
      }
    }
    lines.forEach((String tool, List<String> values) {
      final String path = values.isNotEmpty && values.first.startsWith('/')
          ? values.first
          : '';
      final String version = values
          .where((String value) => !value.startsWith('/'))
          .join(' ')
          .trim();
      tools[tool] = <String, Object?>{
        'available': path.isNotEmpty || version.isNotEmpty,
        'path': path,
        'version': version.length > 160 ? version.substring(0, 160) : version,
        'termuxPackage': termuxPackages[tool],
      };
    });
    return <String, Object?>{
      'tools': tools,
      'externalCandidatePaths': probe.length,
      'next': <String>[
        'Missing javac/java → termux package openjdk-17; clang++/g++ → clang or '
            'gcc; rustc/cargo → rust; cmake/make → cmake/make. Install only '
            'when the user agreed (toolchain_ensure).',
      ],
    };
  }

  /// 识别一个目录的项目类型并给出构建命令；run=true 时才真的执行。
  ///
  /// 语言工具链不在 app 内打包（JDK 约 100 MB、rust 工具链数百 MB，且 NDK 是
  /// 交叉编译链，不能在手机上跑宿主编译）；这里负责把「缺什么、该装什么」讲清，
  /// 有工具链时用持久 shell 真的构建。
  Future<Map<String, Object?>> projectBuild(
    String path, {
    bool run = false,
    int timeoutMs = 600000,
  }) async {
    final String safe = DeviceFileDatasource.checkPath(path);
    final pigeon.ShellExecResult listing = await files.runRaw(
      "ls -a '$safe' 2>/dev/null | head -n 200",
    );
    final List<String> entries = listing.stdout
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
    bool has(String name) => entries.contains(name);

    String? kind;
    String? command;
    List<String> required = const <String>[];
    if (has('Cargo.toml')) {
      kind = 'rust';
      command = 'cargo build --release 2>&1 | tail -n 80';
      required = <String>['cargo', 'rustc'];
    } else if (has('gradlew')) {
      kind = 'java-gradle';
      command = 'sh ./gradlew assembleDebug 2>&1 | tail -n 80';
      required = <String>['java'];
    } else if (has('build.gradle') ||
        has('build.gradle.kts') ||
        has('settings.gradle') ||
        has('settings.gradle.kts')) {
      kind = 'java-gradle';
      command = 'gradle assembleDebug 2>&1 | tail -n 80';
      required = <String>['gradle', 'java'];
    } else if (has('CMakeLists.txt')) {
      kind = 'cpp-cmake';
      command =
          'cmake -B build -DCMAKE_BUILD_TYPE=Release >/dev/null 2>&1; '
          'cmake --build build 2>&1 | tail -n 80';
      required = <String>['cmake', 'clang++', 'make'];
    } else if (has('Makefile') || has('makefile')) {
      kind = 'cpp-make';
      command = 'make 2>&1 | tail -n 80';
      required = <String>['make', 'clang++'];
    }

    if (kind == null) {
      return <String, Object?>{
        'path': safe,
        'detected': false,
        'entries': entries.take(40).toList(growable: false),
        'next': <String>[
          'No Cargo.toml / gradle files / CMakeLists.txt / Makefile here. Ask '
              'which project root to use instead of guessing.',
        ],
      };
    }

    final Map<String, Object?> toolchains = await languageToolchains();
    final Map<String, Object?> tools =
        (toolchains['tools'] as Map<String, Object?>?) ??
        const <String, Object?>{};
    final List<String> missing = required
        .where((String tool) {
          final Map<String, Object?>? info =
              (tools[tool] as Map<String, Object?>?);
          return info == null || info['available'] != true;
        })
        .toList(growable: false);

    if (!run) {
      return <String, Object?>{
        'path': safe,
        'detected': true,
        'kind': kind,
        'command': command,
        'required': required,
        'missing': missing,
        'next': <String>[
          if (missing.isNotEmpty)
            'Install missing toolchains (toolchain_ensure) or run on a device '
                'that has them; do not claim a build succeeded.'
          else
            'Toolchain present. Call project_build with run=true to build.',
        ],
      };
    }
    if (missing.isNotEmpty) {
      return <String, Object?>{
        'path': safe,
        'detected': true,
        'kind': kind,
        'ran': false,
        'missing': missing,
        'next': <String>[
          'Build not started: missing ${missing.join(', ')}. Offer '
              'toolchain_ensure; do not fake output.',
        ],
      };
    }

    final pigeon.ShellExecResult result = await files.runRaw(
      "cd '$safe' && $command",
      timeoutMs: timeoutMs,
    );
    return <String, Object?>{
      'path': safe,
      'detected': true,
      'kind': kind,
      'ran': true,
      'exitCode': result.exitCode,
      'timedOut': result.timedOut,
      'output': result.stdout.length > 12000
          ? result.stdout.substring(0, 12000)
          : result.stdout,
      'stderr': result.stderr.length > 4000
          ? result.stderr.substring(0, 4000)
          : result.stderr,
    };
  }

  static ElfSection? _textSection(List<ElfSection> sections) {
    for (final ElfSection section in sections) {
      if (section.name == '.text') return section;
    }
    return null;
  }

  Future<_ElfView?> _readElf(String path) async {
    final Uint8List? head = await files.readRange(path, 0, 0x40);
    if (head == null) return null;
    final ElfHeader? header = parseElfHeader(head);
    if (header == null) return null;

    List<ElfProgramHeader> programs = const <ElfProgramHeader>[];
    if (header.programCount > 0 && header.programEntrySize > 0) {
      final Uint8List? table = await files.readRange(
        path,
        header.programOffset,
        header.programEntrySize * min(header.programCount, 128),
      );
      if (table != null) programs = parseProgramHeaders(table, header);
    }

    List<ElfSection> sections = const <ElfSection>[];
    if (header.sectionCount > 0 && header.sectionEntrySize > 0) {
      final int count = min(header.sectionCount, 512);
      final Uint8List? table = await files.readRange(
        path,
        header.sectionOffset,
        header.sectionEntrySize * count,
      );
      if (table != null) {
        sections = parseSectionHeaders(table, header);
        if (header.sectionNameIndex < sections.length) {
          final ElfSection names = sections[header.sectionNameIndex];
          final Uint8List? shstr = await files.readRange(
            path,
            names.offset,
            min(names.size, 1024 * 1024),
          );
          if (shstr != null) sections = nameSections(sections, shstr);
        }
      }
    }
    return _ElfView(header, sections, programs, head);
  }

  static bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static String _textPreview(Uint8List data) {
    final int sample = data.length > 512 ? 512 : data.length;
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < sample; i++) {
      final int b = data[i];
      if (b >= 0x20 && b < 0x7f || b == 0x0a) {
        out.writeCharCode(b);
      } else if (b == 0x09) {
        out.write(' ');
      }
    }
    final String text = out.toString().trim();
    return text.length > 300 ? text.substring(0, 300) : text;
  }
}

class _ElfView {
  const _ElfView(this.header, this.sections, this.programs, this.bytes);

  final ElfHeader header;
  final List<ElfSection> sections;
  final List<ElfProgramHeader> programs;

  /// 文件头部字节，用于 section 之外的兜底读取。
  final Uint8List bytes;
}
