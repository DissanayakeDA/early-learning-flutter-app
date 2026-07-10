import 'package:flutter/material.dart';
import 'dart:math';

class VesakMagicalBackground extends StatefulWidget {
  const VesakMagicalBackground({super.key});

  @override
  State<VesakMagicalBackground> createState() => _VesakMagicalBackgroundState();
}

class _VesakMagicalBackgroundState extends State<VesakMagicalBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Rich Twilight Gradient
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0F172A), // Deep night sky
                  Color(0xFF312E81), // Twilight indigo
                  Color(0xFF5B21B6), // Magical purple
                  Color(0xFFB45309), // Warm glowing horizon
                ],
                stops: [0.0, 0.4, 0.8, 1.0],
              ),
            ),
          ),
        ),
        // Animated Stars & Magic Painter
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _animCtrl,
            builder: (context, _) {
              return CustomPaint(
                painter: _VesakMagicPainter(_animCtrl.value),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _VesakMagicPainter extends CustomPainter {
  final double animationValue;

  _VesakMagicPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(42); // Fixed seed for stable stars

    // Tiny stars
    final tinyPaint = Paint()
      ..color = const Color(0xFFFFD166).withOpacity(0.4)
      ..style = PaintingStyle.fill;
      
    for (int i = 0; i < 40; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height * 0.8;
      
      final twinkleOffset = rand.nextDouble() * pi * 2;
      final twinkleSine = sin(animationValue * pi * 4 + twinkleOffset);
      final radius = 1.0 + (twinkleSine * 1.0);
      
      if (radius > 0.5) {
         canvas.drawCircle(Offset(x, y), radius, tinyPaint);
      }
    }

    // Draw BIG kawaii stars
    final bigRand = Random(43);
    for (int i = 0; i < 6; i++) {
      final x = bigRand.nextDouble() * size.width;
      final y = bigRand.nextDouble() * (size.height * 0.6);
      
      final twinkleOffset = bigRand.nextDouble() * pi * 2;
      final twinkleSine = sin(animationValue * pi * 2 + twinkleOffset);
      final radius = 15.0 + (twinkleSine * 4.0); // 11 to 19 radius!

      final starPaint = Paint()
        ..color = const Color(0xFFFFD166)
        ..style = PaintingStyle.fill;
        
      canvas.drawCircle(Offset(x, y), radius, starPaint);
      
      // Face
      final facePaint = Paint()..color = const Color(0xFF1D3557)..style = PaintingStyle.fill;
      final blushPaint = Paint()..color = Colors.pinkAccent.withOpacity(0.6)..style = PaintingStyle.fill;
      
      // Eyes
      canvas.drawCircle(Offset(x - radius*0.3, y - radius*0.1), radius*0.15, facePaint);
      canvas.drawCircle(Offset(x + radius*0.3, y - radius*0.1), radius*0.15, facePaint);
      
      // Blush
      canvas.drawCircle(Offset(x - radius*0.5, y + radius*0.2), radius*0.2, blushPaint);
      canvas.drawCircle(Offset(x + radius*0.5, y + radius*0.2), radius*0.2, blushPaint);
      
      // Smile
      final smilePath = Path()
        ..moveTo(x - radius*0.2, y + radius*0.1)
        ..quadraticBezierTo(x, y + radius*0.4, x + radius*0.2, y + radius*0.1);
      canvas.drawPath(smilePath, Paint()..color = const Color(0xFF1D3557)..style = PaintingStyle.stroke..strokeWidth = radius*0.1);
    }

    // Draw BIG moving magical orbs mapping upwards
    final orbPaint = Paint()..style = PaintingStyle.fill;
    final orbRand = Random(44);
    
    for (int i = 0; i < 8; i++) {
      final baseX = orbRand.nextDouble() * size.width;
      
      // Height offset so they wrap around seamlessly
      final progress = (animationValue + orbRand.nextDouble()) % 1.0;
      final y = size.height * (1.0 - progress);
      
      // Wavy float
      final floatX = sin(progress * pi * 4) * 20;

      final glowPaint = Paint()
        ..color = const Color(0xFFF48C06).withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
      
      orbPaint.color = const Color(0xFFFFBA08);
      
      canvas.drawCircle(Offset(baseX + floatX, y), 25, glowPaint);
      canvas.drawCircle(Offset(baseX + floatX, y), 8, orbPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VesakMagicPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}