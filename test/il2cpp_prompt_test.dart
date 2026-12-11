import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/il2cpp/data/il2cpp_analyzer.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FixedTarget extends Il2CppTarget {
  @override
  Future<String> build() async => 'com.example.game';
}

class _EmptyTarget extends Il2CppTarget {
  @override
  Future<String> build() async => '';
}

Future<pigeon.ShellExecResult> _noop(String command, int timeoutMs) async =>
    pigeon.ShellExecResult(
      exitCode: 0,
      stdout: '',
      stderr: '',
      durationMs: 0,
      timedOut: false,
    );

class _FakeAnalyzer extends Il2CppAnalyzer {
  _FakeAnalyzer()
    : super(
        files: DeviceFileDatasource(exec: _noop),
        exec: _noop,
      );
}

void main() {
  test('system prompt names the app picked in the composer', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [il2CppTargetProvider.overrideWith(_FixedTarget.new)],
    );
    addTearDown(container.dispose);
    await container.read(il2CppTargetProvider.future);

    final String prompt = container.read(chatSystemPromptProvider);
    expect(prompt, contains('## IL2CPP target'));
    expect(prompt, contains('com.example.game'));
  });

  test('no target section when nothing is selected', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [il2CppTargetProvider.overrideWith(_EmptyTarget.new)],
    );
    addTearDown(container.dispose);
    await container.read(il2CppTargetProvider.future);
    expect(
      container.read(chatSystemPromptProvider),
      isNot(contains('## IL2CPP target')),
    );
  });

  test('clearing the target drops the remembered package too', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final _FakeAnalyzer analyzer = _FakeAnalyzer();
    final ProviderContainer container = ProviderContainer(
      overrides: [il2CppAnalyzerProvider.overrideWithValue(analyzer)],
    );
    addTearDown(container.dispose);

    await container
        .read(preferencesStoreProvider)
        .write<String>(il2CppTargetKey, 'com.example.game');
    expect(
      await container.read(il2CppTargetProvider.future),
      'com.example.game',
    );
    expect(
      container.read(chatSystemPromptProvider),
      contains('com.example.game'),
    );

    await container.read(il2CppTargetProvider.notifier).select('');

    expect(analyzer.lastPackage, isNull);
    expect(
      container.read(chatSystemPromptProvider),
      isNot(contains('## IL2CPP target')),
    );
  });
}
