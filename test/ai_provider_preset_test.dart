import 'package:Aisupass/features/ai/data/datasources/ai_model_query_datasource.dart';
import 'package:Aisupass/features/ai/domain/constants/ai_provider_presets.dart';
import 'package:Aisupass/features/ai/domain/enums/ai_api_type.dart';
import 'package:Aisupass/features/ai/domain/models/ai_provider_preset.dart';
import 'package:flutter_test/flutter_test.dart';

/// 服务方文档给出的对话地址（2026-12 核对）。
///
/// 预置渠道一旦改地址，这里必须先跟着改：这条断言就是「不许写错端点」
/// 的那道闸。
const Map<String, String> _documentedChatUrls = <String, String>{
  'google-ai-studio':
      'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions',
  'groq': 'https://api.groq.com/openai/v1/chat/completions',
  'openrouter': 'https://openrouter.ai/api/v1/chat/completions',
  'z-ai': 'https://api.z.ai/api/paas/v4/chat/completions',
  'cohere': 'https://api.cohere.ai/compatibility/v1/chat/completions',
  'kiro-9router': 'http://localhost:20128/v1/chat/completions',
};

void main() {
  test('预置渠道字段齐全、标识唯一', () {
    final Set<String> ids = <String>{};
    for (final AiProviderPreset preset in aiProviderPresets) {
      expect(ids.add(preset.id), isTrue, reason: '重复标识 ${preset.id}');
      expect(preset.name.trim(), isNotEmpty, reason: preset.id);
      expect(Uri.tryParse(preset.baseUrl)?.host, isNotEmpty, reason: preset.id);
      expect(preset.defaultModel.trim(), isNotEmpty, reason: preset.id);
      expect(preset.models, contains(preset.defaultModel), reason: preset.id);
      expect(
        preset.models.toSet().length,
        preset.models.length,
        reason: '推荐模型重复 ${preset.id}',
      );
      expect(
        Uri.tryParse(preset.keyUrl)?.scheme,
        anyOf('http', 'https'),
        reason: preset.id,
      );
      expect(preset.apiType, AiApiType.openai, reason: preset.id);
      expect(
        preset.isLocal,
        preset.kind == AiProviderPresetKind.selfHosted,
        reason: '自建网关才允许局域网地址 ${preset.id}',
      );
      if (preset.kind != AiProviderPresetKind.selfHosted) {
        expect(
          preset.baseUrl,
          startsWith('https://'),
          reason: '公网渠道必须走 https ${preset.id}',
        );
      }
    }
  });

  test('每个预置渠道的对话与模型目录地址都按服务方文档拼接', () {
    expect(
      _documentedChatUrls.length,
      aiProviderPresets.length,
      reason: '新增预置渠道要同时登记文档地址',
    );

    for (final AiProviderPreset preset in aiProviderPresets) {
      final String? expectedChatUrl = _documentedChatUrls[preset.id];
      expect(expectedChatUrl, isNotNull, reason: '未登记 ${preset.id} 的地址');
      expect(
        AiModelQueryDatasource.resolveChatUrl(preset.baseUrl, preset.apiType),
        expectedChatUrl,
        reason: preset.id,
      );
      expect(
        AiModelQueryDatasource.resolveModelsUrl(preset.baseUrl),
        expectedChatUrl!.replaceFirst('/chat/completions', '/models'),
        reason: preset.id,
      );
    }
  });
}
