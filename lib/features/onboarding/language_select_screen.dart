import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/widgets/kid_button.dart';
import '../../core/localization/language_controller.dart';
import '../../core/localization/tr.dart';

/// First-run language picker, shown once before the onboarding intro so the
/// intro (and everything after it) already speaks the parent's language.
///
/// Tapping a language applies it immediately through
/// [languageControllerProvider] — the whole tree rebuilds, so the heading and
/// button re-render in the chosen language as instant feedback. The choice is
/// persisted by the controller itself; this screen adds no extra state.
class LanguageSelectScreen extends ConsumerWidget {
  const LanguageSelectScreen({super.key});

  // Accent per language, matching the onboarding pages' palette.
  static const _accents = {
    AppLanguage.sinhala: Color(0xFFFF8F00),
    AppLanguage.tamil: Color(0xFF7E57C2),
    AppLanguage.english: Color(0xFF0D8B6F),
  };

  // The language's own script, used as the card's avatar glyph.
  static const _glyphs = {
    AppLanguage.sinhala: 'අ',
    AppLanguage.tamil: 'அ',
    AppLanguage.english: 'A',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(languageControllerProvider.notifier);
    final current = AppLanguage.fromCode(
      ref.watch(languageControllerProvider).languageCode,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 12, 28, 22),
          child: Column(
            children: [
              const Spacer(),

              // Friendly globe badge above the heading.
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text('🌍', style: TextStyle(fontSize: 42)),
              ),
              const SizedBox(height: 20),

              // Re-renders in the tapped language — instant confirmation that
              // the choice took effect.
              Text(
                tr(context, 'භාෂාව තෝරන්න',
                    ta: 'மொழியைத் தேர்ந்தெடுக்கவும்',
                    en: 'Choose your language'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0D5C49),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr(context, 'පසුව සැකසුම් තුළින් වෙනස් කළ හැක.',
                    ta: 'பின்னர் அமைப்புகளில் மாற்றலாம்.',
                    en: 'You can change this later in Settings.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0D5C49).withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 28),

              for (final language in AppLanguage.values) ...[
                _LanguageCard(
                  language: language,
                  accent: _accents[language]!,
                  glyph: _glyphs[language]!,
                  selected: language == current,
                  onTap: () => controller.setLanguage(language),
                ),
                const SizedBox(height: 14),
              ],

              const Spacer(),

              KidButton(
                label: tr(context, 'ඉදිරියට යමු',
                    ta: 'தொடரவும்', en: 'Continue'),
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tappable language option: a script-letter avatar, the language's native
/// name with its English name beneath, and a check when selected.
class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.accent,
    required this.glyph,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final Color accent;
  final String glyph;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? accent : Colors.black.withValues(alpha: 0.08),
            width: selected ? 2.5 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? accent.withValues(alpha: 0.25)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: selected ? 14 : 8,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                glyph,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language.nativeName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D2D2D),
                    ),
                  ),
                  if (language.nativeName != language.englishName)
                    Text(
                      language.englishName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black.withValues(alpha: 0.45),
                      ),
                    ),
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: selected
                  ? Icon(Icons.check_circle_rounded,
                      key: const ValueKey('on'), color: accent, size: 28)
                  : Icon(Icons.circle_outlined,
                      key: const ValueKey('off'),
                      color: Colors.black.withValues(alpha: 0.15),
                      size: 28),
            ),
          ],
        ),
      ),
    );
  }
}
