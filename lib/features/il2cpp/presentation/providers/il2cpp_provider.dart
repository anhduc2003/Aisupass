import 'dart:typed_data';

import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/app_catalog.dart';
import 'package:Aisupass/features/il2cpp/data/il2cpp_analyzer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 目标应用在偏好设置里的键。
const String il2CppTargetKey = 'il2cpp.package';

/// 原生应用目录（PackageManager）。
final Provider<AppCatalog> appCatalogProvider = Provider<AppCatalog>(
  (Ref ref) => AppCatalog(),
);

/// 已安装第三方应用（带显示名），选择器与聊天 chip 共用。
final FutureProvider<List<InstalledApp>> installedAppsProvider =
    FutureProvider<List<InstalledApp>>(
      (Ref ref) => ref.watch(appCatalogProvider).listApps(),
    );

/// 应用图标（PNG）；失败时为 null，界面显示默认图标。
final appIconProvider = FutureProvider.family<Uint8List?, String>(
  (Ref ref, String package) => ref.watch(appCatalogProvider).icon(package),
);

/// 设备侧 IL2CPP 分析入口：跟随当前命令通道（ADB / Stellar / su 兜底）。
final Provider<Il2CppAnalyzer> il2CppAnalyzerProvider =
    Provider<Il2CppAnalyzer>(
      (Ref ref) => Il2CppAnalyzer(
        files: DeviceFileDatasource(exec: ref.watch(channelShellExecProvider)),
        exec: ref.watch(channelShellExecProvider),
        catalog: ref.watch(appCatalogProvider),
      ),
    );

/// 当前目标应用；在页面或聊天里选中后持久化。
class Il2CppTarget extends AsyncNotifier<String> {
  @override
  Future<String> build() async {
    final String saved = await ref
        .watch(preferencesStoreProvider)
        .read<String>(il2CppTargetKey, defaultValue: '');
    if (saved.isNotEmpty) {
      ref.read(il2CppAnalyzerProvider).selectPackage(saved);
    }
    return saved;
  }

  Future<void> select(String package) async {
    final String value = package.trim();
    await ref
        .read(preferencesStoreProvider)
        .write<String>(il2CppTargetKey, value);
    state = AsyncData<String>(value);
    if (value.isNotEmpty) {
      ref.read(il2CppAnalyzerProvider).selectPackage(value);
    } else {
      // 取消选择后连 analyzer 的默认包一起清掉，否则系统提示词和工具
      // 仍会把上一次的 app 当成「当前应用」。
      ref.read(il2CppAnalyzerProvider).clearPackage();
    }
  }
}

final AsyncNotifierProvider<Il2CppTarget, String> il2CppTargetProvider =
    AsyncNotifierProvider<Il2CppTarget, String>(Il2CppTarget.new);

/// 选择器/聊天 chip 用的应用条目：优先原生目录，退回 pm 列表。
class Il2CppAppChoice {
  const Il2CppAppChoice({
    required this.package,
    required this.label,
    this.hasIcon = false,
  });

  final String package;
  final String label;
  final bool hasIcon;
}

final FutureProvider<List<Il2CppAppChoice>> il2CppAppChoicesProvider =
    FutureProvider<List<Il2CppAppChoice>>((Ref ref) async {
      final List<InstalledApp> catalog = await ref.watch(
        installedAppsProvider.future,
      );
      if (catalog.isNotEmpty) {
        return <Il2CppAppChoice>[
          for (final InstalledApp app in catalog)
            Il2CppAppChoice(
              package: app.package,
              label: app.label,
              hasIcon: true,
            ),
        ];
      }
      final Map<String, Object?> fallback = await ref
          .watch(il2CppAnalyzerProvider)
          .listApps(limit: 300);
      return <Il2CppAppChoice>[
        for (final Object? item
            in fallback['apps'] as List<Object?>? ?? const <Object?>[])
          if (item is Map<String, Object?>)
            Il2CppAppChoice(
              package: '${item['package']}',
              label: '${item['label'] ?? item['package']}',
            ),
      ];
    });

/// 当前包的探测结果；页面刷新时 invalidate。
final il2CppProbeProvider = FutureProvider.family<Map<String, Object?>, String>(
  (Ref ref, String package) => ref.watch(il2CppAnalyzerProvider).probe(package),
);
