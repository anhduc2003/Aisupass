/// Frida 运行环境状态。
///
/// 只描述探测到的内容：frida-server 是否在、版本、进程号，以及 frida-inject
/// 是否可用。缺哪一环就在界面上说清缺哪一环，不做「大概能跑」的假设。
class FridaStatus {
  const FridaStatus({
    this.serverPath = '',
    this.serverVersion = '',
    this.pid = '',
    this.injectPath = '',
    this.probeError = '',
  });

  /// frida-server 的可执行文件路径，空串表示没找到。
  final String serverPath;

  /// `frida-server --version` 的输出。
  final String serverVersion;

  /// 正在运行的 frida-server 进程号，空串表示没在跑。
  final String pid;

  /// frida-inject 的路径，空串表示没找到。
  final String injectPath;

  /// 命令通道错误。
  final String probeError;

  bool get serverAvailable => serverPath.isNotEmpty;
  bool get running => pid.isNotEmpty;
  bool get canInject => injectPath.isNotEmpty;
  bool get failed => probeError.isNotEmpty;
}

/// 解析探测脚本输出（`::key=value` 分段）。
FridaStatus parseFridaProbe(String output, {String probeError = ''}) {
  String serverPath = '';
  String serverVersion = '';
  String pid = '';
  String injectPath = '';

  for (final String line in output.split('\n')) {
    if (line.startsWith('::bin=')) {
      serverPath = line.substring(6).trim();
    } else if (line.startsWith('::ver=')) {
      serverVersion = line.substring(6).trim();
    } else if (line.startsWith('::pid=')) {
      pid = line.substring(6).trim();
    } else if (line.startsWith('::inject=')) {
      injectPath = line.substring(9).trim();
    }
  }

  return FridaStatus(
    serverPath: serverPath,
    serverVersion: serverVersion,
    pid: pid,
    injectPath: injectPath,
    probeError: probeError,
  );
}

/// 探测脚本：只读，不改设备状态。
const String fridaProbeScript = r'''
F=''
for p in /data/local/tmp/frida-server /data/adb/modules/*/frida-server /data/adb/frida/frida-server; do
  if [ -x "$p" ]; then F="$p"; break; fi
done
if [ -z "$F" ]; then
  C=$(command -v frida-server 2>/dev/null)
  if [ -n "$C" ]; then F="$C"; fi
fi
echo "::bin=$F"
if [ -n "$F" ]; then
  V=$("$F" --version 2>&1 | head -n 1)
  echo "::ver=$V"
fi
P=$(pgrep -x frida-server 2>/dev/null | head -n 1)
echo "::pid=$P"
I=''
for p in /data/local/tmp/frida-inject /data/adb/modules/*/frida-inject; do
  if [ -x "$p" ]; then I="$p"; break; fi
done
if [ -z "$I" ]; then
  C=$(command -v frida-inject 2>/dev/null)
  if [ -n "$C" ]; then I="$C"; fi
fi
echo "::inject=$I"
''';

/// 脚本写入设备的路径；注入时传这个路径给 frida-inject。
const String fridaRemoteScriptPath = '/data/local/tmp/aisupass_hook.js';

/// 内置脚本模板：让用户不必从空白开始，也不是替他决定要 hook 什么。
const Map<String, String> fridaScriptTemplates = <String, String>{
  'java': '''
Java.perform(function () {
  var Activity = Java.use('android.app.Activity');
  Activity.onCreate.overload('android.os.Bundle').implementation = function (b) {
    console.log('[aisupass] onCreate ' + this.getClass().getName());
    return this.onCreate(b);
  };
});
''',
  'native': '''
var dlopen = Module.findExportByName(null, 'dlopen');
if (dlopen) {
  Interceptor.attach(dlopen, {
    onEnter: function (args) {
      console.log('[aisupass] dlopen ' + args[0].readCString());
    }
  });
}
''',
};
