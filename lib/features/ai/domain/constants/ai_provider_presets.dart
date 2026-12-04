import 'package:Aisupass/features/ai/domain/models/ai_provider_preset.dart';

/// 预置的免费渠道。
///
/// 地址、协议与模型 id 均取自服务方文档（2026-12 核对）；只保留当天仍可
/// 免费调用的渠道，已经取消免费额度或下线的不再列出。

const List<AiProviderPreset> aiProviderPresets = <AiProviderPreset>[
  AiProviderPreset(
    id: 'google-ai-studio',
    name: 'Google AI Studio',
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
    defaultModel: 'gemini-3.8-flash',
    models: <String>[
      'gemini-3.8-flash',
      'gemini-3.6-flash',
      'gemini-3.5-flash-lite',
      'gemini-4-hydrogen',
    ],
    keyUrl: 'https://aistudio.google.com/apikey',
    kind: AiProviderPresetKind.freeNoCard,
    limits: '5-30 RPM',
  ),
  AiProviderPreset(
    id: 'groq',
    name: 'Groq',
    baseUrl: 'https://api.groq.com/openai/v1',
    defaultModel: 'openai/gpt-oss-20b',
    models: <String>['openai/gpt-oss-20b', 'openai/gpt-oss-120b'],
    keyUrl: 'https://console.groq.com/keys',
    kind: AiProviderPresetKind.freeNoCard,
    limits: '30 RPM · 1,000 RPD',
  ),
  AiProviderPreset(
    id: 'openrouter',
    name: 'OpenRouter',
    baseUrl: 'https://openrouter.ai/api/v1',
    defaultModel: 'google/gemma-4-31b-it:free',
    models: <String>[
      'google/gemma-4-31b-it:free',
      'google/gemma-4-26b-a4b-it:free',
      'nvidia/nemotron-3-ultra-550b-a55b:free',
      'particle-ai/particle-1:free',
    ],
    keyUrl: 'https://openrouter.ai/settings/keys',
    kind: AiProviderPresetKind.freeTier,
    limits: '20 RPM · 50 RPD',
  ),
  AiProviderPreset(
    id: 'z-ai',
    name: 'Z.AI (GLM)',
    baseUrl: 'https://api.z.ai/api/paas/v4',
    defaultModel: 'glm-4.7-flash',
    models: <String>['glm-4.7-flash'],
    keyUrl: 'https://z.ai/manage-apikey/apikey-list',
    kind: AiProviderPresetKind.freeTier,
  ),
  AiProviderPreset(
    id: 'cohere',
    name: 'Cohere',
    baseUrl: 'https://api.cohere.ai/compatibility/v1',
    defaultModel: 'command-a-03-2025',
    models: <String>[
      'command-a-03-2025',
      'command-a-reasoning-08-2025',
      'north-mini-code-1.0',
      'command-r7b-12-2024',
    ],
    keyUrl: 'https://dashboard.cohere.com/api-keys',
    kind: AiProviderPresetKind.freeTier,
    limits: '20 RPM · 1,000 / mo',
  ),
  AiProviderPreset(
    id: 'kiro-9router',
    name: 'Kiro (9router)',
    baseUrl: 'http://localhost:20128/v1',
    defaultModel: 'kr/claude-sonnet-4.5',
    models: <String>[
      'kr/claude-sonnet-4.5',
      'kr/claude-haiku-4.5',
      'kr/glm-5',
      'kr/MiniMax-M2.5',
    ],
    keyUrl: 'https://github.com/decolua/9router',
    kind: AiProviderPresetKind.selfHosted,
    isLocal: true,
  ),
];
