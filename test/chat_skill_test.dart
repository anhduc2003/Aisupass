import 'dart:convert';

import 'package:Aisupass/features/chat/data/datasources/chat_skill_store.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/domain/skill_context.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:flutter_test/flutter_test.dart';

ChatSkill _skill({
  String id = 's1',
  String name = 'Skill',
  String content = 'Nội dung kỹ năng',
  ChatSkillKind kind = ChatSkillKind.skill,
  bool enabled = true,
}) => ChatSkill(
  id: id,
  name: name,
  content: content,
  kind: kind,
  enabled: enabled,
);

void main() {
  group('buildSkillContext', () {
    test('没有任何启用项时不追加内容', () {
      expect(buildSkillContext(const <ChatSkill>[]), isEmpty);
      expect(buildSkillContext(<ChatSkill>[_skill(enabled: false)]), isEmpty);
    });

    test('启用项按名称与正文写进上下文，行为类排在文档前', () {
      final String context = buildSkillContext(<ChatSkill>[
        _skill(
          id: 'doc',
          name: 'Tài liệu A',
          content: 'Nội dung tài liệu',
          kind: ChatSkillKind.document,
        ),
        _skill(id: 'behaviour', name: 'Kỹ năng B', content: 'Nội dung kỹ năng'),
      ]);

      expect(context, contains('## Skills in use'));
      expect(context, contains('Kỹ năng B'));
      expect(context, contains('Nội dung kỹ năng'));
      expect(context, contains('Tài liệu A'));
      expect(
        context.indexOf('Kỹ năng B'),
        lessThan(context.indexOf('Tài liệu A')),
        reason: '行为类技能必须排在参考资料前',
      );
    });

    test('超出上下文上限的条目被跳过并说明', () {
      final String context = buildSkillContext(<ChatSkill>[
        _skill(id: 'big', name: 'Mục lớn', content: 'a' * 20000),
        _skill(id: 'huge', name: 'Mục khổng lồ', content: 'b' * 6000),
      ]);

      expect(context, contains('Mục lớn'));
      expect(context, isNot(contains('Mục khổng lồ')));
      expect(context, contains('not loaded because the skill context'));
    });
  });

  group('composeChatSystemPrompt', () {
    const String base = 'BASE PROMPT';

    test('总开关关闭时原样返回基础提示词', () {
      expect(
        composeChatSystemPrompt(
          basePrompt: base,
          skills: <ChatSkill>[_skill()],
          enabled: false,
        ),
        base,
      );
    });

    test('没有启用项时原样返回基础提示词', () {
      expect(
        composeChatSystemPrompt(
          basePrompt: base,
          skills: <ChatSkill>[_skill(enabled: false)],
          enabled: true,
        ),
        base,
      );
    });

    test('有启用项时把技能接在基础提示词之后', () {
      final String prompt = composeChatSystemPrompt(
        basePrompt: base,
        skills: <ChatSkill>[_skill()],
        enabled: true,
      );
      expect(prompt, startsWith(base));
      expect(prompt, contains('Nội dung kỹ năng'));
    });
  });

  group('normalizeSkillSourceUrl', () {
    test('GitHub 页面链接换成 raw 地址', () {
      expect(
        normalizeSkillSourceUrl(
          'https://github.com/acme/skills/blob/main/android/SKILL.md',
        ),
        'https://raw.githubusercontent.com/acme/skills/main/android/SKILL.md',
      );
    });

    test('raw 链接原样保留', () {
      const String raw = 'https://raw.githubusercontent.com/a/b/main/SKILL.md';
      expect(normalizeSkillSourceUrl(raw), raw);
    });

    test('非 http(s) 与无效地址返回 null', () {
      expect(normalizeSkillSourceUrl('ftp://example.com/a.md'), isNull);
      expect(normalizeSkillSourceUrl('không phải link'), isNull);
      expect(normalizeSkillSourceUrl(''), isNull);
    });

    test('从链接推断条目名', () {
      expect(
        skillNameFromUrl('https://raw.githubusercontent.com/a/b/main/SKILL.md'),
        'SKILL',
      );
    });
  });

  group('chatSkillAddFailure', () {
    test('空内容被拒绝', () {
      expect(
        chatSkillAddFailure(
          existing: const <ChatSkill>[],
          candidate: _skill(content: '   '),
        ),
        ChatSkillAddFailure.emptyContent,
      );
    });

    test('超长内容被拒绝', () {
      expect(
        chatSkillAddFailure(
          existing: const <ChatSkill>[],
          candidate: _skill(content: 'a' * (maxChatSkillChars + 1)),
        ),
        ChatSkillAddFailure.tooLarge,
      );
    });

    test('超过条数上限被拒绝', () {
      final List<ChatSkill> existing = <ChatSkill>[
        for (int index = 0; index < maxChatSkillCount; index++)
          _skill(id: 'item$index'),
      ];
      expect(
        chatSkillAddFailure(
          existing: existing,
          candidate: _skill(id: 'new'),
        ),
        ChatSkillAddFailure.tooMany,
      );
      expect(
        chatSkillAddFailure(
          existing: existing.take(maxChatSkillCount - 1).toList(),
          candidate: _skill(id: 'new'),
        ),
        isNull,
      );
    });

    test('同名同内容视为已存在', () {
      final ChatSkill item = _skill(name: 'A', content: 'B');
      expect(chatSkillAlreadyAdded(<ChatSkill>[item], item), isTrue);
    });
  });

  group('落盘与还原', () {
    test('整表 JSON 往返保持字段', () {
      final List<ChatSkill> skills = <ChatSkill>[
        _skill(id: 'a', name: 'Một', content: 'Nội dung'),
        _skill(
          id: 'b',
          name: 'Hai',
          content: 'Tài liệu',
          kind: ChatSkillKind.document,
          enabled: false,
        ),
      ];
      final List<ChatSkill> restored = decodeChatSkills(
        jsonDecode(encodeChatSkills(skills)),
      );

      expect(restored.length, 2);
      expect(restored.first.name, 'Một');
      expect(restored.last.kind, ChatSkillKind.document);
      expect(restored.last.enabled, isFalse);
    });

    test('坏条目被跳过，不影响其余条目', () {
      final List<ChatSkill> restored = decodeChatSkills(<Object?>[
        <String, Object?>{'id': 'ok', 'name': 'Tốt', 'content': 'Có nội dung'},
        <String, Object?>{'id': 'missing-content'},
        'rác',
      ]);

      expect(restored.length, 1);
      expect(restored.single.id, 'ok');
    });

    test('非数组内容按空表处理', () {
      expect(decodeChatSkills(<String, Object?>{}), isEmpty);
      expect(decodeChatSkills(null), isEmpty);
    });
  });

  group('ChatSkillsState', () {
    test('总开关关闭时没有启用项', () {
      const ChatSkillsState state = ChatSkillsState(
        skills: <ChatSkill>[],
        enabled: false,
        loaded: true,
      );
      expect(state.activeSkills, isEmpty);
      expect(state.activeChars, 0);
    });

    test('只统计启用项的字数', () {
      final ChatSkillsState state = ChatSkillsState(
        skills: <ChatSkill>[
          _skill(id: 'on', content: '12345'),
          _skill(id: 'off', content: '1234567890', enabled: false),
        ],
        loaded: true,
      );
      expect(state.activeSkills.length, 1);
      expect(state.activeChars, 5);
    });
  });
}
