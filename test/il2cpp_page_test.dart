import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/app_catalog.dart';
import 'package:Aisupass/features/il2cpp/data/il2cpp_analyzer.dart';
import 'package:Aisupass/features/il2cpp/presentation/pages/il2cpp_page.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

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

  @override
  Future<Map<String, Object?>> listApps({
    String query = '',
    int limit = 80,
  }) async => <String, Object?>{
    'count': 1,
    'apps': <Map<String, Object?>>[
      <String, Object?>{'package': 'com.example.game', 'label': 'Example Game'},
    ],
  };

  @override
  Future<Map<String, Object?>> probe(String package) async => <String, Object?>{
    'package': package,
    'uid': '0',
    'apks': <Map<String, Object?>>[
      <String, Object?>{
        'apk': '/data/app/base.apk',
        'metadataEntry': 'assets/bin/Data/Managed/Metadata/global-metadata.dat',
        'libEntry': 'lib/arm64-v8a/libil2cpp.so',
      },
    ],
    'unity': true,
    'metadata': <String, Object?>{
      'metadataVersion': '29',
      'types': 12,
      'methods': 34,
      'fields': 56,
      'images': 1,
      'imageNames': <String>['Assembly-CSharp.dll'],
    },
    'lib': <String, Object?>{
      'entry': 'lib/arm64-v8a/libil2cpp.so',
      'compressedBytes': 100,
      'uncompressedBytes': 200,
    },
  };

  @override
  Future<Map<String, Object?>> dump({
    String package = '',
    String filter = '',
    int limit = 800,
    bool includeFields = false,
  }) async => <String, Object?>{
    'matched': 1,
    'returned': 1,
    'types': <Map<String, Object?>>[
      <String, Object?>{
        'type': 'Game.Player',
        'methods': <String>['Update token=0x6000002 params=0'],
      },
    ],
  };

  @override
  Future<Map<String, Object?>> search({
    String package = '',
    required String query,
    int limit = 60,
  }) async => <String, Object?>{
    'matched': 1,
    'results': <Map<String, Object?>>[
      <String, Object?>{
        'type': 'Game.Player',
        'methods': <String>['Update'],
      },
    ],
  };
}

ProviderContainer _container() {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      il2CppAnalyzerProvider.overrideWithValue(_FakeAnalyzer()),
      installedAppsProvider.overrideWith(
        (Ref ref) async => const <InstalledApp>[],
      ),
    ],
  );
  container.listen(il2CppTargetProvider, (_, _) {});
  return container;
}

Future<void> _pump(WidgetTester tester, ProviderContainer container) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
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
          home: const Il2CppPage(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('chọn app, probe và thấy thống kê metadata', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = _container();
    addTearDown(container.dispose);
    await _pump(tester, container);

    expect(find.text('IL2CPP Dumper'), findsWidgets);
    expect(find.text('Chưa chọn ứng dụng'), findsOneWidget);

    await tester.tap(find.text('Chưa chọn ứng dụng'));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Example Game'), findsOneWidget);
    await tester.tap(find.text('Example Game'));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('com.example.game'), findsOneWidget);
    expect(find.textContaining('12'), findsWidgets);
    expect(find.textContaining('34'), findsWidgets);
  });
}
