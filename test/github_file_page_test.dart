import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_requests.dart';
import 'package:Aisupass/features/github/presentation/pages/github_file_page.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('文件编辑页加载内容，修改后才允许提交', (WidgetTester tester) async {
    const String fullName = 'dugongzi/aisupass';
    const String path = 'README.md';
    const String branch = 'master';
    const GithubRepo repo = GithubRepo(
      id: 1,
      name: 'aisupass',
      fullName: fullName,
      owner: 'dugongzi',
      defaultBranch: branch,
      canPush: true,
      canAdmin: true,
    );
    const GithubFile file = GithubFile(
      path: path,
      name: path,
      sha: 'sha-1',
      size: 12,
      text: '# AISUPASS\n',
    );
    final GithubFileRequest request = const GithubFileRequest(
      fullName: fullName,
      path: path,
      branch: branch,
    );

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          githubRepoDetailProvider(fullName).overrideWith((ref) async => repo),
          githubFileProvider(request).overrideWith((ref) async => file),
        ],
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
            home: const GithubFilePage(
              fullName: fullName,
              path: path,
              branch: branch,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final TextField editor = tester.widget<TextField>(
      find.byType(TextField).first,
    );
    expect(editor.controller?.text, '# AISUPASS\n');

    FloatingActionButton fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    expect(fab.onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '# AISUPASS\n\nMore.');
    await tester.pump();
    fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    expect(fab.onPressed, isNotNull);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.text('Commit thay đổi'), findsOneWidget);

    await tester.tap(find.text('Huỷ'));
    await tester.pump();
    expect(find.text('Commit thay đổi'), findsNothing);
  });
}
