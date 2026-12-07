import 'package:Aisupass/features/github/domain/enums/github_failure.dart';

/// GitHub 调用失败。
///
/// [message] 是 GitHub 返回的原始文案（英文），只在需要定位问题时展示；
/// 界面优先按 [failure] 给出本地化提示。详情字段用于表单类错误，
/// 例如仓库名重复时 GitHub 会在 `errors[].message` 里说明原因。
class GithubException implements Exception {
  const GithubException(
    this.failure, {
    this.message = '',
    this.statusCode,
    this.resetAt,
    this.details = const <String>[],
  });

  final GithubFailure failure;

  /// 服务端返回的原始错误文案，可能为空。
  final String message;

  /// HTTP 状态码；网络层失败时为 null。
  final int? statusCode;

  /// 触发限流时，配额重置的时间。
  final DateTime? resetAt;

  /// 逐字段的校验错误。
  final List<String> details;

  /// 是否属于需要重新登录的失败。
  bool get isUnauthorized => failure == GithubFailure.unauthorized;

  /// 拼出可以放进日志的完整描述。
  String get debugMessage {
    final StringBuffer buffer = StringBuffer('GithubException(${failure.name}');
    if (statusCode != null) buffer.write(', HTTP $statusCode');
    buffer.write(')');
    if (message.isNotEmpty) buffer.write(': $message');
    if (details.isNotEmpty) buffer.write(' [${details.join('; ')}]');
    return buffer.toString();
  }

  @override
  String toString() => debugMessage;
}
