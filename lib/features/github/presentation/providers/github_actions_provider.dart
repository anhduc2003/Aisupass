import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_draft.dart';
import 'package:Aisupass/features/github/domain/repositories/github_repo_repository.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_actions_provider.g.dart';

/// GitHub 写操作的编排。
///
/// 每个方法完成后只失效受影响的 provider，页面无需自己知道要刷新哪些列表；
/// 失败原样抛出 `GithubException`，由界面按失败类型提示。
@Riverpod(keepAlive: true)
GithubRepoActions githubRepoActions(Ref ref) => GithubRepoActions(ref);

/// 仓库与文件的写操作集合。
class GithubRepoActions {
  GithubRepoActions(this._ref);

  final Ref _ref;

  GithubRepoRepository get _repository =>
      _ref.read(githubRepoRepositoryProvider);

  /// 新建仓库并刷新列表。
  Future<GithubRepo> createRepo(GithubRepoDraft draft) async {
    final GithubRepo repo = await _repository.createRepo(draft);
    _ref.invalidate(githubRepoFeedControllerProvider);
    return repo;
  }

  /// 修改仓库设置，刷新详情与列表。
  Future<GithubRepo> updateRepo({
    required String fullName,
    required GithubRepoUpdate update,
  }) async {
    final GithubRepo repo = await _repository.updateRepo(
      fullName: fullName,
      update: update,
    );
    _ref.invalidate(githubRepoDetailProvider(fullName));
    _ref.invalidate(githubRepoFeedControllerProvider);
    return repo;
  }

  /// 删除仓库并清掉相关缓存；详情页随后会被关闭。
  Future<void> deleteRepo(String fullName) async {
    await _repository.deleteRepo(fullName);
    _ref.invalidate(githubRepoFeedControllerProvider);
    _ref.invalidate(githubRepoDetailProvider(fullName));
  }

  /// 新建或更新文件，提交成功后刷新目录、README、提交记录与仓库摘要。
  Future<GithubFileCommit> saveFile(GithubFileChange change) async {
    final GithubFileCommit commit = await _repository.saveFile(change);
    _invalidateFileData(change.fullName);
    return commit;
  }

  /// 删除文件。
  Future<GithubFileCommit> deleteFile(GithubFileDeletion deletion) async {
    final GithubFileCommit commit = await _repository.deleteFile(deletion);
    _invalidateFileData(deletion.fullName);
    return commit;
  }

  void _invalidateFileData(String fullName) {
    _ref.invalidate(githubRepoDetailProvider(fullName));
    _ref.invalidate(githubRepoFeedControllerProvider);
    _ref.invalidate(githubContentsProvider);
    _ref.invalidate(githubFileProvider);
    _ref.invalidate(githubReadmeProvider);
    _ref.invalidate(githubCommitsProvider);
    _ref.invalidate(githubBranchesProvider);
  }
}
