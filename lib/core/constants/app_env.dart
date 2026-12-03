import 'package:flutter_dotenv/flutter_dotenv.dart';

/// 更新接口地址，值来自随包分发的 `.env`。
///
/// 未配置或留空时返回 null，由调用方决定如何处理。
class AppEnv {
  AppEnv._();

  static String? get apiUrl {
    // `main()` 用 isOptional 加载 .env；测试或纯预览入口不会调用它，
    // 此时按「未配置」处理，而不是抛 NotInitializedError。
    if (!dotenv.isInitialized) return null;
    final String value = dotenv.env['API_URL']?.trim() ?? '';
    return value.isEmpty ? null : value;
  }
}
