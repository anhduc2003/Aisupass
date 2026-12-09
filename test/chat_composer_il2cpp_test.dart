import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/chat_widgets/chat_input_bar.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/app_catalog.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _Skills extends ChatSkillsNotifier {
  @override
  Future<ChatSkillsState> build() async => const ChatSkillsState(loaded: true);
}

class _Target extends Il2CppTarget {
  @override
  Future<String> build() async => '';
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('composer shows a visible IL2CPP app chip and opens picker', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatSkillsProvider.overrideWith(_Skills.new),
          il2CppTargetProvider.overrideWith(_Target.new),
          installedAppsProvider.overrideWith(
            (Ref ref) async => const <InstalledApp>[],
          ),
          il2CppAppChoicesProvider.overrideWith(
            (Ref ref) async => const <Il2CppAppChoice>[
              Il2CppAppChoice(package: 'com.example.game', label: 'Example'),
            ],
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (BuildContext context, Widget? child) => MaterialApp(
            locale: const Locale('vi'),
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: FlutterSmartDialog.init(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: ChatInputBar(
                    streaming: false,
                    onSend: (String text, List<dynamic> attachments) {},
                    onStop: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final Finder chip = find.text('Chọn app');
    expect(chip, findsOneWidget);
    final Size size = tester.getSize(chip);
    expect(size.width, greaterThan(20), reason: 'chip must not collapse');

    await tester.tap(chip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Example'), findsOneWidget);
    expect(find.text('com.example.game'), findsOneWidget);
  });
}
