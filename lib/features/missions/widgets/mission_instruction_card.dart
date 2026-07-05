import 'package:flutter/material.dart';
import '../../../core/assets/app_assets.dart';

/// A themed instruction card that shows the fairy guide + voice prompt text.
/// Matches the style of [DeepawaliInstructionCard] but adapts per world theme.
class MissionInstructionCard extends StatefulWidget {
  final String themeId;
  final String text;
  final VoidCallback? onPlayAudio;

  const MissionInstructionCard({
    super.key,
    required this.themeId,
    required this.text,
    this.onPlayAudio,
  });

  @override
  State<MissionInstructionCard> createState() => _MissionInstructionCardState();
}

class _MissionInstructionCardState extends State<MissionInstructionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  /// Returns theme-specific colors and emoji
  _ThemeStyle _getStyle() {
    switch (widget.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeStyle(
          cardBg: const Color(0xFFF0F8FF),
          borderColor: const Color(0xFF0288D1),
          glowColor: const Color(0xFF0288D1).withValues(alpha: 0.3),
          fairyCircleBg: const Color(0xFFE3F2FD),
          fairyCircleBorder: const Color(0xFF0288D1),
          textColor: const Color(0xFF0D47A1),
          mascotEmoji: '🧚',
        );
      case 'THEME_VILLAGE':
        return _ThemeStyle(
          cardBg: const Color(0xFFF1F8E9),
          borderColor: const Color(0xFF388E3C),
          glowColor: const Color(0xFF388E3C).withValues(alpha: 0.3),
          fairyCircleBg: const Color(0xFFE8F5E9),
          fairyCircleBorder: const Color(0xFF388E3C),
          textColor: const Color(0xFF1B5E20),
          mascotEmoji: '🧚',
        );
      case 'THEME_MARKET':
        return _ThemeStyle(
          cardBg: const Color(0xFFFFF8F0),
          borderColor: const Color(0xFFE65100),
          glowColor: const Color(0xFFE65100).withValues(alpha: 0.3),
          fairyCircleBg: const Color(0xFFFFF3E0),
          fairyCircleBorder: const Color(0xFFE65100),
          textColor: const Color(0xFFBF360C),
          mascotEmoji: '🧚',
        );
      default: // THEME_HOME
        return _ThemeStyle(
          cardBg: const Color(0xFFFFFDF7),
          borderColor: const Color(0xFFFFB300),
          glowColor: const Color(0xFFFFB300).withValues(alpha: 0.35),
          fairyCircleBg: const Color(0xFFFFE5D9),
          fairyCircleBorder: const Color(0xFFFB5607),
          textColor: const Color(0xFF7A4000),
          mascotEmoji: '🧚',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _getStyle();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: style.cardBg,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: style.borderColor.withValues(alpha: 0.8), width: 4.0),
          boxShadow: [
            BoxShadow(
              color: style.glowColor,
              blurRadius: 16,
              spreadRadius: 4,
            ),
            BoxShadow(
              color: style.borderColor.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Floating mascot button
            GestureDetector(
              onTap: widget.onPlayAudio,
              child: AnimatedBuilder(
                animation: _floatAnim,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnim.value),
                    child: child,
                  );
                },
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: style.fairyCircleBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: style.fairyCircleBorder, width: 2.0),
                    boxShadow: [
                      BoxShadow(
                        color: style.borderColor.withValues(alpha: 0.25),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image(image: AppAssets.image(
                      'assets/images/items_and_objects/fairy_guide.png'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          style.mascotEmoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 14),

            // Instruction text
            Expanded(
              child: Text(
                widget.text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: style.textColor,
                  height: 1.4,
                ),
              ),
            ),

            // Replay button
            if (widget.onPlayAudio != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.onPlayAudio,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: style.borderColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: style.borderColor.withValues(alpha: 0.4), width: 1.5),
                  ),
                  child: Icon(
                    Icons.volume_up_rounded,
                    color: style.borderColor,
                    size: 22,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThemeStyle {
  final Color cardBg;
  final Color borderColor;
  final Color glowColor;
  final Color fairyCircleBg;
  final Color fairyCircleBorder;
  final Color textColor;
  final String mascotEmoji;

  const _ThemeStyle({
    required this.cardBg,
    required this.borderColor,
    required this.glowColor,
    required this.fairyCircleBg,
    required this.fairyCircleBorder,
    required this.textColor,
    required this.mascotEmoji,
  });
}
