import 'dart:convert';

/// 找出 [content] 能放进 [maxChars] 的最长前缀（按 JSON 编码后的长度）。
///
/// [payload] 是即将 jsonEncode 的对象，必须已经包含 `content` 键；函数会
/// 在二分过程中临时改写它，调用方随后用返回的长度截取正式内容。
/// 返回值至少为 1（只要 [content] 非空），保证分页 offset 一定前进。
int fittingGithubReadContentPrefix({
  required Map<String, Object?> payload,
  required String content,
  required int maxChars,
}) {
  if (content.isEmpty) return 0;
  int low = 1;
  int high = content.length;
  int best = 0;
  while (low <= high) {
    final int mid = (low + high) >> 1;
    final int cut = _surrogateSafeCut(content, mid);
    payload['content'] = content.substring(0, cut);
    if (jsonEncode(payload).length <= maxChars) {
      best = cut;
      low = mid + 1;
    } else {
      high = mid - 1;
    }
  }
  if (best > 0) return best;
  final int cut = _surrogateSafeCut(content, 1);
  return cut > 0 ? cut : 1;
}

/// 避免 substring 把代理对切成两半。
int _surrogateSafeCut(String text, int cut) {
  if (cut <= 0 || cut >= text.length) return cut;
  final int previous = text.codeUnitAt(cut - 1);
  if (previous >= 0xD800 && previous <= 0xDBFF) return cut + 1;
  return cut;
}
