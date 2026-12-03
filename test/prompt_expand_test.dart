import 'package:Aisupass/features/ai/data/models/ai_config_dto.dart';
import 'package:Aisupass/features/ai/domain/enums/ai_api_type.dart';
import 'package:Aisupass/features/ai/domain/models/ai_config.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_action_datasource.dart';
import 'package:Aisupass/features/chat/domain/models/chat_stream_event.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/domain/models/chat_turn.dart';
import 'package:Aisupass/features/chat/domain/prompt_expand.dart';
import 'package:Aisupass/features/chat/presentation/providers/prompt_expand_provider.dart';
import 'package:flutter_test/flutter_test.dart';

const PromptExpandLabels _labels = PromptExpandLabels(
  goal: 'Mục tiêu',
  context: 'Kiểm tra trước',
  steps: 'Cách làm',
  constraints: 'Ràng buộc',
  output: 'Cách trả lời',
  contextLines: <String>['đọc model', 'đọc ROOT'],
  stepLines: <String>['bước một', 'bước hai'],
  constraintLines: <String>['không đoán'],
  outputLines: <String>['kết luận trước'],
);

const AiConfig _config = AiConfig(
  id: 'c1',
  name: 'test',
  apiUrl: 'https://example.com/v1/chat/completions',
  apiKey: 'sk-test',
  modelName: 'test-model',
  maxToken: 0,
  temperature: -1,
  apiType: AiApiType.openai,
);

/// 只替换流式请求，其余保持父类行为。
class _FakeDatasource extends ChatActionDatasource {
  _FakeDatasource(this.events);

  final List<ChatStreamEvent> events;
  String lastSystemPrompt = '';

  @override
  Stream<ChatStreamEvent> streamChat({
    required AiConfigDto config,
    required List<ChatTurn> history,
    required List<ChatToolDefinition> tools,
    String systemPrompt = '',
  }) async* {
    lastSystemPrompt = systemPrompt;
    for (final ChatStreamEvent event in events) {
      yield event;
    }
  }
}

void main() {
  test('本地模板把一句话展开成五段结构', () {
    final String text = buildLocalExpandedPrompt('  tìm ROM cho máy tôi  ', _labels);

    expect(text, startsWith('Mục tiêu:\ntìm ROM cho máy tôi'));
    expect(text, contains('Kiểm tra trước:\n- đọc model\n- đọc ROOT'));
    expect(text, contains('Cách làm:\n1. bước một\n2. bước hai'));
    expect(text, contains('Ràng buộc:\n- không đoán'));
    expect(text, contains('Cách trả lời:\n- kết luận trước'));
  });

  test('没配好 AI 时走本地模板，并带上原因码', () async {
    final PromptExpander expander = PromptExpander(
      readConfig: () async => null,
      datasource: _FakeDatasource(const <ChatStreamEvent>[]),
    );

    final PromptExpandResult result = await expander.expand(
      input: 'kiểm tra máy',
      labels: _labels,
      languageName: 'tiếng Việt',
    );

    expect(result.usedModel, isFalse);
    expect(result.note, PromptExpandNotes.aiUnavailable);
    expect(result.text, contains('kiểm tra máy'));
  });

  test('模型可用时用模型改写，并剥掉代码块包装', () async {
    final _FakeDatasource datasource = _FakeDatasource(const <ChatStreamEvent>[
      ChatTextDelta('```\n'),
      ChatTextDelta('MỤC TIÊU\nđọc kernel'),
      ChatTextDelta('\n```'),
      ChatStreamFinished(),
    ]);
    final PromptExpander expander = PromptExpander(
      readConfig: () async => _config,
      datasource: datasource,
    );

    final PromptExpandResult result = await expander.expand(
      input: 'xem kernel',
      labels: _labels,
      languageName: 'tiếng Việt',
    );

    expect(result.usedModel, isTrue);
    expect(result.text, 'MỤC TIÊU\nđọc kernel');
    // 改写走的是自己的系统指令，不能把设备助手的工具规则一起发过去。
    expect(datasource.lastSystemPrompt, contains('rewrite short user requests'));
    expect(datasource.lastSystemPrompt, isNot(contains('AiSuPass')));
  });

  test('模型报错时退回本地模板，不把异常抛给界面', () async {
    final _FakeDatasource datasource = _FakeDatasource(const <ChatStreamEvent>[
      ChatStreamFailed(message: 'HTTP 401'),
    ]);
    final PromptExpander expander = PromptExpander(
      readConfig: () async => _config,
      datasource: datasource,
    );

    final PromptExpandResult result = await expander.expand(
      input: 'phân tích máy',
      labels: _labels,
      languageName: 'tiếng Việt',
    );

    expect(result.usedModel, isFalse);
    expect(result.note, PromptExpandNotes.aiFailed);
    expect(result.text, contains('phân tích máy'));
  });
}
