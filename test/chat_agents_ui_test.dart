import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/core/routes/app_router.dart';
import 'package:Aisupass/core/storage/preferences_store.dart';
import 'package:Aisupass/features/announcement/domain/models/announcement.dart';
import 'package:Aisupass/features/announcement/presentation/providers/announcement_query_provider.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_store.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// 公告走网络，测试里替换成空公告。
///
/// 技能库改成只走 preferences 内存实现：widget 测试跑在 fake async 里，
/// 真实文件 IO 不会自己完成，落在磁盘上的那一侧在测试中不可用。

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _openAgentsPage(WidgetTester tester) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final ProviderContainer container = ProviderContainer(
    overrides: [
      latestAnnouncementProvider.overrideWith(
        (ref) async => const Announcement(content: ''),
      ),
      chatSkillStoreProvider.overrideWithValue(
        ChatSkillStore(
          preferences: PreferencesStore(),
          supportDirectory: () async => throw StateError('no filesystem'),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const AiSuPassApp()),
  );
  await _settle(tester);

  container.read(appRouterProvider).go(AppRoute.chatAgents);
  await _settle(tester);
}

void main() {
  testWidgets('Agent 页列出内置 Agent，默认不使用', (WidgetTester tester) async {
    await _openAgentsPage(tester);

    expect(find.text('Agent thông minh'), findsOneWidget);
    expect(find.text('Agent ReAct'), findsOneWidget);
    expect(find.text('Không dùng agent'), findsWidgets);
  });

  testWidgets('选中 Agent 后顶部显示正在使用的角色', (WidgetTester tester) async {
    await _openAgentsPage(tester);

    await tester.tap(find.text('Agent ReAct'));
    await _settle(tester);

    expect(find.text('Đang dùng: Agent ReAct'), findsOneWidget);
  });
}
