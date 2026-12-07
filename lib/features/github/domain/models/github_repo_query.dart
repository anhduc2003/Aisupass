import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repo_query.freezed.dart';

/// 仓库列表的查询条件；作为 provider 参数时会参与相等判断。
@freezed
abstract class GithubRepoQuery with _$GithubRepoQuery {
  const GithubRepoQuery._();

  const factory GithubRepoQuery({
    @Default(GithubVisibility.all) GithubVisibility visibility,
    @Default(GithubRepoSort.updated) GithubRepoSort sort,
    @Default('') String search,
  }) = _GithubRepoQuery;

  /// 有搜索词时走 Search API，否则走当前账号的仓库列表。
  bool get isSearching => search.trim().isNotEmpty;
}
