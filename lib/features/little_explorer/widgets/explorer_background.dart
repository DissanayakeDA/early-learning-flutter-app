import 'package:flutter/material.dart';

/// Shared cute illustrated background for the Little Explorer screens.
///
/// Renders [bg_01.jpg](../../../../assets/images/background/bg_01.jpg) full
/// screen with a soft tint on top so cards and text stay readable.
class ExplorerBackground extends StatelessWidget {
  const ExplorerBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/background/bg_01.jpg',
          fit: BoxFit.cover,
        ),
        Container(color: Colors.white.withValues(alpha: 0.55)),
        child,
      ],
    );
  }
}
