import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_repo_card.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('仓库卡片展示名称、描述、可见性与指标', (WidgetTester tester) async {
    final GithubRepo repo = GithubRepo(
      id: 1,
      name: 'aisupass',
      fullName: 'dugongzi/aisupass',
      owner: 'dugongzi',
      description: 'AI escalation assistant',
      isPrivate: true,
      language: 'Dart',
      stars: 12,
      forks: 3,
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (BuildContext context, Widget? child) => MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: GithubRepoCard(repo: repo, onTap: () {}),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('aisupass'), findsOneWidget);
    expect(find.text('AI escalation assistant'), findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('Riêng tư'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('2 giờ trước'), findsOneWidget);
  });
}
