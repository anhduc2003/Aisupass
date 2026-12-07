import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repo.freezed.dart';

/// 一个 GitHub 仓库。
@freezed
abstract class GithubRepo with _$GithubRepo {
  const GithubRepo._();

  const factory GithubRepo({
    required int id,
    required String name,
    required String fullName,
    required String owner,
    @Default('') String ownerAvatarUrl,
    @Default('') String description,
    @Default(false) bool isPrivate,
    @Default(false) bool isFork,
    @Default(false) bool isArchived,
    @Default('') String defaultBranch,
    @Default('') String language,
    @Default(0) int stars,
    @Default(0) int forks,
    @Default(0) int openIssues,
    @Default(0) int sizeKb,
    @Default('') String htmlUrl,
    @Default('') String cloneUrl,
    @Default('') String sshUrl,
    @Default('') String homepage,
    @Default(false) bool canPush,
    @Default(false) bool canAdmin,
    DateTime? updatedAt,
    DateTime? pushedAt,
  }) = _GithubRepo;

  /// 是否具备改文件与提交的权限。
  bool get canEdit => canPush && !isArchived;

  /// 是否具备改仓库设置与删除的权限；归档仓库仍需能在这里取消归档。
  bool get canManage => canAdmin;
}
