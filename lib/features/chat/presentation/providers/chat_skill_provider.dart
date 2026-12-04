import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_remote_datasource.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_store.dart';
import 'package:Aisupass/features/chat/domain/constants/builtin_skills.dart';
import 'package:Aisupass/features/chat/domain/constants/chat_system_prompt.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/domain/skill_context.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// 技能列表与总开关。
@immutable
class ChatSkillsState {
  const ChatSkillsState({
    this.skills = const <ChatSkill>[],
    this.enabled = chatSkillsEnabledByDefault,
    this.loaded = false,
  });

  final List<ChatSkill> skills;

  /// 总开关：关掉后本次请求不附加任何技能内容。
  final bool enabled;

  /// 是否已完成首次读取，未完成前界面不展示空态。
  final bool loaded;

  /// 真正会写进系统提示词的条目。
  List<ChatSkill> get activeSkills => enabled
      ? <ChatSkill>[
          for (final ChatSkill item in skills)
            if (item.enabled) item,
        ]
      : const <ChatSkill>[];

  /// 会写进提示词的总字符数，用于界面提示上下文成本。
  int get activeChars => activeSkills.fold<int>(
    0,
    (int sum, ChatSkill item) => sum + item.content.trim().length,
  );

  ChatSkillsState copyWith({
    List<ChatSkill>? skills,
    bool? enabled,
    bool? loaded,
  }) => ChatSkillsState(
    skills: skills ?? this.skills,
    enabled: enabled ?? this.enabled,
    loaded: loaded ?? this.loaded,
  );
}

/// 技能存储。
final Provider<ChatSkillStore> chatSkillStoreProvider =
    Provider<ChatSkillStore>(
      (Ref ref) =>
          ChatSkillStore(preferences: ref.watch(preferencesStoreProvider)),
    );

/// 链接导入数据源。
final Provider<ChatSkillRemoteDatasource> chatSkillRemoteProvider =
    Provider<ChatSkillRemoteDatasource>(
      (Ref ref) => ChatSkillRemoteDatasource(),
    );

/// 技能控制器：全局共享，改动后整表落盘。
class ChatSkillsNotifier extends AsyncNotifier<ChatSkillsState> {
  @override
  Future<ChatSkillsState> build() async {
    final ChatSkillStore store = ref.watch(chatSkillStoreProvider);
    final bool enabled = await store.readEnabled();
    final List<ChatSkill>? stored = await store.load();

    // 首次启动铺好内置技能并默认启用，用户进来只需关掉不需要的。
    if (stored == null) {
      final List<ChatSkill> seeded = List<ChatSkill>.unmodifiable(
        builtinChatSkills,
      );
      await store.save(seeded);
      return ChatSkillsState(skills: seeded, enabled: enabled, loaded: true);
    }
    return ChatSkillsState(
      skills: List<ChatSkill>.unmodifiable(stored),
      enabled: enabled,
      loaded: true,
    );
  }

  ChatSkillsState get _current => state.value ?? const ChatSkillsState();

  Future<void> _commit(List<ChatSkill> skills, {bool? enabled}) async {
    state = AsyncData<ChatSkillsState>(
      _current.copyWith(
        skills: List<ChatSkill>.unmodifiable(skills),
        enabled: enabled,
        loaded: true,
      ),
    );
    final ChatSkillStore store = ref.read(chatSkillStoreProvider);
    await store.save(skills);
    if (enabled != null) await store.writeEnabled(enabled);
  }

  Future<void> setEnabled(bool value) =>
      _commit(_current.skills, enabled: value);

  Future<void> setSkillEnabled(String id, bool value) => _commit(<ChatSkill>[
    for (final ChatSkill item in _current.skills)
      item.id == id ? item.copyWith(enabled: value) : item,
  ]);

  Future<void> remove(String id) => _commit(<ChatSkill>[
    for (final ChatSkill item in _current.skills)
      if (item.id != id) item,
  ]);

  /// 返回 `null` 表示已添加，否则是失败原因。
  Future<ChatSkillAddFailure?> add(ChatSkill skill) async {
    final List<ChatSkill> current = _current.skills;
    final ChatSkillAddFailure? failure = chatSkillAddFailure(
      existing: current,
      candidate: skill,
    );
    if (failure != null) return failure;
    await _commit(<ChatSkill>[...current, skill]);
    return null;
  }

  /// 加回一条内置技能；已经存在时原样返回。
  Future<ChatSkillAddFailure?> addBuiltin(String builtinId) async {
    for (final ChatSkill item in builtinChatSkills) {
      if (item.id != builtinId) continue;
      final bool exists = _current.skills.any(
        (ChatSkill skill) => skill.id == item.id,
      );
      if (exists) return null;
      return add(item);
    }
    return null;
  }

  /// 已经加入过的内置技能 id。
  Set<String> get addedBuiltinIds => <String>{
    for (final ChatSkill item in _current.skills)
      if (item.source == 'builtin') item.id,
  };
}

/// 技能列表状态。
final AsyncNotifierProvider<ChatSkillsNotifier, ChatSkillsState>
chatSkillsProvider = AsyncNotifierProvider<ChatSkillsNotifier, ChatSkillsState>(
  ChatSkillsNotifier.new,
);

/// 本次请求下发的完整系统提示词：基础提示词 + 启用中的技能与文档。
///
/// 技能还没读出来时退回基础提示词，绝不因为技能没加载好而卡住对话。
final Provider<String> chatSystemPromptProvider = Provider<String>((Ref ref) {
  final ChatSkillsState? skills = ref.watch(chatSkillsProvider).value;
  if (skills == null) return chatSystemPrompt;
  return composeChatSystemPrompt(
    basePrompt: chatSystemPrompt,
    skills: skills.skills,
    enabled: skills.enabled,
  );
});

/// 新建条目的 id。
String newChatSkillId() => const Uuid().v4();
