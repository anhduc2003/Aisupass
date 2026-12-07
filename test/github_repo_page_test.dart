import 'package:Aisupass/features/github/domain/enums/github_content_type.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_requests.dart';
import 'package:Aisupass/features/github/presentation/pages/github_repo_page.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('仓库页展示概览、文件与提交三个页签', (WidgetTester tester) async {
    const String fullName = 'dugongzi/aisupass';
    const GithubRepo repo = GithubRepo(
      id: 1,
      name: 'aisupass',
      fullName: fullName,
      owner: 'dugongzi',
      description: 'AI escalation assistant',
      defaultBranch: 'master',
      language: 'Dart',
      stars: 12,
      forks: 3,
      sizeKb: 2048,
      htmlUrl: 'https://github.com/dugongzi/aisupass',
      cloneUrl: 'https://github.com/dugongzi/aisupass.git',
      canPush: true,
      canAdmin: true,
    );
    const List<GithubBranch> branches = <GithubBranch>[
      GithubBranch(name: 'master', sha: 'abc'),
    ];
    const GithubDirectory directory = GithubDirectory(
      branch: 'master',
      entries: <GithubContentEntry>[
        GithubContentEntry(
          name: 'lib',
          path: 'lib',
          type: GithubContentType.directory,
        ),
        GithubContentEntry(
          name: 'README.md',
          path: 'README.md',
          type: GithubContentType.file,
          size: 120,
        ),
      ],
    );
    const GithubFile readme = GithubFile(
      path: 'README.md',
      name: 'README.md',
      text: '# AISUPASS',
    );
    const List<GithubCommit> commits = <GithubCommit>[
      GithubCommit(
        sha: '1234567890',
        message: 'feat(github): add repository browser',
        authorName: 'Duc Doan',
        authorLogin: 'dugongzi',
      ),
    ];

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final GithubContentsRequest contentsRequest = const GithubContentsRequest(
      fullName: fullName,
      branch: 'master',
    );
    final GithubReadmeRequest readmeRequest = const GithubReadmeRequest(
      fullName: fullName,
      branch: 'master',
    );
    final GithubCommitsRequest commitsRequest = const GithubCommitsRequest(
      fullName: fullName,
      branch: 'master',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          githubRepoDetailProvider(fullName).overrideWith((ref) async => repo),
          githubBranchesProvider(fullName)
              .overrideWith((ref) async => branches),
          githubContentsProvider(contentsRequest)
              .overrideWith((ref) async => directory),
          githubReadmeProvider(readmeRequest)
              .overrideWith((ref) async => readme),
          githubCommitsProvider(commitsRequest)
              .overrideWith((ref) async => commits),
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
            home: const GithubRepoPage(fullName: fullName),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(fullName), findsOneWidget);
    expect(find.text('AI escalation assistant'), findsOneWidget);
    expect(find.text('README'), findsOneWidget);

    await tester.tap(find.text('Tệp'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('lib'), findsOneWidget);
    expect(find.text('README.md'), findsOneWidget);

    await tester.tap(find.text('Commit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('feat(github): add repository browser'), findsOneWidget);
  });
}
