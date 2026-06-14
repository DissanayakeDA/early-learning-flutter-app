import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'math_theme.dart';

/// A cute full-screen loading state shown while a level map's data and
/// background are being prepared, so children never see a plain blank
/// color flash.
///
/// Shows a bouncing bunny animation, a friendly message, and gently
/// pulsing dots — designed to feel like part of the game rather than a
/// technical "please wait" screen.
class MathLoadingScreen extends StatefulWidget {
  const MathLoadingScreen({
    super.key,
    this.message = 'සූදානම් වෙමින්... 🎈',
  });

  final String message;

  @override
  State<MathLoadingScreen> createState() => _MathLoadingScreenState();
}

class _MathLoadingScreenState extends State<MathLoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _dotsCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5BA3D9),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF5BA3D9),
              Color(0xFFA8D8EA),
              Color(0xFFD4EDDA),
              Color(0xFF7CB342),
            ],
            stops: [0.0, 0.32, 0.58, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _floatCtrl,
                builder: (context, child) {
                  final offset = math.sin(_floatCtrl.value * math.pi) * -14;
                  return Transform.translate(
                    offset: Offset(0, offset),
                    child: child,
                  );
                },
                child: SizedBox(
                  width: 160,
                  height: 160,
                  child: Lottie.asset(
                    'assets/lottie/bunny_eating.json',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Image.asset(
                      'assets/images/math-func/bunny-smile.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Text(
                        '🧸',
                        style: TextStyle(fontSize: 96),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: mathPillDecoration(),
                child: Text(
                  widget.message,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: kMathBrownText,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: _dotsCtrl,
                builder: (context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) {
                      final t = (_dotsCtrl.value - i * 0.2) % 1.0;
                      final scale = 0.6 + 0.4 * math.sin(t * math.pi).abs();
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
