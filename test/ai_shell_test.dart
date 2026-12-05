import 'dart:convert';

import 'package:Aisupass/features/binary/domain/models/ai_shell.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('command is base64 encoded and marked with its exit code', () {
    const String command = 'cd /data/local/tmp && echo "a b" > x';
    final String built = buildAiShellCommand(command);
    final RegExpMatch? match = RegExp(r"echo '([A-Za-z0-9+/=]+)'")
        .firstMatch(built);

    expect(match, isNotNull);
    expect(utf8.decode(base64Decode(match!.group(1)!)), command);
    expect(built, contains(aiShellMarker));
    expect(built, contains(r'$?'));
  });

  test('read command starts at the requested offset', () {
    expect(buildAiShellReadCommand(0), contains(r'$(( 0 + 1 ))'));
    expect(buildAiShellReadCommand(4096), contains(r'$(( 4096 + 1 ))'));
  });

  test('read parser splits size and text', () {
    final ({int size, String text}) parsed = parseAiShellRead(
      '120\nhello\nworld\n',
    );
    expect(parsed.size, 120);
    expect(parsed.text, 'hello\nworld\n');
    expect(parseAiShellRead('').size, 0);
  });

  test('start and stop scripts touch the same shell paths', () {
    expect(aiShellStartScript, contains(aiShellInput));
    expect(aiShellStartScript, contains(aiShellOutput));
    expect(aiShellStartScript, contains('tail -f'));
    expect(aiShellStopScript, contains(aiShellPid));
  });

  test('termux package mapping covers the requested tools', () {
    for (final String tool in <String>[
      'radare2',
      'gdb',
      'lldb',
      'clang',
      'nasm',
      'nm',
      'objdump',
      'readelf',
      'apktool',
      'baksmali',
      'luac',
      'unluac',
      'nsenter',
      'lsof',
      'mountpoint',
      'busybox',
    ]) {
      expect(termuxPackages[tool], isNotNull, reason: tool);
    }
  });
}
