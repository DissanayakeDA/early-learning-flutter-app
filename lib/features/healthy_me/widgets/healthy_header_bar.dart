import 'package:flutter/material.dart';

/// A custom, highly polished, cute header bar for the Healthy Habits (සුවෙන් සිටිමු)
/// section, styled to match the Little Explorer theme guidelines.
class HealthyHeaderBar extends StatelessWidget {
  final String title;
  final Color themeColor;
  final VoidCallback? onBack;
  final int? points; // Optional points parameter

  const HealthyHeaderBar({
    required this.title,
    required this.themeColor,
    this.onBack,
    this.points,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Cute Green Circle Back Button
          Center(
            child: Container(
              width: 42,
              height: 42,
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: themeColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: themeColor.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  splashRadius: 22,
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Title Banner
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  color: themeColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: themeColor.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🍃', style: TextStyle(fontSize: 15)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('🍃', style: TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ),
          ),
          // Stars/Coins Badge
          if (points != null) ...[
            const SizedBox(width: 12),
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      color: Color(0xFFFFB300), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '$points',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE65100),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(width: 42 + 12), // Placeholder for balance if no points badge
          ]
        ],
      ),
    );
  }
}

