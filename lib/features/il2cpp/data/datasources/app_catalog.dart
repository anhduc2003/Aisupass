import 'package:flutter/services.dart';

/// 一个已安装应用：包名、显示名和版本号。
class InstalledApp {
  const InstalledApp({
    required this.package,
    required this.label,
    this.versionName = '',
  });

  final String package;
  final String label;
  final String versionName;
}

/// 通过原生 PackageManager 读取已安装应用与图标。
///
/// 图标按需读取并缓存；桌面/测试环境没有这个通道时返回空列表，调用方
/// 会退回 `pm list packages` 的包名列表。
class AppCatalog {
  static const MethodChannel _channel = MethodChannel('aisupass/app_catalog');
  static final Map<String, Uint8List?> _iconCache = <String, Uint8List?>{};

  Future<List<InstalledApp>> listApps() async {
    try {
      final List<Object?>? raw = await _channel.invokeMethod<List<Object?>>(
        'listApps',
      );
      if (raw == null) return const <InstalledApp>[];
      return <InstalledApp>[
            for (final Object? item in raw)
              if (item is Map)
                InstalledApp(
                  package: '${item['package'] ?? ''}',
                  label: '${item['label'] ?? item['package'] ?? ''}',
                  versionName: '${item['versionName'] ?? ''}',
                ),
          ]
          .where((InstalledApp app) => app.package.isNotEmpty)
          .toList(growable: false);
    } on MissingPluginException {
      return const <InstalledApp>[];
    } on PlatformException {
      return const <InstalledApp>[];
    }
  }

  Future<Uint8List?> icon(String package) async {
    if (_iconCache.containsKey(package)) return _iconCache[package];
    try {
      final Uint8List? bytes = await _channel.invokeMethod<Uint8List>(
        'icon',
        <String, Object?>{'package': package},
      );
      _iconCache[package] = bytes;
      return bytes;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
