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
