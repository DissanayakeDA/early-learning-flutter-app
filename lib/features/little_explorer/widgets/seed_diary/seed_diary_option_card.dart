import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'seed_diary_ui_kit.dart';

/// A tappable image+label choice card used for the prediction question and
/// the three daily-observation options. Shows a glowing selected border and
/// an optional audio-replay button.
class SeedDiaryOptionCard extends StatelessWidget {
  const SeedDiaryOptionCard({
    required this.label,
    required this.selected,
    required this.onTap,
    this.imageAsset,
    this.color = const Color(0xFF558B2F),
    this.onReplayAudio,
    this.imageSize = 96,
    super.key,
  });

  final String label;
  final String? imageAsset;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final VoidCallback? onReplayAudio;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 130;
        final resolvedImageSize = math.min(
          imageSize,
          math.max(56.0, constraints.maxWidth - (compact ? 20.0 : 28.0)),
        );
        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.all(compact ? 7 : 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: selected
                    ? [Colors.green.shade50, Colors.green.shade100]
                    : [Colors.white, color.withValues(alpha: 0.05)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected
                    ? Colors.green.shade400
                    : color.withValues(alpha: 0.18),
                width: selected ? 3 : 2,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.green.withValues(alpha: 0.28),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (imageAsset != null)
                  SeedDiaryImage(
                    assetPath: imageAsset!,
                    width: resolvedImageSize,
                    height: resolvedImageSize,
                  )
                else
                  const Text('🌱', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 13 : 15,
                          fontWeight: FontWeight.w900,
                          color: selected
                              ? Colors.green.shade800
                              : const Color(0xFF33433C),
                        ),
                      ),
                    ),
                    if (onReplayAudio != null) ...[
                      const SizedBox(width: 6),
                      SeedDiaryAudioButton(
                        onTap: onReplayAudio!,
                        color: color,
                        size: 26,
                      ),
                    ],
                  ],
                ),
                if (selected)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Icon(Icons.check_circle_rounded,
                        color: Colors.green, size: 22),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
