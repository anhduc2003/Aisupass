/// SusFS 状态：只描述从设备上真实读到的内容，不猜内核是否支持。
class SusfsStatus {
  const SusfsStatus({
    this.binaryPath = '',
    this.kernelVersion = '',
    this.moduleVersion = '',
    this.detectedKernel = '',
    this.enabled,
    this.sysfsPresent = false,
    this.commands = const <String>{},
    this.rawShow = '',
    this.rawUsage = '',
    this.probeError = '',
  });

  /// `ksu_susfs` 的实际路径，空串表示没找到。
  final String binaryPath;

  /// 内核里 susfs 的版本（`/sys/kernel/susfs/version`）。
  final String kernelVersion;

  /// `ksu_susfs show` 里报告的版本。
  final String moduleVersion;

  /// 工具自己打印的 `Detected kernel: susfs v2.4.0 (ABI: ...)`。
  ///
  /// 新版 susfs 不再提供 `/sys/kernel/susfs/version`，内核版本只在这句里出现，
  /// 因此它同时是「内核确实打了 susfs」的证据。
  final String detectedKernel;

  /// susfs 是否启用；`null` 表示输出里没读到。
  final bool? enabled;

  /// `/sys/kernel/susfs` 是否存在。
  final bool sysfsPresent;

  /// 当前 `ksu_susfs` 支持的子命令（从它自己的 help 里解析）。
  final Set<String> commands;

  /// `ksu_susfs show` 原文。
  final String rawShow;

  /// `ksu_susfs` 无参数时的 usage 原文。
  final String rawUsage;

  /// 探测过程中的错误（命令通道未连接、su 未授权等）。
  final String probeError;

  /// 找到二进制，且能证明内核侧有 susfs（sysfs 目录、内核版本或工具自报）。
  ///
  /// 只看 `/sys/kernel/susfs` 会把新内核判成「没装 susfs」——那条路径只在旧版
  /// 存在，而工具明明已经能跟内核对话。
  bool get available =>
      binaryPath.isNotEmpty &&
      (sysfsPresent || kernelVersion.isNotEmpty || detectedKernel.isNotEmpty);

  /// 探测是否失败（命令通道问题），与「内核没装 susfs」区分开。
  bool get failed => probeError.isNotEmpty;

  bool supports(String command) => commands.contains(command);

  /// 同一功能在不同版本里可能叫不同名字，命中任意一个即可。
  bool supportsAny(Iterable<String> names) => names.any(commands.contains);
}

/// 把 `ksu_susfs` 帮助文本里的子命令抽出来。
///
/// 帮助里每个命令独占一行且带缩进，形如
/// `  add_sus_path <path>       - hide ...`。只收缩进行里的纯命令名，
/// 带冒号的说明行（`usage:`）和开关（`-h`）都不算。
Set<String> parseSusfsCommands(String usage) {
  final RegExp pattern = RegExp(r'^\s{2,}([a-z][a-z0-9_]*)\b(?!:)');
  final Set<String> commands = <String>{};
  for (final String line in usage.split('\n')) {
    final RegExpMatch? match = pattern.firstMatch(line);
    if (match == null) continue;
    commands.add(match.group(1)!);
  }
  return commands;
}

/// 解析探测脚本的输出。
///
/// 脚本用 `::key=value` 与 `::section` 标记分段，见 [susfsProbeScript]。
SusfsStatus parseSusfsProbe(String output, {String probeError = ''}) {
  String binaryPath = '';
  String kernelVersion = '';
  bool sysfsPresent = false;
  final StringBuffer show = StringBuffer();
  final StringBuffer usage = StringBuffer();
  String? section;

  for (final String line in output.split('\n')) {
    if (line.startsWith('::bin=')) {
      binaryPath = line.substring('::bin='.length).trim();
      section = null;
      continue;
    }
    if (line.startsWith('::ver=')) {
      kernelVersion = line.substring('::ver='.length).trim();
      continue;
    }
    if (line.startsWith('::sysfs=')) {
      sysfsPresent = line.substring('::sysfs='.length).trim() == '1';
      continue;
    }
    if (line == '::show' || line == '::status') {
      section = 'show';
      continue;
    }
    if (line == '::usage') {
      section = 'usage';
      continue;
    }
    if (section == 'show') {
      show.writeln(line);
    } else if (section == 'usage') {
      usage.writeln(line);
    }
  }

  final String rawShow = show.toString().trim();
  final String rawUsage = usage.toString().trim();
  final String detectedKernel = _readDetectedKernel('$rawShow\n$rawUsage');
  return SusfsStatus(
    binaryPath: binaryPath,
    kernelVersion: kernelVersion.isEmpty ? detectedKernel : kernelVersion,
    detectedKernel: detectedKernel,
    moduleVersion: _readValue(rawShow, <String>['susfs_version', 'version']),
    enabled: _readEnabled(rawShow),
    sysfsPresent: sysfsPresent,
    commands: parseSusfsCommands(rawUsage),
    rawShow: rawShow,
    rawUsage: rawUsage,
    probeError: probeError,
  );
}

/// 取工具自报的内核版本：`Detected kernel: susfs v2.4.0 (ABI: sys_reboot)`。
String _readDetectedKernel(String raw) {
  final RegExpMatch? match = RegExp(
    r'Detected kernel:\s*susfs\s+(\S+)',
    caseSensitive: false,
  ).firstMatch(raw);
  return match?.group(1)?.trim() ?? '';
}

/// 在 `key: value` 风格的输出里取第一个匹配键的值。
String _readValue(String raw, List<String> keys) {
  for (final String key in keys) {
    final RegExp pattern = RegExp(
      '^\\s*$key\\s*[:=]\\s*(\\S+)',
      multiLine: true,
      caseSensitive: false,
    );
    final RegExpMatch? match = pattern.firstMatch(raw);
    if (match != null) return match.group(1)!.trim();
  }
  return '';
}

/// 判断是否启用：兼容 `susfs_enabled: 1`、`enabled: true`、`susfs is enabled`。
bool? _readEnabled(String raw) {
  final String lowered = raw.toLowerCase();
  if (RegExp(r'(susfs[_ ]enabled|enabled)\s*[:=]\s*(1|true|on|yes)')
      .hasMatch(lowered)) {
    return true;
  }
  if (RegExp(r'(susfs[_ ]enabled|enabled)\s*[:=]\s*(0|false|off|no)')
      .hasMatch(lowered)) {
    return false;
  }
  if (lowered.contains('susfs is enabled') ||
      lowered.contains('susfs: enabled')) {
    return true;
  }
  if (lowered.contains('susfs is disabled') ||
      lowered.contains('susfs: disabled')) {
    return false;
  }
  return null;
}
