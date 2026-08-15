import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/localization/localized_text.dart';
import '../../../../core/utils/english_tts.dart';
import '../../../../core/utils/tamil_tts.dart';
import '../../../../core/widgets/tap_hint_arrow.dart';

/// Small shared building blocks for the "My Seed Diary" screens
/// (`screens/seed_diary/*`, `widgets/seed_diary/*`). Kept intentionally
/// separate from the equivalent private widgets/audio helper in
/// `explorer_activity_player_screen.dart` since those are file-private and
/// this feature spans several new files.

/// Route name carried by every screen of the seed-diary flow (intro →
/// instruction → prediction, and calendar → observation). The screens are
/// pushed one on top of another, so leaving used to mean pressing back once
/// per step; tagging them lets the close button drop the whole flow at once.
const String kSeedDiaryRouteName = 'seed_diary_flow';

/// [MaterialPageRoute] settings that mark a route as part of the flow.
const RouteSettings kSeedDiaryRouteSettings =
    RouteSettings(name: kSeedDiaryRouteName);

/// Pops every seed-diary screen off the stack, landing back on whatever
/// opened the diary (normally the zone's activity list).
void closeSeedDiaryFlow(BuildContext context) {
  Navigator.of(context)
      .popUntil((route) => route.settings.name != kSeedDiaryRouteName);
}

/// Plays a recorded Sinhala audio asset, or speaks Tamil/English via
/// on-device TTS — the minimal subset the seed-diary screens need (no
/// beep/sequence machinery, unlike the full activity player).
class SeedDiaryAudio {
  SeedDiaryAudio._();

  static final _player = AudioPlayer();

  static Future<void> speak({
    String? siAudioPath,
    String? taText,
    String? enText,
    bool waitForComplete = false,
  }) async {
    final lang = AppLanguageScope.code;
    if (lang == 'en') {
      if (enText == null || enText.isEmpty) return;
      if (waitForComplete) {
        await EnglishTts.speakAndWait(enText);
      } else {
        EnglishTts.speak(enText);
      }
      return;
    }
    if (lang == 'ta') {
      if (taText == null || taText.isEmpty) return;
      if (waitForComplete) {
        await TamilTts.speakAndWait(taText);
      } else {
        await TamilTts.speak(taText);
      }
      return;
    }
    if (siAudioPath == null) return;
    try {
      await _player.stop();
      // Via AppAssets so clips migrated to S3 resolve from CloudFront; it
      // normalises the `assets/` prefix for bundled and remote sources alike.
      await _player.play(AppAssets.audioSource(siAudioPath));
      if (waitForComplete) {
        await Future.any([
          _player.onPlayerComplete.first,
          _player.onPlayerStateChanged
              .firstWhere((s) => s == PlayerState.stopped),
        ]);
      }
    } catch (_) {}
  }

  /// Plays Sinhala asset paths back-to-back (or speaks Tamil/English
  /// sentences in turn via TTS) — used to auto-narrate a screen's intro
  /// line(s) once on load.
  static Future<void> speakSequence({
    List<String> siAudioPaths = const [],
    List<String> taTexts = const [],
    List<String> enTexts = const [],
  }) async {
    final lang = AppLanguageScope.code;
    if (lang == 'en') {
      for (final text in enTexts) {
        await speak(enText: text, waitForComplete: true);
      }
      return;
    }
    if (lang == 'ta') {
      for (final text in taTexts) {
        await speak(taText: text, waitForComplete: true);
      }
      return;
    }
    for (final path in siAudioPaths) {
      await speak(siAudioPath: path, waitForComplete: true);
    }
  }
}

/// Full-width gradient call-to-action button, mirrors `_PrimaryButton` in
/// `explorer_activity_player_screen.dart`.
class SeedDiaryPrimaryButton extends StatefulWidget {
  const SeedDiaryPrimaryButton({
    required this.label,
    required this.onTap,
    this.color = const Color(0xFF558B2F),
    this.enabled = true,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool enabled;
  final bool loading;

  @override
  State<SeedDiaryPrimaryButton> createState() => _SeedDiaryPrimaryButtonState();
}

class _SeedDiaryPrimaryButtonState extends State<SeedDiaryPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !widget.loading;
    return AnimalTapHint(
      active: active,
      color: widget.color,
      borderRadius: BorderRadius.circular(24),
      child: GestureDetector(
        onTapDown: active ? (_) => setState(() => _pressed = true) : null,
        onTapUp: active ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: active ? () => setState(() => _pressed = false) : null,
        onTap: active ? widget.onTap : null,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: active
                    ? [widget.color.withValues(alpha: 0.9), widget.color]
                    : [Colors.grey.shade300, Colors.grey.shade400],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: widget.loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Circular speaker-replay button, mirrors `_AudioReplayButton`.
class SeedDiaryAudioButton extends StatelessWidget {
  const SeedDiaryAudioButton({
    required this.onTap,
    this.color = const Color(0xFF558B2F),
    this.size = 36,
    super.key,
  });

  final VoidCallback onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.25), width: 2),
        ),
        child: Icon(Icons.volume_up_rounded, color: color, size: size * 0.55),
      ),
    );
  }
}

/// Badge telling a parent/teacher this activity needs their supervision —
/// `requiresAdult` on `ExplorerActivity` had no matching UI before this
/// feature; this is the first widget that surfaces it.
class SeedDiaryAdultBadge extends StatelessWidget {
  const SeedDiaryAdultBadge({this.color = const Color(0xFF558B2F), super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final lang = AppLanguageScope.code;
    final text = switch (lang) {
      'ta' => 'பெரியவர் உதவி தேவை',
      'en' => 'Needs adult help',
      _ => 'වැඩිහිටි උදව් අවශ්‍යයි',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.amber.shade300, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🧑‍🤝‍🧑', style: TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: Colors.amber.shade900,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded soft-green card used throughout the seed-diary flow (intro,
/// instructions) so every screen shares the same "cute" chrome.
class SeedDiaryCard extends StatelessWidget {
  const SeedDiaryCard({
    required this.child,
    this.color = const Color(0xFF558B2F),
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, color.withValues(alpha: 0.06)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withValues(alpha: 0.16), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Rounded image helper with an emoji fallback for assets that may not exist
/// yet (e.g. the Day-1 `seed_planted.jpg` placeholder) — mirrors the
/// `errorBuilder` fallback pattern already used elsewhere in this feature area.
class SeedDiaryImage extends StatelessWidget {
  const SeedDiaryImage({
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 20,
    this.fallbackEmoji = '🌱',
    super.key,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final String fallbackEmoji;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image(
        image: AppAssets.image(assetPath),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: const Color(0xFFE8F5E9),
          alignment: Alignment.center,
          child: Text(fallbackEmoji, style: const TextStyle(fontSize: 40)),
        ),
      ),
    );
  }
}

/// The "🎉 saved!" celebration dialog shown after a successful save — used by
/// both the Day-1 (prediction) save and later daily-observation saves.
/// [actions] are full-width buttons stacked below the message; each action is
/// responsible for popping the dialog itself before navigating further.
Future<void> showSeedDiarySuccessDialog(
  BuildContext context, {
  required String message,
  required List<Widget> actions,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.4,
                color: Color(0xFF33433C),
              ),
            ),
            const SizedBox(height: 20),
            for (final action in actions)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: action,
              ),
          ],
        ),
      ),
    ),
  );
}
