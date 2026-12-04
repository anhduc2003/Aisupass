import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/features/susfs/data/datasources/susfs_datasource.dart';
import 'package:Aisupass/features/susfs/domain/models/susfs_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// SusFS 数据源：跟随当前命令通道执行 `su -c`。
final Provider<SusfsDataSource> susfsDatasourceProvider =
    Provider<SusfsDataSource>(
      (Ref ref) => SusfsDataSource(exec: ref.watch(channelShellExecProvider)),
    );

/// 当前 SusFS 快照。
///
/// 只读探测在进入页面时跑一次；只有用户点按钮才会执行改动类命令。
class SusfsProbe extends AsyncNotifier<SusfsStatus> {
  @override
  Future<SusfsStatus> build() => ref.watch(susfsDatasourceProvider).probe();

  /// 重新探测；页面右上角刷新与每次改动后都走这里。
  Future<void> refresh() async {
    state = const AsyncLoading<SusfsStatus>();
    try {
      state = AsyncData<SusfsStatus>(
        await ref.read(susfsDatasourceProvider).probe(),
      );
    } catch (error, stackTrace) {
      state = AsyncError<SusfsStatus>(error, stackTrace);
    }
  }

  /// 执行一条 `ksu_susfs` 子命令，然后把状态重新读一遍。
  ///
  /// 返回命令的原始输出：改没改成功以工具自己说的为准，不在这里替它判断。
  Future<String> run(String arguments) async {
    final SusfsStatus status =
        state.value ?? await ref.read(susfsProbeProvider.future);
    final String output = await ref
        .read(susfsDatasourceProvider)
        .run(binaryPath: status.binaryPath, arguments: arguments);
    await refresh();
    return output;
  }
}

/// SusFS 状态。
final AsyncNotifierProvider<SusfsProbe, SusfsStatus> susfsProbeProvider =
    AsyncNotifierProvider<SusfsProbe, SusfsStatus>(SusfsProbe.new);
