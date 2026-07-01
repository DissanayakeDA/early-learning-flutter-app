import 'package:flutter/material.dart';

import 'game_motion.dart';
import 'math_theme.dart';
import '../../../core/assets/app_assets.dart';

class ZoneCard extends StatelessWidget {
  const ZoneCard({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        padding: const EdgeInsets.all(16),
        decoration: mathCardDecoration(radius: 24),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: kMathPinkSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: HoverFloat(
                  amplitude: 3,
                  duration: const Duration(milliseconds: 2200),
                  child: Image(image: AppAssets.image(iconAsset), fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: kMathRed,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kMathBrownText,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 40,
              color: kMathGreenBottom,
            ),
          ],
        ),
      ),
    );
  }
}
