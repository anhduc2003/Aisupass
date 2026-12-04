/// 技能条目的类型。
enum ChatSkillKind {
  /// 行为约定：注入系统提示词，约束模型怎么做事。
  skill,

  /// 参考资料：用户导入的 Markdown，作为事实来源。
  document,

  /// Agent：一整段对话的工作协议，同一时间只启用一个，不随技能总开关下发。
  agent,
}

/// 单条技能 / 文档的内容上限。
///
/// 整本书塞进系统提示词只会挤掉对话本身，因此超过这个长度直接拒绝，
/// 由用户自己先精简。
const int maxChatSkillChars = 48000;

/// 技能 / 文档的条数上限。
const int maxChatSkillCount = 24;

/// 技能上下文的默认开关：首次启动即生效，用户可随时关掉。
const bool chatSkillsEnabledByDefault = true;

/// 添加失败的三种原因；`null` 表示可以添加。
enum ChatSkillAddFailure { emptyContent, tooLarge, tooMany }

/// 一条技能或参考文档。
///
/// 纯值对象：存储由 `ChatSkillStore` 负责，注入逻辑在 `skill_context.dart`。
class ChatSkill {
  const ChatSkill({
    required this.id,
    required this.name,
    required this.content,
    required this.kind,
    this.enabled = true,
    this.source = '',
  });

  /// 稳定标识，内置条目用固定值，导入条目用 uuid。
  final String id;

  /// 界面展示名，也会作为小标题写进系统提示词。
  final String name;

  /// Markdown 正文。
  final String content;

  final ChatSkillKind kind;

  /// 是否参与注入。
  final bool enabled;

  /// 来源说明：`builtin`、导入的文件名或链接，仅用于界面展示。
  final String source;

  bool get isDocument => kind == ChatSkillKind.document;

  ChatSkill copyWith({
    String? name,
    String? content,
    ChatSkillKind? kind,
    bool? enabled,
    String? source,
  }) => ChatSkill(
    id: id,
    name: name ?? this.name,
    content: content ?? this.content,
    kind: kind ?? this.kind,
    enabled: enabled ?? this.enabled,
    source: source ?? this.source,
  );
}

/// 判断一条候选内容能否加入现有列表。
ChatSkillAddFailure? chatSkillAddFailure({
  required List<ChatSkill> existing,
  required ChatSkill candidate,
}) {
  if (candidate.content.trim().isEmpty) return ChatSkillAddFailure.emptyContent;
  if (candidate.content.length > maxChatSkillChars) {
    return ChatSkillAddFailure.tooLarge;
  }
  if (existing.length >= maxChatSkillCount) return ChatSkillAddFailure.tooMany;
  return null;
}

/// 是否已经加入过同名同内容的条目，避免重复导入。
bool chatSkillAlreadyAdded(List<ChatSkill> existing, ChatSkill candidate) {
  final String content = candidate.content.trim();
  return existing.any(
    (ChatSkill item) =>
        item.name == candidate.name && item.content.trim() == content,
  );
}
