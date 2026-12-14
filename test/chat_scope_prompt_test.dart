import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_action_provider.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/presentation/providers/github_chat_provider.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SelectedRepo extends GithubChatRepoSelection {
  @override
  Future<GithubChatRepo?> build() async => const GithubChatRepo(
    fullName: 'dugongzi/aisupass',
    defaultBranch: 'master',
  );
}

class _NoRepo extends GithubChatRepoSelection {
  @override
  Future<GithubChatRepo?> build() async => null;
}

class _SelectedApp extends Il2CppTarget {
  @override
  Future<String> build() async => 'com.example.game';
}

class _NoApp extends Il2CppTarget {
  @override
  Future<String> build() async => '';
}

Future<ProviderContainer> _container({
  required GithubChatRepoSelection Function() repo,
  Il2CppTarget Function()? app,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final ProviderContainer container = ProviderContainer(
    overrides: [
      githubChatRepoSelectionProvider.overrideWith(repo),
      if (app != null) il2CppTargetProvider.overrideWith(app),
    ],
  );
  addTearDown(container.dispose);
  await container.read(githubChatRepoSelectionProvider.future);
  if (app != null) await container.read(il2CppTargetProvider.future);
  return container;
}

Set<String> _toolNames(ProviderContainer container) => container
    .read(chatToolsProvider)
    .map((ChatToolDefinition tool) => tool.name)
    .toSet();

void main() {
  test(
    'system prompt names the selected repository and forbids repo scans',
    () async {
      final ProviderContainer container = await _container(
        repo: _SelectedRepo.new,
      );

      final String prompt = container.read(chatSystemPromptProvider);
      expect(prompt, contains('## GitHub repository'));
      expect(prompt, contains('dugongzi/aisupass'));
      expect(prompt, contains('Do not call github_list_repos'));
    },
  );

  test('system prompt reports when no repository is selected', () async {
    final ProviderContainer container = await _container(repo: _NoRepo.new);

    final String prompt = container.read(chatSystemPromptProvider);
    expect(prompt, contains('No GitHub repository is selected'));
    expect(prompt, contains('Do not call github_list_repos'));
  });

  test('selecting a repo removes the account-wide listing tool', () async {
    final ProviderContainer container = await _container(
      repo: _SelectedRepo.new,
    );

    final Set<String> names = _toolNames(container);
    expect(names, contains('github_read_file'));
    expect(names, contains('github_tree'));
    expect(names, isNot(contains('github_list_repos')));
  });

  test('listing repos refuses to run once a repo is selected', () async {
    final ProviderContainer container = await _container(repo: _NoRepo.new);
    final ChatToolDefinition listTool = container
        .read(chatToolsProvider)
        .firstWhere(
          (ChatToolDefinition tool) => tool.name == 'github_list_repos',
        );

    await container
        .read(githubChatRepoSelectionProvider.notifier)
        .select(
          const GithubChatRepo(
            fullName: 'dugongzi/aisupass',
            defaultBranch: 'master',
          ),
        );

    expect(
      await listTool.execute(<String, dynamic>{}),
      contains('repoSelected'),
    );
  });

  test('without a repo only status and listing stay available', () async {
    final ProviderContainer container = await _container(repo: _NoRepo.new);

    final Set<String> names = _toolNames(container);
    expect(names, contains('github_status'));
    expect(names, contains('github_list_repos'));
    expect(names, isNot(contains('github_read_file')));
    expect(names, isNot(contains('github_tree')));
  });

  test('without an IL2CPP target the dump tools are not offered', () async {
    final ProviderContainer container = await _container(
      repo: _NoRepo.new,
      app: _NoApp.new,
    );

    final Set<String> names = _toolNames(container);
    expect(names, contains('il2cpp_status'));
    expect(names, contains('il2cpp_apps'));
    expect(names, isNot(contains('il2cpp_probe')));
    expect(names, isNot(contains('il2cpp_dump')));
    expect(names, isNot(contains('il2cpp_elf_symbols')));
  });

  test('with an IL2CPP target the analysis tools come back', () async {
    final ProviderContainer container = await _container(
      repo: _SelectedRepo.new,
      app: _SelectedApp.new,
    );

    final Set<String> names = _toolNames(container);
    expect(names, contains('il2cpp_probe'));
    expect(names, contains('il2cpp_dump'));
    expect(names, contains('il2cpp_elf_symbols'));
  });
}
