import 'dart:async';

import 'package:Aisupass/core/storage/json_codec.dart';
import 'package:Aisupass/core/storage/secure_store.dart';
import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:Aisupass/features/github/domain/repositories/github_auth_repository.dart';
import 'package:Aisupass/features/github/domain/repositories/github_repo_repository.dart';
import 'package:Aisupass/features/github/presentation/pages/github_page.dart';
import 'package:Aisupass/features/github/presentation/providers/github_auth_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('未连接时显示 token 表单，连接成功后进入仓库列表', (WidgetTester tester) async {
    final _FakeSecureStore secure = _FakeSecureStore();
    final ProviderContainer container = _container(secure);
    await _pumpPage(tester, container);

    expect(find.text('Kết nối GitHub'), findsOneWidget);
    expect(find.text('Personal access token'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'test-token');
    await tester.tap(find.widgetWithText(FilledButton, 'Kết nối'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(secure.token, 'test-token');
    expect(find.text('Duc Doan'), findsOneWidget);
    expect(find.textContaining('Chưa có repository nào'), findsOneWidget);
  });

  test('refresh 完成后不会把已退出的登录状态恢复', () async {
    final _FakeSecureStore secure = _FakeSecureStore()..token = 'test-token';
    final _DelayedAuthRepository authRepository = _DelayedAuthRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        secureStoreProvider.overrideWithValue(secure),
        githubAuthRepositoryProvider.overrideWithValue(authRepository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(githubAuthProvider, (_, _) {});

    final session = await container.read(githubAuthProvider.future);
    expect(session?.token, 'test-token');

    final Future<void> refresh = container
        .read(githubAuthProvider.notifier)
        .refresh();
    expect(authRepository.calls, 2);

    await container.read(githubAuthProvider.notifier).signOut();
    expect(container.read(githubAuthProvider).value, isNull);

    authRepository.refreshGate.complete();
    await refresh;

    expect(container.read(githubAuthProvider).value, isNull);
    expect(secure.token, isNull);
  });

  testWidgets('token 无效时停在表单并显示失败原因', (WidgetTester tester) async {
    final _FakeSecureStore secure = _FakeSecureStore();
    final ProviderContainer container = _container(secure);
    await _pumpPage(tester, container);

    await tester.enterText(find.byType(TextField).first, 'wrong-token');
    await tester.tap(find.text('Kết nối'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(secure.token, isNull);
    expect(find.textContaining('Kết nối thất bại'), findsOneWidget);
    expect(find.textContaining('Token không hợp lệ'), findsOneWidget);
  });
}

ProviderContainer _container(_FakeSecureStore secure) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      secureStoreProvider.overrideWithValue(secure),
      githubAuthRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      githubRepoRepositoryProvider.overrideWithValue(_FakeRepoRepository()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _pumpPage(WidgetTester tester, ProviderContainer container) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (BuildContext context, Widget? child) => MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: FlutterSmartDialog.init(),
          home: const GithubPage(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

class _FakeSecureStore extends SecureStore {
  String? token;

  @override
  Future<T> read<T>(
    String key, {
    T? defaultValue,
    JsonDecoder<T>? fromJson,
  }) async {
    if (T == String) return (token ?? defaultValue ?? '') as T;
    throw StateError('unsupported type $T');
  }

  @override
  Future<void> write<T>(String key, T value) async {
    if (T == String) token = value as String;
  }

  @override
  Future<void> delete(String key) async {
    token = null;
  }
}

class _FakeAuthRepository implements GithubAuthRepository {
  @override
  Future<GithubAccount> fetchAccount(String token) async {
    if (token != 'test-token') {
      throw const GithubException(GithubFailure.unauthorized);
    }
    return const GithubAccount(
      login: 'dugongzi',
      name: 'Duc Doan',
      publicRepos: 1,
      privateRepos: 1,
    );
  }
}

class _FakeRepoRepository implements GithubRepoRepository {
  @override
  Future<GithubRepoPage> fetchRepos({
    required int page,
    required int perPage,
    required GithubVisibility visibility,
    required GithubRepoSort sort,
  }) async =>
      const GithubRepoPage(items: <GithubRepo>[], page: 1, hasMore: false);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DelayedAuthRepository implements GithubAuthRepository {
  final Completer<void> refreshGate = Completer<void>();
  int calls = 0;

  @override
  Future<GithubAccount> fetchAccount(String token) async {
    calls += 1;
    if (calls == 1) return _account;
    await refreshGate.future;
    return _account;
  }

  static const GithubAccount _account = GithubAccount(
    login: 'dugongzi',
    name: 'Duc Doan',
    publicRepos: 1,
    privateRepos: 1,
  );
}
