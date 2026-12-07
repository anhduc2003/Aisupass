import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_branch.freezed.dart';

/// 仓库分支。
@freezed
abstract class GithubBranch with _$GithubBranch {
  const factory GithubBranch({
    required String name,
    @Default('') String sha,
    @Default(false) bool isProtected,
  }) = _GithubBranch;
}
