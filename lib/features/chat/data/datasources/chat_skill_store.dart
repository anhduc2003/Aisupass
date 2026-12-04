import 'dart:convert';

import 'package:Aisupass/core/storage/preferences_store.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';

/// 技能列表的存储键，值为 JSON 数组字符串。
const String chatSkillListKey = 'chat_skills';

/// 技能总开关的存储键。
const String chatSkillEnabledKey = 'chat_skills_enabled';

/// 当前选中的 Agent 存储键，空串表示不启用 Agent。
const String chatAgentActiveKey = 'chat_agents_active';

/// 技能条目落盘：整表 JSON 存一个键。
///
/// 单条上限 48 KB、最多 24 条，最坏情况约 1.1 MB；超出上限的条目在添加时
/// 就被拒绝，因此这里不需要分片存储。
class ChatSkillStore {
  const ChatSkillStore({required this._preferences});

  final PreferencesStore _preferences;

  /// 读取全部条目；返回 `null` 表示从未写过（首次启动，需要铺内置技能）。
  ///
  /// 与「用户把条目全删了」区分开，否则每次启动都会把内置技能重新塞回来。
  Future<List<ChatSkill>?> load() async {
    if (!await _preferences.containsKey(chatSkillListKey)) return null;

    final String raw = await _preferences.read<String>(
      chatSkillListKey,
      defaultValue: '',
    );
    if (raw.trim().isEmpty) return const <ChatSkill>[];

    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) return const <ChatSkill>[];

    return decodeChatSkills(decoded);
  }

  Future<void> save(List<ChatSkill> skills) =>
      _preferences.write<String>(chatSkillListKey, encodeChatSkills(skills));

  Future<bool> readEnabled() => _preferences.read<bool>(
    chatSkillEnabledKey,
    defaultValue: chatSkillsEnabledByDefault,
  );

  Future<void> writeEnabled(bool enabled) =>
      _preferences.write<bool>(chatSkillEnabledKey, enabled);

  Future<String> readActiveAgentId() =>
      _preferences.read<String>(chatAgentActiveKey, defaultValue: '');

  Future<void> writeActiveAgentId(String id) =>
      _preferences.write<String>(chatAgentActiveKey, id);

  static ChatSkill? decodeOne(Map<String, dynamic> json) {
    final String id = (json['id'] as String? ?? '').trim();
    final String content = json['content'] as String? ?? '';
    if (id.isEmpty || content.trim().isEmpty) return null;
    return ChatSkill(
      id: id,
      name: (json['name'] as String? ?? '').trim().isEmpty
          ? id
          : (json['name'] as String).trim(),
      content: content,
      kind: json['kind'] == ChatSkillKind.document.name
          ? ChatSkillKind.document
          : ChatSkillKind.skill,
      enabled: json['enabled'] as bool? ?? true,
      source: json['source'] as String? ?? '',
    );
  }

  static Map<String, dynamic> encodeOne(ChatSkill skill) => <String, dynamic>{
    'id': skill.id,
    'name': skill.name,
    'content': skill.content,
    'kind': skill.kind.name,
    'enabled': skill.enabled,
    'source': skill.source,
  };
}

/// 解析整表 JSON：坏条目跳过，不让一条脏数据带走整份技能表。
List<ChatSkill> decodeChatSkills(Object? decoded) {
  if (decoded is! List) return const <ChatSkill>[];
  final List<ChatSkill> skills = <ChatSkill>[];
  for (final Object? item in decoded) {
    if (item is! Map) continue;
    final Map<String, dynamic> map = item.map(
      (Object? key, Object? value) => MapEntry(key.toString(), value),
    );
    final ChatSkill? skill = ChatSkillStore.decodeOne(map);
    if (skill != null) skills.add(skill);
  }
  return skills;
}

/// 序列化整表。
String encodeChatSkills(List<ChatSkill> skills) =>
    jsonEncode(<Map<String, dynamic>>[
      for (final ChatSkill skill in skills) ChatSkillStore.encodeOne(skill),
    ]);
