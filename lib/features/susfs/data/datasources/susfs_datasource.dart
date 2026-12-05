import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/susfs/domain/models/susfs_status.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;

/// 探测脚本：找工具、读内核版本、抓 `show` 与 usage 原文。
///
/// 只读不写：任何改动都在用户点按钮后单独执行，避免刷新页面就改了内核状态。
const String susfsProbeScript = r'''
K=''
for p in /data/adb/ksu/bin/ksu_susfs /data/adb/modules/ksu_susfs/bin/ksu_susfs /data/adb/modules/*/bin/ksu_susfs; do
  if [ -x "$p" ]; then K="$p"; break; fi
done
if [ -z "$K" ]; then
  C=$(command -v ksu_susfs 2>/dev/null)
  if [ -n "$C" ]; then K="$C"; fi
fi
echo "::bin=$K"
if [ -d /sys/kernel/susfs ]; then echo "::sysfs=1"; else echo "::sysfs=0"; fi
V=$(cat /sys/kernel/susfs/version 2>/dev/null)
if [ -n "$V" ]; then echo "::ver=$V"; fi
if [ -n "$K" ]; then
  echo "::show"
  "$K" show 2>&1
  echo "::status"
  "$K" show version 2>&1
  "$K" show enabled_features 2>&1
  echo "::usage"
  "$K" 2>&1
fi
''';

/// SusFS 数据源：以 root 身份探测与执行 `ksu_susfs`。
///
/// 命令通道由调用方注入（ADB 或 Stellar），与提权链路走同一条出口。
class SusfsDataSource {
  SusfsDataSource({required ShellExec exec}) : _su = SuShell(exec: exec);

  final SuShell _su;

  /// 允许出现在子命令里的字符：字母、数字、下划线、点、斜杠、空格、冒号与连字符。
  ///
  /// 页面不是终端：所有命令都由固定模板拼出来，这里再挡一层，避免路径里的
  /// 引号或分号把一条命令拆成两条。
  static final RegExp _safeArguments = RegExp(r'^[a-zA-Z0-9_./ :@-]+$');

  /// 读取当前状态；失败时把原因放进 [SusfsStatus.probeError]。
  Future<SusfsStatus> probe() async {
    final pigeon.ShellExecResult result = await _su.run(
      susfsProbeScript,
      timeoutMs: 90000,
    );
    final String stdout = result.stdout;
    if (result.timedOut) {
      return const SusfsStatus(probeError: 'timeout');
    }
    if (result.exitCode == -1) {
      return SusfsStatus(
        probeError: result.stderr.trim().isEmpty
            ? 'channel unavailable'
            : result.stderr.trim(),
      );
    }
    if (stdout.trim().isEmpty) {
      return SusfsStatus(
        probeError: result.stderr.trim().isEmpty
            ? 'exit ${result.exitCode}'
            : result.stderr.trim(),
      );
    }
    return parseSusfsProbe(stdout);
  }

  /// 执行一条 `ksu_susfs` 子命令，返回原始输出。
  Future<String> run({
    required String binaryPath,
    required String arguments,
  }) async {
    if (binaryPath.trim().isEmpty) {
      throw ArgumentError.value(binaryPath, 'binaryPath');
    }
    if (!_safeArguments.hasMatch(arguments)) {
      throw ArgumentError.value(arguments, 'arguments');
    }
    final pigeon.ShellExecResult result = await _su.run(
      '"$binaryPath" $arguments',
      timeoutMs: 90000,
    );
    final String output = '${result.stdout}${result.stderr}'.trim();
    if (result.timedOut) return output.isEmpty ? 'timeout' : '$output\ntimeout';
    if (result.exitCode == -1) {
      return output.isEmpty ? 'channel unavailable' : output;
    }
    return output.isEmpty ? 'exit ${result.exitCode}' : output;
  }
}
