import 'dart:convert';

import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/frida/domain/models/frida_status.dart';
import 'package:Aisupass/features/frida/domain/models/frida_target.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;

/// Frida 数据源：以 root 身份探测、启停 frida-server，写脚本并调用注入。
class FridaDataSource {
  FridaDataSource({
    required ShellExec exec,
    required ShellExecWithStdin execWithStdin,
  }) : _su = SuShell(exec: exec),
       _suWithStdin = execWithStdin;

  final SuShell _su;
  final ShellExecWithStdin _suWithStdin;

  /// 目标进程名/包名允许的字符，避免把目标名拼成第二条命令。
  static final RegExp _safeTarget = RegExp(r'^[a-zA-Z0-9_.:-]+$');

  Future<FridaStatus> probe() async {
    final pigeon.ShellExecResult result = await _su.run(
      fridaProbeScript,
      timeoutMs: 60000,
    );
    if (result.exitCode == -1) {
      return FridaStatus(
        probeError: result.stderr.trim().isEmpty
            ? 'channel unavailable'
            : result.stderr.trim(),
      );
    }
    if (result.timedOut) return const FridaStatus(probeError: 'timeout');
    if (result.stdout.trim().isEmpty) {
      return FridaStatus(probeError: 'exit ${result.exitCode}');
    }
    return parseFridaProbe(result.stdout);
  }

  /// 启动 frida-server；已在跑时直接返回提示。
  Future<String> start(FridaStatus status) async {
    if (status.serverPath.isEmpty) {
      throw ArgumentError('frida-server not found');
    }
    final String script =
        'if pgrep -x frida-server >/dev/null 2>&1; then echo "already running"; '
        'exit 0; fi; '
        'setsid "${status.serverPath}" -l 0.0.0.0:27042 </dev/null '
        '>/data/local/tmp/frida-server.log 2>&1 & '
        'sleep 1; pgrep -x frida-server >/dev/null 2>&1 '
        '&& echo "started pid=\$(pgrep -x frida-server | head -n 1)" '
        '|| { echo "start failed"; cat /data/local/tmp/frida-server.log 2>/dev/null; }';
    return _run(script);
  }

  Future<String> stop() => _run(
    'if pgrep -x frida-server >/dev/null 2>&1; then '
    'pkill -x frida-server; sleep 1; fi; '
    'pgrep -x frida-server >/dev/null 2>&1 '
    '&& echo "still running" || echo "stopped"',
  );

  /// 把脚本正文写到设备上（stdin 直写，避免引号与换行被 shell 解释）。
  Future<String> writeScript(String content) async {
    final pigeon.ShellExecResult result = await _suWithStdin(
      SuShell.wrap('cat > "$fridaRemoteScriptPath"'),
      60000,
      utf8.encode(content),
    );
    if (result.exitCode != 0) {
      final String error = '${result.stdout}${result.stderr}'.trim();
      return error.isEmpty ? 'exit ${result.exitCode}' : error;
    }
    return _run(
      'ls -l "$fridaRemoteScriptPath" 2>/dev/null | awk \'{print \$5" bytes"}\'',
    );
  }

  /// 用 frida-inject 把脚本注入目标进程。
  ///
  /// 有 [pid] 时按 PID 注入：名字只认进程名，多进程应用容易对不上；没有
  /// PID 才退回 `-n`，输出原样带回。
  Future<String> inject({
    required FridaStatus status,
    required String target,
    String pid = '',
  }) async {
    if (status.injectPath.isEmpty) {
      throw ArgumentError('frida-inject not found');
    }
    final String trimmed = target.trim();
    final String trimmedPid = pid.trim();
    if (trimmedPid.isEmpty && !_safeTarget.hasMatch(trimmed)) {
      throw ArgumentError.value(target, 'target');
    }
    if (trimmedPid.isNotEmpty && !RegExp(r'^\d+$').hasMatch(trimmedPid)) {
      throw ArgumentError.value(pid, 'pid');
    }
    final String selector = trimmedPid.isNotEmpty
        ? '-p "$trimmedPid"'
        : '-n "$trimmed"';
    return _run(
      '"${status.injectPath}" $selector -s "$fridaRemoteScriptPath" '
      '2>&1 | tail -n 40',
    );
  }

  /// 设备上正在运行的应用进程，前台包排在最前。
  ///
  /// 名字和 PID 一起取：`frida-inject -n` 只认进程名，多进程应用（:push 之类）
  /// 用包名根本对不上，界面上让用户从真实列表里选，再按 PID 注入。
  Future<List<FridaTarget>> targets() async {
    final pigeon.ShellExecResult ps = await _su.run(
      'ps -A -o PID,NAME 2>/dev/null',
      timeoutMs: 30000,
    );
    final pigeon.ShellExecResult fg = await _su.run(
      "dumpsys activity activities 2>/dev/null "
      "| grep -E 'topResumedActivity|mResumedActivity' | head -n 1",
      timeoutMs: 30000,
    );
    return parseFridaTargets(
      ps.stdout,
      foreground: parseFridaForeground(fg.stdout),
    );
  }

  /// 打开目标应用（monkey/am 由系统自己找 launcher activity）。
  Future<String> launch(String package) async {
    final String trimmed = package.trim();
    if (!_safeTarget.hasMatch(trimmed)) {
      throw ArgumentError.value(package, 'package');
    }
    return _run(
      'ACT=\$(cmd package resolve-activity --brief "$trimmed" 2>/dev/null '
      '| tail -n 1); '
      'case "\$ACT" in '
      '*/*) am start -n "\$ACT" >/dev/null 2>&1 && echo "started \$ACT" '
      '|| echo "am start failed";; '
      '*) monkey -p "$trimmed" -c android.intent.category.LAUNCHER 1 '
      '>/dev/null 2>&1 && echo "started via monkey" '
      '|| echo "no launcher activity for $trimmed";; esac',
    );
  }

  /// 最近一段与 frida 相关的日志。
  Future<String> logs() => _run(
    'logcat -d -t 300 2>/dev/null | grep -i -E "frida|inject|aisupass" '
    '| tail -n 60',
  );

  Future<String> _run(String script) async {
    final pigeon.ShellExecResult result = await _su.run(
      script,
      timeoutMs: 90000,
    );
    final String output = '${result.stdout}${result.stderr}'.trim();
    if (result.timedOut) return output.isEmpty ? 'timeout' : '$output\ntimeout';
    if (result.exitCode == -1) {
      return output.isEmpty ? 'channel unavailable' : output;
    }
    return output.isEmpty ? 'done (exit ${result.exitCode})' : output;
  }
}
