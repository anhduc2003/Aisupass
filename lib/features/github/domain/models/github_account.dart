import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_account.freezed.dart';

/// 已连接的 GitHub 账号。
@freezed
abstract class GithubAccount with _$GithubAccount {
  const GithubAccount._();

  const factory GithubAccount({
    required String login,
    @Default('') String name,
    @Default('') String avatarUrl,
    @Default('') String htmlUrl,
    @Default(0) int publicRepos,
    @Default(0) int privateRepos,
  }) = _GithubAccount;

  /// 界面展示名：没填姓名时退回登录名。
  String get displayName => name.trim().isEmpty ? login : name.trim();

  /// 公开与私有仓库总数。
  int get repositoryCount => publicRepos + privateRepos;
}
