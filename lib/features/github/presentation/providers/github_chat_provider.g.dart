// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_chat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 对话里选中的仓库；AI 工具默认读写它，重启后仍然保留。

@ProviderFor(GithubChatRepoSelection)
const githubChatRepoSelectionProvider = GithubChatRepoSelectionProvider._();

/// 对话里选中的仓库；AI 工具默认读写它，重启后仍然保留。
final class GithubChatRepoSelectionProvider
    extends $AsyncNotifierProvider<GithubChatRepoSelection, GithubChatRepo?> {
  /// 对话里选中的仓库；AI 工具默认读写它，重启后仍然保留。
  const GithubChatRepoSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubChatRepoSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubChatRepoSelectionHash();

  @$internal
  @override
  GithubChatRepoSelection create() => GithubChatRepoSelection();
}

String _$githubChatRepoSelectionHash() =>
    r'3a47c7c5f581e017504a6c5b93962a1058538be1';

/// 对话里选中的仓库；AI 工具默认读写它，重启后仍然保留。

abstract class _$GithubChatRepoSelection
    extends $AsyncNotifier<GithubChatRepo?> {
  FutureOr<GithubChatRepo?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<GithubChatRepo?>, GithubChatRepo?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<GithubChatRepo?>, GithubChatRepo?>,
              AsyncValue<GithubChatRepo?>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// 选择器里的仓库列表：一次取 100 个，最近更新的在前。

@ProviderFor(githubChatRepos)
const githubChatReposProvider = GithubChatReposProvider._();

/// 选择器里的仓库列表：一次取 100 个，最近更新的在前。

final class GithubChatReposProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GithubRepo>>,
          List<GithubRepo>,
          FutureOr<List<GithubRepo>>
        >
    with $FutureModifier<List<GithubRepo>>, $FutureProvider<List<GithubRepo>> {
  /// 选择器里的仓库列表：一次取 100 个，最近更新的在前。
  const GithubChatReposProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubChatReposProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubChatReposHash();

  @$internal
  @override
  $FutureProviderElement<List<GithubRepo>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GithubRepo>> create(Ref ref) {
    return githubChatRepos(ref);
  }
}

String _$githubChatReposHash() => r'3d3c93b1d494b39417a3cc66b713c6bbf1fce01a';
