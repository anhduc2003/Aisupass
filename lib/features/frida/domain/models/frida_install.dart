/// Frida 自动安装用到的纯函数：设备架构映射、发布包命名、ELF 校验。
///
/// 只做「把设备信息翻译成官方发布包名」这一件事，方便单独测试，也避免把
/// 字符串拼装散在数据源里。
library;

/// 要装到设备上的 Frida 可执行文件。
enum FridaBinary {
  server('frida-server'),
  inject('frida-inject');

  const FridaBinary(this.baseName);

  final String baseName;
}

/// GitHub API 不可用（限流、离线）时回退的版本号。
///
/// 固定一个验证过的版本，比「猜最新」可靠：下载地址是官方 release 的固定
/// 路径，离线时也不会指到不存在的文件。
const String fridaPinnedVersion = '17.30.2';

/// 官方发布页地址；安装前给用户看清从哪里下载。
const String fridaReleasesApiUrl =
    'https://api.github.com/repos/frida/frida/releases/latest';

/// `getprop ro.product.cpu.abi` 的值 → 发布包里的架构后缀。
///
/// 只认 Frida 实际发布过的四种；认不出就返回 null，由调用方说明「认不出」，
/// 而不是装错架构的二进制。
String? fridaArchForAbi(String abi) {
  switch (abi.trim().toLowerCase()) {
    case 'arm64-v8a':
      return 'arm64';
    case 'armeabi-v7a':
    case 'armeabi':
      return 'arm';
    case 'x86_64':
      return 'x86_64';
    case 'x86':
      return 'x86';
  }
  return null;
}

/// `uname -m` 的值 → 架构后缀，作为 `getprop` 读不到时的回退。
String? fridaArchForUname(String machine) {
  switch (machine.trim().toLowerCase()) {
    case 'aarch64':
    case 'arm64':
      return 'arm64';
    case 'armv7l':
    case 'armv8l':
    case 'arm':
      return 'arm';
    case 'x86_64':
    case 'amd64':
      return 'x86_64';
    case 'i686':
    case 'i386':
    case 'x86':
      return 'x86';
  }
  return null;
}

/// 发布包文件名，例如 `frida-server-17.30.2-android-arm64.xz`。
String fridaAssetName({
  required String version,
  required String arch,
  required FridaBinary binary,
}) => '${binary.baseName}-$version-android-$arch.xz';

/// 官方 release 的固定下载地址（不经 API，重定向到 CDN）。
String fridaDownloadUrl({
  required String version,
  required String arch,
  required FridaBinary binary,
}) =>
    'https://github.com/frida/frida/releases/download/$version/'
    '${fridaAssetName(version: version, arch: arch, binary: binary)}';

/// 从 GitHub release JSON 里取版本号；结构不对就返回 null。
String? parseFridaReleaseTag(Object? json) {
  if (json is! Map) return null;
  final Object? tag = json['tag_name'];
  if (tag is! String) return null;
  final String trimmed = tag.trim();
  if (trimmed.isEmpty) return null;
  // 只接受纯版本号，避免把 tag 拼进 URL 时带进路径分隔符。
  return RegExp(r'^\d+(\.\d+)+$').hasMatch(trimmed) ? trimmed : null;
}

/// 解压后的内容是不是 ELF 可执行文件。
///
/// 下载到的 `.xz` 解出来若不是 ELF（比如拿到一段 HTML 错误页），宁可不装。
bool looksLikeElf(List<int> bytes) =>
    bytes.length > 4 &&
    bytes[0] == 0x7f &&
    bytes[1] == 0x45 &&
    bytes[2] == 0x4c &&
    bytes[3] == 0x46;

/// 安装过程中上报的阶段，供界面显示进度。
enum FridaInstallStage { detect, resolve, download, decompress, push, done }

/// 一次安装阶段事件，界面据此显示进度。
class FridaInstallEvent {
  const FridaInstallEvent(this.stage, {this.asset = '', this.percent = -1});

  final FridaInstallStage stage;
  final String asset;

  /// 下载进度百分比；非下载阶段是 -1。
  final int percent;
}

/// 安装结果：装了哪个版本、落在哪两个路径。
class FridaInstallResult {
  const FridaInstallResult({
    required this.version,
    required this.arch,
    required this.serverPath,
    required this.injectPath,
  });

  final String version;
  final String arch;
  final String serverPath;
  final String injectPath;
}
