import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/assets/app_assets.dart';
import 'avurudu_teacher_guide_overlay.dart';

// ═══════════════════════════════════════════════════════════
//  SNOWFLAKE CLASS
// ═══════════════════════════════════════════════════════════
class Snowflake {
  double x; // 0.0 to 1.0
  double y; // 0.0 to 1.0
  double speed;
  double size;
  double angle;
  double spinSpeed;
  final int type; // 0 = circle, 1 = Unicode ❄, 2 = Unicode ❆

  Snowflake({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.angle,
    required this.spinSpeed,
    required this.type,
  });
}

// ═══════════════════════════════════════════════════════════
//  CHRISTMAS BACKGROUND (WITH SNOW & FAIRY LIGHTS)
// ═══════════════════════════════════════════════════════════
class ChristmasBackground extends StatefulWidget {
  final Widget child;
  final bool showSnow;
  final bool showLights;

  const ChristmasBackground({
    super.key,
    required this.child,
    this.showSnow = true,
    this.showLights = true,
  });

  @override
  State<ChristmasBackground> createState() => _ChristmasBackgroundState();
}

class _ChristmasBackgroundState extends State<ChristmasBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  final List<Snowflake> _snowflakes = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    // Initialize 60 snowflakes
    for (int i = 0; i < 60; i++) {
      _snowflakes.add(
        Snowflake(
          x: _random.nextDouble(),
          y: _random.nextDouble() * 1.5 - 0.5, // stagger start positions
          speed: 0.0015 + _random.nextDouble() * 0.0025,
          size: 4.0 + _random.nextDouble() * 8.0,
          angle: _random.nextDouble() * math.pi * 2,
          spinSpeed: 0.01 + _random.nextDouble() * 0.03,
          type: _random.nextInt(3),
        ),
      );
    }

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _animCtrl.addListener(_updateSnow);
  }

  void _updateSnow() {
    if (!widget.showSnow) return;
    setState(() {
      for (var flake in _snowflakes) {
        flake.y += flake.speed;
        flake.angle += flake.spinSpeed;
        flake.x += math.sin(flake.angle) * 0.001; // sway left/right

        // Reset if off bottom
        if (flake.y > 1.05) {
          flake.y = -0.05;
          flake.x = _random.nextDouble();
        }
        // Wrap horizontally
        if (flake.x < -0.05) flake.x = 1.05;
        if (flake.x > 1.05) flake.x = -0.05;
      }
    });
  }

  @override
  void dispose() {
    _animCtrl.removeListener(_updateSnow);
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Cozy winter night gradient
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF05110E), // Very dark pine shadow
                  Color(0xFF0E3023), // Deep spruce green
                  Color(0xFF4A0E17), // Rich mulled wine red
                ],
                stops: [0.0, 0.65, 1.0],
              ),
            ),
          ),
        ),

        // 2. Custom Painted Snowfall
        if (widget.showSnow)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: SnowfallPainter(snowflakes: _snowflakes),
              ),
            ),
          ),

        // 3. Custom Painted Twinkling Lights
        if (widget.showLights)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 80,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _animCtrl,
                builder: (context, _) {
                  return CustomPaint(
                    painter: FairyLightsPainter(
                      animationValue: _animCtrl.value,
                    ),
                  );
                },
              ),
            ),
          ),

        // 4. Main content child
        Positioned.fill(
          child: widget.child,
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SNOWFALL PAINTER
// ═══════════════════════════════════════════════════════════
class SnowfallPainter extends CustomPainter {
  final List<Snowflake> snowflakes;
  final Paint _snowPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
  final TextPainter _textPainter = TextPainter(textDirection: TextDirection.ltr);

  SnowfallPainter({required this.snowflakes});

  @override
  void paint(Canvas canvas, Size size) {
    for (var flake in snowflakes) {
      final dx = flake.x * size.width;
      final dy = flake.y * size.height;

      if (flake.type == 0) {
        // Soft circles
        _snowPaint.color = Colors.white.withValues(alpha: (0.4 + (flake.size / 12.0) * 0.55).clamp(0.1, 0.95));
        canvas.drawCircle(Offset(dx, dy), flake.size / 2.0, _snowPaint);
      } else {
        // Unicode shapes
        final char = flake.type == 1 ? '❄' : '❆';
        _textPainter.text = TextSpan(
          text: char,
          style: TextStyle(
            color: Colors.white.withValues(alpha: (0.3 + (flake.size / 12.0) * 0.5).clamp(0.1, 0.8)),
            fontSize: flake.size * 1.5,
            fontFamily: 'Roboto',
          ),
        );
        _textPainter.layout();
        _textPainter.paint(
          canvas,
          Offset(dx - _textPainter.width / 2, dy - _textPainter.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant SnowfallPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════
//  FAIRY LIGHTS PAINTER
// ═══════════════════════════════════════════════════════════
class FairyLightsPainter extends CustomPainter {
  final double animationValue;

  FairyLightsPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw hanging wire
    final wirePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    const int loops = 4;
    final double segmentWidth = size.width / loops;

    for (int i = 0; i < loops; i++) {
      final double startX = i * segmentWidth;
      final double endX = (i + 1) * segmentWidth;
      final double controlX = startX + segmentWidth / 2;
      const double controlY = 32.0;

      path.moveTo(startX, 6);
      path.quadraticBezierTo(controlX, controlY, endX, 6);
    }
    canvas.drawPath(path, wirePaint);

    // 2. Draw bulbs along wire
    final List<Color> bulbColors = [
      const Color(0xFFEF4444), // Red
      const Color(0xFFFFD166), // Yellow Gold
      const Color(0xFF10B981), // Emerald Green
      const Color(0xFF3B82F6), // Blue
      const Color(0xFFEC4899), // Pink
      const Color(0xFFF59E0B), // Amber
    ];

    final capPaint = Paint()
      ..color = const Color(0xFF475569)
      ..style = PaintingStyle.fill;

    const int bulbsPerSegment = 5;
    int bulbIndex = 0;

    for (int i = 0; i < loops; i++) {
      final double startX = i * segmentWidth;
      final double endX = (i + 1) * segmentWidth;
      final double controlX = startX + segmentWidth / 2;
      const double controlY = 32.0;

      for (int b = 0; b < bulbsPerSegment; b++) {
        // Calculate t coordinate for quadratic bezier
        final double t = (b + 0.5) / bulbsPerSegment;

        // Quadratic Bezier Formula: B(t) = (1-t)^2 * P0 + 2*(1-t)*t * P1 + t^2 * P2
        final double x = (1 - t) * (1 - t) * startX + 2 * (1 - t) * t * controlX + t * t * endX;
        final double y = (1 - t) * (1 - t) * 6 + 2 * (1 - t) * t * controlY + t * t * 6;

        final Color baseColor = bulbColors[bulbIndex % bulbColors.length];
        bulbIndex++;

        // Blinking phase determination
        // alternating twinkle using sine function
        final double phaseOffset = (bulbIndex % 2 == 0) ? 0.0 : math.pi;
        final double brightness = 0.35 + 0.65 * (math.sin(animationValue * math.pi * 4 + phaseOffset) * 0.5 + 0.5);

        final bulbPaint = Paint()
          ..color = baseColor.withValues(alpha: brightness)
          ..style = PaintingStyle.fill;

        final glowPaint = Paint()
          ..color = baseColor.withValues(alpha: brightness * 0.45)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

        // Draw little metal cap first
        canvas.drawRect(Rect.fromCenter(center: Offset(x, y - 2), width: 5, height: 4), capPaint);

        // Draw glow ring
        canvas.drawCircle(Offset(x, y + 4), 9.0 * brightness, glowPaint);

        // Draw egg/bulb shape
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y + 5), width: 7, height: 11), bulbPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant FairyLightsPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

// ═══════════════════════════════════════════════════════════
//  CHRISTMAS INSTRUCTION CARD
// ═══════════════════════════════════════════════════════════
class ChristmasInstructionCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPlayPrompt;

  const ChristmasInstructionCard({
    super.key,
    required this.child,
    this.onPlayPrompt,
  });

  @override
  State<ChristmasInstructionCard> createState() => _ChristmasInstructionCardState();
}

class _ChristmasInstructionCardState extends State<ChristmasInstructionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -4.0, end: 4.0).animate(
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
          // Frosted Glass Christmas Look
          color: const Color(0xFFFFFDF9).withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFFFD166), // Gold border
            width: 3.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: const Color(0xFF4A0E17).withValues(alpha: 0.12),
              blurRadius: 6,
              spreadRadius: -2,
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Interactive Floating Mascot (Fairy / Santa / Elf)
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
                    color: const Color(0xFFFDE2E4),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE63946), width: 1.5),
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
