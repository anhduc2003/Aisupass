import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/domain/skill_context.dart';
import 'package:Aisupass/features/chat/domain/tool_result_budget.dart';
import 'package:flutter_test/flutter_test.dart';

ChatSkill _builtin({String id = 'builtin_x', String name = 'Kỹ năng X'}) =>
    ChatSkill(
      id: id,
      name: name,
      kind: ChatSkillKind.skill,
      source: 'builtin',
      content: 'Dòng mô tả ngắn.\n\nChi tiết rất dài ${'x' * 2000}',
    );

void main() {
  group('tool result budget', () {
    test('short results are untouched', () {
      expect(limitToolResult('{"ok":true}'), '{"ok":true}');
    });

    test('long results keep the head and say what was dropped', () {
      final String result = limitToolResult('a' * 20, maxChars: 10);
      expect(result, startsWith('aaaaaaaaaa'));
      expect(result, contains('truncated'));
      expect(result, contains('dropped 10'));
      expect(result, contains('Narrow the query'));
    });
  });

  group('lazy builtin skills', () {
    test('index lists id, name and summary without the full body', () {
      final String index = buildSkillIndex(<ChatSkill>[_builtin()]);
      expect(index, contains('Built-in skills index'));
      expect(index, contains('builtin_x'));
      expect(index, contains('Kỹ năng X'));
      expect(index, contains('Dòng mô tả ngắn'));
      expect(index, isNot(contains('xxxxxxxxxx')));
    });

    test('system prompt injects index but not builtin content', () {
      final String prompt = composeChatSystemPrompt(
        basePrompt: 'BASE',
        skills: <ChatSkill>[_builtin()],
        enabled: true,
      );
      expect(prompt, contains('builtin_x'));
      expect(prompt, isNot(contains('xxxxxxxxxx')));
    });

    test('user skills and documents still load in full', () {
      const ChatSkill user = ChatSkill(
        id: 'user',
        name: 'Người dùng',
        content: 'Nội dung người dùng đầy đủ',
        kind: ChatSkillKind.skill,
      );
      final String prompt = composeChatSystemPrompt(
        basePrompt: 'BASE',
        skills: <ChatSkill>[_builtin(), user],
        enabled: true,
      );
      expect(prompt, contains('Nội dung người dùng đầy đủ'));
      expect(prompt, contains('builtin_x'));
    });

    test('index can be switched off by the skill toggle', () {
      final String prompt = composeChatSystemPrompt(
        basePrompt: 'BASE',
        skills: <ChatSkill>[_builtin()],
        enabled: false,
      );
      expect(prompt, 'BASE');
    });
  });
}
