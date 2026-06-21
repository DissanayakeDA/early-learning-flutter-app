import 'package:flutter/material.dart';

/// Rounded, thick-bordered card with a soft drop shadow — the base
/// building block for picture cards, text cards and tip cards across the
/// storybook companion screens.
class RoundedLearningCard extends StatelessWidget {
  const RoundedLearningCard({
    required this.child,
    this.color = Colors.white,
    this.borderColor = const Color(0xFFFFD54F),
    this.borderWidth = 4,
    this.borderRadius = 28,
    this.padding = const EdgeInsets.all(18),
    super.key,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
