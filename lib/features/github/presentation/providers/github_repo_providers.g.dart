// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_repo_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 仓库仓储：token 变化时重建，依赖它的列表与详情会自动重新请求。

@ProviderFor(githubRepoRepository)
const githubRepoRepositoryProvider = GithubRepoRepositoryProvider._();

/// 仓库仓储：token 变化时重建，依赖它的列表与详情会自动重新请求。

final class GithubRepoRepositoryProvider
    extends
        $FunctionalProvider<
          GithubRepoRepository,
          GithubRepoRepository,
          GithubRepoRepository
        >
    with $Provider<GithubRepoRepository> {
  /// 仓库仓储：token 变化时重建，依赖它的列表与详情会自动重新请求。
  const GithubRepoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubRepoRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubRepoRepositoryHash();

  @$internal
  @override
  $ProviderElement<GithubRepoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GithubRepoRepository create(Ref ref) {
    return githubRepoRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GithubRepoRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GithubRepoRepository>(value),
    );
  }
}

String _$githubRepoRepositoryHash() =>
    r'c9026412a0c0348becea9117dfd12c950a682fc7';

/// 仓库列表：首屏、搜索与下拉刷新都从这里取。

@ProviderFor(GithubRepoFeedController)
const githubRepoFeedControllerProvider = GithubRepoFeedControllerFamily._();

/// 仓库列表：首屏、搜索与下拉刷新都从这里取。
final class GithubRepoFeedControllerProvider
    extends $AsyncNotifierProvider<GithubRepoFeedController, GithubRepoFeed> {
  /// 仓库列表：首屏、搜索与下拉刷新都从这里取。
  const GithubRepoFeedControllerProvider._({
    required GithubRepoFeedControllerFamily super.from,
    required GithubRepoQuery super.argument,
  }) : super(
         retry: null,
         name: r'githubRepoFeedControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubRepoFeedControllerHash();

  @override
  String toString() {
    return r'githubRepoFeedControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GithubRepoFeedController create() => GithubRepoFeedController();

  @override
  bool operator ==(Object other) {
    return other is GithubRepoFeedControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubRepoFeedControllerHash() =>
    r'f3bd4254a8df63a465cf54e78e9777d58827d250';

/// 仓库列表：首屏、搜索与下拉刷新都从这里取。

final class GithubRepoFeedControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          GithubRepoFeedController,
          AsyncValue<GithubRepoFeed>,
          GithubRepoFeed,
          FutureOr<GithubRepoFeed>,
          GithubRepoQuery
        > {
  const GithubRepoFeedControllerFamily._()
    : super(
        retry: null,
        name: r'githubRepoFeedControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 仓库列表：首屏、搜索与下拉刷新都从这里取。

  GithubRepoFeedControllerProvider call(GithubRepoQuery query) =>
      GithubRepoFeedControllerProvider._(argument: query, from: this);

  @override
  String toString() => r'githubRepoFeedControllerProvider';
}

/// 仓库列表：首屏、搜索与下拉刷新都从这里取。

abstract class _$GithubRepoFeedController
    extends $AsyncNotifier<GithubRepoFeed> {
  late final _$args = ref.$arg as GithubRepoQuery;
  GithubRepoQuery get query => _$args;

  FutureOr<GithubRepoFeed> build(GithubRepoQuery query);
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build(_$args);
    final ref = this.ref as $Ref<AsyncValue<GithubRepoFeed>, GithubRepoFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<GithubRepoFeed>, GithubRepoFeed>,
              AsyncValue<GithubRepoFeed>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// 单个仓库的最新信息。

@ProviderFor(githubRepoDetail)
const githubRepoDetailProvider = GithubRepoDetailFamily._();

/// 单个仓库的最新信息。

final class GithubRepoDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<GithubRepo>,
          GithubRepo,
          FutureOr<GithubRepo>
        >
    with $FutureModifier<GithubRepo>, $FutureProvider<GithubRepo> {
  /// 单个仓库的最新信息。
  const GithubRepoDetailProvider._({
    required GithubRepoDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'githubRepoDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubRepoDetailHash();

  @override
  String toString() {
    return r'githubRepoDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GithubRepo> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<GithubRepo> create(Ref ref) {
    final argument = this.argument as String;
    return githubRepoDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GithubRepoDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubRepoDetailHash() => r'77c7fea74f8515c02d6d02a91ab910e7b853558d';

/// 单个仓库的最新信息。

final class GithubRepoDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GithubRepo>, String> {
  const GithubRepoDetailFamily._()
    : super(
        retry: null,
        name: r'githubRepoDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单个仓库的最新信息。

  GithubRepoDetailProvider call(String fullName) =>
      GithubRepoDetailProvider._(argument: fullName, from: this);

  @override
  String toString() => r'githubRepoDetailProvider';
}

/// 仓库分支列表。

@ProviderFor(githubBranches)
const githubBranchesProvider = GithubBranchesFamily._();

/// 仓库分支列表。

final class GithubBranchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GithubBranch>>,
          List<GithubBranch>,
          FutureOr<List<GithubBranch>>
        >
    with
        $FutureModifier<List<GithubBranch>>,
        $FutureProvider<List<GithubBranch>> {
  /// 仓库分支列表。
  const GithubBranchesProvider._({
    required GithubBranchesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'githubBranchesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubBranchesHash();

  @override
  String toString() {
    return r'githubBranchesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<GithubBranch>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GithubBranch>> create(Ref ref) {
    final argument = this.argument as String;
    return githubBranches(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GithubBranchesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubBranchesHash() => r'f6ca6e277d8a44bcd31916775150dd86dadcea78';

/// 仓库分支列表。

final class GithubBranchesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<GithubBranch>>, String> {
  const GithubBranchesFamily._()
    : super(
        retry: null,
        name: r'githubBranchesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 仓库分支列表。

  GithubBranchesProvider call(String fullName) =>
      GithubBranchesProvider._(argument: fullName, from: this);

  @override
  String toString() => r'githubBranchesProvider';
}

/// 目录内容。

@ProviderFor(githubContents)
const githubContentsProvider = GithubContentsFamily._();

/// 目录内容。

final class GithubContentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<GithubDirectory>,
          GithubDirectory,
          FutureOr<GithubDirectory>
        >
    with $FutureModifier<GithubDirectory>, $FutureProvider<GithubDirectory> {
  /// 目录内容。
  const GithubContentsProvider._({
    required GithubContentsFamily super.from,
    required GithubContentsRequest super.argument,
  }) : super(
         retry: null,
         name: r'githubContentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubContentsHash();

  @override
  String toString() {
    return r'githubContentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GithubDirectory> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GithubDirectory> create(Ref ref) {
    final argument = this.argument as GithubContentsRequest;
    return githubContents(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GithubContentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubContentsHash() => r'c2b23f2fff038d7ee6844a88703b1d9f8554cba7';

/// 目录内容。

final class GithubContentsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<GithubDirectory>,
          GithubContentsRequest
        > {
  const GithubContentsFamily._()
    : super(
        retry: null,
        name: r'githubContentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 目录内容。

  GithubContentsProvider call(GithubContentsRequest request) =>
      GithubContentsProvider._(argument: request, from: this);

  @override
  String toString() => r'githubContentsProvider';
}

/// 单文件内容。

@ProviderFor(githubFile)
const githubFileProvider = GithubFileFamily._();

/// 单文件内容。

final class GithubFileProvider
    extends
        $FunctionalProvider<
          AsyncValue<GithubFile>,
          GithubFile,
          FutureOr<GithubFile>
        >
    with $FutureModifier<GithubFile>, $FutureProvider<GithubFile> {
  /// 单文件内容。
  const GithubFileProvider._({
    required GithubFileFamily super.from,
    required GithubFileRequest super.argument,
  }) : super(
         retry: null,
         name: r'githubFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubFileHash();

  @override
  String toString() {
    return r'githubFileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GithubFile> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<GithubFile> create(Ref ref) {
    final argument = this.argument as GithubFileRequest;
    return githubFile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GithubFileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubFileHash() => r'2d281e9b2cbf9539c39fbbe9e7bd59b254c06866';

/// 单文件内容。

final class GithubFileFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GithubFile>, GithubFileRequest> {
  const GithubFileFamily._()
    : super(
        retry: null,
        name: r'githubFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单文件内容。

  GithubFileProvider call(GithubFileRequest request) =>
      GithubFileProvider._(argument: request, from: this);

  @override
  String toString() => r'githubFileProvider';
}

/// README；没有 README 时返回 `null`，页面显示空状态而不是报错。

@ProviderFor(githubReadme)
const githubReadmeProvider = GithubReadmeFamily._();

/// README；没有 README 时返回 `null`，页面显示空状态而不是报错。

final class GithubReadmeProvider
    extends
        $FunctionalProvider<
          AsyncValue<GithubFile?>,
          GithubFile?,
          FutureOr<GithubFile?>
        >
    with $FutureModifier<GithubFile?>, $FutureProvider<GithubFile?> {
  /// README；没有 README 时返回 `null`，页面显示空状态而不是报错。
  const GithubReadmeProvider._({
    required GithubReadmeFamily super.from,
    required GithubReadmeRequest super.argument,
  }) : super(
         retry: null,
         name: r'githubReadmeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubReadmeHash();

  @override
  String toString() {
    return r'githubReadmeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GithubFile?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GithubFile?> create(Ref ref) {
    final argument = this.argument as GithubReadmeRequest;
    return githubReadme(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GithubReadmeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubReadmeHash() => r'81dd7e6f11c51f49c9049e0b34e8346cbcc3e4be';

/// README；没有 README 时返回 `null`，页面显示空状态而不是报错。

final class GithubReadmeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GithubFile?>, GithubReadmeRequest> {
  const GithubReadmeFamily._()
    : super(
        retry: null,
        name: r'githubReadmeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// README；没有 README 时返回 `null`，页面显示空状态而不是报错。

  GithubReadmeProvider call(GithubReadmeRequest request) =>
      GithubReadmeProvider._(argument: request, from: this);

  @override
  String toString() => r'githubReadmeProvider';
}

/// 提交列表。

@ProviderFor(githubCommits)
const githubCommitsProvider = GithubCommitsFamily._();

/// 提交列表。

final class GithubCommitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GithubCommit>>,
          List<GithubCommit>,
          FutureOr<List<GithubCommit>>
        >
    with
        $FutureModifier<List<GithubCommit>>,
        $FutureProvider<List<GithubCommit>> {
  /// 提交列表。
  const GithubCommitsProvider._({
    required GithubCommitsFamily super.from,
    required GithubCommitsRequest super.argument,
  }) : super(
         retry: null,
         name: r'githubCommitsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$githubCommitsHash();

  @override
  String toString() {
    return r'githubCommitsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<GithubCommit>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GithubCommit>> create(Ref ref) {
    final argument = this.argument as GithubCommitsRequest;
    return githubCommits(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GithubCommitsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$githubCommitsHash() => r'f739ae0f97621ae5728f5449201b4d10d70d84c0';

/// 提交列表。

final class GithubCommitsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<GithubCommit>>,
          GithubCommitsRequest
        > {
  const GithubCommitsFamily._()
    : super(
        retry: null,
        name: r'githubCommitsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 提交列表。

  GithubCommitsProvider call(GithubCommitsRequest request) =>
      GithubCommitsProvider._(argument: request, from: this);

  @override
  String toString() => r'githubCommitsProvider';
}
