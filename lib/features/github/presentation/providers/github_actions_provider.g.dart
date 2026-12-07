// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_actions_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// GitHub 写操作的编排。
///
/// 每个方法完成后只失效受影响的 provider，页面无需自己知道要刷新哪些列表；
/// 失败原样抛出 `GithubException`，由界面按失败类型提示。

@ProviderFor(githubRepoActions)
const githubRepoActionsProvider = GithubRepoActionsProvider._();

/// GitHub 写操作的编排。
///
/// 每个方法完成后只失效受影响的 provider，页面无需自己知道要刷新哪些列表；
/// 失败原样抛出 `GithubException`，由界面按失败类型提示。

final class GithubRepoActionsProvider
    extends
        $FunctionalProvider<
          GithubRepoActions,
          GithubRepoActions,
          GithubRepoActions
        >
    with $Provider<GithubRepoActions> {
  /// GitHub 写操作的编排。
  ///
  /// 每个方法完成后只失效受影响的 provider，页面无需自己知道要刷新哪些列表；
  /// 失败原样抛出 `GithubException`，由界面按失败类型提示。
  const GithubRepoActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubRepoActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubRepoActionsHash();

  @$internal
  @override
  $ProviderElement<GithubRepoActions> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GithubRepoActions create(Ref ref) {
    return githubRepoActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GithubRepoActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GithubRepoActions>(value),
    );
  }
}

String _$githubRepoActionsHash() => r'744fa0fcb9b9a43299f9c907ebed98d9d9608b6f';
