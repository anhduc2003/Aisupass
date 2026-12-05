/// 开机自启脚本：让 Stellar 特权服务在每次开机后自己跑起来。
///
/// 设备已经 root（KernelSU / Magisk），`/data/adb/service.d/*.sh` 会在开机后期
/// 以 root 执行。把脚本放到那里，就不必每次开机都重新配一次无线调试——这也是
/// 命令通道断掉时唯一能自救的办法（拉起服务本身需要一条已存在的通道）。
library;

import 'dart:convert';

/// 脚本落点。
const String stellarBootScriptPath = '/data/adb/service.d/aisupass_stellar.sh';

/// 自启脚本等待 `pm` 就绪的上限：90 次 × 2 秒。
const int stellarBootPmRetries = 90;

/// 应用包名。
const String stellarBootPackage = 'org.supass.ai_su_pass';

/// 服务日志；出问题时用户和助手都能直接看。
const String stellarBootLogPath = '/data/local/tmp/aisupass_stellar.log';

/// 生成自启脚本。
///
/// token 优先从应用自己的 shared_preferences 里读，读不到才用 [embeddedToken]：
/// 重装应用会换 token，写死的值会过期，而脚本读文件就能自己跟上。
String buildStellarBootScript({required String embeddedToken}) {
  final String token = _safeToken(embeddedToken);
  final StringBuffer script = StringBuffer()
    ..writeln('#!/system/bin/sh')
    ..writeln('# Aisupass: giữ Stellar sống sau mỗi lần khởi động máy.')
    ..writeln(
      '# KernelSU/Magisk chạy file này bằng root từ $stellarBootScriptPath',
    )
    ..writeln('PKG=$stellarBootPackage')
    ..writeln('LOG=$stellarBootLogPath')
    ..writeln('PREF=/data/data/\$PKG/shared_prefs/FlutterSharedPreferences.xml')
    ..writeln(
      'TOKEN=\$(sed -n '
      "'s/.*name=\"flutter.stellar_service_token\">\\([0-9a-f]\\{64\\}\\)<.*/\\1/p' "
      '"\$PREF" 2>/dev/null | head -n 1)',
    );
  if (token.isNotEmpty) {
    // 脚本里只用单引号包 token：它是十六进制，没有需要转义的字符。
    script
      ..writeln("[ -n \"\$TOKEN\" ] || TOKEN='$token'")
      ..writeln('[ -n "\$TOKEN" ] || exit 0');
  } else {
    script.writeln('[ -n "\$TOKEN" ] || exit 0');
  }
  script
    ..writeln('i=0')
    ..writeln('while [ \$i -lt $stellarBootPmRetries ]; do')
    ..writeln(
      '  APK=\$(pm path \$PKG 2>/dev/null | head -n 1 | sed "s/^package://")',
    )
    ..writeln('  [ -n "\$APK" ] && break')
    ..writeln('  i=\$((i + 1))')
    ..writeln('  sleep 2')
    ..writeln('done')
    ..writeln('[ -n "\$APK" ] || exit 0')
    ..writeln('LIB=\${APK%/*}/lib/arm64')
    ..writeln('while true; do')
    ..writeln('  [ -x "\$LIB/libstellar_svc.so" ] || exit 0')
    ..writeln(
      '  "\$LIB/libstellar_svc.so" --svc-token="\$TOKEN" >>"\$LOG" 2>&1',
    )
    ..writeln('  sleep 10')
    ..writeln('done');
  return script.toString();
}

/// 安装命令：base64 落盘，避免多行脚本在 shell 引号里被拆坏。
String buildInstallCommand(String script) {
  final String encoded = base64Encode(utf8.encode(script));
  return 'mkdir -p /data/adb/service.d && '
      'echo \'$encoded\' | base64 -d > $stellarBootScriptPath && '
      'chmod 755 $stellarBootScriptPath && '
      '[ -f $stellarBootScriptPath ] && echo ok';
}

/// 卸载命令。
const String stellarBootRemoveCommand =
    'rm -f $stellarBootScriptPath && echo ok';

/// 判断是否已安装的只读命令。
const String stellarBootCheckCommand =
    '[ -f $stellarBootScriptPath ] && echo 1 || echo 0';

/// 只接受 64 位小写十六进制 token；其他内容一律不写进脚本。
String _safeToken(String token) {
  final String trimmed = token.trim();
  if (trimmed.length != 64) return '';
  for (int i = 0; i < trimmed.length; i++) {
    final int code = trimmed.codeUnitAt(i);
    final bool digit = code >= 0x30 && code <= 0x39;
    final bool lower = code >= 0x61 && code <= 0x66;
    if (!digit && !lower) return '';
  }
  return trimmed;
}
