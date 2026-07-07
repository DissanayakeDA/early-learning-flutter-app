import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/assets/app_assets.dart';
import 'avurudu_teacher_guide_overlay.dart';

// ═══════════════════════════════════════════════════════════
//  DIWALI SPARKLE (LIGHT PARTICLE) CLASS
// ═══════════════════════════════════════════════════════════
class DiwaliSparkle {
  double x; // 0.0 to 1.0
  double y; // 0.0 to 1.0
  double speed;
  double size;
  double angle;
  double swaySpeed;
  double opacity;

  DiwaliSparkle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.angle,
    required this.swaySpeed,
    required this.opacity,
  });
}

// ═══════════════════════════════════════════════════════════
//  DEEPAWALI BACKGROUND (WITH FLOATING SPARKLES & GLOWING LAMPS)
// ═══════════════════════════════════════════════════════════
class DeepawaliBackground extends StatefulWidget {
  final Widget child;
  final bool showSparkles;
  final bool showGarland;

  const DeepawaliBackground({
    super.key,
    required this.child,
    this.showSparkles = true,
    this.showGarland = true,
  });

  @override
  State<DeepawaliBackground> createState() => _DeepawaliBackgroundState();
}

class _DeepawaliBackgroundState extends State<DeepawaliBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  final List<DiwaliSparkle> _sparkles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    // Initialize 45 golden sparkles
    for (int i = 0; i < 45; i++) {
      _sparkles.add(
        DiwaliSparkle(
          x: _random.nextDouble(),
          y: _random.nextDouble() * 1.5 - 0.2, // stagger start heights
          speed: 0.0008 + _random.nextDouble() * 0.0018, // slow upward drift
          size: 3.0 + _random.nextDouble() * 6.0,
          angle: _random.nextDouble() * math.pi * 2,
          swaySpeed: 0.02 + _random.nextDouble() * 0.04,
          opacity: 0.15 + _random.nextDouble() * 0.65,
        ),
      );
    }

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _animCtrl.addListener(_updateSparkles);
  }

  void _updateSparkles() {
    if (!widget.showSparkles) return;
    setState(() {
      for (var sparkle in _sparkles) {
        // Drift upwards (y decreases)
        sparkle.y -= sparkle.speed;
        sparkle.angle += sparkle.swaySpeed;
        sparkle.x += math.sin(sparkle.angle) * 0.0008; // gentle sway

        // Fade in/out slightly to twinkle
        sparkle.opacity = (0.2 + 0.6 * (math.sin(sparkle.angle * 2) * 0.5 + 0.5)).clamp(0.1, 0.9);

        // Reset if off top
        if (sparkle.y < -0.05) {
          sparkle.y = 1.05;
          sparkle.x = _random.nextDouble();
          sparkle.opacity = 0.15 + _random.nextDouble() * 0.65;
        }

        // Wrap horizontally
        if (sparkle.x < -0.05) sparkle.x = 1.05;
        if (sparkle.x > 1.05) sparkle.x = -0.05;
      }
    });
  }

  @override
  void dispose() {
    _animCtrl.removeListener(_updateSparkles);
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Deep night-to-dawn Diwali gradient
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0F001D), // Cosmic Deep Violet
                  Color(0xFF28004C), // Festive Purple
                  Color(0xFF4C006B), // Vivid Violet
                  Color(0xFF7B004F), // Deep Rose
                  Color(0xFFAB2A00), // Ember Orange base
                ],
                stops: [0.0, 0.3, 0.55, 0.8, 1.0],
              ),
            ),
          ),
        ),

        // 2. Floating Golden Sparkles (Light Particles)
        if (widget.showSparkles)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: DiwaliSparklePainter(sparkles: _sparkles),
              ),
            ),
          ),

        // 3. Hanging Light/Diya Garland
        if (widget.showGarland)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _animCtrl,
                builder: (context, _) {
                  return CustomPaint(
                    painter: DiyaGarlandPainter(
                      animationValue: _animCtrl.value,
                    ),
                  );
                },
              ),
            ),
          ),

        // 4. Content Child
        Positioned.fill(
          child: widget.child,
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  DIWALI SPARKLE PAINTER
// ═══════════════════════════════════════════════════════════
class DiwaliSparklePainter extends CustomPainter {
  final List<DiwaliSparkle> sparkles;
  final Paint _paint = Paint()..style = PaintingStyle.fill;

  DiwaliSparklePainter({required this.sparkles});

  @override
  void paint(Canvas canvas, Size size) {
    for (var sparkle in sparkles) {
      final dx = sparkle.x * size.width;
      final dy = sparkle.y * size.height;

      // Outer soft glow
      _paint.color = const Color(0xFFFFB703).withValues(alpha: sparkle.opacity * 0.35);
      canvas.drawCircle(Offset(dx, dy), sparkle.size * 1.8, _paint);

      // Bright inner core
      _paint.color = Colors.white.withValues(alpha: sparkle.opacity);
      canvas.drawCircle(Offset(dx, dy), sparkle.size * 0.7, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant DiwaliSparklePainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════
//  DIYA GARLAND PAINTER (HANGING MARIGOLD & CLAY LAMPS)
// ═══════════════════════════════════════════════════════════
class DiyaGarlandPainter extends CustomPainter {
  final double animationValue;

  DiyaGarlandPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw hanging garland wire
    final stringPaint = Paint()
      ..color = const Color(0xFF5C3C15).withValues(alpha: 0.8) // Brown string
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    const int loops = 3;
    final double segmentWidth = size.width / loops;

    for (int i = 0; i < loops; i++) {
      final double startX = i * segmentWidth;
      final double endX = (i + 1) * segmentWidth;
      final double controlX = startX + segmentWidth / 2;
      const double controlY = 30.0;

      path.moveTo(startX, 6);
      path.quadraticBezierTo(controlX, controlY, endX, 6);
    }
    canvas.drawPath(path, stringPaint);

    // 2. Draw hanging garlands
    final marigoldOrange = const Color(0xFFFB5607);
    final marigoldYellow = const Color(0xFFFFB703);
    final clayBrown = const Color(0xFFAB5C2A);

    const int itemsPerSegment = 6;
    int index = 0;

    for (int i = 0; i < loops; i++) {
      final double startX = i * segmentWidth;
      final double endX = (i + 1) * segmentWidth;
      final double controlX = startX + segmentWidth / 2;
      const double controlY = 30.0;

      for (int b = 0; b < itemsPerSegment; b++) {
        final double t = (b + 0.5) / itemsPerSegment;

        // Quadratic Bezier coordinate
        final double x = (1 - t) * (1 - t) * startX + 2 * (1 - t) * t * controlX + t * t * endX;
        final double y = (1 - t) * (1 - t) * 6 + 2 * (1 - t) * t * controlY + t * t * 6;

        index++;

        // Twinkle effect on flame
        final double phase = (index % 2 == 0) ? 0.0 : math.pi;
        final double flameScale = 0.85 + 0.3 * (math.sin(animationValue * math.pi * 5 + phase) * 0.5 + 0.5);

        // A. Draw little hanging marigold orange/yellow flower first
        final flowerPaint = Paint()
          ..color = (index % 2 == 0) ? marigoldOrange : marigoldYellow
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y + 2), 4, flowerPaint);

        // B. Draw Clay Diya base (terracotta bowl)
        final diyaPaint = Paint()
          ..color = clayBrown
          ..style = PaintingStyle.fill;
        
        final clayPath = Path();
        clayPath.moveTo(x - 8, y + 7);
        clayPath.cubicTo(x - 8, y + 15, x + 8, y + 15, x + 8, y + 7);
        clayPath.quadraticBezierTo(x, y + 9, x - 8, y + 7);
        clayPath.close();
        canvas.drawPath(clayPath, diyaPaint);

        // C. Draw glowing flame
        final flamePaint = Paint()
          ..color = const Color(0xFFFF5400)
          ..style = PaintingStyle.fill;
        
        final flameInnerPaint = Paint()
          ..color = const Color(0xFFFFD166)
          ..style = PaintingStyle.fill;

        final glowPaint = Paint()
          ..color = const Color(0xFFFFB703).withValues(alpha: 0.65 * flameScale)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

        // Glow circle
        canvas.drawCircle(Offset(x, y + 4), 10.0 * flameScale, glowPaint);

        // Outer flame tear-drop
        final flamePath = Path();
        flamePath.moveTo(x - 3 * flameScale, y + 6);
        flamePath.quadraticBezierTo(x, y + 8, x + 3 * flameScale, y + 6);
        flamePath.quadraticBezierTo(x + 2 * flameScale, y + 1, x, y - 2 * flameScale);
        flamePath.quadraticBezierTo(x - 2 * flameScale, y + 1, x - 3 * flameScale, y + 6);
        flamePath.close();
        canvas.drawPath(flamePath, flamePaint);

        // Inner flame yellow core
        final innerPath = Path();
        innerPath.moveTo(x - 1.5 * flameScale, y + 6);
        innerPath.quadraticBezierTo(x, y + 7, x + 1.5 * flameScale, y + 6);
        innerPath.quadraticBezierTo(x + 1 * flameScale, y + 3, x, y + 1);
        innerPath.quadraticBezierTo(x - 1 * flameScale, y + 3, x - 1.5 * flameScale, y + 6);
        innerPath.close();
        canvas.drawPath(innerPath, flameInnerPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DiyaGarlandPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

// ═══════════════════════════════════════════════════════════
//  DEEPAWALI INSTRUCTION CARD (GLOWING DIWALI STYLE)
// ═══════════════════════════════════════════════════════════
class DeepawaliInstructionCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPlayPrompt;

  const DeepawaliInstructionCard({
    super.key,
    required this.child,
    this.onPlayPrompt,
  });

  @override
  State<DeepawaliInstructionCard> createState() =>
      _DeepawaliInstructionCardState();
}

class _DeepawaliInstructionCardState extends State<DeepawaliInstructionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AvuruduTeacherGuideConfig.showLegacySpeechBubble) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          // Frosted glass warmth look
          color: const Color(0xFFFFFDF7).withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: const Color(0xFFFFB703), // Vibrant gold border
            width: 3.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFB703).withValues(alpha: 0.35),
              blurRadius: 16,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Interactive Floating Mascot (Fairy)
            GestureDetector(
              onTap: widget.onPlayPrompt,
              child: AnimatedBuilder(
                animation: _floatAnim,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnim.value),
                    child: child,
                  );
                },
                child: Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5D9),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFB5607), width: 1.5),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Image(image: AppAssets.image(
                    'assets/images/items_and_objects/fairy_guide.png'),
                    height: 55,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Text('🧚', style: TextStyle(fontSize: 34)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: widget.child),
          ],
        ),
      ),
    );
  }
}
