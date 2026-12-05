import 'dart:convert';

import 'package:Aisupass/core/utils/stellar_boot_script.dart';
import 'package:flutter_test/flutter_test.dart';

const String _token =
    '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

void main() {
  test('script reads the token from the app preferences first', () {
    final String script = buildStellarBootScript(embeddedToken: _token);

    expect(script, startsWith('#!/system/bin/sh'));
    expect(
      script,
      contains('/data/data/\$PKG/shared_prefs/FlutterSharedPreferences.xml'),
    );
    expect(script, contains('flutter.stellar_service_token'));
    expect(script, contains("TOKEN='$_token'"));
    expect(script, contains('libstellar_svc.so'));
    expect(script, contains('--svc-token="\$TOKEN"'));
    expect(script, contains('sleep 10'));
  });

  test('an invalid token is never written into the script', () {
    final String script = buildStellarBootScript(
      embeddedToken: 'not-a-token; rm -rf /',
    );

    expect(script, isNot(contains('rm -rf')));
    expect(script, isNot(contains("TOKEN='")));
    expect(script, contains('exit 0'));
  });

  test('install command base64-encodes the script', () {
    final String script = buildStellarBootScript(embeddedToken: _token);
    final String command = buildInstallCommand(script);
    final RegExpMatch? match = RegExp("echo '([A-Za-z0-9+/=]+)'")
        .firstMatch(command);

    expect(match, isNotNull);
    expect(utf8.decode(base64Decode(match!.group(1)!)), script);
    expect(command, contains(stellarBootScriptPath));
    expect(command, contains('chmod 755'));
  });

  test('check and remove commands point at the same path', () {
    expect(stellarBootCheckCommand, contains(stellarBootScriptPath));
    expect(stellarBootRemoveCommand, contains(stellarBootScriptPath));
    expect(stellarBootRemoveCommand, contains('rm -f'));
  });
}
