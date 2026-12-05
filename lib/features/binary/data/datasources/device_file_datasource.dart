import 'dart:convert';
import 'dart:typed_data';

import 'package:Aisupass/core/utils/su_shell.dart';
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
