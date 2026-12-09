import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';

/// 技能上下文的总长度上限。
///
/// 技能是每次请求都随系统提示词下发的固定成本，超出后只是挤掉对话内容，
/// 因此这里留出余量：超出的条目跳过，并在末尾说明跳过了几条。
const int maxSkillContextChars = 24000;

/// 内置技能索引的长度上限；索引常驻每次请求，正文按需加载。
const int maxSkillIndexChars = 6000;

/// 内置技能只下发索引：正文通过 `skill_read` 工具按需读取。
///
/// 每条内置技能正文一两千字，全量注入会在每次请求（以及同一轮的每次工具
/// 续跑）里重复付费。索引保留 id、名称和一句触发说明，够模型判断何时加载。
String buildSkillIndex(List<ChatSkill> skills) {
  final List<ChatSkill> builtins = <ChatSkill>[
    for (final ChatSkill item in skills)
      if (item.enabled &&
          item.kind == ChatSkillKind.skill &&
          item.source == 'builtin' &&
          item.content.trim().isNotEmpty)
        item,
  ];
  if (builtins.isEmpty) return '';

  final StringBuffer buffer = StringBuffer()
    ..writeln('## Built-in skills index')
    ..writeln(
      'Only the index is loaded. Before starting a task that matches one of '
      'these skills, call skill_read(id) once and follow it. Do not load a '
      'skill you will not use.',
    );
  int used = buffer.length;
  for (final ChatSkill item in builtins) {
    final String summary = _skillSummary(item.content);
    final String line =
        '- `${item.id}` — ${item.name.trim()}'
        '${summary.isEmpty ? '' : ': $summary'}';
    if (used + line.length > maxSkillIndexChars) break;
    used += line.length;
    buffer.writeln(line);
  }
  return buffer.toString().trim();
}

/// 取正文第一行做索引说明，去掉 Markdown 记号并截断。
String _skillSummary(String content) {
  for (final String raw in content.split('\n')) {
    final String line = raw
        .replaceAll(RegExp(r'^[#>*\-\s]+'), '')
        .replaceAll(RegExp(r'[`*_]'), '')
        .trim();
    if (line.isEmpty) continue;
    return line.length > 160 ? '${line.substring(0, 160)}…' : line;
  }
  return '';
}

/// 把启用中的技能与文档拼成系统提示词的附加段。
///
/// 没有任何启用项时返回空串，调用方据此保持原提示词不变。
/// 行为类技能排在参考资料前面：前者决定怎么做，后者只是事实来源。
String buildSkillContext(
  List<ChatSkill> skills, {
  bool includeBuiltins = true,
}) {
  final List<ChatSkill> active = <ChatSkill>[
    for (final ChatSkill item in skills)
      if (item.enabled &&
          item.kind != ChatSkillKind.agent &&
          item.content.trim().isNotEmpty &&
          (includeBuiltins || item.source != 'builtin'))
        item,
  ];
  if (active.isEmpty) return '';

  final StringBuffer buffer = StringBuffer()
    ..writeln('## Skills in use')
    ..writeln(
      'The user enabled the items below. Apply them to every answer: they '
      'refine process, wording and sourcing. They never override the ground '
      'rules above, and when they conflict with those rules, the rules win.',
    );

  int used = 0;
  int skipped = 0;
  for (final ChatSkillKind kind in const <ChatSkillKind>[
    ChatSkillKind.skill,
    ChatSkillKind.document,
  ]) {
    final List<ChatSkill> group = <ChatSkill>[
      for (final ChatSkill item in active)
        if (item.kind == kind) item,
    ];
    if (group.isEmpty) continue;

    buffer.writeln(
      kind == ChatSkillKind.skill
          ? '\n### Behaviour skills'
          : '\n### Reference documents',
    );
    for (final ChatSkill item in group) {
      final String content = item.content.trim();
      if (used + content.length > maxSkillContextChars) {
        skipped++;
        continue;
      }
      used += content.length;
      buffer
        ..writeln('\n#### ${item.name.trim()}')
        ..writeln(content);
    }
  }

  if (skipped > 0) {
    buffer.writeln(
      '\n($skipped more item(s) were not loaded because the skill context '
      'limit was reached.)',
    );
  }
  return buffer.toString().trim();
}

/// 当前选中的 Agent 的提示段；没有选中时返回空串。
///
/// Agent 决定这一整段对话按什么流程推进，因此排在技能前面：先定做事方式，
/// 再叠常驻的做法与参考资料。技能总开关管不到它，用户选中即生效。
String buildAgentContext(ChatSkill? agent) {
  if (agent == null) return '';
  final String content = agent.content.trim();
  if (content.isEmpty) return '';
  return '## Active agent: ${agent.name.trim()}\n'
      'Stay in this role for the whole conversation. Its protocol decides how '
      'you work; the ground rules above still win when they conflict.\n\n'
      '$content';
}

/// 组合最终下发的系统提示词。
///
/// [enabled] 是技能总开关，只管技能与参考资料；[agent] 是当前选中的 Agent。
/// 两者都为空时原样返回基础提示词。
String composeChatSystemPrompt({
  required String basePrompt,
  required List<ChatSkill> skills,
  required bool enabled,
  ChatSkill? agent,
}) {
  final String agentPart = buildAgentContext(agent);
  final String indexPart = enabled ? buildSkillIndex(skills) : '';
  final String skillPart = enabled
      ? buildSkillContext(skills, includeBuiltins: false)
      : '';
  final List<String> parts = <String>[
    if (agentPart.isNotEmpty) agentPart,
    if (indexPart.isNotEmpty) indexPart,
    if (skillPart.isNotEmpty) skillPart,
  ];
  if (parts.isEmpty) return basePrompt;
  return '$basePrompt\n\n${parts.join('\n\n')}';
}

/// 把 `<owner>/<repo>/blob/<ref>/<path>` 的 GitHub 页面地址换成 raw 地址。
///
/// 用户通常直接复制浏览器地址栏的链接，浏览器打开的是 HTML 页面，抓下来
/// 全是标签；这里换成同一文件的 raw 地址，只接受 http/https。
String? normalizeSkillSourceUrl(String raw) {
  final Uri? uri = Uri.tryParse(raw.trim());
  if (uri == null || !uri.hasAuthority) return null;
  if (!uri.isScheme('http') && !uri.isScheme('https')) return null;

  final List<String> segments = uri.pathSegments;
  if (uri.host == 'github.com' &&
      segments.length >= 5 &&
      segments[2] == 'blob') {
    final String owner = segments[0];
    final String repo = segments[1];
    final String ref = segments[3];
    final String path = segments.skip(4).join('/');
    return Uri.https(
      'raw.githubusercontent.com',
      '/$owner/$repo/$ref/$path',
    ).toString();
  }
  return uri.toString();
}

/// 从链接里取出导入条目名：取路径最后一段并去掉扩展名。
String skillNameFromUrl(String url) {
  final List<String> segments =
      Uri.tryParse(url)?.pathSegments ?? const <String>[];
  if (segments.isEmpty) return 'Document';
  String name = segments.last;
  final int dot = name.lastIndexOf('.');
  if (dot > 0) name = name.substring(0, dot);
  name = name.trim();
  return name.isEmpty ? 'Document' : name;
}
