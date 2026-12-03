import 'package:Aisupass/core/storage/preferences_store.dart';
import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 当前界面语言，持久化在 [PreferencesStore] 里。
///
/// 默认越南语；启动后异步读回上次选择，读不到就保持越南语。
class LocaleNotifier extends Notifier<Locale> {
  static const _storageKey = 'locale_language_code';

  /// 没有历史选择时的界面语言：越南语。
  static const String defaultLanguageCode = 'vi';

  @override
  Locale build() {
    Future.microtask(_load);
    return _localeOf(defaultLanguageCode);
  }

  PreferencesStore get _store => ref.read(preferencesStoreProvider);

  Future<void> _load() async {
    try {
      final String code = await _store.read<String>(
        _storageKey,
        defaultValue: defaultLanguageCode,
      );
      if (code == state.languageCode) return;
      state = _localeOf(code);
    } catch (_) {
      // 存储不可用时保持默认语言，不阻塞界面。
    }
  }

  /// 切换语言并落盘。[code] 只接受 `vi` / `zh` / `en`。
  Future<void> setLanguage(String code) async {
    state = _localeOf(code);
    await _store.write<String>(_storageKey, code);
  }

  Locale _localeOf(String code) => switch (code) {
    'en' => const Locale('en', 'US'),
    'zh' => const Locale('zh', 'CN'),
    _ => const Locale('vi', 'VN'),
  };
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
