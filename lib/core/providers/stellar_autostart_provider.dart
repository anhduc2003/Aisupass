import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/core/providers/stellar_token_provider.dart';
import 'package:Aisupass/core/utils/stellar_boot_script.dart';
import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 开机自启是否已安装；`null` 表示当前读不到（没有命令通道）。
class StellarAutostartState {
  const StellarAutostartState({this.installed, this.error, this.busy = false});

  final bool? installed;
  final String? error;
  final bool busy;
}

/// 读写 `/data/adb/service.d/aisupass_stellar.sh`。
///
/// 写入本身要 root，而 root 只能经当前命令通道拿到；所以通道断开时这里只会
/// 报告「读不到」，不会假装成功。脚本装好之后，通道由开机脚本自己拉起，不再
/// 依赖无线调试。
class StellarAutostart extends Notifier<StellarAutostartState> {
  @override
  StellarAutostartState build() {
    _readInstalled();
    return const StellarAutostartState();
  }

  SuShell get _su => SuShell(exec: ref.read(channelShellExecProvider));

  Future<void> _readInstalled() async {
    try {
      final pigeon.ShellExecResult result = await _su.run(
        stellarBootCheckCommand,
        timeoutMs: 30000,
      );
      if (!ref.mounted) return;
      if (result.exitCode == -1) {
        state = const StellarAutostartState(installed: null);
        return;
      }
      state = StellarAutostartState(
        installed: result.stdout.trim().endsWith('1'),
      );
    } catch (error) {
      if (ref.mounted) {
        state = StellarAutostartState(installed: null, error: '$error');
      }
    }
  }

  Future<void> refresh() async {
    state = const StellarAutostartState(busy: true);
    await _readInstalled();
  }

  /// 写入或删除自启脚本；返回失败原因，成功返回 null。
  Future<String?> setEnabled(bool enabled) async {
    if (state.busy) return null;
    state = const StellarAutostartState(busy: true);
    final String token;
    try {
      token = await ref.read(stellarServiceTokenProvider.future);
    } catch (error) {
      state = StellarAutostartState(
        installed: state.installed,
        error: '$error',
      );
      return '$error';
    }
    final String command = enabled
        ? buildInstallCommand(buildStellarBootScript(embeddedToken: token))
        : stellarBootRemoveCommand;
    try {
      final pigeon.ShellExecResult result = await _su.run(
        command,
        timeoutMs: 60000,
      );
      if (result.exitCode == -1) {
        if (ref.mounted) {
          state = const StellarAutostartState(
            installed: null,
            error: 'channelUnavailable',
          );
        }
        return 'channelUnavailable';
      }
      if (result.exitCode != 0 || !result.stdout.contains('ok')) {
        final String detail = '${result.stdout}${result.stderr}'.trim();
        final String message = detail.isEmpty
            ? 'exit ${result.exitCode}'
            : detail;
        if (ref.mounted) {
          state = StellarAutostartState(
            installed: state.installed,
            error: message,
          );
        }
        return message;
      }
      if (ref.mounted) state = StellarAutostartState(installed: enabled);
      return null;
    } catch (error) {
      state = StellarAutostartState(
        installed: state.installed,
        error: '$error',
      );
      return '$error';
    }
  }
}

/// 开机自启状态。
final NotifierProvider<StellarAutostart, StellarAutostartState>
stellarAutostartProvider =
    NotifierProvider<StellarAutostart, StellarAutostartState>(
      StellarAutostart.new,
    );
