// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// GitHub 数据请求用的 Dio。
///
/// 统一挂应用级拦截器，只额外补 GitHub 要求的版本头与 User-Agent；
/// `Authorization` 由数据源按当前 token 逐请求附加。

@ProviderFor(githubDio)
const githubDioProvider = GithubDioProvider._();

/// GitHub 数据请求用的 Dio。
///
/// 统一挂应用级拦截器，只额外补 GitHub 要求的版本头与 User-Agent；
/// `Authorization` 由数据源按当前 token 逐请求附加。

final class GithubDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// GitHub 数据请求用的 Dio。
  ///
  /// 统一挂应用级拦截器，只额外补 GitHub 要求的版本头与 User-Agent；
  /// `Authorization` 由数据源按当前 token 逐请求附加。
  const GithubDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubDioProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return githubDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$githubDioHash() => r'502f667a634091721821477e5fd4392af6362305';

/// 账号校验仓储。

@ProviderFor(githubAuthRepository)
const githubAuthRepositoryProvider = GithubAuthRepositoryProvider._();

/// 账号校验仓储。

final class GithubAuthRepositoryProvider
    extends
        $FunctionalProvider<
          GithubAuthRepository,
          GithubAuthRepository,
          GithubAuthRepository
        >
    with $Provider<GithubAuthRepository> {
  /// 账号校验仓储。
  const GithubAuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubAuthRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubAuthRepositoryHash();

  @$internal
  @override
  $ProviderElement<GithubAuthRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GithubAuthRepository create(Ref ref) {
    return githubAuthRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GithubAuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GithubAuthRepository>(value),
    );
  }
}

String _$githubAuthRepositoryHash() =>
    r'cde8a0bf75f6d66f64d979815d2df1ba887920e1';

/// 当前会话的 token；未登录时为空串。

@ProviderFor(githubAccessToken)
const githubAccessTokenProvider = GithubAccessTokenProvider._();

/// 当前会话的 token；未登录时为空串。

final class GithubAccessTokenProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// 当前会话的 token；未登录时为空串。
  const GithubAccessTokenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubAccessTokenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubAccessTokenHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return githubAccessToken(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$githubAccessTokenHash() => r'd3dd6c10f08d6fd9ba8011fb9d3d414515194ddc';

/// GitHub 登录状态。
///
/// 启动时从安全存储读 token 并调 `GET /user` 校验；401 会清掉失效 token，
/// 网络失败则保留 token 并让页面显示重试入口，避免断网把登录状态清空。

@ProviderFor(GithubAuth)
const githubAuthProvider = GithubAuthProvider._();

/// GitHub 登录状态。
///
/// 启动时从安全存储读 token 并调 `GET /user` 校验；401 会清掉失效 token，
/// 网络失败则保留 token 并让页面显示重试入口，避免断网把登录状态清空。
final class GithubAuthProvider
    extends $AsyncNotifierProvider<GithubAuth, GithubSession?> {
  /// GitHub 登录状态。
  ///
  /// 启动时从安全存储读 token 并调 `GET /user` 校验；401 会清掉失效 token，
  /// 网络失败则保留 token 并让页面显示重试入口，避免断网把登录状态清空。
  const GithubAuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubAuthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubAuthHash();

  @$internal
  @override
  GithubAuth create() => GithubAuth();
}

String _$githubAuthHash() => r'a0c9ae3f56f02609d6d3d9996c6f709cc1075ae1';

/// GitHub 登录状态。
///
/// 启动时从安全存储读 token 并调 `GET /user` 校验；401 会清掉失效 token，
/// 网络失败则保留 token 并让页面显示重试入口，避免断网把登录状态清空。

abstract class _$GithubAuth extends $AsyncNotifier<GithubSession?> {
  FutureOr<GithubSession?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<GithubSession?>, GithubSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<GithubSession?>, GithubSession?>,
              AsyncValue<GithubSession?>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
