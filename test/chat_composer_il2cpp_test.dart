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

/// 可控的目标应用：记住最后一次选择，测试里直接断言。
class _Target extends Il2CppTarget {
  _Target(this.initial);

  final String initial;
  String? lastSelected;

  @override
  Future<String> build() async => initial;

  @override
  Future<void> select(String package) async {
    lastSelected = package;
    state = AsyncData<String>(package.trim());
  }
}

Future<_Target> _pumpComposer(WidgetTester tester, {String target = ''}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final _Target selection = _Target(target);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatSkillsProvider.overrideWith(_Skills.new),
        il2CppTargetProvider.overrideWith(() => selection),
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
  return selection;
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('composer shows a visible IL2CPP app chip and opens picker', (
    WidgetTester tester,
  ) async {
    await _pumpComposer(tester);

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

  testWidgets('picker offers a no-app option that clears the target', (
    WidgetTester tester,
  ) async {
    final _Target selection = await _pumpComposer(
      tester,
      target: 'com.example.game',
    );
    expect(find.text('Example'), findsOneWidget);

    await tester.tap(find.text('Example'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // 打开后 chip 仍显示 Example，列表里的行要单独找。
    final Finder row = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Example'),
    );
    expect(row, findsOneWidget);
    expect(find.text('Không chọn ứng dụng'), findsOneWidget);
    // 「不选应用」排在最前，选中的 app 有勾。
    expect(
      tester.getTopLeft(find.text('Không chọn ứng dụng')).dy,
      lessThan(tester.getTopLeft(row).dy),
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(find.text('Không chọn ứng dụng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(selection.lastSelected, '');
    expect(find.text('Chọn app'), findsOneWidget);
  });

  testWidgets('no-app row is checked when nothing is selected', (
    WidgetTester tester,
  ) async {
    await _pumpComposer(tester);

    await tester.tap(find.text('Chọn app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final Finder none = find.text('Không chọn ứng dụng');
    expect(none, findsOneWidget);
    final Finder check = find.byIcon(Icons.check_rounded);
    expect(check, findsOneWidget);
    expect(
      tester.getCenter(check).dy,
      closeTo(tester.getCenter(none).dy, 2),
      reason: 'the check belongs to the no-app row',
    );
  });

  testWidgets('selected chip has a close button that clears the target', (
    WidgetTester tester,
  ) async {
    final _Target selection = await _pumpComposer(
      tester,
      target: 'com.example.game',
    );
    expect(find.text('Example'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(selection.lastSelected, '');
    expect(find.text('Chọn app'), findsOneWidget);
  });
}
