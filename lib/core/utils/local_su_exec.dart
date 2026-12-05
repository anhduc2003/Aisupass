import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;

/// 本地 `su` 兜底：无线调式/Stellar 都没连上时，直接从应用进程请求 root。
///
/// 设备用 KernelSU/Magisk 时，普通应用执行 `su -c` 会由 root 管理器授权（首次
/// 弹框），不依赖 ADB 配对，也不需要 Stellar 已经在跑。只在「通道层失败」
/// （exitCode = -1）时才尝试，正常通道的结果优先级始终更高。
class LocalSu {
  const LocalSu();

  /// 各 ROM/管理器里 `su` 可能出现的位置。
  static const List<String> candidates = <String>[
    '/system/bin/su',
    '/system/xbin/su',
    '/sbin/su',
    '/product/bin/su',
    '/debug_ramdisk/su',
    '/data/adb/ksu/bin/su',
    '/data/adb/magisk/su',
    '/data/local/tmp/su',
  ];

  /// 找不到可执行的 su 时只记一次，避免每条命令都去试探文件系统。
  static bool _missing = false;

  /// 是否在本次进程里确认过「没有 su」。
  static bool get missing => _missing;

  /// 本次进程里是否已经确认本地 su 能拿到 uid 0。
  ///
  /// 只缓存「能用」：被拒绝时留着重试的机会（用户可能刚刚在管理器里点了允许）。
  static bool _granted = false;

  /// 上次被拒绝的时间；一分钟内不再重复请求，避免每条命令都弹一次授权框。
  static DateTime? _deniedAt;

  /// 探测本地 su 能否以 root 执行；[binaryOverride] 只给测试用。
  Future<bool> isRoot({String? binaryOverride}) async {
    if (_granted && binaryOverride == null) return true;
    if (binaryOverride == null) {
      final DateTime? deniedAt = _deniedAt;
      if (deniedAt != null &&
          DateTime.now().difference(deniedAt) < const Duration(minutes: 1)) {
        return false;
      }
    }
    final pigeon.ShellExecResult result = await run(
      'id -u',
      15000,
      null,
      binaryOverride: binaryOverride,
    );
    final bool ok = result.exitCode == 0 && result.stdout.trim() == '0';
    if (binaryOverride == null) {
      if (ok) {
        _granted = true;
        _deniedAt = null;
      } else {
        _deniedAt = DateTime.now();
      }
    }
    return ok;
  }

  Future<pigeon.ShellExecResult> run(
    String command,
    int timeoutMs,
    Uint8List? stdin, {
    String? binaryOverride,
  }) async {
    if (binaryOverride == null && _missing) {
      return failure('noSu');
    }
    final String? binary = binaryOverride ?? _findSu();
    if (binary == null) {
      _missing = true;
      return failure('noSu');
    }

    final Stopwatch watch = Stopwatch()..start();
    final Process process;
    try {
      process = await Process.start(binary, <String>['-c', command]);
    } catch (error) {
      return failure('$error');
    }

    final BytesBuilder out = BytesBuilder(copy: false);
    final BytesBuilder err = BytesBuilder(copy: false);
    final Future<void> outDone = process.stdout.forEach(out.add);
    final Future<void> errDone = process.stderr.forEach(err.add);

    try {
      if (stdin != null && stdin.isNotEmpty) {
        process.stdin.add(stdin);
      }
      await process.stdin.flush();
      await process.stdin.close();
    } catch (_) {
      // 进程没读 stdin 就退出时写入会抛；结果以退出码与输出为准。
    }

    bool timedOut = false;
    int code;
    try {
      code = timeoutMs <= 0
          ? await process.exitCode
          : await process.exitCode.timeout(Duration(milliseconds: timeoutMs));
    } on TimeoutException {
      timedOut = true;
      process.kill(ProcessSignal.sigkill);
      code = -1;
    }
    await Future.wait(<Future<void>>[outDone, errDone])
        .timeout(const Duration(seconds: 5), onTimeout: () => const <void>[]);

    return pigeon.ShellExecResult(
      exitCode: code,
      stdout: utf8.decode(out.takeBytes(), allowMalformed: true),
      stderr: utf8.decode(err.takeBytes(), allowMalformed: true),
      durationMs: watch.elapsedMilliseconds,
      timedOut: timedOut,
    );
  }

  /// 找到第一个可执行的 su；测试里用 [binaryOverride] 跳过这一步。
  String? _findSu() {
    if (!Platform.isAndroid) return null;
    for (final String path in candidates) {
      final File file = File(path);
      try {
        if (file.existsSync()) return path;
      } catch (_) {
        // 无权 stat 的路径直接跳过。
      }
    }
    return null;
  }

  static pigeon.ShellExecResult failure(String reason) =>
      pigeon.ShellExecResult(
        exitCode: -1,
        stdout: '',
        stderr: reason,
        durationMs: 0,
        timedOut: false,
      );
}

/// 本地 root 可用时执行命令，返回 `(是否真的用 su 跑了, 结果)`。
///
/// 供对话工具在「通道没连上」时兜底：先确认能拿到 uid 0，再执行真正的命令，
/// 避免把一次失败的探测当成命令结果返回给模型。
Future<(bool, pigeon.ShellExecResult)> runWithLocalSu(
  String command,
  int timeoutMs, [
  Uint8List? stdin,
]) async {
  const LocalSu su = LocalSu();
  if (!await su.isRoot()) {
    return (false, LocalSu.failure('noRoot'));
  }
  final pigeon.ShellExecResult result = await su.run(command, timeoutMs, stdin);
  return (result.exitCode != -1, result);
}
