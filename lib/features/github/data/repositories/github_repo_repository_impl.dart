import 'package:Aisupass/features/github/data/datasources/github_api_datasource.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_draft.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:Aisupass/features/github/domain/repositories/github_repo_repository.dart';

/// 仓库仓储：对上层隐藏 HTTP 细节，方法一一转发到数据源。
class GithubRepoRepositoryImpl implements GithubRepoRepository {
  const GithubRepoRepositoryImpl(this._datasource);

  final GithubApiDatasource _datasource;

  @override
  Future<GithubRepoPage> fetchRepos({
    required int page,
    required int perPage,
    required GithubVisibility visibility,
    required GithubRepoSort sort,
  }) => _datasource.fetchRepos(
    page: page,
    perPage: perPage,
    visibility: visibility,
    sort: sort,
  );

  @override
  Future<GithubRepoPage> searchRepos({
    required String query,
    required String owner,
    required GithubVisibility visibility,
    required int page,
    required int perPage,
  }) => _datasource.searchRepos(
    query: query,
    owner: owner,
    visibility: visibility,
    page: page,
    perPage: perPage,
  );

  @override
  Future<GithubRepo> fetchRepo(String fullName) =>
      _datasource.fetchRepo(fullName);

  @override
  Future<List<GithubBranch>> fetchBranches(String fullName) =>
      _datasource.fetchBranches(fullName);

  @override
  Future<List<String>> fetchTree({required String fullName, String ref = ''}) =>
      _datasource.fetchTree(fullName: fullName, ref: ref);

  @override
  Future<void> createBranch({
    required String fullName,
    required String branch,
    String from = '',
  }) => _datasource.createBranch(
    fullName: fullName,
    branch: branch,
    from: from,
  );

  @override
  Future<String> createPullRequest({
    required String fullName,
    required String title,
    required String head,
    String base = '',
    String body = '',
  }) => _datasource.createPullRequest(
    fullName: fullName,
    title: title,
    head: head,
    base: base,
    body: body,
  );

  @override
  Future<GithubDirectory> fetchDirectory({
    required String fullName,
    required String path,
    required String branch,
  }) => _datasource.fetchDirectory(
    fullName: fullName,
    path: path,
    branch: branch,
  );

  @override
  Future<GithubFile> fetchFile({
    required String fullName,
    required String path,
    required String branch,
  }) => _datasource.fetchFile(fullName: fullName, path: path, branch: branch);

  @override
  Future<GithubFileSlice> fetchFileSlice({
    required String fullName,
    required String path,
    required String branch,
    int offset = 0,
    int maxBytes = 12000,
  }) => _datasource.fetchFileSlice(
    fullName: fullName,
    path: path,
    branch: branch,
    offset: offset,
    maxBytes: maxBytes,
  );

  @override
  Future<GithubFile> fetchReadme({
    required String fullName,
    required String branch,
  }) => _datasource.fetchReadme(fullName: fullName, branch: branch);

  @override
  Future<List<GithubCommit>> fetchCommits({
    required String fullName,
    required String branch,
    required String path,
    required int page,
    int perPage = 30,
  }) => _datasource.fetchCommits(
    fullName: fullName,
    branch: branch,
    path: path,
    page: page,
    perPage: perPage,
  );

  @override
  Future<GithubRepo> createRepo(GithubRepoDraft draft) =>
      _datasource.createRepo(draft);

  @override
  Future<GithubRepo> updateRepo({
    required String fullName,
    required GithubRepoUpdate update,
  }) => _datasource.updateRepo(fullName: fullName, update: update);

  @override
  Future<void> deleteRepo(String fullName) => _datasource.deleteRepo(fullName);

  @override
  Future<GithubFileCommit> saveFile(GithubFileChange change) =>
      _datasource.saveFile(change);

  @override
  Future<GithubFileCommit> deleteFile(GithubFileDeletion deletion) =>
      _datasource.deleteFile(deletion);
}
