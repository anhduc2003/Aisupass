import 'package:Aisupass/core/network/dio_client.dart';
import 'package:Aisupass/core/storage/secure_store.dart';
import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/github/data/repositories/github_auth_repository_impl.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:Aisupass/features/github/domain/models/github_session.dart';
import 'package:Aisupass/features/github/domain/repositories/github_auth_repository.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'github_auth_provider.g.dart';

/// 安全存储里的 GitHub token 键。
const String githubTokenStorageKey = 'github.access_token';

/// GitHub API 根地址。
const String githubApiBaseUrl = 'https://api.github.com';

/// GitHub 数据请求用的 Dio。
///
/// 统一挂应用级拦截器，只额外补 GitHub 要求的版本头与 User-Agent；
/// `Authorization` 由数据源按当前 token 逐请求附加。
@riverpod
Dio githubDio(Ref ref) => createAppDio(
  baseUrl: githubApiBaseUrl,
  // 仓库内容可能是私有源码，debug 日志也不打印响应体。
  logRequests: false,
  // Contents API 单文件最大 1 MB，慢网下 20 秒容易不够。
  receiveTimeout: const Duration(seconds: 30),
  headers: const <String, String>{
    'User-Agent': 'AiSuPASS',
    'X-GitHub-Api-Version': '2022-11-28',
  },
);

/// 账号校验仓储。
@riverpod
GithubAuthRepository githubAuthRepository(Ref ref) =>
    GithubAuthRepositoryImpl(ref.watch(githubDioProvider));

/// 当前会话的 token；未登录时为空串。
@riverpod
String githubAccessToken(Ref ref) =>
    ref.watch(githubAuthProvider).value?.token ?? '';

/// GitHub 登录状态。
///
/// 启动时从安全存储读 token 并调 `GET /user` 校验；401 会清掉失效 token，
/// 网络失败则保留 token 并让页面显示重试入口，避免断网把登录状态清空。
@Riverpod(keepAlive: true)
class GithubAuth extends _$GithubAuth {
  /// 登录代数：登录 / 退出都会 +1，用来丢弃过期的异步结果。
  int _revision = 0;

  @override
  Future<GithubSession?> build() async {
    final SecureStore secure = ref.read(secureStoreProvider);
    final String token = (await secure.read<String>(githubTokenStorageKey))
        .trim();
    if (token.isEmpty) return null;

    try {
      final GithubAccount account = await ref
          .read(githubAuthRepositoryProvider)
          .fetchAccount(token);
      return GithubSession(token: token, account: account);
    } on GithubException catch (error) {
      if (error.isUnauthorized) {
        await secure.delete(githubTokenStorageKey);
        return null;
      }
      rethrow;
    }
  }

  /// 校验并保存新 token；成功后整个 GitHub 数据层随 provider 依赖自动刷新。
  Future<GithubAccount> signIn(String rawToken) async {
    final String token = rawToken.trim();
    if (token.isEmpty) {
      throw const GithubException(
        GithubFailure.unauthorized,
        message: 'Token rỗng',
      );
    }

    final int revision = ++_revision;
    final GithubAccount account = await ref
        .read(githubAuthRepositoryProvider)
        .fetchAccount(token);
    if (!ref.mounted || revision != _revision) return account;
    await ref
        .read(secureStoreProvider)
        .write<String>(githubTokenStorageKey, token);
    if (!ref.mounted || revision != _revision) return account;
    state = AsyncData<GithubSession?>(
      GithubSession(token: token, account: account),
    );
    return account;
  }

  /// 断开连接并删除本地 token。
  Future<void> signOut() async {
    _revision += 1;
    await ref.read(secureStoreProvider).delete(githubTokenStorageKey);
    if (!ref.mounted) return;
    state = const AsyncData<GithubSession?>(null);
  }

  /// 重新校验当前 token，保持页面已有数据直到新结果返回。
  Future<void> refresh() async {
    final GithubSession? previous = state.value;
    if (previous == null) {
      ref.invalidateSelf();
      return;
    }

    final int revision = _revision;
    try {
      final GithubAccount account = await ref
          .read(githubAuthRepositoryProvider)
          .fetchAccount(previous.token);
      if (!ref.mounted || revision != _revision) return;
      if (state.value?.token != previous.token) return;
      state = AsyncData<GithubSession?>(previous.copyWith(account: account));
    } on GithubException catch (error, stackTrace) {
      if (!ref.mounted || revision != _revision) return;
      if (error.isUnauthorized) {
        await signOut();
        return;
      }
      if (state.value?.token != previous.token) return;
      state = AsyncData<GithubSession?>(previous);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
