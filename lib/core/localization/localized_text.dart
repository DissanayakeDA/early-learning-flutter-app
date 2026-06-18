import 'package:flutter/widgets.dart';

/// A single piece of authored content available in one or more of the app's
/// languages. Sinhala is the source of truth and the guaranteed fallback —
/// this app is Sinhala-first, so `si` is required while `ta`/`en` are filled
/// in incrementally as translations land. Resolving for a language that has no
/// translation yet falls back to Sinhala rather than showing a blank.
///
/// Use this for data-driven content (the `*_data.dart` model fields). For
/// static app chrome (buttons, screen titles) prefer the generated
/// `AppLocalizations` (ARB) strings instead — see `LOCALIZATION.md`.
@immutable
class LocalizedText {
  const LocalizedText(this.si, {this.ta, this.en});

  /// Sinhala — required, and the fallback for every other language.
  final String si;

  /// Tamil translation, or `null`/empty until one is authored.
  final String? ta;

  /// English translation, or `null`/empty until one is authored.
  final String? en;

  /// Resolve to a plain string for a BCP-47 language code (`si`, `ta`, `en`).
  /// Anything unknown — or a missing/empty translation — falls back to Sinhala.
  String resolve(String languageCode) {
    switch (languageCode) {
      case 'ta':
        return _orSinhala(ta);
      case 'en':
        return _orSinhala(en);
      default:
        return si;
    }
  }

  /// Resolve using the active locale of the surrounding widget tree. This is
  /// the normal call site inside `build()` and rebuilds automatically when the
  /// user switches language (the root `MaterialApp.locale` changes).
  String of(BuildContext context) =>
      resolve(Localizations.localeOf(context).languageCode);

  /// Resolve without a [BuildContext] — for the data/service layer (audio path
  /// pickers, TTS, logging) where no widget tree is in scope. Reads the
  /// app-wide [AppLanguageScope.code], which the language controller keeps in
  /// sync with the active locale.
  String get current => resolve(AppLanguageScope.code);

  String _orSinhala(String? value) =>
      (value != null && value.isNotEmpty) ? value : si;
}

/// Resolve a list of [LocalizedText] (e.g. quiz answer options) in one call.
extension LocalizedTextList on List<LocalizedText> {
  List<String> resolveAll(BuildContext context) =>
      map((t) => t.of(context)).toList(growable: false);
}

/// Recursively walks a nested data structure (Map / List / LocalizedText) and
/// resolves every [LocalizedText] to a plain [String] for the current locale.
/// Non-LocalizedText leaves (bool, int, String, etc.) pass through unchanged.
dynamic resolveLocalizedData(dynamic value, BuildContext context) {
  if (value is LocalizedText) return value.of(context);
  if (value is Map) {
    return <String, dynamic>{
      for (final e in value.entries)
        e.key.toString(): resolveLocalizedData(e.value, context),
    };
  }
  if (value is List) {
    return value.map((v) => resolveLocalizedData(v, context)).toList();
  }
  return value;
}

/// Process-wide holder for the active language code, so non-widget code can
/// resolve [LocalizedText] without a [BuildContext]. The single writer is the
/// language controller (and app startup); never mutate this from UI code.
class AppLanguageScope {
  AppLanguageScope._();

  /// Defaults to Sinhala until startup reads the saved preference.
  static String code = 'si';
}
