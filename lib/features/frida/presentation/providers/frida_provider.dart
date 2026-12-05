import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/frida/data/datasources/frida_datasource.dart';
import 'package:Aisupass/features/frida/data/datasources/frida_install_datasource.dart';
import 'package:Aisupass/features/frida/domain/models/frida_install.dart';
import 'package:Aisupass/features/frida/domain/models/frida_status.dart';
import 'package:Aisupass/features/frida/domain/models/frida_target.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 脚本草稿的存储键：退出应用再回来不用重写。
const String fridaScriptDraftKey = 'frida_script_draft';

/// Frida 数据源：跟随当前命令通道。
final Provider<FridaDataSource> fridaDatasourceProvider =
    Provider<FridaDataSource>(
      (Ref ref) => FridaDataSource(
        exec: ref.watch(channelShellExecProvider),
        execWithStdin: ref.watch(channelShellExecWithStdinProvider),
      ),
    );

/// 自动安装数据源：下载、解压都在应用内完成。
final Provider<FridaInstallDatasource> fridaInstallDatasourceProvider =
    Provider<FridaInstallDatasource>(
      (Ref ref) => FridaInstallDatasource(
        exec: ref.watch(channelShellExecProvider),
        execWithStdin: ref.watch(channelShellExecWithStdinProvider),
      ),
    );

/// 上次编辑的脚本内容，首次打开时给一段可用的模板。
final FutureProvider<String> fridaScriptDraftProvider = FutureProvider<String>(
  (Ref ref) => ref
      .watch(preferencesStoreProvider)
      .read<String>(
        fridaScriptDraftKey,
        defaultValue: fridaScriptTemplates['java']!,
      ),
);

/// Frida 环境状态与操作。
class FridaProbe extends AsyncNotifier<FridaStatus> {
  @override
  Future<FridaStatus> build() => ref.watch(fridaDatasourceProvider).probe();

  Future<void> refresh() async {
    state = const AsyncLoading<FridaStatus>();
    try {
      state = AsyncData<FridaStatus>(
        await ref.read(fridaDatasourceProvider).probe(),
      );
    } catch (error, stackTrace) {
      state = AsyncError<FridaStatus>(error, stackTrace);
    }
  }

  Future<String> start() async {
    final FridaStatus status =
        state.value ?? await ref.read(fridaDatasourceProvider).probe();
    final String output = await ref.read(fridaDatasourceProvider).start(status);
    await refresh();
    return output;
  }

  Future<String> stop() async {
    final String output = await ref.read(fridaDatasourceProvider).stop();
    await refresh();
    return output;
  }

  /// 写入脚本并注入目标；返回每一步的原始输出。
  Future<String> runScript({
    required String target,
    required String script,
    String pid = '',
  }) async {
    final FridaStatus status =
        state.value ?? await ref.read(fridaDatasourceProvider).probe();
    final FridaDataSource datasource = ref.read(fridaDatasourceProvider);
    final String written = await datasource.writeScript(script);
    // 先从真实进程表里对出 PID：名字对不上时 `-n` 会直接报 Process not
    // found，而用户要的其实是「hook 这个应用」。
    String resolvedPid = pid.trim();
    if (resolvedPid.isEmpty) {
      try {
        for (final FridaTarget item in await datasource.targets()) {
          if (item.name == target.trim() && item.pid.isNotEmpty) {
            resolvedPid = item.pid;
            break;
          }
        }
      } catch (_) {
        // 拿不到进程表就退回按名字注入，让 frida 自己报错。
      }
    }
    final String injected = await datasource.inject(
      status: status,
      target: target,
      pid: resolvedPid,
    );
    await ref
        .read(preferencesStoreProvider)
        .write<String>(fridaScriptDraftKey, script);
    return 'script: $written\n$injected';
  }

  Future<String> logs() => ref.read(fridaDatasourceProvider).logs();

  /// 当前可注入的进程列表。
  Future<List<FridaTarget>> targets() =>
      ref.read(fridaDatasourceProvider).targets();

  /// 打开目标应用，返回设备上的原文。
  Future<String> launch(String package) =>
      ref.read(fridaDatasourceProvider).launch(package);
}

/// Frida 状态。
final AsyncNotifierProvider<FridaProbe, FridaStatus> fridaProbeProvider =
    AsyncNotifierProvider<FridaProbe, FridaStatus>(FridaProbe.new);

/// 自动安装的界面状态：忙不忙、进行到哪一步、失败原因。
class FridaInstallState {
  const FridaInstallState({
    this.busy = false,
    this.event,
    this.error,
    this.result,
  });

  final bool busy;
  final FridaInstallEvent? event;
  final String? error;
  final FridaInstallResult? result;

  bool get failed => error != null;
}

/// 缺 frida-server / frida-inject 时，从官方 release 装到 /data/local/tmp。
class FridaInstaller extends Notifier<FridaInstallState> {
  @override
  FridaInstallState build() => const FridaInstallState();

  Future<FridaInstallResult?> install() async {
    if (state.busy) return null;
    state = const FridaInstallState(busy: true);
    try {
      final FridaInstallResult result = await ref
          .read(fridaInstallDatasourceProvider)
          .install(
            onEvent: (FridaInstallEvent event) {
              if (!ref.mounted) return;
              state = FridaInstallState(busy: true, event: event);
            },
          );
      if (!ref.mounted) return result;
      state = FridaInstallState(result: result);
      await ref.read(fridaProbeProvider.notifier).refresh();
      return result;
    } catch (error) {
      if (ref.mounted) state = FridaInstallState(error: '$error');
      return null;
    }
  }
}

/// 自动安装状态。
final NotifierProvider<FridaInstaller, FridaInstallState> fridaInstallProvider =
    NotifierProvider<FridaInstaller, FridaInstallState>(FridaInstaller.new);
