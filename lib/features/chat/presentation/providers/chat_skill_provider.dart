import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_remote_datasource.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_store.dart';
import 'package:Aisupass/features/chat/domain/constants/builtin_agents.dart';
import 'package:Aisupass/features/chat/domain/constants/builtin_skills.dart';
import 'package:Aisupass/features/chat/domain/constants/chat_system_prompt.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/domain/skill_context.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/presentation/providers/github_chat_provider.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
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
    this.activeAgentId = '',
  });

  final List<ChatSkill> skills;

  /// 总开关：关掉后本次请求不附加任何技能内容。
  final bool enabled;

  /// 是否已完成首次读取，未完成前界面不展示空态。
  final bool loaded;

  /// 当前选中的 Agent id，空串表示不启用。
  final String activeAgentId;

  /// Agent 条目：同一时间只用其中一个。
  List<ChatSkill> get agents => <ChatSkill>[
    for (final ChatSkill item in skills)
      if (item.kind == ChatSkillKind.agent) item,
  ];

  /// 技能与文档条目：受技能总开关控制。
  List<ChatSkill> get knowledgeSkills => <ChatSkill>[
    for (final ChatSkill item in skills)
      if (item.kind != ChatSkillKind.agent) item,
  ];

  /// 当前选中的 Agent；被删掉或从未选择时为 `null`。
  ChatSkill? get activeAgent {
    for (final ChatSkill item in agents) {
      if (item.id == activeAgentId) return item;
    }
    return null;
  }

  /// 真正会写进系统提示词的条目。
  List<ChatSkill> get activeSkills => enabled
      ? <ChatSkill>[
          for (final ChatSkill item in knowledgeSkills)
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
    String? activeAgentId,
  }) => ChatSkillsState(
    skills: skills ?? this.skills,
    enabled: enabled ?? this.enabled,
    loaded: loaded ?? this.loaded,
    activeAgentId: activeAgentId ?? this.activeAgentId,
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
    final ChatKnowledgeLoadResult loaded = await store.load();
    final ChatKnowledgeRecord? record = loaded.record;

    if (record != null) {
      return ChatSkillsState(
        skills: List<ChatSkill>.unmodifiable(record.skills),
        enabled: record.enabled,
        loaded: true,
        activeAgentId: record.activeAgentId,
      );
    }

    // 这次读不出来（存储未解锁、平台异常）：先用内置条目顶着，但不落盘，
    // 否则一次读取异常就会把还没读出来的旧条目覆盖掉。
    if (loaded.readFailed) {
      return ChatSkillsState(
        skills: List<ChatSkill>.unmodifiable(<ChatSkill>[
          ...builtinChatSkills,
          ...builtinChatAgents,
        ]),
        enabled: chatSkillsEnabledByDefault,
        loaded: true,
      );
    }

    // 首次启动铺好内置技能与 Agent：技能默认启用，Agent 由用户自己选，
    // 免得开箱就替用户决定了工作方式。
    final List<ChatSkill> seeded = List<ChatSkill>.unmodifiable(<ChatSkill>[
      ...builtinChatSkills,
      ...builtinChatAgents,
    ]);
    final ChatKnowledgeRecord next = ChatKnowledgeRecord(
      skills: seeded,
      enabled: chatSkillsEnabledByDefault,
      activeAgentId: '',
    );
    await store.save(next);
    return ChatSkillsState(skills: seeded, enabled: next.enabled, loaded: true);
  }

  ChatSkillsState get _current => state.value ?? const ChatSkillsState();

  /// 首次读取完成前先等它结束再改。
  ///
  /// 没读完就写会把整表覆盖成空表：内存里还没有旧条目，写下去的却会落盘。
  Future<ChatSkillsState> _loadedState() async {
    final ChatSkillsState current = _current;
    if (current.loaded) return current;
    return await future;
  }

  Future<void> _commit(
    List<ChatSkill> skills, {
    bool? enabled,
    String? activeAgentId,
  }) async {
    final ChatSkillsState base = await _loadedState();
    final ChatSkillsState next = base.copyWith(
      skills: List<ChatSkill>.unmodifiable(skills),
      enabled: enabled,
      loaded: true,
      activeAgentId: activeAgentId,
    );
    state = AsyncData<ChatSkillsState>(next);
    await ref
        .read(chatSkillStoreProvider)
        .save(
          ChatKnowledgeRecord(
            skills: next.skills,
            enabled: next.enabled,
            activeAgentId: next.activeAgentId,
          ),
        );
  }

  Future<void> setEnabled(bool value) =>
      _commit(_current.skills, enabled: value);

  Future<void> setSkillEnabled(String id, bool value) => _commit(<ChatSkill>[
    for (final ChatSkill item in _current.skills)
      item.id == id ? item.copyWith(enabled: value) : item,
  ]);

  /// 选中一个 Agent；传空串表示不启用。
  Future<void> setActiveAgent(String id) async {
    final ChatSkillsState base = await _loadedState();
    await _commit(base.skills, activeAgentId: id);
  }

  Future<void> remove(String id) async {
    final ChatSkillsState base = await _loadedState();
    // 删掉的正是当前 Agent 时一并清空选择，避免提示词里挂着已消失的角色。
    await _commit(<ChatSkill>[
      for (final ChatSkill item in base.skills)
        if (item.id != id) item,
    ], activeAgentId: base.activeAgentId == id ? '' : base.activeAgentId);
  }

  /// 返回 `null` 表示已添加，否则是失败原因。
  Future<ChatSkillAddFailure?> add(ChatSkill skill) async {
    final List<ChatSkill> current = (await _loadedState()).skills;
    final ChatSkillAddFailure? failure = chatSkillAddFailure(
      existing: current,
      candidate: skill,
    );
    if (failure != null) return failure;
    await _commit(<ChatSkill>[...current, skill]);
    return null;
  }

  /// 加回一条内置技能或 Agent；已经存在时原样返回。
  Future<ChatSkillAddFailure?> addBuiltin(String builtinId) async {
    final ChatSkillsState base = await _loadedState();
    for (final ChatSkill item in <ChatSkill>[
      ...builtinChatSkills,
      ...builtinChatAgents,
    ]) {
      if (item.id != builtinId) continue;
      final bool exists = base.skills.any(
        (ChatSkill skill) => skill.id == item.id,
      );
      if (exists) return null;
      return add(item);
    }
    return null;
  }

  /// 已经加入过的内置条目 id（技能与 Agent 合并）。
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
  final String base = skills == null
      ? chatSystemPrompt
      : composeChatSystemPrompt(
          basePrompt: chatSystemPrompt,
          skills: skills.knowledgeSkills,
          enabled: skills.enabled,
          agent: skills.activeAgent,
        );
  final StringBuffer prompt = StringBuffer(base);

  // 仓库选择必须随每次请求写进提示词：只在工具描述里写「默认仓库」，模型
  // 仍会先列一遍账号下的仓库来确认，于是选中的范围被它自己扩大了。
  final GithubChatRepo? repo = ref.watch(githubChatRepoSelectionProvider).value;
  if (repo == null) {
    prompt.write(
      '\n\n## GitHub repository\n'
      'No GitHub repository is selected. Do not call github_list_repos, do not '
      'browse GitHub and do not inspect repository files. Ask the user to pick '
      'the repo chip or give owner/name first. Listing repositories is allowed '
      'only when the user explicitly asks to see that list.\n',
    );
  } else {
    prompt.write(
      '\n\n## GitHub repository\n'
      'The user selected the repository `${repo.fullName}` (default branch '
      '`${repo.defaultBranch}`) with the repo chip in the chat composer. Work '
      'only inside this repository. Do not call github_list_repos and do not '
      'look at other repositories. Pass a different `repo` only when the user '
      'names it explicitly. Start from github_tree and read only the files the '
      'task needs.\n',
    );
  }

  // 输入栏选了 IL2CPP 目标应用时，把它写进系统提示词：用户说「app này」
  // 时模型不用猜，也不必先调工具才知道选了什么。
  final String target =
      ref.watch(il2CppTargetProvider).value ??
      ref.watch(il2CppAnalyzerProvider).lastPackage ??
      '';
  if (target.isNotEmpty) {
    prompt.write(
      '\n\n## IL2CPP target\n'
      'The user selected the Android package `$target` with the IL2CPP chip in '
      'the chat composer. Treat phrases like "this app", "ứng dụng này" or "the '
      'game" as this package. Call il2cpp_probe(package: "$target") before '
      'making any claim about its metadata, then use il2cpp_dump/search/'
      'strings/disassemble with the same package.\n',
    );
  }
  return prompt.toString();
});

/// 新建条目的 id。
String newChatSkillId() => const Uuid().v4();
