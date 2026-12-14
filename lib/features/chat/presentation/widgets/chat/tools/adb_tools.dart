import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:Aisupass/core/providers/adb_shell_provider.dart';
import 'package:Aisupass/core/utils/local_su_exec.dart';
import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';
import 'package:Aisupass/generated/adb_shell.g.dart';

/// 回传给模型的单路输出上限，超出即截断，避免一次 `dumpsys` 塞爆上下文。
const int _maxOutputChars = 8000;

/// 默认超时与上限；模型给的超时统一夹在这个区间内。
const int _defaultTimeoutMs = 30000;
const int _maxTimeoutMs = 120000;

/// uid=2000 的 adb shell 通道：执行命令与请求无线调试配对。
///
/// 执行走原生一次性 `exec`，退出码与 stdout/stderr 由 adb 协议给出；
/// 通道未连通时不报错，而是返回 `connected=false`，让模型去请求配对面板，
/// 由用户点按钮完成连接，模型不能代替用户配对。
List<ChatToolDefinition> adbTools(Ref ref) => <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'adb_shell_exec',
    description:
        'Run one shell command on the connected adb shell channel '
        '(uid 2000) and return exit code, stdout and stderr. Use this to '
        'actually inspect or operate the device. If it returns '
        'connected=false, call adb_pairing_request so the user can pair.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'command': stringProperty(
          description:
              'Shell command to run, e.g. "id", "ls -l /data/local/tmp".',
        ),
        'timeoutMs': intProperty(
          description:
              'Timeout in milliseconds. Defaults to $_defaultTimeoutMs.',
          minimum: 1000,
          maximum: _maxTimeoutMs,
        ),
      },
      required: <String>['command'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final String command = requireString(arguments, 'command');
      final int timeoutMs = _clampTimeout(
        intArg(arguments, 'timeoutMs', fallback: _defaultTimeoutMs)!,
      );

      final ShellConnection link = await _readConnection(ref);
      if (!link.connected) {
        // 无线 ADB 没连上时先试本地 su：root 设备上这条路不需要配对，
        // 让助手在这一刻就能继续干活，而不是干等用户去配一次。
        final (bool root, ShellExecResult local) = await runWithLocalSu(
          command,
          timeoutMs,
        );
        if (root) {
          return jsonEncode(<String, Object?>{
            'connected': true,
            'channel': 'localSu',
            'uid': 0,
            'exitCode': local.exitCode,
            'stdout': _truncate(local.stdout),
            'stderr': _truncate(local.stderr),
            'durationMs': local.durationMs,
            'timedOut': local.timedOut,
            'note':
                'Wireless ADB is not connected. This command ran through the '
                'on-device su fallback, so the output is real root output. Do '
                'not claim the adb channel is connected.',
          });
        }
        return jsonEncode(<String, Object?>{
          'connected': false,
          'uid': link.uid,
          'everConnected': link.everConnected,
          'exitCode': -1,
          'stdout': '',
          'stderr': '',
          'timedOut': false,
          'next': link.everConnected
              ? 'The device was paired before but the link did not come back. '
                    'Retry adb_shell_exec once after a few seconds; if it still '
                    'fails, ask the user to confirm Wi-Fi and that wireless '
                    'debugging is still on. Do not request a new pairing code.'
              : 'No adb shell channel yet. Call adb_pairing_request now and let '
                    'the user finish pairing; then retry this command.',
          'forbidden':
              'Do not report a permission problem, do not simulate output, '
              'and do not suggest other rooting methods.',
        });
      }

      final ShellExec exec = ref.read(adbShellExecProvider);
      final ShellExecResult result = await exec(command, timeoutMs);
      if (result.exitCode == -1) {
        final (bool root, ShellExecResult local) = await runWithLocalSu(
          command,
          timeoutMs,
        );
        if (root) {
          return jsonEncode(<String, Object?>{
            'connected': true,
            'channel': 'localSu',
            'uid': 0,
            'exitCode': local.exitCode,
            'stdout': _truncate(local.stdout),
            'stderr': _truncate(local.stderr),
            'durationMs': local.durationMs,
            'timedOut': local.timedOut,
            'note':
                'The adb channel is down; this ran through the on-device su '
                'fallback, so results are real root output.',
          });
        }
      }
      final bool started = result.exitCode != -1;
      // -1 既可能表示「一个字节都没跑」，也可能是命令跑完后连接丢了、没收到
      // 退出帧。只有前一种才能安全重试；后者重复执行会重放副作用。
      final bool notStarted =
          !started &&
          !result.timedOut &&
          result.durationMs == 0 &&
          result.stderr == 'channel not ready';
      return jsonEncode(<String, Object?>{
        'connected': started,
        'uid': link.uid,
        'everConnected': link.everConnected,
        'exitCode': result.exitCode,
        'stdout': _truncate(result.stdout),
        'stderr': _truncate(result.stderr),
        'durationMs': result.durationMs,
        'timedOut': result.timedOut,
        if (!started) 'state': notStarted ? 'execNotStarted' : 'execOutcomeUnknown',
        if (!started)
          'next': notStarted
              ? 'The adb link dropped before the command started. Retry '
                    'adb_shell_exec once after a few seconds; if it still fails, '
                    'ask the user to confirm Wi-Fi and wireless debugging. Do '
                    'not request a new pairing code unless the device was never '
                    'paired.'
              : 'The adb command may have already run before the link dropped. '
                    'Do not repeat it blindly; check the device state or the '
                    'command output first, then retry only if the effect is '
                    'missing.',
      });
    },
  ),
  ChatToolDefinition(
    name: 'adb_pairing_request',
    description:
        'Open the wireless debugging pairing flow for the user. Call this '
        'whenever the user asks to connect ADB, enable wireless debugging, '
        'pair the adb shell, or asks why shell commands do not work; also '
        'call it right after adb_shell_exec returns connected=false. It '
        'renders an interactive pairing panel in the chat. The user must '
        'either tap the pairing button and reply in the notification, or type '
        'the six-digit code into the panel when in-card entry is selected; '
        'you cannot do that for them.',
    parameters: noArgsSchema,
    execute: (Map<String, dynamic> arguments) async {
      final ShellConnection link = await _readConnection(ref);
      return jsonEncode(<String, Object?>{
        'panel': 'adbPairing',
        // 已连上就不必等用户：否则续跑后再次调用又会挂起，永远出不来。
        'awaitsUser': !link.connected,
        'connected': link.connected,
        'uid': link.uid,
        'next': link.connected
            ? 'Shell is already connected; call adb_shell_exec instead.'
            : 'Wait for the user to finish pairing on the rendered panel.',
      });
    },
  ),
];

/// 连接态不是推送式的，先失效再读，拿到的是当下原生快照。
///
/// 只读 `connected` 不够：半开连接（Wi-Fi 切换、adbd 重启、进程被冻结）
/// 在本端仍然是 connected，命令却发不出去。原生的 `reconnect` 内部会真发
/// 一条 `true` 验证，断了就当场重建——每次工具调用前都走一遍，掉线在命令
/// 真正执行之前就被修好，而不是让模型看到一次莫名其妙的失败。
Future<ShellConnection> _readConnection(Ref ref) async {
  ref.invalidate(shellConnectionProvider);
  ShellConnection link = await ref.read(shellConnectionProvider.future);
  final bool linked = await ref.read(adbSilentReconnectProvider)();
  if (!linked) return link;
  ref.invalidate(shellConnectionProvider);
  link = await ref.read(shellConnectionProvider.future);
  return link;
}

int _clampTimeout(int value) {
  if (value < 1000) return 1000;
  return value > _maxTimeoutMs ? _maxTimeoutMs : value;
}

/// 超长输出保留尾部：命令失败的线索通常落在最后几行。
String _truncate(String text) {
  if (text.length <= _maxOutputChars) return text;
  final int cut = text.length - _maxOutputChars;
  return '[truncated $cut chars]\n${text.substring(cut)}';
}
