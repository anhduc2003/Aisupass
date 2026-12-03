import 'package:Aisupass/core/providers/adb_shell_provider.dart';
import 'package:Aisupass/generated/adb_shell.g.dart';
import 'package:flutter_test/flutter_test.dart';

/// 只实现看门狗用到的两个调用，其余一律走 `noSuchMethod`。
class _FakeNative implements AdbShellNative {
  _FakeNative({this.connected = false, this.everConnected = false, this.linked});

  bool connected;
  bool everConnected;

  /// `reconnect()` 的返回值；为 null 时回 `connected`。
  bool? linked;

  int connectionCalls = 0;
  int reconnectCalls = 0;

  @override
  Future<ShellConnection> connection() async {
    connectionCalls++;
    return ShellConnection(
      connected: connected,
      uid: connected ? 2000 : -1,
      everConnected: everConnected,
    );
  }

  @override
  Future<bool> reconnect(int timeoutMs) async {
    reconnectCalls++;
    return linked ?? connected;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('从没配对过时不发起重连，避免每轮白跑 mDNS 发现', () async {
    final fake = _FakeNative();
    final watchdog = AdbLinkWatchdog(native: fake, onLinkChanged: () {});

    await watchdog.check();

    expect(fake.connectionCalls, 1);
    expect(fake.reconnectCalls, 0);
  });

  test('配对过但掉线时重连一次，并把结果回报给界面', () async {
    final fake = _FakeNative(everConnected: true);
    int changes = 0;
    final watchdog = AdbLinkWatchdog(
      native: fake,
      onLinkChanged: () => changes++,
    );

    await watchdog.check();

    expect(fake.reconnectCalls, 1);
    expect(changes, 1);
  });

  test('链路稳定时只在第一次变化通知界面，之后的心跳不重绘', () async {
    final fake = _FakeNative(connected: true, everConnected: true, linked: true);
    int changes = 0;
    final watchdog = AdbLinkWatchdog(
      native: fake,
      onLinkChanged: () => changes++,
    );

    await watchdog.check();
    await watchdog.check();

    expect(fake.reconnectCalls, 2);
    expect(changes, 1);
  });

  test('命令失败后的补救会被节流，不会连点成串', () async {
    final fake = _FakeNative(connected: true, everConnected: true, linked: true);
    final watchdog = AdbLinkWatchdog(native: fake, onLinkChanged: () {});

    watchdog.kick();
    watchdog.kick();
    watchdog.kick();
    await pumpEventQueue();

    expect(fake.reconnectCalls, 1);
  });
}
