import 'package:Aisupass/features/ai/domain/enums/ai_api_type.dart';
import 'package:Aisupass/features/ai/domain/models/ai_config.dart';
import 'package:Aisupass/features/chat/domain/enums/chat_notice.dart';
import 'package:Aisupass/features/chat/domain/models/chat_stream_event.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/domain/models/chat_turn.dart';
import 'package:Aisupass/features/chat/domain/repositories/chat_action_repository.dart';
import 'package:Aisupass/features/chat/presentation/controllers/chat_stream_session.dart';
import 'package:flutter_test/flutter_test.dart';

const AiConfig _config = AiConfig(
  id: 'test',
  name: 'test',
  apiUrl: 'https://example.test',
  apiKey: 'key',
  modelName: 'model',
  maxToken: 0,
  temperature: -1,
  apiType: AiApiType.openai,
);

class _ToolLoopRepository implements ChatActionRepository {
  int rounds = 0;

  @override
  Stream<ChatStreamEvent> streamChat({
    required AiConfig config,
    required List<ChatTurn> history,
    required List<ChatToolDefinition> tools,
    required String systemPrompt,
  }) async* {
    rounds += 1;
    yield ChatToolCallStarted(index: 0, callId: 'call-$rounds', name: 'noop');
    yield const ChatToolCallArgumentsDelta(index: 0, fragment: '{}');
    yield const ChatStreamFinished();
  }
}

ChatToolDefinition _noop() => ChatToolDefinition(
  name: 'noop',
  description: 'no-op',
  parameters: const <String, dynamic>{'type': 'object', 'properties': {}},
  execute: (Map<String, dynamic> arguments) async => '{}',
);

void main() {
  test('auto-continues past the budget instead of asking for a new message',
      () async {
    final _ToolLoopRepository repository = _ToolLoopRepository();
    final ChatStreamSession session = ChatStreamSession(
      sessionId: 'session',
      initialTurns: const <ChatTurn>[],
      maxToolRounds: 2,
      maxAutoContinues: 1,
    );

    await session.run(
      repository: repository,
      config: _config,
      tools: <ChatToolDefinition>[_noop()],
      systemPrompt: '',
    );

    // 一段 2 轮 + 自动续跑一段 2 轮：中途不停、也不提示用户再发消息。
    expect(repository.rounds, 4);
    expect(session.turns, hasLength(4));
    expect(
      session.turns
          .take(3)
          .every((ChatTurn turn) => turn.notice == ChatNotice.none),
      isTrue,
    );
  });

  test('stops after the auto-continue allowance and says how to continue',
      () async {
    final _ToolLoopRepository repository = _ToolLoopRepository();
    final ChatStreamSession session = ChatStreamSession(
      sessionId: 'session',
      initialTurns: const <ChatTurn>[],
      maxToolRounds: 3,
      maxAutoContinues: 2,
    );

    await session.run(
      repository: repository,
      config: _config,
      tools: <ChatToolDefinition>[_noop()],
      systemPrompt: '',
    );

    // 3 段 × 3 轮：自动续跑也用尽后才收尾。
    expect(repository.rounds, 9);
    expect(session.turns, hasLength(9));
    expect(session.turns.last.notice, ChatNotice.toolLimit);
    expect(session.turns.last.streaming, isFalse);
  });
}
