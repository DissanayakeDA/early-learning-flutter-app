# Localization (සිංහල / தமிழ் / English)

The app is **Sinhala-first**: Sinhala is the source of truth and the guaranteed
fallback. Tamil and English are filled in incrementally — anything not yet
translated automatically shows the Sinhala text, so the app is never blank.

Users switch language in **Settings → භාෂාව (Language)**. The choice is saved
and the whole app re-localizes instantly.

## How the mechanism works

The active language lives in one place and drives everything:

- `lib/core/localization/language_controller.dart`
  - `AppLanguage` — the picker's languages (`sinhala`, `tamil`, `english`).
  - `LanguageController` (Riverpod `StateNotifier<Locale>`) — reads/writes the
    saved choice in `shared_preferences` and exposes `setLanguage(...)`.
  - `languageControllerProvider` — watched by the root `MaterialApp` in
    `main.dart`, so changing it rebuilds the entire widget tree.
- `lib/core/localization/localized_text.dart`
  - `LocalizedText` — a value holding `si` (required) + optional `ta` / `en`.
  - `AppLanguageScope.code` — the active language code for **non-widget** code
    (services, audio/TTS path pickers) that has no `BuildContext`.

There are **two string systems**, by design:

| Use it for | System | Example |
|---|---|---|
| Static app chrome (buttons, titles, dialogs) | **ARB / `AppLocalizations`** | `AppLocalizations.of(context)!.settingsTitle` |
| Authored content in `*_data.dart` model fields | **`LocalizedText`** | `habit.title.of(context)` |

Both resolve from the same active locale, so they always agree.

## Pattern 1 — ARB strings (static UI chrome)

1. Add the key to **all three** templates: `lib/l10n/app_en.arb`,
   `app_si.arb`, `app_ta.arb` (Sinhala is mandatory; en/si/ta should match).
   ```json
   "nextHabit": "Next habit"
   ```
   For values with a number, use a placeholder:
   ```json
   "lessonsCount": "{count} lessons",
   "@lessonsCount": { "placeholders": { "count": { "type": "int" } } }
   ```
2. Regenerate the Dart:
   ```bash
   flutter gen-l10n
   ```
   This rewrites `lib/l10n/app_localizations*.dart` (committed files).
3. Use it in a widget:
   ```dart
   import '../../../l10n/app_localizations.dart';
   Text(AppLocalizations.of(context)!.nextHabit)
   ```

> `app_id.arb` (Indonesian) is legacy and not offered in the picker. Missing
> keys there fall back to English — the `gen-l10n` "untranslated" warning for
> `id` is expected and harmless.

## Pattern 2 — `LocalizedText` (content in `*_data.dart`)

This is how the **Good Habits** feature was converted — copy it for the rest.

**Model** — change `String` content fields to `LocalizedText`
(`List<String>` → `List<LocalizedText>`):
```dart
import '../../../core/localization/localized_text.dart';

final LocalizedText title;          // was: final String title;
final List<LocalizedText> options;  // was: final List<String> options;
```

**Data** — wrap each string; add `ta`/`en` when you have them (Sinhala only is
fine to start):
```dart
title: LocalizedText(
  'හොඳ පුරුදු',
  ta: 'நல்ல பழக்கம்',
  en: 'Good habit',
),
```

**Screen** — resolve at render time so it follows the active language:
```dart
Text(habit.title.of(context))            // with a BuildContext
// or, for a whole list of options:
final labels = habit.options.resolveAll(context);
```
For service/data code with no context, use `myText.current` (reads
`AppLanguageScope.code`).

## Adding a brand-new language

1. Add a value to the `AppLanguage` enum (code + native name + English name).
2. Add `lib/l10n/app_<code>.arb` with every key, and run `flutter gen-l10n`.
3. Add `Locale('<code>')` to `supportedLocales` in `main.dart`.
4. Fill in the `<code>:` field on `LocalizedText` content as it gets translated.

## Status

- **Mechanism:** complete — persisted, reactive switching across the whole app.
- **Converted as the template:** Settings + the **Good Habits** feature
  (Sinhala/Tamil/English). Tamil & English here are **best-effort drafts** —
  please have the content team review.
- **Everything else:** still Sinhala. It keeps working in every language
  (Sinhala fallback) and gets translated feature-by-feature using Pattern 2.
  The big remaining content lives in the `*_data.dart` files (e.g.
  `healthy_me_data.dart`, `stories_data.dart`, `little_explorer_data.dart`,
  `themes_data.dart`).
