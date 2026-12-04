import 'package:Aisupass/features/frida/domain/models/frida_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseFridaProbe', () {
    test('reads the binary, version, pid and injector markers', () {
      const String output =
          '::bin=/data/local/tmp/frida-server\n'
          '::ver=16.1.4\n'
          '::pid=12345\n'
          '::inject=/data/local/tmp/frida-inject\n';

      final FridaStatus status = parseFridaProbe(output);

      expect(status.serverPath, '/data/local/tmp/frida-server');
      expect(status.serverAvailable, isTrue);
      expect(status.serverVersion, '16.1.4');
      expect(status.pid, '12345');
      expect(status.running, isTrue);
      expect(status.injectPath, '/data/local/tmp/frida-inject');
      expect(status.canInject, isTrue);
      expect(status.failed, isFalse);
    });

    test('empty markers mean nothing was found', () {
      const String output = '::bin=\n::pid=\n::inject=\n';

      final FridaStatus status = parseFridaProbe(output);

      expect(status.serverAvailable, isFalse);
      expect(status.running, isFalse);
      expect(status.canInject, isFalse);
      expect(status.serverVersion, isEmpty);
      expect(status.failed, isFalse);
    });

    test('no markers at all leaves a blank status', () {
      final FridaStatus status = parseFridaProbe('sh: su: not found');

      expect(status.serverPath, isEmpty);
      expect(status.pid, isEmpty);
      expect(status.injectPath, isEmpty);
      expect(status.failed, isFalse);
    });

    test('probe error is carried through', () {
      final FridaStatus status = parseFridaProbe('', probeError: 'timeout');

      expect(status.failed, isTrue);
      expect(status.probeError, 'timeout');
      expect(status.serverAvailable, isFalse);
    });

    test('trims whitespace around marker values', () {
      final FridaStatus status = parseFridaProbe(
        '::bin= /data/x/frida-server \n',
      );

      expect(status.serverPath, '/data/x/frida-server');
    });
  });

  test('script templates exist and name the remote script path', () {
    expect(fridaScriptTemplates.containsKey('java'), isTrue);
    expect(fridaScriptTemplates.containsKey('native'), isTrue);
    expect(fridaScriptTemplates['java'], contains('Java.perform'));
    expect(fridaScriptTemplates['native'], contains('Interceptor.attach'));
    expect(fridaRemoteScriptPath, '/data/local/tmp/aisupass_hook.js');
  });

  test('probe script only inspects the device', () {
    expect(fridaProbeScript, contains('pgrep -x frida-server'));
    expect(fridaProbeScript, isNot(contains('pkill')));
    expect(fridaProbeScript, isNot(contains('setsid')));
  });
}
