/// 设备上可以被注入的进程。
///
/// 名字来自 `ps -A -o PID,NAME`：Android 上应用进程名通常就是包名，但
/// 多进程应用（:push、:remote 等）会带后缀，所以这里同时带上 PID——注入时
/// 用 PID 比用名字更不容易打错目标。
class FridaTarget {
  const FridaTarget({
    required this.pid,
    required this.name,
    this.foreground = false,
  });

  final String pid;
  final String name;

  /// 当前处于前台的包，界面上排在第一位。
  final bool foreground;
}

/// 不应该出现在「你的应用」列表里的进程前缀：系统与厂商常驻进程。
const List<String> _systemPrefixes = <String>[
  'android.',
  'com.android.',
  'com.google.android.',
  'com.google.',
  'com.qualcomm.',
  'com.mediatek.',
  'com.sec.',
  'com.samsung.',
  'com.miui.',
  'com.xiaomi.',
  'vendor.',
  'system.',
  'com.googlecode.',
];

bool _isUserProcess(String name) {
  if (!name.contains('.')) return false;
  if (name.startsWith('/')) return false;
  for (final String prefix in _systemPrefixes) {
    if (name.startsWith(prefix)) return false;
  }
  return true;
}

/// 解析 `ps -A -o PID,NAME`；[foreground] 包名会被标记并排在最前。
List<FridaTarget> parseFridaTargets(String psOutput, {String foreground = ''}) {
  final Map<String, FridaTarget> byName = <String, FridaTarget>{};
  for (final String line in psOutput.split('\n')) {
    final RegExpMatch? match = RegExp(r'^\s*(\d+)\s+(\S.*)$').firstMatch(line);
    if (match == null) continue;
    final String pid = match.group(1)!;
    final String name = match.group(2)!.trim();
    if (pid == '0' || !_isUserProcess(name)) continue;
    byName[name] = FridaTarget(
      pid: pid,
      name: name,
      foreground: foreground.isNotEmpty && name == foreground,
    );
  }
  final String fg = foreground.trim();
  if (fg.isNotEmpty && !byName.containsKey(fg)) {
    // 前台包还没进列表（刚启动、ps 快照晚一拍）也要能选到。
    byName[fg] = FridaTarget(pid: '', name: fg, foreground: true);
  }
  final List<FridaTarget> targets = byName.values.toList(growable: false);
  targets.sort((FridaTarget a, FridaTarget b) {
    if (a.foreground != b.foreground) return a.foreground ? -1 : 1;
    return a.name.compareTo(b.name);
  });
  return targets;
}

/// 从 `dumpsys activity activities` 里取前台包名，取不到返回空串。
///
/// 行形如 `topResumedActivity=ActivityRecord{123 u0 com.foo/.Main t42}`，
/// 包名在 `u0 ` 之后、`/` 之前。
String parseFridaForeground(String dumpsysOutput) {
  final RegExpMatch? match = RegExp(
    r'(?:topResumedActivity|mResumedActivity)[^\n]*?\su\d+\s+([A-Za-z0-9_.]+)/',
  ).firstMatch(dumpsysOutput);
  return match?.group(1) ?? '';
}
