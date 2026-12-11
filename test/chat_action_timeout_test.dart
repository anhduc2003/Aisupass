import 'dart:typed_data';

import 'package:Aisupass/features/ai/data/models/ai_config_dto.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_action_datasource.dart';
import 'package:Aisupass/features/chat/domain/models/chat_stream_event.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/domain/models/chat_turn.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const AiConfigDto _config = AiConfigDto(
  apiUrl: 'https://example.com/v1/chat/completions',
  apiKey: 'sk-test',
  modelName: 'test-model',
);

/// 前 [failures] 次请求在连接阶段直接失败，模拟连不上 API。
class _ConnectTimeoutAdapter implements HttpClientAdapter {
  _ConnectTimeoutAdapter({this.failures = 1});

  final int failures;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (calls <= failures) {
      throw DioException.connectionTimeout(
        timeout: options.connectTimeout ?? Duration.zero,
        requestOptions: options,
      );
    }
    return ResponseBody.fromString(
      '{"choices":[{"message":{"content":"hi"}}]}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<List<ChatStreamEvent>> _run(int failures, _ConnectTimeoutAdapter adapter) {
  final Dio dio = Dio(BaseOptions(connectTimeout: kChatConnectTimeout));
  dio.httpClientAdapter = adapter;
  return ChatActionDatasource(dio: dio)
      .streamChat(
        config: _config,
        history: const <ChatTurn>[],
        tools: const <ChatToolDefinition>[],
      )
      .toList();
}

void main() {
  test('connect timeout is generous enough for slow mobile links', () {
    expect(kChatConnectTimeout.inSeconds, greaterThanOrEqualTo(60));
    expect(kChatSendTimeout.inSeconds, greaterThanOrEqualTo(60));
  });

  test('a failed connect is retried once before the turn fails', () async {
    final _ConnectTimeoutAdapter adapter = _ConnectTimeoutAdapter(failures: 1);
    final List<ChatStreamEvent> events = await _run(1, adapter);

    expect(adapter.calls, 2, reason: 'one retry after a connect timeout');
    expect(
      events.whereType<ChatTextDelta>().map((ChatTextDelta e) => e.text),
      contains('hi'),
    );
    expect(events.whereType<ChatStreamFailed>(), isEmpty);
  });

  test('two failed connects end the turn with a readable message', () async {
    final _ConnectTimeoutAdapter adapter = _ConnectTimeoutAdapter(failures: 2);
    final List<ChatStreamEvent> events = await _run(2, adapter);

    expect(adapter.calls, 2);
    final ChatStreamFailed failed = events.whereType<ChatStreamFailed>().single;
    expect(failed.message, contains('Không kết nối được tới API'));
    expect(failed.message, contains('60s'));
    expect(failed.message, isNot(contains('took longer than')));
    expect(failed.rawBody, contains('took longer than'));
  });
}
