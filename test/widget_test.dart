import 'package:Aisupass/core/routes/app_router.dart';
import 'package:Aisupass/features/announcement/domain/models/announcement.dart';
import 'package:Aisupass/features/announcement/presentation/providers/announcement_query_provider.dart';
import 'package:Aisupass/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 首页里有常驻动画（滚动指示器、光标闪烁等），`pumpAndSettle` 永远等不到
/// 「没有待调度帧」，因此这里只推进固定时长，不用 `pumpAndSettle`。
/// 公告拉取走网络，测试里替换成一条空公告：既不联网，也不会在
/// 测试结束时留下仍在 loading 的 FutureProvider（riverpod 会在 dispose 时抛错）。
final _testOverrides = [
  latestAnnouncementProvider.overrideWith(
    (ref) async => const Announcement(content: ''),
  ),
];

Future<void> _settleFirstFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('启动后进入首页', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: _testOverrides, child: const AiSuPassApp()),
    );
    await _settleFirstFrame(tester);

    // 标题栏、底栏、首页内容都会出现「Trang chủ」。
    expect(find.text('Trang chủ'), findsWidgets);
  });

  testWidgets('未知路径显示错误页', (WidgetTester tester) async {
    final container = ProviderContainer(overrides: _testOverrides);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AiSuPassApp(),
      ),
    );
    await _settleFirstFrame(tester);

    container.read(appRouterProvider).go('/not-exist');
    await _settleFirstFrame(tester);

    expect(find.text('Không tìm thấy trang'), findsOneWidget);
  });
}
