import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/domain/skill_context.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const ChatSkill _agent = ChatSkill(
  id: 'agent_test',
  name: 'Agent thử',
  kind: ChatSkillKind.agent,
  content: 'Bước một: thu dữ kiện. Bước hai: kết luận.',
);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('buildAgentContext', () {
    test('没有选中 Agent 时返回空串', () {
      expect(buildAgentContext(null), isEmpty);
    });

    test('选中后写入角色名与流程正文', () {
      final String context = buildAgentContext(_agent);
      expect(context, contains('## Active agent: Agent thử'));
      expect(context, contains('Bước một: thu dữ kiện'));
      expect(context, contains('ground rules above still win'));
    });
  });

  group('composeChatSystemPrompt 与 Agent', () {
    const String base = 'BASE PROMPT';

    test('Agent 排在技能之前，技能总开关不影响 Agent', () {
      final String prompt = composeChatSystemPrompt(
        basePrompt: base,
        skills: const <ChatSkill>[
          ChatSkill(
            id: 'skill_test',
            name: 'Kỹ năng thử',
            kind: ChatSkillKind.skill,
            content: 'Nội dung kỹ năng',
          ),
        ],
        enabled: false,
        agent: _agent,
      );

      expect(prompt, startsWith(base));
      expect(prompt, contains('## Active agent: Agent thử'));
      expect(prompt, isNot(contains('Nội dung kỹ năng')));
    });

    test('Agent 与技能同时存在时顺序为 Agent 在前', () {
      final String prompt = composeChatSystemPrompt(
        basePrompt: base,
        skills: const <ChatSkill>[
          ChatSkill(
            id: 'skill_test',
            name: 'Kỹ năng thử',
            kind: ChatSkillKind.skill,
            content: 'Nội dung kỹ năng',
          ),
        ],
        enabled: true,
        agent: _agent,
      );

      expect(
        prompt.indexOf('Active agent'),
        lessThan(prompt.indexOf('Kỹ năng thử')),
      );
    });
  });

  group('Agent 状态与注入', () {
    test('首次启动带 4 个内置 Agent，且默认不启用', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final ChatSkillsState state = await container.read(
        chatSkillsProvider.future,
      );

      expect(state.agents.length, 4);
      expect(state.activeAgent, isNull);
      expect(
        state.knowledgeSkills.length,
        state.skills.length - state.agents.length,
        reason: '技能列表不应混入 Agent',
      );
      expect(
        container.read(chatSystemPromptProvider),
        isNot(contains('Active agent')),
      );
    });

    test('选中 Agent 后系统提示词带上它的流程', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(chatSkillsProvider.future);

      await container.read(chatSkillsProvider.notifier).setActiveAgent(
        'agent_react',
      );

      final String prompt = container.read(chatSystemPromptProvider);
      expect(prompt, contains('## Active agent: Agent ReAct'));
      expect(prompt, contains('vòng lặp ReAct'));
    });

    test('删除正在使用的 Agent 会清空选择', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(chatSkillsProvider.future);

      await container.read(chatSkillsProvider.notifier).setActiveAgent(
        'agent_react',
      );
      await container.read(chatSkillsProvider.notifier).remove('agent_react');

      expect(
        container.read(chatSkillsProvider).value!.activeAgentId,
        isEmpty,
      );
      expect(
        container.read(chatSystemPromptProvider),
        isNot(contains('Active agent')),
      );
    });
  });
}
