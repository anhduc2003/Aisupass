import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/il2cpp/data/il2cpp_analyzer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 目标应用在偏好设置里的键。
const String il2CppTargetKey = 'il2cpp.package';

/// 设备侧 IL2CPP 分析入口：跟随当前命令通道（ADB / Stellar / su 兜底）。
final Provider<Il2CppAnalyzer> il2CppAnalyzerProvider =
    Provider<Il2CppAnalyzer>(
      (Ref ref) => Il2CppAnalyzer(
        files: DeviceFileDatasource(exec: ref.watch(channelShellExecProvider)),
        exec: ref.watch(channelShellExecProvider),
      ),
    );

/// 当前目标应用；在页面或对话里选中后持久化。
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
    }
  }
}

final AsyncNotifierProvider<Il2CppTarget, String> il2CppTargetProvider =
    AsyncNotifierProvider<Il2CppTarget, String>(Il2CppTarget.new);

/// 已安装第三方应用列表（页面选择器用）。
final FutureProvider<List<Map<String, Object?>>> il2CppAppsProvider =
    FutureProvider<List<Map<String, Object?>>>((Ref ref) async {
      final Map<String, Object?> result = await ref
          .read(il2CppAnalyzerProvider)
          .listApps();
      return (result['apps'] as List<Object?>? ?? const <Object?>[])
          .cast<Map<String, Object?>>();
    });

/// 当前包的探测结果；页面刷新时 invalidate。
final il2CppProbeProvider = FutureProvider.family<Map<String, Object?>, String>(
  (Ref ref, String package) => ref.watch(il2CppAnalyzerProvider).probe(package),
);
