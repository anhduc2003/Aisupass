import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repo_draft.freezed.dart';

/// 新建仓库的表单内容。
@freezed
abstract class GithubRepoDraft with _$GithubRepoDraft {
  const factory GithubRepoDraft({
    required String name,
    @Default('') String description,
    @Default(false) bool isPrivate,
    @Default(true) bool autoInit,
  }) = _GithubRepoDraft;
}

/// 修改仓库设置；字段与 PATCH 请求体一一对应。
@freezed
abstract class GithubRepoUpdate with _$GithubRepoUpdate {
  const factory GithubRepoUpdate({
    @Default('') String description,
    @Default('') String homepage,
    required bool isPrivate,
    @Default(false) bool archived,
  }) = _GithubRepoUpdate;
}
