import 'package:Aisupass/features/susfs/domain/models/susfs_status.dart';
import 'package:flutter_test/flutter_test.dart';

const String _usage = '''
usage: ksu_susfs <command> [options]

  show                                    - show current susfs settings
  add_sus_path <path>                     - hide a path from non-root processes
  add_sus_mount <path>                    - hide a mount
  enable_log 1|0                          - toggle susfs logging
  hide_sus_mnts_for_all_procs 1|0         - hide sus mounts for all processes
  avc_log_spoofing 1|0                    - spoof avc denied logs
  set_uname <release> <version>           - spoof uname strings
''';

const String _probe = '''
::bin=/data/adb/ksu/bin/ksu_susfs
::sysfs=1
::ver=v1.5.2-gki
::show
susfs_version: v1.5.2
susfs_enabled: 1
susfs feature: CONFIG_KSU_SUSFS_SUS_PATH
::usage
usage: ksu_susfs <command> [options]

  show                                    - show current susfs settings
  add_sus_path <path>                     - hide a path from non-root processes
  enable_log 1|0                          - toggle susfs logging
  set_uname <release> <version>           - spoof uname strings
''';

/// 真机（susfs v2.4.0）上的实际输出：没有 /sys/kernel/susfs，内核版本只在工具
/// 自报的 "Detected kernel" 里出现，`show` 无参数时打印的是 usage。
const String _realProbe = '''
::bin=/data/adb/ksu/bin/ksu_susfs
::sysfs=0
::show
usage: ksu_susfs <CMD> [CMD options]
help: ksu_susfs --help <CMD>  (for more details of a specific command)
Detected kernel: susfs v2.4.0 (ABI: sys_reboot)

<CMD>:
  add_sus_path <path>
  add_sus_path_loop <path>
  hide_sus_mnts_for_non_su_procs <0|1>
  enable_log [0|1]
  set_uname <release> <version> (pass 'default' for either)
  enable_avc_log_spoofing <0|1>
  show <version|enabled features>
::status
::usage
usage: ksu_susfs <CMD> [CMD options]
  hide_sus_mnts_for_non_su_procs <0|1>
  enable_log [0|1]
  enable_avc_log_spoofing <0|1>
''';

void main() {
  group('parseSusfsCommands', () {
    test('只收下划线风格的子命令', () {
      final Set<String> commands = parseSusfsCommands(_usage);
      expect(
        commands,
        containsAll(<String>[
          'show',
          'add_sus_path',
          'add_sus_mount',
          'enable_log',
          'hide_sus_mnts_for_all_procs',
          'avc_log_spoofing',
          'set_uname',
        ]),
      );
      expect(commands, isNot(contains('usage')));
    });

    test('空帮助文本不会崩', () {
      expect(parseSusfsCommands(''), isEmpty);
    });
  });

  group('parseSusfsProbe', () {
    test('读出路径、内核版本、工具版本与启用状态', () {
      final SusfsStatus status = parseSusfsProbe(_probe);

      expect(status.binaryPath, '/data/adb/ksu/bin/ksu_susfs');
      expect(status.kernelVersion, 'v1.5.2-gki');
      expect(status.moduleVersion, 'v1.5.2');
      expect(status.enabled, isTrue);
      expect(status.sysfsPresent, isTrue);
      expect(status.available, isTrue);
      expect(status.rawShow, contains('susfs feature'));
      expect(status.supports('add_sus_path'), isTrue);
      expect(status.supports('avc_log_spoofing'), isFalse);
    });

    test('新版内核没有 sysfs 目录，靠工具自报的版本仍判为可用', () {
      final SusfsStatus status = parseSusfsProbe(_realProbe);

      expect(status.binaryPath, '/data/adb/ksu/bin/ksu_susfs');
      expect(status.sysfsPresent, isFalse);
      expect(status.detectedKernel, 'v2.4.0');
      expect(status.kernelVersion, 'v2.4.0');
      expect(status.available, isTrue);
      expect(status.supports('hide_sus_mnts_for_non_su_procs'), isTrue);
      expect(status.supportsAny(<String>['enable_avc_log_spoofing']), isTrue);
      expect(status.supports('hide_sus_mnts_for_all_procs'), isFalse);
    });

    test('只有二进制、内核毫无回应的输出仍判为不可用', () {
      const String output = '::bin=/data/adb/ksu/bin/ksu_susfs\n::sysfs=0\n';

      final SusfsStatus status = parseSusfsProbe(output);

      expect(status.available, isFalse);
      expect(status.detectedKernel, isEmpty);
    });

    test('没有二进制与 sysfs 时判为不可用', () {
      const SusfsStatus status = SusfsStatus();
      expect(status.available, isFalse);
      expect(status.failed, isFalse);
    });

    test('探测失败带原因', () {
      final SusfsStatus status = parseSusfsProbe('', probeError: 'channel');
      expect(status.failed, isTrue);
      expect(status.available, isFalse);
    });

    test('启用状态的几种写法都能识别', () {
      expect(parseSusfsProbe('::show\nenabled: true').enabled, isTrue);
      expect(parseSusfsProbe('::show\nsusfs is enabled').enabled, isTrue);
      expect(parseSusfsProbe('::show\nsusfs_enabled: 0').enabled, isFalse);
      expect(parseSusfsProbe('::show\nnothing here').enabled, isNull);
    });
  });
}
