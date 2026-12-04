import 'dart:typed_data';

import 'package:Aisupass/features/frida/data/datasources/frida_install_datasource.dart';
import 'package:Aisupass/features/frida/domain/models/frida_install.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:flutter_test/flutter_test.dart';

pigeon.ShellExecResult _result(String stdout, {int exitCode = 0}) =>
    pigeon.ShellExecResult(
      exitCode: exitCode,
      stdout: stdout,
      stderr: '',
      durationMs: 1,
      timedOut: false,
    );

void main() {
  group('fridaArchForAbi', () {
    test('maps the ABIs Frida publishes for', () {
      expect(fridaArchForAbi('arm64-v8a'), 'arm64');
      expect(fridaArchForAbi('armeabi-v7a'), 'arm');
      expect(fridaArchForAbi('armeabi'), 'arm');
      expect(fridaArchForAbi('x86_64'), 'x86_64');
      expect(fridaArchForAbi('x86'), 'x86');
    });

    test('is case and whitespace tolerant', () {
      expect(fridaArchForAbi('  ARM64-V8A\n'), 'arm64');
    });

    test('returns null for anything else', () {
      expect(fridaArchForAbi('mips64'), isNull);
      expect(fridaArchForAbi(''), isNull);
    });
  });

  group('fridaArchForUname', () {
    test('maps uname -m output', () {
      expect(fridaArchForUname('aarch64'), 'arm64');
      expect(fridaArchForUname('armv7l'), 'arm');
      expect(fridaArchForUname('armv8l'), 'arm');
      expect(fridaArchForUname('x86_64'), 'x86_64');
      expect(fridaArchForUname('i686'), 'x86');
      expect(fridaArchForUname('riscv64'), isNull);
    });
  });

  group('release naming', () {
    test('asset name follows the official scheme', () {
      expect(
        fridaAssetName(
          version: '17.30.2',
          arch: 'arm64',
          binary: FridaBinary.server,
        ),
        'frida-server-17.30.2-android-arm64.xz',
      );
      expect(
        fridaAssetName(
          version: '17.30.2',
          arch: 'arm',
          binary: FridaBinary.inject,
        ),
        'frida-inject-17.30.2-android-arm.xz',
      );
    });

    test('download URL points at the official release path', () {
      expect(
        fridaDownloadUrl(
          version: '17.30.2',
          arch: 'arm64',
          binary: FridaBinary.server,
        ),
        'https://github.com/frida/frida/releases/download/17.30.2/'
        'frida-server-17.30.2-android-arm64.xz',
      );
    });

    test('pinned version is a plain version string', () {
      expect(RegExp(r'^\d+(\.\d+)+$').hasMatch(fridaPinnedVersion), isTrue);
      expect(fridaPinnedVersion, isNotEmpty);
    });
  });

  group('parseFridaReleaseTag', () {
    test('reads tag_name from the release payload', () {
      expect(
        parseFridaReleaseTag(<String, Object?>{'tag_name': '17.30.2'}),
        '17.30.2',
      );
    });

    test('rejects malformed or unsafe tags', () {
      expect(parseFridaReleaseTag(null), isNull);
      expect(parseFridaReleaseTag('17.30.2'), isNull);
      expect(parseFridaReleaseTag(<String, Object?>{'tag_name': 1}), isNull);
      expect(parseFridaReleaseTag(<String, Object?>{'tag_name': '  '}), isNull);
      expect(
        parseFridaReleaseTag(<String, Object?>{'tag_name': '17.30.2/../../x'}),
        isNull,
      );
    });
  });

  test('looksLikeElf accepts ELF magic and rejects everything else', () {
    expect(looksLikeElf(<int>[0x7f, 0x45, 0x4c, 0x46, 0x02]), isTrue);
    expect(looksLikeElf(<int>[0x3c, 0x21, 0x64, 0x6f]), isFalse);
    expect(looksLikeElf(<int>[0x7f, 0x45]), isFalse);
    expect(looksLikeElf(Uint8List(0)), isFalse);
  });

  group('detectArch', () {
    test('uses ro.product.cpu.abi when present', () async {
      final List<String> commands = <String>[];
      final FridaInstallDatasource datasource = FridaInstallDatasource(
        exec: (String command, int timeoutMs) async {
          commands.add(command);
          return _result('arm64-v8a\n');
        },
        execWithStdin: (
          String command,
          int timeoutMs,
          Uint8List? stdin,
        ) async => _result(''),
      );

      expect(await datasource.detectArch(), 'arm64');
      expect(commands.single, contains('getprop ro.product.cpu.abi'));
    });

    test('falls back to uname -m when getprop returns nonsense', () async {
      int calls = 0;
      final FridaInstallDatasource datasource = FridaInstallDatasource(
        exec: (String command, int timeoutMs) async {
          calls += 1;
          return calls == 1 ? _result('\n') : _result('aarch64\n');
        },
        execWithStdin: (
          String command,
          int timeoutMs,
          Uint8List? stdin,
        ) async => _result(''),
      );

      expect(await datasource.detectArch(), 'arm64');
      expect(calls, 2);
    });

    test('reports channelUnavailable instead of blaming the device', () {
      final FridaInstallDatasource datasource = FridaInstallDatasource(
        exec: (String command, int timeoutMs) async =>
            _result('', exitCode: -1),
        execWithStdin: (
          String command,
          int timeoutMs,
          Uint8List? stdin,
        ) async => _result(''),
      );

      expect(
        () => datasource.detectArch(),
        throwsA(
          isA<FridaInstallException>().having(
            (FridaInstallException error) => error.code,
            'code',
            'channelUnavailable',
          ),
        ),
      );
    });

    test('throws unknownArch with the raw values when nothing matches', () {
      final FridaInstallDatasource datasource = FridaInstallDatasource(
        exec: (String command, int timeoutMs) async =>
            _result('mips64\n', exitCode: 0),
        execWithStdin: (
          String command,
          int timeoutMs,
          Uint8List? stdin,
        ) async => _result(''),
      );

      expect(
        () => datasource.detectArch(),
        throwsA(
          isA<FridaInstallException>().having(
            (FridaInstallException error) => error.code,
            'code',
            'unknownArch',
          ),
        ),
      );
    });
  });
}
