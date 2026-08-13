import 'package:flutter/material.dart';

/// Friendly rounded header bar used across the storybook companion
/// screens, refactored to match the Little Explorer style prompt.
class KidsHeader extends StatelessWidget {
  const KidsHeader({
    required this.title,
    this.onBack,
    this.trailing,
    this.accentColor = const Color(0xFF0D8B6F),
    super.key,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back Button
          Center(
            child: Container(
              width: 42,
              height: 42,
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.35),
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
                  color: accentColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.35),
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
          // Trailing widget or empty placeholder to balance center alignment
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ] else ...[
            const SizedBox(width: 42 + 12),
          ],
        ],
      ),
    );
  }
}
