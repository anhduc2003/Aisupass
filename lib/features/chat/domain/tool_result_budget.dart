/// 单条工具结果进入对话上下文的上限。
///
/// 工具结果会被存进轮次并在后续每次请求里重发；几十 KB 的 dump 会让每一轮
/// 都重复付费。超限时保留开头并明确写出截断，模型应改用更窄的查询，而不是
/// 原样重试。
const int maxToolResultChars = 16000;

/// 截断过长的工具结果；留下可读证据与下一步提示。
String limitToolResult(String result, {int maxChars = maxToolResultChars}) {
  if (result.length <= maxChars) return result;
  final int dropped = result.length - maxChars;
  return '${result.substring(0, maxChars)}\n\n'
      '[truncated: kept $maxChars of ${result.length} characters, dropped '
      '$dropped. Narrow the query (filter/limit/range) instead of repeating '
      'this call.]';
}
