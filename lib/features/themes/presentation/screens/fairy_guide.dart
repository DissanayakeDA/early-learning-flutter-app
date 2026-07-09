import 'package:flutter/material.dart';
import 'dart:math';
import '../../../../core/assets/app_assets.dart';

class FairyGuide extends StatefulWidget {
  const FairyGuide({super.key});

  @override
  State<FairyGuide> createState() => _FairyGuideState();
}

class _FairyGuideState extends State<FairyGuide> with SingleTickerProviderStateMixin {
  late AnimationController _swingController;
  late Animation<double> _swingAnimation;

  @override
  void initState() {
    super.initState();
    // Fast flutter for wings/body bobbing
    _swingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);
    
    // Slight rotation to simulate flying effort
    _swingAnimation = Tween<double>(begin: -0.08, end: 0.08).animate(
      CurvedAnimation(parent: _swingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _swingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _swingAnimation,
        builder: (context, child) {
          // Add a subtle up and down bobbing
          final dy = sin(_swingController.value * pi) * 6;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(
              angle: _swingAnimation.value,
              child: child,
            ),
          );
        },
        child: Container(
          width: 80, 
          height: 100,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.3),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.yellow.withValues(alpha: 0.5),
                blurRadius: 15,
                spreadRadius: 5,
              )
            ]
          ),
          child: Image(image: AppAssets.image(
            'assets/images/items_and_objects/fairy_guide.png'),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Text('🧚', style: TextStyle(fontSize: 45)),
          ),
        ),
      ),
    );
  }
}
