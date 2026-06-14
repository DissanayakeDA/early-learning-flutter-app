import 'package:flutter/material.dart';

/// Soft sky-blue-to-green gradient backdrop with cute floating clouds,
/// leaves and flowers — shared across the storybook companion screens
/// (vocabulary, parent guide, story complete).
class KidsGradientBackground extends StatelessWidget {
  const KidsGradientBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFB3E5FC),
                Color(0xFFE1F5FE),
                Color(0xFFE8F5E9),
                Color(0xFFFFFDE7),
              ],
            ),
          ),
        ),
        const Positioned(
          top: 18,
          left: 18,
          child: Text('☁️', style: TextStyle(fontSize: 38)),
        ),
        const Positioned(
          top: 56,
          right: 36,
          child: Text('☁️', style: TextStyle(fontSize: 30)),
        ),
        const Positioned(
          top: 140,
          left: 60,
          child: Text('🌼', style: TextStyle(fontSize: 26)),
        ),
        const Positioned(
          bottom: 90,
          right: 18,
          child: Text('🌸', style: TextStyle(fontSize: 34)),
        ),
        const Positioned(
          bottom: 40,
          left: 26,
          child: Text('🌿', style: TextStyle(fontSize: 36)),
        ),
        child,
      ],
    );
  }
}
