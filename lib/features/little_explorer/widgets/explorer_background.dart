import 'package:flutter/material.dart';

/// Shared cute illustrated background for the Little Explorer screens.
///
/// Uses the main illustrated background with a gentle scrim for readable cards
/// and text.
class ExplorerBackground extends StatelessWidget {
  const ExplorerBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/background/main_bg.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.42),
                Colors.black.withValues(alpha: 0.18),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
