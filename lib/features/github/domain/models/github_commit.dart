import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_commit.freezed.dart';

/// 仓库提交记录。
@freezed
abstract class GithubCommit with _$GithubCommit {
  const GithubCommit._();

  const factory GithubCommit({
    required String sha,
    @Default('') String message,
    @Default('') String authorName,
    @Default('') String authorLogin,
    @Default('') String authorAvatarUrl,
    DateTime? date,
    @Default('') String htmlUrl,
  }) = _GithubCommit;

  /// 短 sha，列表里展示 7 位。
  String get shortSha => sha.length <= 7 ? sha : sha.substring(0, 7);

  /// 取提交信息第一行作为标题。
  String get title {
    final String firstLine = message.split('\n').first.trim();
    return firstLine.isEmpty ? shortSha : firstLine;
  }
}
