import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:Aisupass/core/storage/preferences_store.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';

/// 技能列表在 preferences 里的镜像键（旧版本就在用，保留兼容）。
const String chatSkillListKey = 'chat_skills';

/// 技能总开关在 preferences 里的镜像键。
const String chatSkillEnabledKey = 'chat_skills_enabled';

/// 当前 Agent 在 preferences 里的镜像键。
const String chatAgentActiveKey = 'chat_agents_active';

/// 主存文件名。
const String chatKnowledgeFileName = 'chat_knowledge.json';

/// 知识库的一份完整快照：条目、总开关与当前 Agent。
///
/// 三者必须一起写：分三个键写会在中途断电时留下开关与列表不一致的状态，
/// 例如「选中了某个 Agent，但列表里已经没有它」。
class ChatKnowledgeRecord {
  const ChatKnowledgeRecord({
    required this.skills,
    required this.enabled,
    required this.activeAgentId,
  });

  final List<ChatSkill> skills;
  final bool enabled;
  final String activeAgentId;
}

/// 一次读取的结果。
///
/// 区分「确实没有数据」与「这次读不出来」：前者可以铺内置条目并落盘，后者
/// 只能先拿内置条目顶着。把读失败当成空表再写回去，就等于用一次异常清空用户
/// 的技能与 Agent。
class ChatKnowledgeLoadResult {
  const ChatKnowledgeLoadResult({this.record, this.readFailed = false});

  final ChatKnowledgeRecord? record;

  /// 读取过程中出过错（存储未解锁、平台异常、文件损坏且镜像也不可用）。
  final bool readFailed;

  bool get isEmpty => record == null && !readFailed;
}

/// 技能与 Agent 的落盘。
///
/// 双写两处，互为备份：
/// 1. 应用私有目录下的 `knowledge/chat_knowledge.json`，先写临时文件再改名，
///    断电最多丢掉这一次改动，不会留下半个文件；
/// 2. preferences 里的镜像（列表 / 开关 / 当前 Agent 三个键），保持旧版本格式。
///
/// 读取时文件优先，文件缺失或损坏就用镜像补回来并重写文件。这样即使某一侧
/// 被清掉（系统清理、升级迁移、写失败），另一侧仍能把条目恢复出来。
class ChatSkillStore {
  ChatSkillStore({
    required this._preferences,
    Future<Directory> Function()? supportDirectory,
  }) : _supportDirectory = supportDirectory ?? getApplicationSupportDirectory;

  final PreferencesStore _preferences;
  final Future<Directory> Function() _supportDirectory;

  /// 读取全部条目。
  ///
  /// 返回空结果且 [ChatKnowledgeLoadResult.readFailed] 为 false 时，才代表
  /// 两处都确实没有数据（首次启动）。
  Future<ChatKnowledgeLoadResult> load() async {
    final File? file = await _file();
    bool failed = false;

    if (file != null && await file.exists()) {
      try {
        final ChatKnowledgeRecord? parsed = decodeKnowledgeRecord(
          await file.readAsString(),
        );
        if (parsed != null) {
          log('[skills] loaded from file: ${parsed.skills.length} items');
          return ChatKnowledgeLoadResult(record: parsed);
        }
        log('[skills] file content unusable, falling back to preferences');
        failed = true;
      } catch (error) {
        log('[skills] read file failed: $error');
        failed = true;
      }
    }

    final _MirrorRead mirror = await _loadMirror();
    if (mirror.record != null) {
      log(
        '[skills] recovered ${mirror.record!.skills.length} items from mirror',
      );
      // 从镜像恢复后立刻补回主文件，下次读取就走文件。
      final ChatKnowledgeRecord recovered = mirror.record!;
      await save(recovered);
      return ChatKnowledgeLoadResult(record: recovered);
    }
    if (mirror.failed) {
      log('[skills] mirror unreadable, will not overwrite stored data');
      return const ChatKnowledgeLoadResult(readFailed: true);
    }
    if (!failed) {
      log('[skills] no stored data anywhere, will seed built-ins');
      return const ChatKnowledgeLoadResult();
    }
    return const ChatKnowledgeLoadResult(readFailed: true);
  }

  /// 写入两处；任何一侧失败都不影响另一侧，也不让调用方以为整次保存失败。
  Future<void> save(ChatKnowledgeRecord record) async {
    final String json = encodeKnowledgeRecord(record);

    final File? file = await _file();
    if (file != null) {
      try {
        final Directory parent = file.parent;
        if (!await parent.exists()) await parent.create(recursive: true);
        final File temp = File('${file.path}.tmp');
        await temp.writeAsString(json, flush: true);
        await temp.rename(file.path);
      } catch (error) {
        log('[skills] write file failed: $error');
      }
    }

    try {
      await _preferences.write<String>(
        chatSkillListKey,
        encodeChatSkills(record.skills),
      );
      await _preferences.write<bool>(chatSkillEnabledKey, record.enabled);
      await _preferences.write<String>(
        chatAgentActiveKey,
        record.activeAgentId,
      );
    } catch (error) {
      log('[skills] write mirror failed: $error');
    }
  }

  Future<_MirrorRead> _loadMirror() async {
    try {
      final String raw = await _preferences.read<String>(
        chatSkillListKey,
        defaultValue: '',
      );
      if (raw.trim().isEmpty) return const _MirrorRead();
      final List<ChatSkill> skills = decodeChatSkills(jsonDecode(raw));
      if (skills.isEmpty) return const _MirrorRead();
      return _MirrorRead(
        record: ChatKnowledgeRecord(
          skills: skills,
          enabled: await _preferences.read<bool>(
            chatSkillEnabledKey,
            defaultValue: chatSkillsEnabledByDefault,
          ),
          activeAgentId: await _preferences.read<String>(
            chatAgentActiveKey,
            defaultValue: '',
          ),
        ),
      );
    } catch (error) {
      log('[skills] read mirror failed: $error');
      return const _MirrorRead(failed: true);
    }
  }

  Future<File?> _file() async {
    try {
      // 平台调用异常时不能拖住整页：拿不到目录就直接走 preferences 镜像。
      final Directory root = await _supportDirectory().timeout(
        const Duration(seconds: 2),
      );
      return File(
        '${root.path}${Platform.pathSeparator}knowledge'
        '${Platform.pathSeparator}$chatKnowledgeFileName',
      );
    } catch (error) {
      log('[skills] support directory unavailable: $error');
      return null;
    }
  }
}

/// 序列化整份快照。
String encodeKnowledgeRecord(ChatKnowledgeRecord record) =>
    jsonEncode(<String, Object?>{
      'version': 1,
      'enabled': record.enabled,
      'activeAgentId': record.activeAgentId,
      'items': <Map<String, dynamic>>[
        for (final ChatSkill skill in record.skills) encodeChatSkill(skill),
      ],
    });

/// 解析整份快照；坏内容返回 `null`，交给镜像兜底。
///
/// 同时接受旧格式（裸数组），方便从早期版本的文件直接读上来。
ChatKnowledgeRecord? decodeKnowledgeRecord(String raw) {
  if (raw.trim().isEmpty) return null;
  final Object? decoded = jsonDecode(raw);
  if (decoded is List) {
    final List<ChatSkill> skills = decodeChatSkills(decoded);
    if (skills.isEmpty) return null;
    return ChatKnowledgeRecord(
      skills: skills,
      enabled: chatSkillsEnabledByDefault,
      activeAgentId: '',
    );
  }
  if (decoded is! Map) return null;
  final Map<String, dynamic> map = decoded.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
  final List<ChatSkill> skills = decodeChatSkills(map['items']);
  if (skills.isEmpty) return null;
  return ChatKnowledgeRecord(
    skills: skills,
    enabled: map['enabled'] as bool? ?? chatSkillsEnabledByDefault,
    activeAgentId: map['activeAgentId'] as String? ?? '',
  );
}

/// 解析整表 JSON：坏条目跳过，不让一条脏数据带走整份列表。
List<ChatSkill> decodeChatSkills(Object? decoded) {
  if (decoded is! List) return const <ChatSkill>[];
  final List<ChatSkill> skills = <ChatSkill>[];
  for (final Object? item in decoded) {
    if (item is! Map) continue;
    final Map<String, dynamic> map = item.map(
      (Object? key, Object? value) => MapEntry(key.toString(), value),
    );
    final ChatSkill? skill = decodeChatSkill(map);
    if (skill != null) skills.add(skill);
  }
  return skills;
}

/// 序列化列表（也是 preferences 镜像的格式）。
String encodeChatSkills(List<ChatSkill> skills) =>
    jsonEncode(<Map<String, dynamic>>[
      for (final ChatSkill skill in skills) encodeChatSkill(skill),
    ]);

ChatSkill? decodeChatSkill(Map<String, dynamic> json) {
  final String id = (json['id'] as String? ?? '').trim();
  final String content = json['content'] as String? ?? '';
  if (id.isEmpty || content.trim().isEmpty) return null;
  return ChatSkill(
    id: id,
    name: (json['name'] as String? ?? '').trim().isEmpty
        ? id
        : (json['name'] as String).trim(),
    content: content,
    kind: switch (json['kind']) {
      'document' => ChatSkillKind.document,
      'agent' => ChatSkillKind.agent,
      _ => ChatSkillKind.skill,
    },
    enabled: json['enabled'] as bool? ?? true,
    source: json['source'] as String? ?? '',
  );
}

Map<String, dynamic> encodeChatSkill(ChatSkill skill) => <String, dynamic>{
  'id': skill.id,
  'name': skill.name,
  'content': skill.content,
  'kind': skill.kind.name,
  'enabled': skill.enabled,
  'source': skill.source,
};

/// 镜像读取结果：空表示确实没有数据，[failed] 表示这次没读出来。
class _MirrorRead {
  const _MirrorRead({this.record, this.failed = false});

  final ChatKnowledgeRecord? record;
  final bool failed;
}
