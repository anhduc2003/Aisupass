import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/core/routes/app_router.dart';
import 'package:Aisupass/features/announcement/domain/models/announcement.dart';
import 'package:Aisupass/features/announcement/presentation/providers/announcement_query_provider.dart';
import 'package:Aisupass/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 公告走网络，测试里替换成空公告，避免测试结束时留下仍在 loading 的 Future。
final _overrides = [
  latestAnnouncementProvider.overrideWith(
    (ref) async => const Announcement(content: ''),
  ),
];

/// 首页有常驻动画，`pumpAndSettle` 等不到静止，这里只推进固定时长。
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// 打开新建配置页。默认测试视口只有 800×600，ScreenUtil 会把整页放大到
/// 一屏放不下，这里按手机逻辑尺寸（360×800）铺开。
Future<void> _openNewConfigPage(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final ProviderContainer container = ProviderContainer(
    overrides: _overrides,
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const AiSuPassApp()),
  );
  await _settle(tester);

  container
      .read(appRouterProvider)
      .go(AppRoute.aiConfigEditPath(AppRoute.newConfigId));
  await _settle(tester);
}

void main() {
  testWidgets('新建配置页可以一键套用免费渠道模板', (WidgetTester tester) async {
    await _openNewConfigPage(tester);

    expect(find.text('Mẫu nhà cung cấp miễn phí'), findsOneWidget);
    expect(find.text('Google AI Studio'), findsOneWidget);

    await tester.tap(find.text('Google AI Studio'));
    await _settle(tester);

    // 免费类型与额度直接展示在模板下面。
    expect(find.text('Miễn phí, không cần thẻ'), findsOneWidget);
    expect(find.text('Hạn mức: 5-30 RPM'), findsOneWidget);

    // 地址与模型已随模板填好，用户只剩填 API Key。
    final Finder list = find
        .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
        .first;
    final Finder urlText = find.text(
      'https://generativelanguage.googleapis.com/v1beta/openai',
    );
    await tester.dragUntilVisible(urlText, list, const Offset(0, -200));
    expect(urlText, findsOneWidget);

    final Finder modelText = find.text('gemini-3.8-flash');
    await tester.dragUntilVisible(modelText, list, const Offset(0, -200));
    expect(modelText, findsOneWidget);
  });

  testWidgets('自建网关模板提示改成局域网地址', (WidgetTester tester) async {
    await _openNewConfigPage(tester);

    await tester.tap(find.text('Kiro (9router)'));
    await _settle(tester);

    expect(find.text('Cổng tự host'), findsOneWidget);
    expect(find.textContaining('IP LAN của máy tính'), findsOneWidget);
  });
}
