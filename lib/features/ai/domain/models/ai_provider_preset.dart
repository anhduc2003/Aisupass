import 'package:Aisupass/features/ai/domain/enums/ai_api_type.dart';

/// 预置渠道的免费类型，决定编辑页上的徽标与说明。
enum AiProviderPresetKind {
  /// 免费额度，且不需要信用卡。
  freeNoCard,

  /// 有免费额度，但带速率或调用次数限制。
  freeTier,

  /// 网关跑在用户自己的设备上，需要先自建。
  selfHosted,
}

/// 一条预置渠道。
///
/// 只保存服务方公开的地址、协议与官方模型 id：界面按这些值一次性填好新建
/// 配置，用户只需要补 API Key。免费额度由服务方随时调整，因此额度只按厂商
/// 写法提示，不做承诺。
class AiProviderPreset {
  const AiProviderPreset({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.defaultModel,
    required this.models,
    required this.keyUrl,
    required this.kind,
    this.apiType = AiApiType.openai,
    this.limits = '',
    this.isLocal = false,
  });

  /// 稳定标识，用于界面选中态与测试。
  final String id;

  /// 渠道名，属于产品专有名词，不做翻译。
  final String name;

  /// 服务方的接口前缀，[apiType] 决定在其后补全的端点。
  final String baseUrl;

  /// 对话协议。
  final AiApiType apiType;

  /// 默认选中的模型 id。
  final String defaultModel;

  /// 推荐模型列表：拉不到服务方模型目录时也能直接保存。
  final List<String> models;

  /// 获取 API Key 的页面。
  final String keyUrl;

  /// 免费类型。
  final AiProviderPresetKind kind;

  /// 服务方公布的额度写法，例如 `30 RPM · 1,000 RPD`。
  final String limits;

  /// 地址指向用户自己的设备，手机端需要替换成局域网地址。
  final bool isLocal;
}
