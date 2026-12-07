import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_draft.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';

/// 仓库读取与写操作。
///
/// 写操作返回提交结果，调用方负责刷新受影响的列表与详情。
abstract interface class GithubRepoRepository {
  /// 当前账号可见的仓库（自己的、协作的、组织的）。
  Future<GithubRepoPage> fetchRepos({
    required int page,
    required int perPage,
    required GithubVisibility visibility,
    required GithubRepoSort sort,
  });

  /// 在 [owner] 名下的仓库里搜索；Search API 不支持跨协作仓库，因此限定归属。
  Future<GithubRepoPage> searchRepos({
    required String query,
    required String owner,
    required GithubVisibility visibility,
    required int page,
    required int perPage,
  });

  Future<GithubRepo> fetchRepo(String fullName);

  Future<List<GithubBranch>> fetchBranches(String fullName);

  Future<GithubDirectory> fetchDirectory({
    required String fullName,
    required String path,
    required String branch,
  });

  Future<GithubFile> fetchFile({
    required String fullName,
    required String path,
    required String branch,
  });

  Future<GithubFile> fetchReadme({
    required String fullName,
    required String branch,
  });

  Future<List<GithubCommit>> fetchCommits({
    required String fullName,
    required String branch,
    required String path,
    required int page,
    int perPage = 30,
  });

  Future<GithubRepo> createRepo(GithubRepoDraft draft);

  Future<GithubRepo> updateRepo({
    required String fullName,
    required GithubRepoUpdate update,
  });

  Future<void> deleteRepo(String fullName);

  /// 新建（[GithubFileChange.sha] 为空）或更新文件。
  Future<GithubFileCommit> saveFile(GithubFileChange change);

  Future<GithubFileCommit> deleteFile(GithubFileDeletion deletion);
}
