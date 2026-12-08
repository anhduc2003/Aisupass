import 'dart:convert';

import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:Aisupass/features/github/presentation/providers/github_auth_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_chat_provider.g.dart';

/// 聊天默认仓库在偏好设置里的键。
const String githubChatRepoStorageKey = 'github.chat_repo';

/// 对话里选中的仓库；AI 工具默认读写它，重启后仍然保留。
@Riverpod(keepAlive: true)
class GithubChatRepoSelection extends _$GithubChatRepoSelection {
  @override
  Future<GithubChatRepo?> build() async {
    final String raw = await ref
        .watch(preferencesStoreProvider)
        .read<String>(githubChatRepoStorageKey, defaultValue: '');
    if (raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        return GithubChatRepo.fromJson(decoded);
      }
    } catch (_) {
      // 旧值损坏就当未选择，不阻塞对话。
    }
    return null;
  }

  Future<void> select(GithubChatRepo? repo) async {
    final store = ref.read(preferencesStoreProvider);
    if (repo == null) {
      await store.remove(githubChatRepoStorageKey);
      state = const AsyncData<GithubChatRepo?>(null);
      return;
    }
    await store.write<String>(
      githubChatRepoStorageKey,
      jsonEncode(repo.toJson()),
    );
    state = AsyncData<GithubChatRepo?>(repo);
  }

  /// 直接按 `owner/name` 设置，仓库详情里的默认分支稍后由工具补齐。
  Future<void> selectByFullName(String fullName) async {
    final GithubChatRepo? parsed = GithubChatRepo.parse(fullName);
    if (parsed != null) await select(parsed);
  }
}

/// 选择器里的仓库列表：一次取 100 个，最近更新的在前。
@riverpod
Future<List<GithubRepo>> githubChatRepos(Ref ref) async {
  final session = await ref.watch(githubAuthProvider.future);
  if (session == null) return const <GithubRepo>[];
  final GithubRepoPage page = await ref
      .watch(githubRepoRepositoryProvider)
      .fetchRepos(
        page: 1,
        perPage: 100,
        visibility: GithubVisibility.all,
        sort: GithubRepoSort.updated,
      );
  return page.items;
}
