import 'package:Aisupass/features/github/data/datasources/github_api_datasource.dart';
import 'package:Aisupass/features/github/data/repositories/github_repo_repository_impl.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_query.dart';
import 'package:Aisupass/features/github/domain/models/github_requests.dart';
import 'package:Aisupass/features/github/domain/models/github_session.dart';
import 'package:Aisupass/features/github/domain/repositories/github_repo_repository.dart';
import 'package:Aisupass/features/github/presentation/providers/github_auth_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_repo_providers.g.dart';

/// 仓库仓储：token 变化时重建，依赖它的列表与详情会自动重新请求。
@riverpod
GithubRepoRepository githubRepoRepository(Ref ref) => GithubRepoRepositoryImpl(
  GithubApiDatasource(
    dio: ref.watch(githubDioProvider),
    token: ref.watch(githubAccessTokenProvider),
  ),
);

/// 仓库列表的当前页数据。
@immutable
class GithubRepoFeed {
  const GithubRepoFeed({
    required this.repos,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.loadMoreError,
  });

  /// 未登录或登录态加载中时的空列表。
  const GithubRepoFeed.empty()
    : repos = const <GithubRepo>[],
      page = 0,
      hasMore = false,
      loadingMore = false,
      loadMoreError = null;

  final List<GithubRepo> repos;

  /// 已加载到第几页；0 表示还没请求过。
  final int page;

  final bool hasMore;

  /// 正在追加下一页，列表底部显示进度条。
  final bool loadingMore;

  /// 追加下一页失败的原因；非空时列表底部显示重试。
  final Object? loadMoreError;

  static const Object _unset = Object();

  GithubRepoFeed copyWith({
    List<GithubRepo>? repos,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Object? loadMoreError = _unset,
  }) => GithubRepoFeed(
    repos: repos ?? this.repos,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: identical(loadMoreError, _unset)
        ? this.loadMoreError
        : loadMoreError,
  );
}

/// 仓库列表：首屏、搜索与下拉刷新都从这里取。
@riverpod
class GithubRepoFeedController extends _$GithubRepoFeedController {
  static const int pageSize = 30;

  late GithubRepoQuery _query;

  @override
  Future<GithubRepoFeed> build(GithubRepoQuery query) async {
    _query = query;
    final GithubRepoRepository repository = ref.watch(
      githubRepoRepositoryProvider,
    );
    final GithubSession? session = await ref.watch(githubAuthProvider.future);
    if (session == null) return const GithubRepoFeed.empty();
    return _fetchPage(repository, session, 1);
  }

  /// 追加下一页；失败时保留已加载内容并把异常抛给调用方提示。
  Future<void> loadMore() async {
    final GithubRepoFeed? current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData<GithubRepoFeed>(
      current.copyWith(loadingMore: true, loadMoreError: null),
    );
    try {
      final GithubSession? session = await ref.read(githubAuthProvider.future);
      if (session == null) {
        state = const AsyncData<GithubRepoFeed>(GithubRepoFeed.empty());
        return;
      }
      final GithubRepoFeed next = await _fetchPage(
        ref.read(githubRepoRepositoryProvider),
        session,
        current.page + 1,
      );
      final Set<int> loaded = <int>{
        for (final GithubRepo repo in current.repos) repo.id,
      };
      final List<GithubRepo> fresh = next.repos
          .where((GithubRepo repo) => !loaded.contains(repo.id))
          .toList(growable: false);
      state = AsyncData<GithubRepoFeed>(
        current.copyWith(
          repos: <GithubRepo>[...current.repos, ...fresh],
          page: next.page,
          hasMore: next.hasMore && fresh.isNotEmpty,
          loadingMore: false,
        ),
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = AsyncData<GithubRepoFeed>(
        current.copyWith(loadingMore: false, loadMoreError: error),
      );
    }
  }

  Future<GithubRepoFeed> _fetchPage(
    GithubRepoRepository repository,
    GithubSession session,
    int page,
  ) async {
    final GithubRepoPage result = _query.isSearching
        ? await repository.searchRepos(
            query: _query.search.trim(),
            owner: session.account.login,
            visibility: _query.visibility,
            page: page,
            perPage: pageSize,
          )
        : await repository.fetchRepos(
            page: page,
            perPage: pageSize,
            visibility: _query.visibility,
            sort: _query.sort,
          );
    return GithubRepoFeed(
      repos: result.items,
      page: result.page,
      hasMore: result.hasMore,
    );
  }
}

/// 单个仓库的最新信息。
@riverpod
Future<GithubRepo> githubRepoDetail(Ref ref, String fullName) async {
  final GithubRepoRepository repository = ref.watch(
    githubRepoRepositoryProvider,
  );
  final GithubSession? session = await ref.watch(githubAuthProvider.future);
  if (session == null) {
    throw const GithubException(GithubFailure.unauthorized);
  }
  return repository.fetchRepo(fullName);
}

/// 仓库分支列表。
@riverpod
Future<List<GithubBranch>> githubBranches(Ref ref, String fullName) async {
  final GithubRepoRepository repository = ref.watch(
    githubRepoRepositoryProvider,
  );
  final GithubSession? session = await ref.watch(githubAuthProvider.future);
  if (session == null) {
    throw const GithubException(GithubFailure.unauthorized);
  }
  return repository.fetchBranches(fullName);
}

/// 目录内容。
@riverpod
Future<GithubDirectory> githubContents(
  Ref ref,
  GithubContentsRequest request,
) async {
  final GithubRepoRepository repository = ref.watch(
    githubRepoRepositoryProvider,
  );
  final GithubSession? session = await ref.watch(githubAuthProvider.future);
  if (session == null) {
    throw const GithubException(GithubFailure.unauthorized);
  }
  return repository.fetchDirectory(
    fullName: request.fullName,
    path: request.path,
    branch: request.branch,
  );
}

/// 单文件内容。
@riverpod
Future<GithubFile> githubFile(Ref ref, GithubFileRequest request) async {
  final GithubRepoRepository repository = ref.watch(
    githubRepoRepositoryProvider,
  );
  final GithubSession? session = await ref.watch(githubAuthProvider.future);
  if (session == null) {
    throw const GithubException(GithubFailure.unauthorized);
  }
  return repository.fetchFile(
    fullName: request.fullName,
    path: request.path,
    branch: request.branch,
  );
}

/// README；没有 README 时返回 `null`，页面显示空状态而不是报错。
@riverpod
Future<GithubFile?> githubReadme(Ref ref, GithubReadmeRequest request) async {
  final GithubRepoRepository repository = ref.watch(
    githubRepoRepositoryProvider,
  );
  final GithubSession? session = await ref.watch(githubAuthProvider.future);
  if (session == null) {
    throw const GithubException(GithubFailure.unauthorized);
  }
  try {
    return await repository.fetchReadme(
      fullName: request.fullName,
      branch: request.branch,
    );
  } on GithubException catch (error) {
    if (error.failure == GithubFailure.notFound) return null;
    rethrow;
  }
}

/// 提交列表。
@riverpod
Future<List<GithubCommit>> githubCommits(
  Ref ref,
  GithubCommitsRequest request,
) async {
  final GithubRepoRepository repository = ref.watch(
    githubRepoRepositoryProvider,
  );
  final GithubSession? session = await ref.watch(githubAuthProvider.future);
  if (session == null) {
    throw const GithubException(GithubFailure.unauthorized);
  }
  return repository.fetchCommits(
    fullName: request.fullName,
    branch: request.branch,
    path: request.path,
    page: request.page,
  );
}
