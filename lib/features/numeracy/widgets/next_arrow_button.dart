import 'package:flutter/material.dart';

import 'math_theme.dart';

/// Floating "next" arrow shown in the bottom-right corner once an activity
/// is complete. Tapping it opens the completion popup.
///
/// Kept separate from the popup itself so the child can finish watching/
/// listening to the on-screen celebration before choosing to continue.
class NextArrowButton extends StatelessWidget {
  const NextArrowButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 18,
      bottom: 18,
      child: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(36),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [kMathGreenTop, kMathGreenBottom],
                ),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: kMathGreenBottom.withValues(alpha: 0.5),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
