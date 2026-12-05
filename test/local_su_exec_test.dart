import 'dart:io';
import 'dart:typed_data';

import 'package:Aisupass/core/utils/local_su_exec.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:flutter_test/flutter_test.dart';

void main() {
  const LocalSu localSu = LocalSu();

  test('runs a command through the injected binary', () async {
    final pigeon.ShellExecResult result = await localSu.run(
      'echo hello',
      5000,
      null,
      binaryOverride: '/bin/sh',
    );

    expect(result.exitCode, 0);
    expect(result.stdout.trim(), 'hello');
    expect(result.timedOut, isFalse);
  });

  test('feeds stdin to the command', () async {
    final pigeon.ShellExecResult result = await localSu.run(
      'cat',
      5000,
      Uint8List.fromList('binary-payload'.codeUnits),
      binaryOverride: '/bin/sh',
    );

    expect(result.stdout, 'binary-payload');
  });

  test('reports the exit code and stderr', () async {
    final pigeon.ShellExecResult result = await localSu.run(
      'echo boom >&2; exit 7',
      5000,
      null,
      binaryOverride: '/bin/sh',
    );

    expect(result.exitCode, 7);
    expect(result.stderr.trim(), 'boom');
  });

  test('kills the command and flags the timeout', () async {
    final pigeon.ShellExecResult result = await localSu.run(
      'sleep 5',
      300,
      null,
      binaryOverride: '/bin/sh',
    );

    expect(result.timedOut, isTrue);
    expect(result.exitCode, -1);
  });

  test('isRoot reads the uid the binary prints', () async {
    final Directory dir = await Directory.systemTemp.createTemp('local_su');
    addTearDown(() => dir.delete(recursive: true));

    final File okScript = File('${dir.path}/root_ok.sh')
      ..writeAsStringSync('#!/bin/sh\necho 0\n');
    final File noScript = File('${dir.path}/root_no.sh')
      ..writeAsStringSync('#!/bin/sh\necho 1000\n');
    Process.runSync('chmod', <String>['755', okScript.path, noScript.path]);

    expect(await const LocalSu().isRoot(binaryOverride: okScript.path), isTrue);
    expect(
      await const LocalSu().isRoot(binaryOverride: noScript.path),
      isFalse,
    );
  });

  test('a missing binary is reported as channel failure', () async {
    final pigeon.ShellExecResult result = await localSu.run(
      'echo never',
      1000,
      null,
      binaryOverride: '/nonexistent/su',
    );

    expect(result.exitCode, -1);
    expect(result.stderr, isNotEmpty);
  });
}
