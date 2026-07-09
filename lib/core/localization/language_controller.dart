import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'localized_text.dart';

/// The languages a user can pick in Settings. Sinhala stays first because the
/// app is Sinhala-first; `id` from the old `supportedLocales` is intentionally
/// not offered here (it was never real content).
enum AppLanguage {
  sinhala('si', 'සිංහල', 'Sinhala'),
  tamil('ta', 'தமிழ்', 'Tamil'),
  english('en', 'English', 'English');

  const AppLanguage(this.code, this.nativeName, this.englishName);

  /// BCP-47 language code used for the [Locale] and for [LocalizedText].
  final String code;

  /// The language's own name, shown in its own script in the picker.
  final String nativeName;

  /// English name, useful as a secondary label.
  final String englishName;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.sinhala,
    );
  }
}

const _prefsKey = 'app_language_code';

/// Holds the [SharedPreferences] instance. Overridden in `main()` after it is
/// loaded so the controller can read/write synchronously.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

/// The active app locale. Watched by the root `MaterialApp` so switching
/// language rebuilds the whole tree and re-resolves every localized string.
final languageControllerProvider =
    StateNotifierProvider<LanguageController, Locale>((ref) {
  return LanguageController(ref.watch(sharedPreferencesProvider));
});

/// Reads the saved language on creation, persists changes, and keeps the
/// non-widget [AppLanguageScope.code] in sync so the data/service layer
/// resolves [LocalizedText] for the same language the UI is showing.
class LanguageController extends StateNotifier<Locale> {
  LanguageController(this._prefs)
      : super(AppLanguage.fromCode(_prefs.getString(_prefsKey)).locale) {
    AppLanguageScope.code = state.languageCode;
  }

  final SharedPreferences _prefs;

  AppLanguage get current => AppLanguage.fromCode(state.languageCode);

  Future<void> setLanguage(AppLanguage language) async {
    if (language.code == state.languageCode) return;
    AppLanguageScope.code = language.code;
    state = language.locale;
    await _prefs.setString(_prefsKey, language.code);
  }

  /// Reads any persisted choice once, before the widget tree exists, so the
  /// first frame already renders in the saved language. Call from `main()`.
  static void primeScope(SharedPreferences prefs) {
    AppLanguageScope.code =
        AppLanguage.fromCode(prefs.getString(_prefsKey)).code;
  }
}
