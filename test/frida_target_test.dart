import 'package:Aisupass/features/frida/domain/models/frida_target.dart';
import 'package:flutter_test/flutter_test.dart';

const String _ps = '''
  PID NAME
    1 init
  420 android.hardware.audio.service
  551 system_server
 1002 com.android.systemui
 2001 com.google.android.gms
 3312 com.android.settings
 4100 com.garena.kvyn
 4110 com.garena.kvyn:push
 5000 org.supass.ai_su_pass
 6100 kworker/0:1
''';

void main() {
  group('parseFridaTargets', () {
    test('keeps user apps and drops system processes', () {
      final List<FridaTarget> targets = parseFridaTargets(_ps);
      final List<String> names = targets
          .map((FridaTarget t) => t.name)
          .toList();

      expect(names, contains('com.garena.kvyn'));
      expect(names, contains('com.garena.kvyn:push'));
      expect(names, contains('org.supass.ai_su_pass'));
      expect(names, isNot(contains('system_server')));
      expect(names, isNot(contains('com.android.systemui')));
      expect(names, isNot(contains('com.google.android.gms')));
      expect(names, isNot(contains('kworker/0:1')));
      expect(names, isNot(contains('init')));
    });

    test('carries the pid and puts the foreground app first', () {
      final List<FridaTarget> targets = parseFridaTargets(
        _ps,
        foreground: 'com.garena.kvyn',
      );

      expect(targets.first.name, 'com.garena.kvyn');
      expect(targets.first.pid, '4100');
      expect(targets.first.foreground, isTrue);
      expect(targets[1].foreground, isFalse);
    });

    test('adds the foreground package even when ps has not caught up', () {
      final List<FridaTarget> targets = parseFridaTargets(
        _ps,
        foreground: 'com.example.fresh',
      );

      expect(targets.first.name, 'com.example.fresh');
      expect(targets.first.foreground, isTrue);
      expect(targets.first.pid, isEmpty);
    });

    test('tolerates empty and malformed output', () {
      expect(parseFridaTargets(''), isEmpty);
      expect(parseFridaTargets('  PID NAME\nnot a row\n'), isEmpty);
    });
  });

  group('parseFridaForeground', () {
    test('reads topResumedActivity', () {
      const String dumpsys =
          '  topResumedActivity=ActivityRecord{2b4c1fd u0 '
          'com.garena.kvyn/.MainActivity t42}\n';

      expect(parseFridaForeground(dumpsys), 'com.garena.kvyn');
    });

    test('reads mResumedActivity', () {
      const String dumpsys =
          'mResumedActivity: ActivityRecord{11 u0 org.supass.ai_su_pass/.Main '
          't7}';

      expect(parseFridaForeground(dumpsys), 'org.supass.ai_su_pass');
    });

    test('returns empty when there is no resumed activity', () {
      expect(parseFridaForeground(''), isEmpty);
      expect(parseFridaForeground('mFocusedApp=null'), isEmpty);
    });
  });
}
