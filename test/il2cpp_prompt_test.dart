import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedTarget extends Il2CppTarget {
  @override
  Future<String> build() async => 'com.example.game';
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
}

class _EmptyTarget extends Il2CppTarget {
  @override
  Future<String> build() async => '';
}
