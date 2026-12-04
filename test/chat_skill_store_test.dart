import 'dart:convert';
import 'dart:io';

import 'package:Aisupass/core/storage/json_codec.dart';
import 'package:Aisupass/core/storage/preferences_store.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_store.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const ChatKnowledgeRecord _record = ChatKnowledgeRecord(
  skills: <ChatSkill>[
    ChatSkill(
      id: 'doc',
      name: 'Tài liệu',
      kind: ChatSkillKind.document,
      content: 'nội dung tài liệu',
    ),
    ChatSkill(
      id: 'agent_x',
      name: 'Agent X',
      kind: ChatSkillKind.agent,
      content: 'quy trình',
    ),
  ],
  enabled: false,
  activeAgentId: 'agent_x',
);

void main() {
  late Directory tempDir;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tempDir = await Directory.systemTemp.createTemp('chat_skill_store_test');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  ChatSkillStore store() => ChatSkillStore(
    preferences: PreferencesStore(),
    supportDirectory: () async => tempDir,
  );

  File recordFile() => File(
    '${tempDir.path}${Platform.pathSeparator}knowledge'
    '${Platform.pathSeparator}$chatKnowledgeFileName',
  );

  test('确实没有数据时才允许铺内置条目', () async {
    final ChatKnowledgeLoadResult loaded = await store().load();
    expect(loaded.record, isNull);
    expect(loaded.readFailed, isFalse);
    expect(loaded.isEmpty, isTrue);
  });

  test('保存后换个实例仍能从文件读回全部字段', () async {
    await store().save(_record);

    expect(recordFile().existsSync(), isTrue);
    final ChatKnowledgeLoadResult loaded = await store().load();
    expect(loaded.record, isNotNull);
    expect(loaded.record!.skills.length, 2);
    expect(loaded.record!.enabled, isFalse);
    expect(loaded.record!.activeAgentId, 'agent_x');
  });

  test('主文件被删掉时用 preferences 镜像恢复并补回文件', () async {
    await store().save(_record);
    await recordFile().delete();

    final ChatKnowledgeLoadResult loaded = await store().load();
    expect(loaded.record, isNotNull);
    expect(loaded.record!.skills.length, 2);
    expect(loaded.record!.activeAgentId, 'agent_x');
    expect(recordFile().existsSync(), isTrue, reason: '恢复后应补回主文件');
  });

  test('镜像被清掉时仍能读主文件', () async {
    await store().save(_record);
    // 换一份空的 preferences，模拟系统把它清了。
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    final ChatKnowledgeLoadResult loaded = await store().load();
    expect(loaded.record, isNotNull);
    expect(loaded.record!.skills.length, 2);
  });

  test('旧格式（裸数组）文件依然能解析', () async {
    await recordFile().parent.create(recursive: true);
    await recordFile().writeAsString(
      jsonEncode(<Map<String, Object?>>[
        <String, Object?>{
          'id': 'legacy',
          'name': 'Cũ',
          'content': 'nội dung',
          'kind': 'skill',
          'enabled': true,
          'source': 'builtin',
        },
      ]),
    );

    final ChatKnowledgeLoadResult loaded = await store().load();
    expect(loaded.record!.skills.single.id, 'legacy');
    expect(loaded.record!.enabled, isTrue);
  });

  test('主文件损坏时退回镜像', () async {
    await store().save(_record);
    await recordFile().writeAsString('{ không phải json');

    final ChatKnowledgeLoadResult loaded = await store().load();
    expect(loaded.record, isNotNull);
    expect(loaded.record!.skills.length, 2);
  });

  test('读取失败时报告 readFailed，而不是当成空表', () async {
    final ChatSkillStore broken = ChatSkillStore(
      preferences: _BrokenPreferences(),
      supportDirectory: () async => throw StateError('locked'),
    );

    final ChatKnowledgeLoadResult loaded = await broken.load();
    expect(loaded.record, isNull);
    expect(loaded.readFailed, isTrue);
    expect(loaded.isEmpty, isFalse, reason: '读失败不能被当成没有数据');
  });

  test('首次读取完成前写入不会把整表覆盖成空', () async {
    // 先把内置条目铺好。
    final ProviderContainer first = ProviderContainer();
    await first.read(chatSkillsProvider.future);
    final int seeded = first.read(chatSkillsProvider).value!.skills.length;
    first.dispose();

    // 新容器里不等 build 完成就添加，模拟用户一进页面就操作。
    final ProviderContainer second = ProviderContainer();
    addTearDown(second.dispose);
    final Future<ChatSkillAddFailure?> adding = second
        .read(chatSkillsProvider.notifier)
        .add(
          const ChatSkill(
            id: 'early',
            name: 'Thêm sớm',
            kind: ChatSkillKind.skill,
            content: 'nội dung',
          ),
        );

    expect(await adding, isNull);
    final ChatSkillsState state = await second.read(chatSkillsProvider.future);
    expect(state.skills.length, seeded + 1);
    expect(state.skills.any((ChatSkill s) => s.id == 'early'), isTrue);
  });
}

/// 模拟存储被锁住：任何读取都抛错。
class _BrokenPreferences extends PreferencesStore {
  @override
  Future<T> read<T>(
    String key, {
    T? defaultValue,
    JsonDecoder<T>? fromJson,
  }) async => throw StateError('storage locked');
}
