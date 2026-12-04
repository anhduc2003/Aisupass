import 'package:Aisupass/features/ai/data/datasources/ai_model_query_datasource.dart';
import 'package:Aisupass/features/ai/domain/enums/ai_api_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveChatUrl', () {
    test('缺少版本段时补 /v1 与端点', () {
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://example.com',
          AiApiType.openai,
        ),
        'https://example.com/v1/chat/completions',
      );
    });

    test('地址已带 /v1 时不再重复', () {
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://api.groq.com/openai/v1',
          AiApiType.openai,
        ),
        'https://api.groq.com/openai/v1/chat/completions',
      );
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://openrouter.ai/api/v1',
          AiApiType.openai,
        ),
        'https://openrouter.ai/api/v1/chat/completions',
      );
    });

    test('地址里已有版本段时不再补 /v1', () {
      // Gemini 的 OpenAI 兼容前缀与 Z.AI 的 v4 前缀都不以 /v1 结尾，
      // 旧写法会拼出 /v1beta/openai/v1/chat/completions 这类 404 地址。
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://generativelanguage.googleapis.com/v1beta/openai',
          AiApiType.openai,
        ),
        'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions',
      );
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://api.z.ai/api/paas/v4',
          AiApiType.openai,
        ),
        'https://api.z.ai/api/paas/v4/chat/completions',
      );
    });

    test('末尾斜杠与已写死的端点会被规范化', () {
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://example.com/v1/chat/completions/',
          AiApiType.openai,
        ),
        'https://example.com/v1/chat/completions',
      );
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          '  https://example.com/  ',
          AiApiType.openai,
        ),
        'https://example.com/v1/chat/completions',
      );
    });

    test('端点按协议区分', () {
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://api.openai.com/v1',
          AiApiType.openaiResponses,
        ),
        'https://api.openai.com/v1/responses',
      );
      expect(
        AiModelQueryDatasource.resolveChatUrl(
          'https://api.anthropic.com/v1',
          AiApiType.anthropic,
        ),
        'https://api.anthropic.com/v1/messages',
      );
    });

    test('空地址返回空串', () {
      expect(
        AiModelQueryDatasource.resolveChatUrl('   ', AiApiType.openai),
        isEmpty,
      );
    });
  });

  group('resolveModelsUrl', () {
    test('缺少版本段时补 /v1 与 /models', () {
      expect(
        AiModelQueryDatasource.resolveModelsUrl('https://example.com'),
        'https://example.com/v1/models',
      );
    });

    test('已有版本段时直接接 /models', () {
      expect(
        AiModelQueryDatasource.resolveModelsUrl(
          'https://generativelanguage.googleapis.com/v1beta/openai',
        ),
        'https://generativelanguage.googleapis.com/v1beta/openai/models',
      );
      expect(
        AiModelQueryDatasource.resolveModelsUrl('http://localhost:20128/v1'),
        'http://localhost:20128/v1/models',
      );
    });

    test('已经写到 /models 的地址原样返回', () {
      expect(
        AiModelQueryDatasource.resolveModelsUrl(
          'https://example.com/v1/models',
        ),
        'https://example.com/v1/models',
      );
    });
  });
}
