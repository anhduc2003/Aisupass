import 'dart:convert';
import 'dart:typed_data';

import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/binary/domain/models/ai_shell.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;

/// 设备文件读写：一切经 root shell，应用进程不必自己持有文件权限。
///
/// 命令模板全部是常量，路径与参数先过白名单再拼：这不是终端，不允许把用户
/// 输入直接当命令执行。
class DeviceFileDatasource {
  DeviceFileDatasource({required ShellExec exec}) : _su = SuShell(exec: exec);

  final SuShell _su;

  /// 一次读进内存的上限；再大就分片读，避免把手机内存吃光。
  static const int maxReadBytes = 16 * 1024 * 1024;

  /// 解码时直接读整文件的上限。
  static const int maxFileBytes = 96 * 1024 * 1024;

  static final RegExp _safePath = RegExp(r'^[A-Za-z0-9_./@:+-]+$');
  static final RegExp _safePattern = RegExp(
    r'^[A-Za-z0-9_.:/()?*+\[\]^$|\\-]{1,160}$',
  );

  /// 路径白名单：绝对路径、无引号空格。
  static String checkPath(String path) {
    final String trimmed = path.trim();
    if (!trimmed.startsWith('/') || !_safePath.hasMatch(trimmed)) {
      throw ArgumentError.value(path, 'path');
    }
    return trimmed;
  }

  /// 文件大小；不存在返回 null。
  Future<int?> sizeOf(String path) async {
    final String safe = checkPath(path);
    final pigeon.ShellExecResult result = await _su.run(
      "stat -c %s '$safe' 2>/dev/null",
      timeoutMs: 30000,
    );
    return int.tryParse(result.stdout.trim());
  }

  /// 读一段原始字节；失败返回 null。
  Future<Uint8List?> readRange(String path, int offset, int length) async {
    final String safe = checkPath(path);
    final int start = offset < 0 ? 0 : offset;
    final int count = length.clamp(1, maxReadBytes);
    final pigeon.ShellExecResult result = await _su.run(
      "dd if='$safe' bs=1 skip=$start count=$count 2>/dev/null | base64",
      timeoutMs: 120000,
    );
    return _decodeBase64(result.stdout);
  }

  /// 块对齐的快速范围读取。
  ///
  /// `dd bs=1` 每个字节一次系统调用，读 APK 里的几十 MB 条目会慢到超时；
  /// 这里按 1 MB 块 dd，再用 tail/head 截出真正需要的那一段。
  Future<Uint8List?> readRangeFast(
    String path,
    int offset,
    int length,
  ) async {
    final String safe = checkPath(path);
    final int start = offset < 0 ? 0 : offset;
    final int count = length.clamp(1, maxReadBytes);
    const int block = 1024 * 1024;
    final int blockIndex = start ~/ block;
    final int inner = start % block;
    final int blocks = (inner + count + block - 1) ~/ block;
    final pigeon.ShellExecResult result = await _su.run(
      "dd if='$safe' bs=$block skip=$blockIndex count=$blocks 2>/dev/null "
      "| tail -c +${inner + 1} | head -c $count | base64",
      timeoutMs: 180000,
    );
    return _decodeBase64(result.stdout);
  }

  /// 读整个文件（超过上限时读前半段并标记截断）。
  Future<({Uint8List bytes, bool truncated})?> readFile(
    String path, {
    int? knownSize,
  }) async {
    final int? size = knownSize ?? await sizeOf(path);
    if (size == null) return null;
    final int length = size > maxFileBytes ? maxFileBytes : size;
    final Uint8List? bytes = await readRange(path, 0, length);
    if (bytes == null) return null;
    return (bytes: bytes, truncated: size > maxFileBytes);
  }

  /// 在 [offset] 处写入字节；先备份，再回读校验长度。
  Future<String> writeRange(
    String path,
    int offset,
    Uint8List bytes, {
    bool backup = true,
  }) async {
    final String safe = checkPath(path);
    if (offset < 0) throw ArgumentError.value(offset, 'offset');
    final String encoded = base64Encode(bytes);
    final String backupCommand = backup
        ? "cp -f '$safe' '$safe.aisupass.bak' 2>/dev/null; "
        : '';
    final pigeon.ShellExecResult result = await _su.run(
      "${backupCommand}echo '$encoded' | base64 -d "
      "| dd of='$safe' bs=1 seek=$offset conv=notrunc 2>/dev/null && "
      "echo ok",
      timeoutMs: 120000,
    );
    if (result.exitCode != 0 || !result.stdout.contains('ok')) {
      final String detail = '${result.stdout}${result.stderr}'.trim();
      throw StateError(detail.isEmpty ? 'exit ${result.exitCode}' : detail);
    }
    return backup ? '$safe.aisupass.bak' : '';
  }

  /// 整文件写入（新建或覆盖）。
  Future<void> writeFile(String path, Uint8List bytes) async {
    final String safe = checkPath(path);
    final String encoded = base64Encode(bytes);
    final pigeon.ShellExecResult result = await _su.run(
      "echo '$encoded' | base64 -d > '$safe' && echo ok",
      timeoutMs: 120000,
    );
    if (result.exitCode != 0 || !result.stdout.contains('ok')) {
      final String detail = '${result.stdout}${result.stderr}'.trim();
      throw StateError(detail.isEmpty ? 'exit ${result.exitCode}' : detail);
    }
  }

  /// 用设备上的工具扫可打印字符串；返回原始行。
  ///
  /// 在设备上过滤而不是把整个 .so 拉进内存：几十 MB 的库按 4 KB 抽样之外的
  /// 内容，只有设备侧的 `tr | grep` 能一次扫完。
  Future<List<String>> scanStrings(
    String path, {
    String pattern = '',
    int minLength = 6,
    int limit = 200,
  }) async {
    final String safe = checkPath(path);
    final String filter = pattern.trim();
    if (filter.isNotEmpty && !_safePattern.hasMatch(filter)) {
      throw ArgumentError.value(pattern, 'pattern');
    }
    final String grepPattern = filter.isEmpty ? '.' : filter;
    final int max = limit.clamp(1, 500);
    final int minLen = minLength.clamp(1, 64);
    final pigeon.ShellExecResult result = await _su.run(
      "tr -c '[:print:]' '\\n' < '$safe' "
      "| grep -a -E -i -e '$grepPattern' "
      "| grep -E '.{$minLen,}' "
      "| head -n $max",
      timeoutMs: 120000,
    );
    return result.stdout
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
  }

  /// 以 root 跑一段脚本，返回原始结果（分析器内部用的通用出口）。
  Future<pigeon.ShellExecResult> runRaw(
    String script, {
    int timeoutMs = 120000,
  }) => _su.run(script, timeoutMs: timeoutMs);

  /// 启动持久 shell（AI 的终端）：返回 pid 与输出文件。
  Future<Map<String, Object?>> aiShellStart() async {
    final pigeon.ShellExecResult result = await _su.run(
      aiShellStartScript,
      timeoutMs: 30000,
    );
    final String pid = result.stdout.trim().split('\n').last;
    return <String, Object?>{
      'started': result.exitCode == 0 && RegExp(r'^\d+$').hasMatch(pid),
      'pid': pid,
      'output': aiShellOutput,
      'exitCode': result.exitCode,
      'stderr': result.stderr.trim(),
      'next': <String>[
        'Send commands with ai_shell action=run, then read with action=read '
            'using the returned offset.',
      ],
    };
  }

  /// 把一条命令追加给持久 shell；marker 出现即表示执行完。
  Future<Map<String, Object?>> aiShellRun(
    String command, {
    int waitMs = 1500,
  }) async {
    final String appended = _singleQuote(buildAiShellCommand(command));
    final String wait = (waitMs.clamp(200, 10000) / 1000).toStringAsFixed(2);
    final pigeon.ShellExecResult run = await _su.run(
      'printf %s\\n $appended >> $aiShellInput; '
      'sleep $wait; '
      'tail -n 200 $aiShellOutput 2>/dev/null',
      timeoutMs: 30000,
    );
    return <String, Object?>{
      'running': run.exitCode != -1,
      'sent': command,
      'tail': run.stdout,
      'done': run.stdout.contains(aiShellMarker),
    };
  }

  /// 读取持久 shell 从 [offset] 开始的输出。
  Future<Map<String, Object?>> aiShellRead(int offset) async {
    final pigeon.ShellExecResult result = await _su.run(
      buildAiShellReadCommand(offset),
      timeoutMs: 30000,
    );
    final ({int size, String text}) parsed = parseAiShellRead(result.stdout);
    return <String, Object?>{
      'offset': offset,
      'nextOffset': parsed.size,
      'text': parsed.text,
    };
  }

  /// 停止持久 shell。
  Future<Map<String, Object?>> aiShellStop() async {
    final pigeon.ShellExecResult result = await _su.run(
      aiShellStopScript,
      timeoutMs: 30000,
    );
    return <String, Object?>{'stopped': result.stdout.contains('stopped')};
  }

  /// Termux 是否可用（root 下可直接调用它的包管理器）。
  Future<bool> termuxAvailable() async {
    final pigeon.ShellExecResult result = await _su.run(
      '[ -x /data/data/com.termux/files/usr/bin/pkg ] && echo yes',
      timeoutMs: 15000,
    );
    return result.stdout.contains('yes');
  }

  /// 用 Termux 的包管理器装一个包（仅在用户明确要求时调用）。
  ///
  /// 只走 Termux 官方仓库：包有签名、来源可查；不从任意 URL 拉二进制。
  Future<Map<String, Object?>> termuxInstall(String package) async {
    if (!RegExp(r'^[a-z0-9][a-z0-9+.-]*$').hasMatch(package)) {
      return <String, Object?>{'installed': false, 'error': 'bad package name'};
    }
    if (!await termuxAvailable()) {
      return <String, Object?>{
        'installed': false,
        'reason': 'termuxMissing',
        'next': <String>[
          'Termux is not installed. Tell the user once: install Termux from '
              'F-Droid, then retry. Do not try to download APKs yourself.',
        ],
      };
    }
    final pigeon.ShellExecResult result = await _su.run(
      'PREFIX=/data/data/com.termux/files/usr; '
      'export PREFIX; '
      'export PATH=\$PREFIX/bin:\$PATH; '
      'export LD_LIBRARY_PATH=\$PREFIX/lib; '
      '\$PREFIX/bin/pkg install -y \'$package\' 2>&1 | tail -n 40',
      timeoutMs: 600000,
    );
    final String output = '${result.stdout}${result.stderr}'.trim();
    return <String, Object?>{
      'installed':
          result.exitCode == 0 &&
          !output.toLowerCase().contains('unable to locate package'),
      'package': package,
      'exitCode': result.exitCode,
      'output': output.length > 6000 ? output.substring(0, 6000) : output,
    };
  }

  /// 允许外部工具运行的白名单：命令名 → 探测用候选路径/命令名。
  ///
  /// 应用不打包这些二进制（每个都几十 MB 起），设备（Termux/ROM 自带）装了
  /// 就能用；没装就如实报告，不让模型以为有。
  static const Map<String, List<String>> externalTools = <String, List<String>>{
    'radare2': <String>['r2', 'radare2'],
    'gdb': <String>['gdb'],
    'lldb': <String>['lldb'],
    'clang': <String>['clang'],
    'gcc': <String>['gcc'],
    'nasm': <String>['nasm'],
    'nm': <String>['nm', 'llvm-nm'],
    'objdump': <String>['objdump', 'llvm-objdump'],
    'readelf': <String>['readelf', 'llvm-readelf'],
    'hexdump': <String>['hexdump', 'xxd'],
    'apktool': <String>['apktool'],
    'baksmali': <String>['baksmali'],
    'smali': <String>['smali'],
    'luac': <String>['luac', 'luac5.1', 'luac5.3', 'luac5.4'],
    'unluac': <String>['unluac'],
    'nsenter': <String>['nsenter'],
    'lsof': <String>['lsof'],
    'mountpoint': <String>['mountpoint'],
    'busybox': <String>['busybox'],
  };

  /// 探测设备上装了哪些外部工具；返回 工具名 → 路径（空串表示没有）。
  Future<Map<String, String>> probeTools() async {
    final List<String> names = externalTools.keys.toList(growable: false);
    final StringBuffer script = StringBuffer();
    for (final String name in names) {
      final List<String> candidates = externalTools[name]!;
      script.write('echo "::$name"');
      for (final String candidate in candidates) {
        script.write('; command -v $candidate 2>/dev/null | head -n 1');
      }
    }
    final pigeon.ShellExecResult result = await _su.run(
      script.toString(),
      timeoutMs: 60000,
    );
    final Map<String, String> found = <String, String>{};
    String current = '';
    for (final String line in result.stdout.split('\n')) {
      final String text = line.trim();
      if (text.startsWith('::')) {
        current = text.substring(2);
        if (current.isNotEmpty) found[current] = '';
      } else if (text.startsWith('/') && current.isNotEmpty) {
        found[current] = text;
      }
    }
    return found;
  }

  /// 运行一个白名单内的外部工具；参数经 base64 传入，避免被 shell 解释。
  Future<Map<String, Object?>> runTool(
    String tool,
    List<String> arguments, {
    int timeoutMs = 120000,
  }) async {
    final List<String>? candidates = externalTools[tool];
    if (candidates == null) {
      return <String, Object?>{
        'tool': tool,
        'available': false,
        'error': 'not in the allowed tool list',
      };
    }
    final Map<String, String> probe = await probeTools();
    final String path = probe[tool] ?? '';
    if (path.isEmpty) {
      return <String, Object?>{
        'tool': tool,
        'available': false,
        'next': <String>[
          'The device does not have $tool. Do not ask the user to install it: '
              'use the built-in artifact_*/elf_*/arm64_* tools, which cover '
              'inspection, xrefs, disassembly and patching.',
        ],
      };
    }
    final String quoted = arguments
        .map((String arg) => _singleQuote(arg))
        .join(' ');
    final pigeon.ShellExecResult result = await _su.run(
      "'$path' $quoted",
      timeoutMs: timeoutMs,
    );
    return <String, Object?>{
      'tool': tool,
      'path': path,
      'available': true,
      'exitCode': result.exitCode,
      'timedOut': result.timedOut,
      'stdout': result.stdout.length > 20000
          ? result.stdout.substring(0, 20000)
          : result.stdout,
      'stderr': result.stderr.length > 4000
          ? result.stderr.substring(0, 4000)
          : result.stderr,
    };
  }

  /// 哪些进程打开了 [path]：/proc/*/fd 扫描，不依赖 lsof。
  Future<Map<String, Object?>> openBy(String path) async {
    final String safe = checkPath(path);
    final pigeon.ShellExecResult result = await _su.run(
      'for p in /proc/[0-9]*; do '
      '  pid=\${p#/proc/}; '
      '  for f in \$p/fd/*; do '
      '    t=\$(readlink "\$f" 2>/dev/null) || continue; '
      '    [ "\$t" = "$safe" ] && echo "\$pid \$f"; '
      '  done; '
      'done',
      timeoutMs: 120000,
    );
    final List<Map<String, String>> rows = <Map<String, String>>[];
    for (final String line in result.stdout.split('\n')) {
      final List<String> parts = line.trim().split(' ');
      if (parts.length < 2) continue;
      rows.add(<String, String>{'pid': parts[0], 'fd': parts[1]});
      if (rows.length >= 200) break;
    }
    return <String, Object?>{'path': safe, 'openBy': rows};
  }

  /// 与 [path] 相关的挂载（/proc/self/mounts 里前缀匹配）；可判断是否挂载点。
  Future<Map<String, Object?>> mounts(String path) async {
    final String safe = checkPath(path);
    final pigeon.ShellExecResult result = await _su.run(
      'cat /proc/self/mounts 2>/dev/null',
      timeoutMs: 30000,
    );
    final List<Map<String, String>> matching = <Map<String, String>>[];
    bool isMountpoint = false;
    for (final String line in result.stdout.split('\n')) {
      final List<String> parts = line.split(' ');
      if (parts.length < 4) continue;
      final String mountPoint = parts[1];
      if (mountPoint == safe) isMountpoint = true;
      if (mountPoint.startsWith(safe) || safe.startsWith(mountPoint)) {
        matching.add(<String, String>{
          'device': parts[0],
          'mountPoint': mountPoint,
          'type': parts[2],
          'options': parts[3],
        });
      }
      if (matching.length >= 100) break;
    }
    return <String, Object?>{
      'path': safe,
      'isMountpoint': isMountpoint,
      'mounts': matching,
    };
  }

  /// 在设备上执行 Python 脚本（仅当设备已安装 python3/python）。
  ///
  /// 应用不内置 Python：解释器动辄几十 MB，而且这里需要的 ELF 解析、找
  /// 交叉引用、打补丁都已经有原生实现。设备上装了（Termux 之类）就用它跑，
  /// 没装就如实说没有，不让模型以为有。
  Future<Map<String, Object?>> runPython(
    String code, {
    int timeoutMs = 300000,
  }) async {
    final pigeon.ShellExecResult probe = await _su.run(
      'command -v python3 2>/dev/null || command -v python 2>/dev/null',
      timeoutMs: 15000,
    );
    final String python = probe.stdout
        .split('\n')
        .map((String line) => line.trim())
        .firstWhere((String line) => line.startsWith('/'), orElse: () => '');
    if (python.isEmpty || !_safePath.hasMatch(python)) {
      return <String, Object?>{
        'available': false,
        'next': <String>[
          'No python3/python on the device. Do not ask the user to install it: '
              'use artifact_probe/elf_*/file_strings/artifact_decode instead, '
              'they cover the same work without an interpreter.',
        ],
      };
    }
    final String encoded = base64Encode(utf8.encode(code));
    final pigeon.ShellExecResult result = await _su.run(
      "echo '$encoded' | base64 -d | '$python' -",
      timeoutMs: timeoutMs,
    );
    return <String, Object?>{
      'available': true,
      'python': python,
      'exitCode': result.exitCode,
      'timedOut': result.timedOut,
      'stdout': result.stdout.length > 20000
          ? result.stdout.substring(0, 20000)
          : result.stdout,
      'stderr': result.stderr.length > 4000
          ? result.stderr.substring(0, 4000)
          : result.stderr,
    };
  }

  /// 目录列表；用于先确认文件在不在。
  Future<String> listDir(String path) async {
    final String safe = checkPath(path);
    final pigeon.ShellExecResult result = await _su.run(
      "ls -la '$safe' 2>&1 | head -n 200",
      timeoutMs: 30000,
    );
    return result.stdout.trim();
  }

  /// 单引号包裹一个参数：内部单引号按 shell 规则断开再拼回。
  static String _singleQuote(String value) =>
      "'${value.replaceAll("'", "'\\''")}'";

  static Uint8List? _decodeBase64(String text) {
    final String cleaned = text.replaceAll(RegExp(r'\s'), '');
    if (cleaned.isEmpty) return null;
    try {
      return base64Decode(cleaned);
    } catch (_) {
      return null;
    }
  }
}
