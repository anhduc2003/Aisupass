import 'dart:io';
import 'dart:typed_data';

import 'package:Aisupass/features/binary/domain/models/arm64.dart';
import 'package:Aisupass/features/binary/domain/models/binary_info.dart';
import 'package:flutter_test/flutter_test.dart';

/// 编一条 ADRP（仅用于测试解码器）。
int encodeAdrp(int address, int page, int rd) {
  int imm = (page - (address & ~0xfff)) >> 12;
  final int immlo = imm & 0x3;
  final int immhi = (imm >> 2) & 0x7ffff;
  return 0x90000000 | (immlo << 29) | (immhi << 5) | rd;
}

int encodeAddImm64(int rn, int rd, int imm12) =>
    0x91000000 | (imm12 << 10) | (rn << 5) | rd;

int encodeBl(int address, int target) {
  final int imm = (target - address) >> 2;
  return 0x94000000 | (imm & 0x03ffffff);
}

void main() {
  group('adrp/add', () {
    test('finds an ADRP+ADD pair that points at the target', () {
      const int textAddress = 0x744000;
      const int target = 0x7a5123;
      final int adrp = encodeAdrp(textAddress, target & ~0xfff, 1);
      final int add = encodeAddImm64(1, 1, target & 0xfff);
      final Uint8List text = Uint8List.fromList(<int>[
        ...adrp.toSigned(32).toUnsigned(32).toBytesLittle(),
        ...add.toSigned(32).toUnsigned(32).toBytesLittle(),
      ]);

      final List<Arm64Ref> refs = findAdrpAddRefs(text, textAddress, target);

      expect(refs, hasLength(1));
      expect(refs.first.address, textAddress);
      expect(refs.first.target, target);
    });

    test('ignores pairs that land somewhere else', () {
      const int textAddress = 0x1000;
      final int adrp = encodeAdrp(textAddress, 0x2000, 2);
      final int add = encodeAddImm64(2, 2, 0x10);
      final Uint8List text = Uint8List.fromList(<int>[
        ...adrp.toSigned(32).toUnsigned(32).toBytesLittle(),
        ...add.toSigned(32).toUnsigned(32).toBytesLittle(),
      ]);

      expect(findAdrpAddRefs(text, textAddress, 0x9999), isEmpty);
    });
  });

  group('branch', () {
    test('decodes BL targets forwards and backwards', () {
      const int address = 0x744100;
      expect(decodeBranchLink(address, encodeBl(address, 0x745000)), 0x745000);
      expect(decodeBranchLink(address, encodeBl(address, 0x740000)), 0x740000);
      expect(decodeBranchLink(address, 0x91000000), isNull);
    });

    test('counts the most called targets', () {
      final List<int> words = <int>[];
      const int base = 0x2000;
      for (int i = 0; i < 3; i++) {
        words.addAll(
          encodeBl(
            base + i * 4,
            0x3000,
          ).toSigned(32).toUnsigned(32).toBytesLittle(),
        );
      }
      words.addAll(
        encodeBl(base + 12, 0x4000).toSigned(32).toUnsigned(32).toBytesLittle(),
      );
      final List<({int target, int calls})> top = countCallTargets(
        Uint8List.fromList(words),
        base,
      );
      expect(top.first.target, 0x3000);
      expect(top.first.calls, 3);
    });
  });

  group('function prologues', () {
    test('recognises stp x29, x30 and sub sp sequences', () {
      expect(looksLikeFunctionStart(0xa9bf7bfd), isTrue);
      expect(looksLikeFunctionStart(0xa9ba7bfd), isTrue);
      expect(looksLikeFunctionStart(0xd10043ff), isTrue);
      expect(looksLikeFunctionStart(0xd65f03c0), isFalse);
    });

    test('nearestFunctionStart picks the enclosing entry', () {
      final List<int> starts = <int>[0x100, 0x200, 0x300];
      expect(nearestFunctionStart(starts, 0x2f0), 0x200);
      expect(nearestFunctionStart(starts, 0x40), isNull);
    });
  });

  group('disassembly', () {
    test('renders common instructions', () {
      expect(disassembleWord(0x1000, 0xd503201f), 'nop');
      expect(disassembleWord(0x1000, 0xd65f03c0), 'ret');
      expect(disassembleWord(0x1000, 0xa9bf7bfd), 'stp x29, x30, [sp, #-16]!');
      expect(disassembleWord(0x1000, 0xd10043ff), 'sub sp, sp, #16');
      expect(disassembleWord(0x1000, 0x910003fd), startsWith('add x29, sp'));
      expect(disassembleWord(0x1000, 0xf9001020), 'str x0, [x1, #32]');
      expect(disassembleWord(0x1000, 0xb9401020), 'ldr w0, [x1, #16]');
      expect(disassembleWord(0x1000, 0xd2800020), 'movz x0, #1');
    });

    test('resolves branch targets and leaves unknown words visible', () {
      const int at = 0x2000;
      expect(disassembleWord(at, encodeBl(at, 0x3000)), 'bl 0x3000');
      expect(disassembleWord(at, 0x0), '.word 0x00000000');
    });

    test('decodes adrp targets', () {
      final int word = encodeAdrp(0x1000, 0x4000, 0);
      expect(disassembleWord(0x1000, word), 'adrp x0, 0x4000');
    });
  });

  group('assembler', () {
    test('builds the bytes for common patch instructions', () {
      expect(assembleAarch64(0, 'nop'), 0xd503201f);
      expect(assembleAarch64(0, 'ret'), 0xd65f03c0);
      expect(assembleAarch64(0, 'movz x0, #1'), 0xd2800020);
      expect(assembleAarch64(0, 'add x0, x1, #0x10'), 0x91004020);
      expect(assembleAarch64(0, 'ldr x0, [x1, #32]'), 0xf9401020);
      expect(assembleAarch64(0, 'b 0x100'), 0x14000040);
    });

    test('round-trips through the disassembler', () {
      for (final String line in <String>['nop', 'ret', 'movz x0, #1']) {
        final int word = assembleAarch64(0, line);
        expect(disassembleWord(0, word), line);
      }
    });

    test('rejects unsupported input instead of guessing', () {
      expect(() => assembleAarch64(0, 'frobnicate x0'), throwsFormatException);
      expect(() => assembleAarch64(0, 'movz x99, #1'), throwsFormatException);
    });
  });

  group('program headers', () {
    test('maps file offsets to virtual addresses on a real ELF', () async {
      final File file = File('/bin/ls');
      if (!file.existsSync()) return;
      final Uint8List bytes = await file.readAsBytes();
      final ElfHeader header = parseElfHeader(bytes)!;
      final Uint8List table = Uint8List.sublistView(
        bytes,
        header.programOffset,
        header.programOffset + header.programEntrySize * header.programCount,
      );
      final List<ElfProgramHeader> headers = parseProgramHeaders(table, header);
      final ElfProgramHeader load = headers.firstWhere(
        (ElfProgramHeader h) => h.isLoad,
      );

      expect(fileOffsetToVaddr(headers, load.offset + 1), load.vaddr + 1);
      expect(vaddrToFileOffset(headers, load.vaddr + 1), load.offset + 1);
    });
  });
}

extension on int {
  List<int> toBytesLittle() => <int>[
    this & 0xff,
    (this >> 8) & 0xff,
    (this >> 16) & 0xff,
    (this >> 24) & 0xff,
  ];
}
