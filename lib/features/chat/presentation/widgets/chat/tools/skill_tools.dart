import 'dart:convert';

import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 按需加载内置技能正文；索引常驻系统提示词，正文只在真正要做这类任务时拉取。
List<ChatToolDefinition> skillTools(Ref ref) => <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'skill_read',
    description:
        'Load the full instructions of an enabled built-in skill from the '
        'Built-in skills index in the system prompt. Call it once before '
        'starting a task that matches a skill name, then follow that skill. '
        'Do not load skills you will not use.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'id': stringProperty(
          description:
              'Exact id from the Built-in skills index, e.g. '
              'builtin_token_efficiency.',
        ),
      },
      required: <String>['id'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final String id = requireString(arguments, 'id').trim();
      final ChatSkillsState? state = ref.read(chatSkillsProvider).value;
      final List<ChatSkill> skills =
          state?.knowledgeSkills ?? const <ChatSkill>[];
      ChatSkill? found;
      for (final ChatSkill skill in skills) {
        if (!skill.enabled || skill.content.trim().isEmpty) continue;
        if (skill.id == id) {
          found = skill;
          break;
        }
      }
      if (found == null) {
        final String needle = id.toLowerCase();
        for (final ChatSkill skill in skills) {
          if (!skill.enabled || skill.content.trim().isEmpty) continue;
          if (skill.name.toLowerCase() == needle ||
              skill.id.toLowerCase() == needle) {
            found = skill;
            break;
          }
        }
      }
      if (found == null) {
        return jsonEncode(<String, Object?>{
          'error': 'skillNotFound',
          'requested': id,
          'available': <Map<String, Object?>>[
            for (final ChatSkill skill in skills)
              if (skill.enabled && skill.content.trim().isNotEmpty)
                <String, Object?>{'id': skill.id, 'name': skill.name},
          ],
          'hint':
              'Use an id from the Built-in skills index. Skills are loaded '
              'only when their task actually comes up.',
        });
      }
      return jsonEncode(<String, Object?>{
        'id': found.id,
        'name': found.name,
        'content': found.content.trim(),
      });
    },
  ),
];
