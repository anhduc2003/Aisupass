import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repo_page.freezed.dart';

/// 一页仓库列表。
@freezed
abstract class GithubRepoPage with _$GithubRepoPage {
  const GithubRepoPage._();

  const factory GithubRepoPage({
    @Default(<GithubRepo>[]) List<GithubRepo> items,
    @Default(1) int page,
    @Default(false) bool hasMore,
  }) = _GithubRepoPage;
}
