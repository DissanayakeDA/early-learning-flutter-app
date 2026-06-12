import 'package:flutter/material.dart';

import 'math_theme.dart';

/// Shared header for numeracy screens: green circular back button + cream
/// pill title banner (pink border, bold red text) + optional progress pill
/// and optional star/points badge on the right.
class MathHeaderBar extends StatelessWidget {
  const MathHeaderBar({
    required this.title,
    this.accentColor = kMathPinkBorder,
    this.progressLabel,
    this.points,
    this.onBack,
    super.key,
  });

  final String title;

  /// The activity's theme color, used to fill the title pill so it reads
  /// as a colored "card" behind the white title text.
  final Color accentColor;

  /// e.g. "ක්‍රීඩාව 2/5"
  final String? progressLabel;

  /// Star/points badge shown on the right, when provided.
  final int? points;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BackButton(onTap: onBack ?? () => Navigator.of(context).maybePop()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 12),
                      decoration: mathHeaderPillDecoration(accentColor),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: -6,
                      top: -10,
                      child: Text('🌸', style: TextStyle(fontSize: 22)),
                    ),
                    const Positioned(
                      right: -6,
                      top: -10,
                      child: Text('🌸', style: TextStyle(fontSize: 22)),
                    ),
                  ],
                ),
                if (progressLabel != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [kMathGreenTop, kMathGreenBottom],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      '🌸 $progressLabel',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (points != null) ...[
            const SizedBox(width: 12),
            _PointsBadge(points: points!),
          ],
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: mathGreenCircleDecoration(),
          child: const Icon(Icons.arrow_back_rounded,
              color: Colors.white, size: 26),
        ),
      ),
    );
  }
}

class _PointsBadge extends StatelessWidget {
  const _PointsBadge({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kMathGold, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('⭐', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 4),
          Text(
            '$points',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: kMathBrownText,
            ),
          ),
        ],
      ),
    );
  }
}
