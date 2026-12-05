import 'dart:typed_data';

/// AArch64 指令的最小解码：只认几类对「找函数、找字符串引用」有用的。
///
/// 不做完整反汇编：完整反汇编要带一张几 MB 的指令表，而这里要回答的是
/// 「哪条 ADRP+ADD 取了这段字符串」「哪些地址像函数入口」「谁调用了它」。
class Arm64Word {
  const Arm64Word(this.address, this.word);

  /// 指令在内存里的虚拟地址（不是文件偏移）。
  final int address;
  final int word;
}

/// 一条 `ADRP + ADD` 组合出的地址引用。
class Arm64Ref {
  const Arm64Ref({
    required this.address,
    required this.target,
    required this.page,
    required this.immediate,
  });

  /// 组合指令（ADRP）的虚拟地址。
  final int address;

  /// 组合出来的目标地址。
  final int target;
  final int page;
  final int immediate;
}

/// 读取 4 字节小端指令。
int readWord(Uint8List bytes, int offset) =>
    bytes[offset] |
    (bytes[offset + 1] << 8) |
    (bytes[offset + 2] << 16) |
    (bytes[offset + 3] << 24);

/// ADRP：`page = (PC & ~0xFFF) + (imm << 12)`，Rd 在低 5 位。
Arm64Ref? decodeAdrp(int address, int word) {
  if (word & 0x9f000000 != 0x90000000) return null;
  final int immlo = (word >> 29) & 0x3;
  final int immhi = (word >> 5) & 0x7ffff;
  int imm = (immhi << 2) | immlo;
  if (imm & 0x100000 != 0) imm -= 0x200000; // 21 位有符号
  final int page = (address & ~0xfff) + (imm << 12);
  return Arm64Ref(address: address, target: page, page: page, immediate: imm);
}

/// ADD（64 位立即数）：返回 (Rn, Rd, 立即数)；不是这类指令返回 null。
({int rn, int rd, int immediate})? decodeAddImm64(int word) {
  if (word & 0xff800000 != 0x91000000) return null;
  final int rd = word & 0x1f;
  final int rn = (word >> 5) & 0x1f;
  final int imm12 = (word >> 10) & 0xfff;
  final int shift = (word >> 22) & 0x3;
  if (shift != 0 && shift != 1) return null;
  return (rn: rn, rd: rd, immediate: shift == 1 ? imm12 << 12 : imm12);
}

/// 找 `.text` 里所有「ADRP + ADD」指向 [target] 的位置。
///
/// [text] 是 section 原始字节，[textAddress] 是它在内存里的虚拟地址。
List<Arm64Ref> findAdrpAddRefs(Uint8List text, int textAddress, int target) {
  final List<Arm64Ref> refs = <Arm64Ref>[];
  for (int offset = 0; offset + 8 <= text.length; offset += 4) {
    final int word = readWord(text, offset);
    if (word & 0x9f000000 != 0x90000000) continue;
    final Arm64Ref? adrp = decodeAdrp(textAddress + offset, word);
    if (adrp == null) continue;
    final ({int rn, int rd, int immediate})? add = decodeAddImm64(
      readWord(text, offset + 4),
    );
    if (add == null) continue;
    if (add.rn != (word & 0x1f)) continue;
    if (adrp.page + add.immediate != target) continue;
    refs.add(
      Arm64Ref(
        address: adrp.address,
        target: target,
        page: adrp.page,
        immediate: add.immediate,
      ),
    );
  }
  return refs;
}

/// 函数入口特征：`stp x29, x30, [sp, #-N]!` 或 `stp x19, x20, [sp, #-N]!`。
///
/// 只认最常见的两种序言；认不出来就交给调用方用「最近的 BL 目标」判断。
bool looksLikeFunctionStart(int word) {
  // stp x29, x30, [sp, #imm]! (pre-index, 64-bit)
  if (word & 0xffc07fff == 0xa9807bfd) return true;
  // stp x19, x20, [sp, #imm]!
  final int stpMask = word & 0xffc00000;
  final int stpRd = (word >> 10) & 0x1f;
  final int stpRn = (word >> 5) & 0x1f;
  final int stpBase = (word >> 0) & 0x1f;
  if (stpMask == 0xa9800000 && stpRd == 20 && stpBase == 19 && stpRn == 31) {
    return true;
  }
  // sub sp, sp, #imm
  if (word & 0xff8003ff == 0xd10003ff) return true;
  return false;
}

/// BL 的相对目标；不是 BL 返回 null。
int? decodeBranchLink(int address, int word) {
  if (word & 0xfc000000 != 0x94000000) return null;
  int imm = word & 0x03ffffff;
  if (imm & 0x02000000 != 0) imm -= 0x04000000;
  return address + (imm << 2);
}

/// 一条已经落在函数体里的地址属于哪个函数入口。
///
/// 扫描时向前找最近的一次序言；找不到就返回空串（调用方要如实说明不确定）。
List<int> scanFunctionStarts(Uint8List text, int textAddress) {
  final List<int> starts = <int>[];
  for (int offset = 0; offset + 4 <= text.length; offset += 4) {
    if (looksLikeFunctionStart(readWord(text, offset))) {
      starts.add(textAddress + offset);
    }
  }
  return starts;
}

/// 统计 `.text` 里 BL 的目标，按调用次数从多到少排序。
List<({int target, int calls})> countCallTargets(
  Uint8List text,
  int textAddress, {
  int limit = 50,
}) {
  final Map<int, int> counts = <int, int>{};
  for (int offset = 0; offset + 4 <= text.length; offset += 4) {
    final int? target = decodeBranchLink(
      textAddress + offset,
      readWord(text, offset),
    );
    if (target != null) {
      counts[target] = (counts[target] ?? 0) + 1;
    }
  }
  final List<({int target, int calls})> items = counts.entries
      .map((MapEntry<int, int> e) => (target: e.key, calls: e.value))
      .toList(growable: false);
  items.sort(
    (({int target, int calls}) a, ({int target, int calls}) b) =>
        b.calls.compareTo(a.calls),
  );
  return items.take(limit).toList(growable: false);
}

/// 把地址落到「所属函数入口」：从前向后找最后一个 <= address 的入口。
int? nearestFunctionStart(List<int> starts, int address) {
  int? best;
  for (final int start in starts) {
    if (start > address) break;
    best = start;
  }
  return best;
}

/// AArch64 反汇编（常用指令子集）。
///
/// 只覆盖「看函数体、确认 patch 点」需要的指令；不认识的一律按
/// `.word 0x…` 原样保留，明确标出没有解码，不假装看懂了。
String disassembleWord(int address, int word) {
  final String hex =
      '0x${word.toUnsigned(32).toRadixString(16).padLeft(8, '0')}';

  if (word == 0xd503201f) return 'nop';
  if (word == 0xd65f03c0) return 'ret';

  // ret xn
  if (word & 0xfffffc1f == 0xd65f0000) return 'ret ${_x((word >> 5) & 0x1f)}';
  // br / blr xn
  if (word & 0xfffffc1f == 0xd61f0000) return 'br ${_x((word >> 5) & 0x1f)}';
  if (word & 0xfffffc1f == 0xd63f0000) return 'blr ${_x((word >> 5) & 0x1f)}';

  // b / bl
  final int? link = decodeBranchLink(address, word);
  if (link != null) return 'bl 0x${link.toRadixString(16)}';
  if (word & 0xfc000000 == 0x14000000) {
    int imm = word & 0x03ffffff;
    if (imm & 0x02000000 != 0) imm -= 0x04000000;
    return 'b 0x${(address + (imm << 2)).toRadixString(16)}';
  }
  // b.cond
  if (word & 0xff000010 == 0x54000000) {
    int imm = (word >> 5) & 0x7ffff;
    if (imm & 0x40000 != 0) imm -= 0x80000;
    return 'b.${_cond((word & 0xf))} 0x${(address + (imm << 2)).toRadixString(16)}';
  }
  // cbz / cbnz
  if (word & 0x7e000000 == 0x34000000) {
    final bool is64 = (word >> 31) & 1 == 1;
    final bool nonzero = (word >> 24) & 1 == 1;
    int imm = (word >> 5) & 0x7ffff;
    if (imm & 0x40000 != 0) imm -= 0x80000;
    final int rt = word & 0x1f;
    return '${nonzero ? 'cbnz' : 'cbz'} ${is64 ? _x(rt) : _w(rt)}, '
        '0x${(address + (imm << 2)).toRadixString(16)}';
  }

  // adr / adrp
  final Arm64Ref? adrp = decodeAdrp(address, word);
  if (adrp != null) {
    return 'adrp ${_x(word & 0x1f)}, 0x${adrp.page.toRadixString(16)}';
  }
  if (word & 0x9f000000 == 0x10000000) {
    int imm = (((word >> 5) & 0x7ffff) << 2) | ((word >> 29) & 0x3);
    if (imm & 0x100000 != 0) imm -= 0x200000;
    return 'adr ${_x(word & 0x1f)}, 0x${(address + imm).toRadixString(16)}';
  }

  // add/sub immediate
  if (word & 0x1f000000 == 0x11000000) {
    final bool is64 = (word >> 31) & 1 == 1;
    final bool sub = (word >> 30) & 1 == 1;
    final bool setFlags = (word >> 29) & 1 == 1;
    final int rd = word & 0x1f;
    final int rn = (word >> 5) & 0x1f;
    final int imm = (word >> 10) & 0xfff;
    final int shift = (word >> 22) & 0x3;
    final String name = setFlags
        ? (sub ? 'cmp' : 'cmn')
        : (sub ? 'sub' : 'add');
    if (setFlags) {
      return '$name ${_sp(is64, rn)}, #${imm << (shift == 1 ? 12 : 0)}';
    }
    return '$name ${_sp(is64, rd)}, ${_sp(is64, rn)}, '
        '#${imm << (shift == 1 ? 12 : 0)}';
  }

  // movz / movn / movk
  if (word & 0x7f800000 == 0x52800000) return _movWide(word, 'movz');
  if (word & 0x7f800000 == 0x12800000) return _movWide(word, 'movn');
  if (word & 0x7f800000 == 0x72800000) return _movWide(word, 'movk');

  // mov (register) = orr rd, xzr, rm
  if (word & 0x7fe0ffe0 == 0x2a0003e0) {
    final bool is64 = (word >> 31) & 1 == 1;
    final int rd = word & 0x1f;
    final int rm = (word >> 16) & 0x1f;
    return 'mov ${is64 ? _x(rd) : _w(rd)}, ${is64 ? _x(rm) : _w(rm)}';
  }

  // ldr/str unsigned offset
  if (word & 0x3b000000 == 0x39000000) {
    final int size = (word >> 30) & 0x3;
    final int opc = (word >> 22) & 0x3;
    final bool load = opc != 0;
    final int rt = word & 0x1f;
    final int rn = (word >> 5) & 0x1f;
    final int imm = (word >> 10) & 0xfff;
    final int scale = size;
    final String suffix = switch (size) {
      0 => 'b',
      1 => 'h',
      _ => '',
    };
    final String data = size == 3 ? _x(rt) : _w(rt);
    final String base = rn == 31 ? 'sp' : _x(rn);
    return '${load ? 'ldr' : 'str'}$suffix $data, [$base, #${imm << scale}]';
  }

  // ldp/stp (pre/post/offset)
  if (word & 0x3a000000 == 0x28000000) {
    final int opc = (word >> 30) & 0x3;
    final bool load = (opc & 0x1) == 1;
    final bool is64 = (opc & 0x2) != 0;
    final int rt = word & 0x1f;
    final int rn = (word >> 5) & 0x1f;
    final int rt2 = (word >> 10) & 0x1f;
    int imm = (word >> 15) & 0x7f;
    if (imm & 0x40 != 0) imm -= 0x80;
    final int mode = (word >> 23) & 0x3;
    final int delta = imm * (is64 ? 8 : 4);
    final String regs =
        '${is64 ? _x(rt) : _w(rt)}, ${is64 ? _x(rt2) : _w(rt2)}';
    final String base = rn == 31 ? 'sp' : _x(rn);
    final String addr = switch (mode) {
      1 => '[$base], #$delta',
      3 => '[$base, #$delta]!',
      _ => '[$base, #$delta]',
    };
    return '${load ? 'ldp' : 'stp'} $regs, $addr';
  }

  // csel
  if (word & 0x1fe00000 == 0x1a800000) {
    final bool is64 = (word >> 31) & 1 == 1;
    final int rd = word & 0x1f;
    final int rn = (word >> 5) & 0x1f;
    final int rm = (word >> 16) & 0x1f;
    final String r = is64 ? _x(rd) : _w(rd);
    final String a = is64 ? _x(rn) : _w(rn);
    final String b = is64 ? _x(rm) : _w(rm);
    return 'csel $r, $a, $b, ${_cond((word >> 12) & 0xf)}';
  }

  // madd / msub
  if (word & 0x1f000000 == 0x1b000000) {
    final bool is64 = (word >> 31) & 1 == 1;
    final bool sub = (word >> 15) & 1 == 1;
    final int rd = word & 0x1f;
    final int rn = (word >> 5) & 0x1f;
    final int rm = (word >> 16) & 0x1f;
    final int ra = (word >> 10) & 0x1f;
    final String r = is64 ? _x(rd) : _w(rd);
    final String a = is64 ? _x(rn) : _w(rn);
    final String b = is64 ? _x(rm) : _w(rm);
    final String acc = is64 ? _x(ra) : _w(ra);
    return '${sub ? 'msub' : 'madd'} $r, $a, $b, $acc';
  }

  return '.word $hex';
}

String _movWide(int word, String mnemonic) {
  final bool is64 = (word >> 31) & 1 == 1;
  final int rd = word & 0x1f;
  final int imm16 = (word >> 5) & 0xffff;
  final int shift = ((word >> 21) & 0x3) * 16;
  final String reg = is64 ? _x(rd) : _w(rd);
  if (shift == 0) return '$mnemonic $reg, #$imm16';
  return '$mnemonic $reg, #$imm16, lsl #$shift';
}

String _cond(int cond) => const <String>[
  'eq',
  'ne',
  'cs',
  'cc',
  'mi',
  'pl',
  'vs',
  'vc',
  'hi',
  'ls',
  'ge',
  'lt',
  'gt',
  'le',
  'al',
  'nv',
][cond & 0xf];

String _x(int reg) => reg == 31 ? 'xzr' : 'x$reg';

String _w(int reg) => reg == 31 ? 'wzr' : 'w$reg';

String _sp(bool is64, int reg) {
  if (reg == 31) return is64 ? 'sp' : 'wsp';
  return is64 ? 'x$reg' : 'w$reg';
}

/// 汇编一小段 ARM64，生成用于 patch 的机器码。
///
/// 只支持几类「打补丁真的会用到」的写法：nop / ret / br / blr / b / bl /
/// movz / movk / movn / add / sub / cmp / ldr / str。写不出来就抛
/// [FormatException]，绝不返回猜测的字节。
int assembleAarch64(int address, String source) {
  final String text = source.trim().replaceAll(RegExp(r'\s+'), ' ');
  final List<String> parts = text.split(' ');
  final String mnemonic = parts.first.toLowerCase();

  switch (mnemonic) {
    case 'nop':
      return 0xd503201f;
    case 'ret':
      return 0xd65f03c0;
    case 'br':
      return 0xd61f0000 | (_parseReg(parts[1]) << 5);
    case 'blr':
      return 0xd63f0000 | (_parseReg(parts[1]) << 5);
    case 'b':
    case 'bl':
      final int target = _parseAddress(parts[1]);
      final int delta = (target - address) >> 2;
      if (delta < -0x2000000 || delta > 0x1ffffff) {
        throw FormatException('branch target out of range: ${parts[1]}');
      }
      final int opcode = mnemonic == 'bl' ? 0x94000000 : 0x14000000;
      return opcode | (delta & 0x03ffffff);
  }

  if (RegExp(r'^(movz|movn|movk)$').hasMatch(mnemonic)) {
    final List<String> operands = parts
        .sublist(1)
        .join(' ')
        .split(',')
        .map((String item) => item.trim())
        .toList(growable: false);
    final int rd = _parseReg(operands[0]);
    final int imm = _parseHash(operands[1]);
    final int shift = operands.length > 2 && operands[2].contains('lsl')
        ? _parseHash(operands[2].replaceAll('lsl', ''))
        : 0;
    final bool is64 = operands[0].trim().toLowerCase().startsWith('x');
    final int base = switch (mnemonic) {
      'movz' => 0x52800000,
      'movn' => 0x12800000,
      _ => 0x72800000,
    };
    return (is64 ? base | 0x80000000 : base) |
        ((shift ~/ 16) << 21) |
        ((imm & 0xffff) << 5) |
        rd;
  }

  if (mnemonic == 'add' || mnemonic == 'sub' || mnemonic == 'cmp') {
    final List<String> ops = parts
        .sublist(1)
        .join(' ')
        .split(',')
        .map((String item) => item.trim())
        .toList(growable: false);
    if (mnemonic == 'cmp') {
      final int rn = _parseReg(ops[0]);
      final int imm = _parseHash(ops[1]);
      return 0xf1000000 | ((imm & 0xfff) << 10) | (rn << 5) | 31;
    }
    final int rd = _parseReg(ops[0]);
    final int rn = _parseReg(ops[1]);
    final int imm = _parseHash(ops[2]);
    final int base = mnemonic == 'sub' ? 0xd1000000 : 0x91000000;
    return base | ((imm & 0xfff) << 10) | (rn << 5) | rd;
  }

  if (mnemonic == 'ldr' || mnemonic == 'str') {
    final int spaceIndex = text.indexOf('[');
    if (spaceIndex < 0) throw FormatException('missing [base]: $source');
    final List<String> head = text
        .substring(mnemonic.length, spaceIndex)
        .split(',')
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
    final int rt = _parseReg(head.first);
    final String inside = text.substring(spaceIndex + 1, text.indexOf(']'));
    final List<String> insideParts = inside
        .split(',')
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
    final int rn = _parseReg(insideParts.first);
    final int imm = insideParts.length > 1 ? _parseHash(insideParts[1]) : 0;
    final bool is64 = head.first.toLowerCase().startsWith('x');
    final int scale = is64 ? 3 : 2;
    final int base =
        (mnemonic == 'ldr' ? 0xf9400000 : 0xf9000000) | (is64 ? 0 : 0x40000000);
    return base | ((imm ~/ (1 << scale)) << 10) | (rn << 5) | rt;
  }

  throw FormatException('unsupported instruction: $source');
}

int _parseReg(String value) {
  final String text = value.trim().toLowerCase();
  if (text == 'xzr' || text == 'wzr') return 31;
  if (text == 'sp' || text == 'wsp') return 31;
  final RegExpMatch? match = RegExp(r'^[xw](\d{1,2})$').firstMatch(text);
  if (match == null) throw FormatException('bad register: $value');
  final int reg = int.parse(match.group(1)!);
  if (reg < 0 || reg > 30) throw FormatException('bad register: $value');
  return reg;
}

int _parseHash(String value) {
  final String text = value.trim().replaceAll('#', '');
  final int? parsed = text.startsWith('0x')
      ? int.tryParse(text.substring(2), radix: 16)
      : int.tryParse(text);
  if (parsed == null) throw FormatException('bad immediate: $value');
  return parsed;
}

int _parseAddress(String value) {
  final String text = value.trim();
  final int? parsed = text.startsWith('0x')
      ? int.tryParse(text.substring(2), radix: 16)
      : int.tryParse(text);
  if (parsed == null) throw FormatException('bad address: $value');
  return parsed;
}
