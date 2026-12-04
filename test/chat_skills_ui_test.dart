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
/// 公告走网络，测试里替换成空公告。
///
/// 技能库改成只走 preferences 内存实现：widget 测试跑在 fake async 里，
/// 真实文件 IO 不会自己完成，落在磁盘上的那一侧在测试中不可用。

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// 技能库存放于 SharedPreferences，测试里换成内存实现，并按手机尺寸铺开。
Future<ProviderContainer> _openSkillsPage(WidgetTester tester) async {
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

  container.read(appRouterProvider).go(AppRoute.chatSkills);
  await _settle(tester);
  return container;
}

void main() {
  testWidgets('技能页首次打开就带内置技能并默认启用', (WidgetTester tester) async {
    await _openSkillsPage(tester);

    expect(find.text('Kỹ năng & tài liệu'), findsOneWidget);
    expect(find.text('Kỷ luật suy luận'), findsOneWidget);
    expect(find.text('Chẩn đoán thiết bị Android'), findsOneWidget);
    expect(find.textContaining('mục đang bật'), findsOneWidget);
  });

  testWidgets('关掉总开关后不再向对话追加技能', (WidgetTester tester) async {
    await _openSkillsPage(tester);

    // 第一处开关是总开关，卡片里的开关在列表里。
    await tester.tap(find.byType(Switch).first);
    await _settle(tester);

    expect(
      find.text('Đang tắt, trò chuyện không nhận nội dung kỹ năng nào'),
      findsOneWidget,
    );
  });
}
