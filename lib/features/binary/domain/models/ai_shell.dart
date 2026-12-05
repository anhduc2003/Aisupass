/// AI 用的持久 shell：让模型有「一个终端」，cd/env/变量能跨命令保留。
///
/// 实现方式不依赖交互式 pty：用 `tail -f` 把追加到文件的内容喂给 `sh -i`，
/// 输出写回另一个文件。每次工具调用只是一次普通 exec，但状态留在同一个
/// shell 进程里，模型因此可以像人一样一步步敲命令。
library;

import 'dart:convert';

const String aiShellDir = '/data/local/tmp';
const String aiShellInput = '$aiShellDir/aisupass_ai.in';
const String aiShellOutput = '$aiShellDir/aisupass_ai.out';
const String aiShellPid = '$aiShellDir/aisupass_ai.pid';
const String aiShellMarker = '__AISUPASS_DONE__';

/// 启动脚本：清掉旧文件、起 `tail -f | sh -i`，并记下 pid。
const String aiShellStartScript =
    'cd $aiShellDir; '
    'rm -f $aiShellInput $aiShellOutput $aiShellPid; '
    ': > $aiShellInput; '
    'tail -f $aiShellInput | setsid sh -i > $aiShellOutput 2>&1 & '
    'echo \$! > $aiShellPid; '
    'sleep 0.3; '
    'cat $aiShellPid';

/// 一条要追加给 shell 的命令：原样执行后用 marker 标出退出码。
///
/// 命令内容走 base64，避免引号/换行/特殊字符在 shell 里被提前解释。
String buildAiShellCommand(String command) {
  final String encoded = base64Encode(utf8.encode(command));
  return 'eval "\$(echo \'$encoded\' | base64 -d)"; '
      'echo "$aiShellMarker:\$?"';
}

/// 读取输出：从 [offset] 字节开始取，返回文本与新的 offset。
String buildAiShellReadCommand(int offset) =>
    'wc -c < $aiShellOutput 2>/dev/null; '
    'tail -c +\$(( $offset + 1 )) $aiShellOutput 2>/dev/null';

/// 停止持久 shell 并清理。
const String aiShellStopScript =
    'kill "\$(cat $aiShellPid 2>/dev/null)" 2>/dev/null; '
    'pkill -f "tail -f $aiShellInput" 2>/dev/null; '
    'rm -f $aiShellInput $aiShellOutput $aiShellPid; echo stopped';

/// 解析 [buildAiShellReadCommand] 的输出：第一行是总长度，其余是内容。
({int size, String text}) parseAiShellRead(String raw) {
  final int newline = raw.indexOf('\n');
  if (newline < 0) return (size: 0, text: '');
  final int size = int.tryParse(raw.substring(0, newline).trim()) ?? 0;
  return (size: size, text: raw.substring(newline + 1));
}

/// 工具名 → Termux 包名；没有可靠包名的不列。
const Map<String, String> termuxPackages = <String, String>{
  'radare2': 'radare2',
  'gdb': 'gdb',
  'lldb': 'lldb',
  'clang': 'clang',
  'gcc': 'gcc',
  'nasm': 'nasm',
  'nm': 'binutils',
  'objdump': 'binutils',
  'readelf': 'binutils',
  'hexdump': 'util-linux',
  'apktool': 'apktool',
  'baksmali': 'smali',
  'smali': 'smali',
  'luac': 'lua54',
  'unluac': 'unluac',
  'nsenter': 'util-linux',
  'lsof': 'lsof',
  'mountpoint': 'util-linux',
  'busybox': 'busybox',
  'java': 'openjdk-17',
  'javac': 'openjdk-17',
  'clang++': 'clang',
  'g++': 'gcc',
  'cmake': 'cmake',
  'make': 'make',
  'gradle': 'gradle',
  'cargo': 'rust',
  'rustc': 'rust',
};
