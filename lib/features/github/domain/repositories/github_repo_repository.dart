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

  /// 递归文件树；`ref` 为空时读默认分支。
  Future<List<String>> fetchTree({required String fullName, String ref = ''});

  /// 从 `from`（默认分支）建分支；已存在时视为成功。
  Future<void> createBranch({
    required String fullName,
    required String branch,
    String from = '',
  });

  /// 建 pull request，返回网页地址。
  Future<String> createPullRequest({
    required String fullName,
    required String title,
    required String head,
    String base = '',
    String body = '',
  });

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

  /// 读取文件的一个字节窗口；支持超过 Contents API 1 MB 上限的文件。
  Future<GithubFileSlice> fetchFileSlice({
    required String fullName,
    required String path,
    required String branch,
    int offset = 0,
    int maxBytes = 12000,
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
