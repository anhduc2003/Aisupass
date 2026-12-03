import 'dart:async';

import 'package:Aisupass/features/ai/data/models/ai_config_dto.dart';
import 'package:Aisupass/features/ai/domain/models/ai_config.dart';
import 'package:Aisupass/features/ai/presentation/providers/ai_config_query_provider.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_action_datasource.dart';
import 'package:Aisupass/features/chat/domain/enums/chat_notice.dart';
import 'package:Aisupass/features/chat/domain/enums/chat_role.dart';
import 'package:Aisupass/features/chat/domain/models/chat_stream_event.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool_call.dart';
import 'package:Aisupass/features/chat/domain/models/chat_turn.dart';
import 'package:Aisupass/features/chat/domain/models/chat_usage.dart';
import 'package:Aisupass/features/chat/domain/prompt_expand.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_action_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 扩展提示词的结果。
class PromptExpandResult {
  const PromptExpandResult({
    required this.text,
    required this.usedModel,
    this.note = '',
  });

  /// 最终要放回输入框的提示词。
  final String text;

  /// 是否由模型改写；false 表示走了本地模板。
  final bool usedModel;

  /// 走本地模板的原因：`aiUnavailable`（没配好）或 `aiFailed`（调用失败）。
  final String note;
}

/// 模型不可用时的原因码，界面据此给一句解释。
class PromptExpandNotes {
  const PromptExpandNotes._();

  static const String aiUnavailable = 'aiUnavailable';
  static const String aiFailed = 'aiFailed';
}

/// 把一句短请求扩写成结构化提示词。
///
/// 先用模型改写（更贴用户原意），模型不可用或调用失败时退回本地模板：
/// 这个按钮的承诺是「点一下就有更清楚的提示词」，不应该因为没配 AI 就什么都不给。
class PromptExpander {
  PromptExpander({required this.readConfig, required this.datasource});

  final Future<AiConfig?> Function() readConfig;
  final ChatActionDatasource datasource;

  /// 改写是一句话的活，超过这个时间就没必要让用户继续等，直接走本地模板。
  static const Duration _aiTimeout = Duration(seconds: 35);

  Future<PromptExpandResult> expand({
    required String input,
    required PromptExpandLabels labels,
    required String languageName,
  }) async {
    final String local = buildLocalExpandedPrompt(input, labels);
    if (input.trim().isEmpty) {
      return PromptExpandResult(text: local, usedModel: false);
    }

    AiConfig? config;
    try {
      config = await readConfig();
    } catch (_) {
      config = null;
    }
    if (config == null || !config.hasApiKey || !config.hasModel) {
      return PromptExpandResult(
        text: local,
        usedModel: false,
        note: PromptExpandNotes.aiUnavailable,
      );
    }

    try {
      final String rewritten = await _askModel(
        config,
        input,
        languageName,
      ).timeout(_aiTimeout);
      final String trimmed = _stripWrapper(rewritten);
      if (trimmed.isEmpty) {
        return PromptExpandResult(
          text: local,
          usedModel: false,
          note: PromptExpandNotes.aiFailed,
        );
      }
      return PromptExpandResult(text: trimmed, usedModel: true);
    } catch (_) {
      return PromptExpandResult(
        text: local,
        usedModel: false,
        note: PromptExpandNotes.aiFailed,
      );
    }
  }

  /// 走一次普通对话请求，只要文本增量。
  Future<String> _askModel(
    AiConfig config,
    String input,
    String languageName,
  ) async {
    final StringBuffer buffer = StringBuffer();
    final ChatTurn turn = ChatTurn(
      id: 'prompt-expand',
      role: ChatRole.user,
      text: input,
      reasoning: '',
      toolCalls: const <ChatToolCall>[],
      streaming: false,
      error: '',
      notice: ChatNotice.none,
      createdAt: DateTime.now(),
      duration: Duration.zero,
      usage: ChatUsage.empty,
    );

    await for (final ChatStreamEvent event in datasource.streamChat(
      config: AiConfigDto.fromEntity(config),
      history: <ChatTurn>[turn],
      tools: const <ChatToolDefinition>[],
      systemPrompt: promptExpandSystemInstruction(languageName),
    )) {
      switch (event) {
        case ChatTextDelta(:final String text):
          buffer.write(text);
        case ChatStreamFailed(:final String message):
          throw StateError(message);
        default:
          break;
      }
    }
    return buffer.toString();
  }

  /// 模型偶尔会把整段提示词包进 ``` 代码块里，或者加一句「这是改写后的提示词：」。
  /// 用户要的是能直接用的正文，这两层包装必须剥掉。
  String _stripWrapper(String raw) {
    String text = raw.trim();
    final RegExp fence = RegExp(r'^```[^\n]*\n([\s\S]*?)\n?```$');
    final RegExpMatch? fenced = fence.firstMatch(text);
    if (fenced != null) text = fenced.group(1)!.trim();

    for (final String prefix in const <String>[
      'Đây là prompt đã mở rộng:',
      'Dưới đây là prompt đã mở rộng:',
      '这是扩写后的提示词：',
      'Here is the rewritten prompt:',
    ]) {
      if (text.startsWith(prefix)) text = text.substring(prefix.length).trim();
    }
    return text;
  }
}

/// 扩展提示词的服务实例。
final Provider<PromptExpander> promptExpanderProvider =
    Provider<PromptExpander>((ref) {
      return PromptExpander(
        readConfig: () async {
          final AiConfigState state = await ref.read(aiConfigProvider.future);
          return state.current;
        },
        datasource: ref.watch(chatActionDatasourceProvider),
      );
    });
