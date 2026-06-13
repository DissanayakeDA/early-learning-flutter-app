import 'dart:math';
import 'package:flutter/material.dart';

/// Selects and renders the appropriate custom icon for each Avurudu activity node.
class AvuruduNodeIcon extends StatelessWidget {
  final String activityId;
  const AvuruduNodeIcon({super.key, required this.activityId});

  @override
  Widget build(BuildContext context) {
    switch (activityId) {
      case 'avurudu_koha':
        return const Center(child: Text('🐦', style: TextStyle(fontSize: 60)));
      case 'avurudu_prep':
        return const Center(child: Text('🧹', style: TextStyle(fontSize: 60)));
      case 'avurudu_moon':
        return const Center(child: Text('🌙', style: TextStyle(fontSize: 60)));
      case 'avurudu_bath':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: CuteBathChildPainter()),
            ),
          ),
        );
      case 'avurudu_dawn':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: BoilingPotNodePainter()),
            ),
          ),
        );
      case 'avurudu_temple':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: LotusNodePainter()),
            ),
          ),
        );
      case 'avurudu_hearth':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: HearthNodePainter()),
            ),
          ),
        );
      case 'avurudu_table':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: BetelLeafNodePainter()),
            ),
          ),
        );
      case 'avurudu_sweets':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: KokisNodePainter()),
            ),
          ),
        );
      case 'avurudu_elders':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: FamilyGreetingPainter()),
            ),
          ),
        );
      case 'avurudu_work':
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: CustomPaint(painter: WorkBagNodePainter()),
            ),
          ),
        );
      case 'avurudu_plant':
        return const Center(child: Text('🌱', style: TextStyle(fontSize: 60)));
      default:
        return const Center(child: Text('⭐', style: TextStyle(fontSize: 60)));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. CUTE BATH CHILD – avurudu_bath
// ─────────────────────────────────────────────────────────────────────────────
class CuteBathChildPainter extends CustomPainter {
  const CuteBathChildPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // ── GROUND GRASS ──
    final grassPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF81C784), const Color(0xFF4CAF50)],
      ).createShader(Rect.fromLTWH(0, h * 0.78, w, h * 0.22));
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, h * 0.78, w, h * 0.22),
        bottomLeft: const Radius.circular(20),
        bottomRight: const Radius.circular(20),
      ),
      grassPaint,
    );

    // ── WOODEN POSTS (Left & Right support beams for the pulley) ──
    final woodPaint = Paint()
      ..shader = LinearGradient(
        colors: const [Color(0xFF8D6E63), Color(0xFF5D4037)],
      ).createShader(Rect.fromLTWH(w * 0.22, h * 0.22, w * 0.56, h * 0.45));

    // Left post
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.25, w * 0.05, h * 0.45),
        const Radius.circular(3),
      ),
      woodPaint,
    );
    // Right post
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.71, h * 0.25, w * 0.05, h * 0.45),
        const Radius.circular(3),
      ),
      woodPaint,
    );
    // Crossbar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.22, w * 0.60, h * 0.06),
        const Radius.circular(4),
      ),
      woodPaint,
    );

    // ── PULLEY & ROPE ──
    // Pulley hanger
    canvas.drawLine(
      Offset(cx, h * 0.28),
      Offset(cx, h * 0.35),
      Paint()
        ..color = const Color(0xFF37474F)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
    // Pulley wheel
    canvas.drawCircle(
      Offset(cx, h * 0.37),
      w * 0.09,
      Paint()
        ..color = const Color(0xFF78909C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      Offset(cx, h * 0.37),
      3,
      Paint()..color = const Color(0xFF37474F),
    );

    // Rope hanging down from pulley to the bucket
    final ropePaint = Paint()
      ..color = const Color(0xFFD7CCC8)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    // Left rope side going down into well
    canvas.drawLine(Offset(cx - w * 0.07, h * 0.37), Offset(cx - w * 0.07, h * 0.62), ropePaint);
    // Right rope side going to bucket
    canvas.drawLine(Offset(cx + w * 0.07, h * 0.37), Offset(w * 0.42, h * 0.64), ropePaint);

    // ── WELL BASE (Stone/brick cylinder) ──
    final wellRect = Rect.fromLTWH(w * 0.16, h * 0.56, w * 0.68, h * 0.32);
    final stonePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: const [Color(0xFF90A4AE), Color(0xFF607D8B), Color(0xFF455A64)],
      ).createShader(wellRect);

    // Main cylinder body
    final wellBodyRRect = RRect.fromRectAndCorners(
      wellRect,
      bottomLeft: const Radius.circular(14),
      bottomRight: const Radius.circular(14),
    );
    canvas.drawRRect(wellBodyRRect, stonePaint);

    // Draw some brick texture lines on the well
    final brickPaint = Paint()
      ..color = const Color(0xFF37474F).withValues(alpha: 0.25)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    // Horizontal brick rows
    canvas.drawLine(Offset(w * 0.16, h * 0.66), Offset(w * 0.84, h * 0.66), brickPaint);
    canvas.drawLine(Offset(w * 0.16, h * 0.77), Offset(w * 0.84, h * 0.77), brickPaint);
    // Vertical brick dividers
    canvas.drawLine(Offset(w * 0.30, h * 0.56), Offset(w * 0.30, h * 0.66), brickPaint);
    canvas.drawLine(Offset(w * 0.60, h * 0.56), Offset(w * 0.60, h * 0.66), brickPaint);
    canvas.drawLine(Offset(w * 0.45, h * 0.66), Offset(w * 0.45, h * 0.77), brickPaint);
    canvas.drawLine(Offset(w * 0.72, h * 0.66), Offset(w * 0.72, h * 0.77), brickPaint);
    canvas.drawLine(Offset(w * 0.32, h * 0.77), Offset(w * 0.32, h * 0.88), brickPaint);
    canvas.drawLine(Offset(w * 0.58, h * 0.77), Offset(w * 0.58, h * 0.88), brickPaint);

    // Top outer rim (brick border)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.50, w * 0.72, h * 0.08),
        const Radius.circular(6),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFF78909C), Color(0xFF37474F)],
        ).createShader(Rect.fromLTWH(w * 0.14, h * 0.50, w * 0.72, h * 0.08)),
    );

    // Inner water visible at the opening
    final waterPaint = Paint()
      ..shader = RadialGradient(
        colors: const [Color(0xFF29B6F6), Color(0xFF0288D1)],
      ).createShader(Rect.fromLTWH(w * 0.18, h * 0.51, w * 0.64, h * 0.06));
    canvas.drawOval(
      Rect.fromLTWH(w * 0.18, h * 0.51, w * 0.64, h * 0.06),
      waterPaint,
    );

    // ── CUTE BUCKET SITTING ON RIM ──
    final bucketX = w * 0.35;
    final bucketY = h * 0.44;
    final bucketW = w * 0.20;
    final bucketH = h * 0.15;

    // Bucket handle
    final bucketHandlePaint = Paint()
      ..color = const Color(0xFF78909C)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromLTWH(bucketX, bucketY - 8, bucketW, bucketH),
      pi,
      pi,
      false,
      bucketHandlePaint,
    );

    // Bucket body path (trapezoid)
    final bucketPath = Path()
      ..moveTo(bucketX, bucketY)
      ..lineTo(bucketX + bucketW, bucketY)
      ..lineTo(bucketX + bucketW * 0.8, bucketY + bucketH)
      ..lineTo(bucketX + bucketW * 0.2, bucketY + bucketH)
      ..close();
    canvas.drawPath(
      bucketPath,
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFFB0BEC5), Color(0xFF546E7A)],
        ).createShader(Rect.fromLTWH(bucketX, bucketY, bucketW, bucketH)),
    );

    // Water inside bucket (rim overflow)
    canvas.drawOval(
      Rect.fromLTWH(bucketX, bucketY - 2, bucketW, 8),
      Paint()..color = const Color(0xFF00B0FF),
    );

    // ── DECORATIVE VINES & LEAVES ──
    final leafPaint = Paint()..color = Colors.green.shade600;
    canvas.drawCircle(Offset(w * 0.18, h * 0.62), 6, leafPaint);
    canvas.drawCircle(Offset(w * 0.21, h * 0.59), 4, leafPaint);
    canvas.drawCircle(Offset(w * 0.80, h * 0.64), 7, leafPaint);
    canvas.drawCircle(Offset(w * 0.77, h * 0.68), 5, leafPaint);

    // Small flower on the vine
    canvas.drawCircle(Offset(w * 0.20, h * 0.60), 3, Paint()..color = Colors.pinkAccent);
    canvas.drawCircle(Offset(w * 0.79, h * 0.66), 4, Paint()..color = Colors.amberAccent);

    // ── WATER SPLASHES (traditional bath feel) ──
    final splashPaint = Paint()
      ..color = const Color(0xFF4FC3F7).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    
    // Splashes around the bucket
    _drawSplashDrop(canvas, Offset(bucketX - 4, bucketY + 5), 3, splashPaint);
    _drawSplashDrop(canvas, Offset(bucketX + bucketW + 4, bucketY + 12), 4, splashPaint);
    _drawSplashDrop(canvas, Offset(bucketX + bucketW * 0.5, bucketY - 14), 3.5, splashPaint);
  }

  void _drawSplashDrop(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx - r * 0.8, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx + r * 0.8, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. BOILING MILK POT ON HEARTH – avurudu_dawn
// ─────────────────────────────────────────────────────────────────────────────
class BoilingPotNodePainter extends CustomPainter {
  const BoilingPotNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Hearth stones
    _drawStone(canvas, w * 0.10, h * 0.60, w * 0.22, h * 0.32);
    _drawStone(canvas, w * 0.68, h * 0.60, w * 0.22, h * 0.32);

    // Fire under pot
    _drawFlame(canvas, Offset(w * 0.50, h * 0.60), w * 0.20, h * 0.16);

    // Clay pot body
    final potPath = Path()
      ..moveTo(w * 0.29, h * 0.43)
      ..lineTo(w * 0.17, h * 0.56)
      ..quadraticBezierTo(w * 0.14, h * 0.76, w * 0.50, h * 0.82)
      ..quadraticBezierTo(w * 0.86, h * 0.76, w * 0.83, h * 0.56)
      ..lineTo(w * 0.71, h * 0.43)
      ..close();
    canvas.drawPath(
      potPath,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.25),
          radius: 0.85,
          colors: const [
            Color(0xFFBCAAA4),
            Color(0xFF8D6E63),
            Color(0xFF5D4037),
          ],
        ).createShader(Rect.fromLTWH(w * 0.14, h * 0.42, w * 0.72, h * 0.42)),
    );

    // Decorative stripe
    canvas.drawArc(
      Rect.fromLTWH(w * 0.16, h * 0.57, w * 0.68, h * 0.18),
      0,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF4E342E).withValues(alpha: 0.40)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // Pot shine
    final shinePath = Path()
      ..moveTo(w * 0.22, h * 0.53)
      ..quadraticBezierTo(w * 0.20, h * 0.64, w * 0.27, h * 0.72)
      ..quadraticBezierTo(w * 0.18, h * 0.62, w * 0.22, h * 0.53);
    canvas.drawPath(
        shinePath, Paint()..color = Colors.white.withValues(alpha: 0.30));

    // Pot rim (neck)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.27, h * 0.31, w * 0.46, h * 0.14),
        const Radius.circular(8),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFF6D4C41), Color(0xFF8D6E63)],
        ).createShader(Rect.fromLTWH(w * 0.27, h * 0.31, w * 0.46, h * 0.14)),
    );

    // Milk inside (visible at rim)
    final milkRimPath = Path()
      ..moveTo(w * 0.29, h * 0.33)
      ..lineTo(w * 0.71, h * 0.33)
      ..lineTo(w * 0.71, h * 0.37)
      ..quadraticBezierTo(w * 0.5, h * 0.45, w * 0.29, h * 0.37)
      ..close();
    canvas.drawPath(milkRimPath, Paint()..color = const Color(0xFFF5F5F5));

    // Milk foam overflowing
    final foamPaint = Paint()..color = Colors.white;
    for (final x in [w * 0.30, w * 0.40, w * 0.50, w * 0.60, w * 0.70]) {
      canvas.drawCircle(Offset(x, h * 0.32), w * 0.08, foamPaint);
    }
    canvas.drawRect(
        Rect.fromLTWH(w * 0.28, h * 0.22, w * 0.44, h * 0.12), foamPaint);

    // Overflow drips
    final dripPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        Offset(w * 0.25, h * 0.38), Offset(w * 0.20, h * 0.52), dripPaint);
    canvas.drawLine(
        Offset(w * 0.75, h * 0.38), Offset(w * 0.80, h * 0.52), dripPaint);

    // Steam wisps
    final steamPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    _drawSteam(canvas, Offset(w * 0.38, h * 0.21), steamPaint);
    _drawSteam(canvas, Offset(w * 0.53, h * 0.18), steamPaint);
    _drawSteam(canvas, Offset(w * 0.66, h * 0.21), steamPaint);
  }

  void _drawStone(Canvas canvas, double x, double y, double sw, double sh) {
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x, y, sw, sh),
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
        bottomLeft: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [Color(0xFF9E9E9E), Color(0xFF424242)],
        ).createShader(Rect.fromLTWH(x, y, sw, sh)),
    );
  }

  void _drawFlame(Canvas canvas, Offset center, double fw, double fh) {
    final flamePath = Path()
      ..moveTo(center.dx, center.dy)
      ..cubicTo(center.dx - fw, center.dy, center.dx - fw * 0.3, center.dy - fh,
          center.dx, center.dy - fh)
      ..cubicTo(center.dx + fw * 0.3, center.dy - fh, center.dx + fw, center.dy,
          center.dx, center.dy)
      ..close();
    canvas.drawPath(
      flamePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: const [Color(0xFFE65100), Color(0xFFFFD600)],
        ).createShader(
            Rect.fromCenter(center: center, width: fw * 2, height: fh)),
    );
  }

  void _drawSteam(Canvas canvas, Offset start, Paint paint) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(start.dx - 8, start.dy - 10, start.dx, start.dy - 20)
      ..quadraticBezierTo(start.dx + 8, start.dy - 30, start.dx, start.dy - 40);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// 6. LOTUS FLOWER (PANSALA / TEMPLE) – avurudu_temple
// ─────────────────────────────────────────────────────────────────────────────
class LotusNodePainter extends CustomPainter {
  const LotusNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // ── SACRED BODHI TREE FOLIAGE (Framing background) ──
    final foliagePaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.green.shade400, Colors.green.shade800],
      ).createShader(Rect.fromLTWH(w * 0.08, h * 0.25, w * 0.84, h * 0.40));
    
    // Left foliage clump
    canvas.drawCircle(Offset(w * 0.18, h * 0.46), w * 0.16, foliagePaint);
    canvas.drawCircle(Offset(w * 0.25, h * 0.38), w * 0.12, foliagePaint);
    // Right foliage clump
    canvas.drawCircle(Offset(w * 0.82, h * 0.46), w * 0.16, foliagePaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.38), w * 0.12, foliagePaint);

    // ── STUPA BASE (Pesa Walalu - Triple Circular Steps) ──
    final step1Paint = Paint()..color = const Color(0xFFD7CCC8); // Terracotta/grey base
    final step2Paint = Paint()..color = const Color(0xFFE0E0E0);
    final step3Paint = Paint()..color = const Color(0xFFEEEEEE);

    // Step 1 (Bottom)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.76, w * 0.68, h * 0.09),
        const Radius.circular(4),
      ),
      step1Paint,
    );
    // Step 2
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.69, w * 0.56, h * 0.08),
        const Radius.circular(4),
      ),
      step2Paint,
    );
    // Step 3
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.64, w * 0.48, h * 0.06),
        const Radius.circular(3),
      ),
      step3Paint,
    );

    // ── MAIN DOME (Garbhaya - White Semi-Sphere) ──
    final domeRect = Rect.fromLTWH(w * 0.26, h * 0.32, w * 0.48, w * 0.48);
    final domePath = Path()
      ..moveTo(w * 0.26, h * 0.64)
      ..arcTo(domeRect, pi, pi, false)
      ..close();

    final domePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [Colors.white, Color(0xFFF5F5F5), Color(0xFFE0E0E0)],
      ).createShader(domeRect);
    
    // Draw shadow under dome rim
    canvas.drawPath(domePath, Paint()..color = Colors.black.withValues(alpha: 0.06));
    canvas.drawPath(domePath, domePaint);

    // ── SQUARE CHAMBER (Hatharas Kotuwa) ──
    final chamberRect = Rect.fromLTWH(w * 0.43, h * 0.25, w * 0.14, h * 0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(chamberRect, const Radius.circular(2)),
      Paint()
        ..shader = LinearGradient(
          colors: const [Colors.white, Color(0xFFEEEEEE)],
        ).createShader(chamberRect),
    );
    // Darker outline for chamber definition
    canvas.drawRRect(
      RRect.fromRectAndRadius(chamberRect, const Radius.circular(2)),
      Paint()
        ..color = const Color(0xFFB0BEC5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // ── CONICAL SPIRE (Devatha Kotuwa & Kotha) ──
    final spirePath = Path()
      ..moveTo(w * 0.47, h * 0.25)
      ..lineTo(w * 0.53, h * 0.25)
      ..lineTo(cx, h * 0.08)
      ..close();
    
    final goldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: const [Color(0xFFF57F17), Color(0xFFFBC02D), Color(0xFFFFF59D)],
      ).createShader(Rect.fromLTWH(w * 0.47, h * 0.08, w * 0.06, h * 0.17));
    canvas.drawPath(spirePath, goldPaint);

    // Golden pinnacle ring (Kotha)
    canvas.drawCircle(
      Offset(cx, h * 0.08),
      w * 0.035,
      Paint()
        ..shader = RadialGradient(
          colors: const [Colors.white, Color(0xFFFFD54F), Color(0xFFFF8F00)],
        ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.08), radius: w * 0.035)),
    );

    // ── STUPA GATEWAY (Wahalkada) ──
    final gateWidth = w * 0.18;
    final gateHeight = h * 0.12;
    final gateX = cx - gateWidth / 2;
    final gateY = h * 0.56;

    // Arch outline
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(gateX, gateY, gateWidth, gateHeight),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFFFFB74D), Color(0xFFE65100)],
        ).createShader(Rect.fromLTWH(gateX, gateY, gateWidth, gateHeight)),
    );

    // Gate opening (Dark inside)
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(gateX + 3, gateY + 4, gateWidth - 6, gateHeight - 4),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF3E2723),
    );

    // ── BUDDHIST FLAG (Flying from spire) ──
    final flagPath = Path()
      ..moveTo(cx, h * 0.16)
      ..lineTo(cx + w * 0.18, h * 0.13)
      ..lineTo(cx, h * 0.20)
      ..close();
    canvas.drawPath(
      flagPath,
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFFE53935), Color(0xFFFFB300), Color(0xFF1E88E5)],
        ).createShader(Rect.fromLTWH(cx, h * 0.13, w * 0.18, h * 0.07)),
    );
    // Flag pole link
    canvas.drawLine(
      Offset(cx, h * 0.16),
      Offset(cx, h * 0.20),
      Paint()
        ..color = const Color(0xFF37474F)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// 8. FAMILY GREETING (AMMA + TATA + CHILD BOWING) – avurudu_elders
// ─────────────────────────────────────────────────────────────────────────────
class FamilyGreetingPainter extends CustomPainter {
  const FamilyGreetingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft backdrop aura (radiant light yellow/orange)
    final backdropPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF9C4).withValues(alpha: 0.8),
          const Color(0xFFFFF9C4).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.55), radius: w * 0.45));
    canvas.drawCircle(Offset(w * 0.5, h * 0.55), w * 0.45, backdropPaint);

    // Bench / Platform
    final benchPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.fill;
    final benchTop = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.15, h * 0.62, w * 0.70, h * 0.08),
      const Radius.circular(4),
    );
    canvas.drawRRect(benchTop, benchPaint);

    // Bench legs
    final legPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.25, h * 0.70), Offset(w * 0.25, h * 0.82), legPaint);
    canvas.drawLine(Offset(w * 0.75, h * 0.70), Offset(w * 0.75, h * 0.82), legPaint);

    // --- FATHER (Thatha) on the left (center x = w * 0.35) ---
    final tx = w * 0.35;
    final ty = h * 0.35;
    
    // Head
    canvas.drawCircle(Offset(tx, ty), w * 0.10, Paint()..color = const Color(0xFFFFE0B2));
    
    // Hair
    final hairPaint = Paint()..color = const Color(0xFF212121);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(tx, ty), radius: w * 0.10),
      pi, pi, true, hairPaint
    );
    // Ears
    canvas.drawCircle(Offset(tx - w * 0.10, ty), w * 0.02, Paint()..color = const Color(0xFFFFE0B2));
    canvas.drawCircle(Offset(tx + w * 0.10, ty), w * 0.02, Paint()..color = const Color(0xFFFFE0B2));

    // Father's Eyes & Smile
    final facePaint = Paint()
      ..color = const Color(0xFF4E342E)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Eyes (sleeping/smiling curved arcs)
    canvas.drawArc(Rect.fromCenter(center: Offset(tx - w * 0.035, ty - h * 0.01), width: w * 0.03, height: h * 0.015), pi, pi, false, facePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(tx + w * 0.035, ty - h * 0.01), width: w * 0.03, height: h * 0.015), pi, pi, false, facePaint);
    // Smile
    canvas.drawArc(Rect.fromCenter(center: Offset(tx, ty + h * 0.02), width: w * 0.05, height: h * 0.03), 0.1, pi - 0.2, false, facePaint);

    // Body (Shirt)
    final shirtPaint = Paint()..color = const Color(0xFFE0F7FA); // light cyan/white shirt
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tx - w * 0.09, ty + h * 0.10, w * 0.18, h * 0.18),
        const Radius.circular(8),
      ),
      shirtPaint,
    );
    // Collar
    final collarPaint = Paint()..color = Colors.white;
    final collarPath = Path()
      ..moveTo(tx - w * 0.04, ty + h * 0.10)
      ..lineTo(tx, ty + h * 0.14)
      ..lineTo(tx + w * 0.04, ty + h * 0.10)
      ..lineTo(tx + w * 0.06, ty + h * 0.10)
      ..lineTo(tx, ty + h * 0.16)
      ..lineTo(tx - w * 0.06, ty + h * 0.10)
      ..close();
    canvas.drawPath(collarPath, collarPaint);

    // Sarong
    final sarongPaint = Paint()..color = const Color(0xFF00ACC1); // beautiful teal
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(tx - w * 0.08, ty + h * 0.28, w * 0.16, h * 0.12),
        bottomLeft: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ),
      sarongPaint,
    );

    // Hands blessing (drawn reaching forward/downwards)
    final handPaint = Paint()..color = const Color(0xFFFFE0B2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tx - w * 0.04, ty + h * 0.24, w * 0.08, h * 0.08),
        const Radius.circular(4),
      ),
      handPaint,
    );

    // --- MOTHER (Amma) on the right (center x = w * 0.65) ---
    final ax = w * 0.65;
    final ay = h * 0.35;

    // Head
    canvas.drawCircle(Offset(ax, ay), w * 0.10, Paint()..color = const Color(0xFFFFE0B2));

    // Hair bun
    canvas.drawArc(
      Rect.fromCircle(center: Offset(ax, ay), radius: w * 0.10),
      pi, pi, true, hairPaint
    );
    // Hair bun behind head
    canvas.drawCircle(Offset(ax + w * 0.09, ay - h * 0.02), w * 0.04, hairPaint);
    // Flower in bun
    canvas.drawCircle(Offset(ax + w * 0.09, ay - h * 0.02), w * 0.015, Paint()..color = Colors.yellow);

    // Mother's Eyes & Smile
    canvas.drawArc(Rect.fromCenter(center: Offset(ax - w * 0.035, ay - h * 0.01), width: w * 0.03, height: h * 0.015), pi, pi, false, facePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(ax + w * 0.035, ay - h * 0.01), width: w * 0.03, height: h * 0.015), pi, pi, false, facePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(ax, ay + h * 0.02), width: w * 0.05, height: h * 0.03), 0.1, pi - 0.2, false, facePaint);
    
    // Bindi
    canvas.drawCircle(Offset(ax, ay - h * 0.03), w * 0.012, Paint()..color = const Color(0xFFD81B60));

    // Body (Blouse & Saree)
    final blousePaint = Paint()..color = const Color(0xFFD81B60); // elegant pink blouse
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ax - w * 0.09, ay + h * 0.10, w * 0.18, h * 0.12),
        const Radius.circular(8),
      ),
      blousePaint,
    );
    // Saree Wrap (orange/red saree)
    final sareePaint = Paint()..color = const Color(0xFFF4511E);
    final sareePath = Path()
      ..moveTo(ax - w * 0.09, ay + h * 0.18)
      ..lineTo(ax + w * 0.09, ay + h * 0.14)
      ..lineTo(ax + w * 0.07, ay + h * 0.40)
      ..lineTo(ax - w * 0.08, ay + h * 0.40)
      ..close();
    canvas.drawPath(sareePath, sareePaint);
    
    // Saree gold border
    final borderPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(sareePath, borderPaint);

    // Hands blessing
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ax - w * 0.04, ay + h * 0.24, w * 0.08, h * 0.08),
        const Radius.circular(4),
      ),
      handPaint,
    );

    // --- CHILD BOWING (Center bottom) ---
    final cx = w * 0.50;
    final cy = h * 0.72;

    // Child Head (leaning forward)
    canvas.drawCircle(Offset(cx, cy), w * 0.08, Paint()..color = const Color(0xFFFFE0B2));
    // Child Hair
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.08),
      pi * 1.1, pi * 1.0, true, hairPaint
    );

    // Child Body (tilted down)
    canvas.save();
    canvas.translate(cx, cy + h * 0.08);
    canvas.rotate(-pi / 12);
    final boyShirtPaint = Paint()..color = const Color(0xFF4CAF50); // green shirt
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.06, 0, w * 0.12, h * 0.12),
        const Radius.circular(4),
      ),
      boyShirtPaint,
    );
    canvas.restore();

    // Hands touching the floor (respecting)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.16, cy + h * 0.14, w * 0.12, h * 0.04),
        const Radius.circular(3),
      ),
      handPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.04, cy + h * 0.14, w * 0.12, h * 0.04),
        const Radius.circular(3),
      ),
      handPaint,
    );

    // Legs / Kneeling feet
    final pantsPaint = Paint()..color = const Color(0xFF388E3C);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.07, cy + h * 0.16, w * 0.14, h * 0.04),
        const Radius.circular(4),
      ),
      pantsPaint,
    );

    // --- BLESSING PARTICLES / STARS ---
    _drawStar(canvas, Offset(w * 0.42, h * 0.60), 6, Paint()..color = const Color(0xFFFFD54F));
    _drawStar(canvas, Offset(w * 0.58, h * 0.60), 6, Paint()..color = const Color(0xFFFFD54F));
    _drawStar(canvas, Offset(w * 0.50, h * 0.56), 8, Paint()..color = const Color(0xFFFFD54F));
    _drawStar(canvas, Offset(w * 0.35, h * 0.60), 5, Paint()..color = const Color(0xFFFFE082));
    _drawStar(canvas, Offset(w * 0.65, h * 0.60), 5, Paint()..color = const Color(0xFFFFE082));
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final a = (i * pi * 2 / 5) - pi / 2;
      final ia = a + pi / 5;
      if (i == 0) {
        path.moveTo(center.dx + r * cos(a), center.dy + r * sin(a));
      } else {
        path.lineTo(center.dx + r * cos(a), center.dy + r * sin(a));
      }
      path.lineTo(center.dx + r * 0.4 * cos(ia), center.dy + r * 0.4 * sin(ia));
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// 9. KOKIS & ASMI ON PLATE – avurudu_sweets
// ─────────────────────────────────────────────────────────────────────────────
class KokisNodePainter extends CustomPainter {
  const KokisNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.50;
    final cy = h * 0.50;

    // Drop Shadow for Plate
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, cy + h * 0.08), width: w * 0.88, height: h * 0.15),
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );

    // Terracotta Clay Plate (මැටි පිඟාන)
    final platePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.1, -0.1),
        colors: const [Color(0xFFE57373), Color(0xFFD84315), Color(0xFF5D4037)],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: w * 0.90, height: h * 0.82));
    
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: w * 0.90, height: h * 0.82),
      platePaint,
    );

    // Plate rim border
    final rimPaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: w * 0.90, height: h * 0.82),
      rimPaint,
    );

    // Cute traditional dots/dashes on the rim
    final dotPaint = Paint()..color = const Color(0xFFFFD54F);
    for (int i = 0; i < 16; i++) {
      final angle = i * pi / 8;
      final dx = cx + w * 0.42 * cos(angle);
      final dy = cy + h * 0.38 * sin(angle);
      canvas.drawCircle(Offset(dx, dy), 2.5, dotPaint);
    }

    // Banana Leaf on the plate (very cute green base)
    final leafPaint = Paint()..color = const Color(0xFF4CAF50);
    final leafBorderPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final leafRect = Rect.fromCenter(center: Offset(cx, cy), width: w * 0.76, height: h * 0.68);
    canvas.drawOval(leafRect, leafPaint);
    canvas.drawOval(leafRect, leafBorderPaint);

    // Draw banana leaf veins
    final veinPaint = Paint()
      ..color = const Color(0xFF81C784)
      ..strokeWidth = 1.5;
    for (double i = -0.3; i <= 0.3; i += 0.15) {
      canvas.drawLine(
        Offset(cx + w * i, cy - h * 0.30 * sqrt(1 - i * i)),
        Offset(cx + w * i, cy + h * 0.30 * sqrt(1 - i * i)),
        veinPaint,
      );
    }

    // --- ASMI (left side) ---
    _drawAsmi(canvas, Offset(cx - w * 0.18, cy + h * 0.02), w * 0.20);

    // --- KOKIS (right side, stacked) ---
    // Bottom Kokis
    _drawKokis(canvas, Offset(cx + w * 0.16, cy + h * 0.06), w * 0.18);
    // Top stacked Kokis
    _drawKokis(canvas, Offset(cx + w * 0.05, cy - h * 0.12), w * 0.15);
  }

  void _drawKokis(Canvas canvas, Offset center, double r) {
    final cx = center.dx;
    final cy = center.dy;

    // Kokis golden gradient body
    canvas.drawOval(
      Rect.fromCenter(center: center, width: r * 2, height: r * 1.5),
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFFFFF176), Color(0xFFF57F17)],
          center: const Alignment(-0.2, -0.2),
        ).createShader(Rect.fromCenter(center: center, width: r * 2, height: r * 1.5)),
    );

    // Outer outline
    canvas.drawOval(
      Rect.fromCenter(center: center, width: r * 2, height: r * 1.5),
      Paint()
        ..color = const Color(0xFFE65100)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Star-like petals (cutouts) inside kokis
    final cutoutPaint = Paint()
      ..color = const Color(0xFF4CAF50) // same as banana leaf, to look like a hole revealing the leaf!
      ..style = PaintingStyle.fill;
    
    // Draw 5 triangular/oval cutouts around center
    for (int i = 0; i < 5; i++) {
      final angle = i * pi * 2 / 5 - pi / 2;
      final ox = cx + r * 0.5 * cos(angle);
      final oy = cy + r * 0.38 * sin(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ox, oy), width: r * 0.35, height: r * 0.25),
        cutoutPaint,
      );
      // Cutout brown border
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ox, oy), width: r * 0.35, height: r * 0.25),
        Paint()
          ..color = const Color(0xFFE65100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    // Center circular hole
    canvas.drawCircle(center, r * 0.18, cutoutPaint);
    canvas.drawCircle(
      center,
      r * 0.18,
      Paint()
        ..color = const Color(0xFFE65100)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawAsmi(Canvas canvas, Offset center, double r) {
    final cx = center.dx;
    final cy = center.dy;

    // Nest background (creamy crispy batter color)
    final nestPaint = Paint()
      ..shader = RadialGradient(
        colors: const [Color(0xFFFFFDE7), Color(0xFFFFF59D)],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, nestPaint);
    
    // Outline
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFFFBC02D)..style = PaintingStyle.stroke..strokeWidth = 2);

    // Fine crispy lines / threads
    final linePaint = Paint()
      ..color = const Color(0xFFFFF9C4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    for (int i = -4; i <= 4; i++) {
      final y = cy + i * (r * 0.18);
      final pathH = Path()
        ..moveTo(cx - r * sqrt(1 - (i * 0.18) * (i * 0.18)), y)
        ..quadraticBezierTo(cx, y - 3, cx + r * sqrt(1 - (i * 0.18) * (i * 0.18)), y);
      canvas.drawPath(pathH, linePaint);

      final x = cx + i * (r * 0.18);
      final pathV = Path()
        ..moveTo(x, cy - r * sqrt(1 - (i * 0.18) * (i * 0.18)))
        ..quadraticBezierTo(x - 3, cy, x, cy + r * sqrt(1 - (i * 0.18) * (i * 0.18)));
      canvas.drawPath(pathV, linePaint);
    }

    // Red/pink treacle syrup drizzle (very cute and premium)
    final treaclePaint = Paint()
      ..color = const Color(0xFFAD1457)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final treaclePath = Path()
      ..moveTo(cx - r * 0.7, cy - r * 0.3)
      ..quadraticBezierTo(cx - r * 0.2, cy - r * 0.6, cx + r * 0.3, cy - r * 0.2)
      ..quadraticBezierTo(cx + r * 0.6, cy + r * 0.2, cx - r * 0.1, cy + r * 0.3)
      ..quadraticBezierTo(cx - r * 0.5, cy + r * 0.6, cx + r * 0.5, cy + r * 0.5);
    
    canvas.drawPath(treaclePath, treaclePaint);

    final treacleHighlight = Paint()
      ..color = const Color(0xFFF48FB1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(treaclePath, treacleHighlight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// 10. GRANDFATHER SITTING WITH AN OINTMENT BOWL UNDER A TREE – avurudu_oil
// ─────────────────────────────────────────────────────────────────────────────
class HairOilNodePainter extends CustomPainter {
  const HairOilNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final hairPaint = Paint()..color = const Color(0xFF212121);
    final skinPaint = Paint()..color = const Color(0xFFFFE0B2);
    final facePaint = Paint()
      ..color = const Color(0xFF4E342E)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 1. Hanging Leaves above (cord at top left/center)
    final cordPaint = Paint()
      ..color = const Color(0xFF795548)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.10, h * 0.05), Offset(w * 0.70, h * 0.05), cordPaint);

    // Green leaves hanging from the cord (center around w * 0.35)
    final leafGreen = Paint()..color = const Color(0xFF388E3C);
    final leafDarkGreen = Paint()..color = const Color(0xFF1B5E20);

    void drawLeaf(Canvas canvas, Offset stem, double angle, double scale) {
      canvas.save();
      canvas.translate(stem.dx, stem.dy);
      canvas.rotate(angle);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-w * 0.03 * scale, w * 0.04 * scale, 0, w * 0.09 * scale)
        ..quadraticBezierTo(w * 0.03 * scale, w * 0.04 * scale, 0, 0)
        ..close();
      canvas.drawPath(p, leafGreen);
      
      // Center vein
      final veinPaint = Paint()
        ..color = const Color(0xFF81C784)
        ..strokeWidth = 1;
      canvas.drawLine(Offset(0, 0), Offset(0, w * 0.08 * scale), veinPaint);
      canvas.restore();
    }

    drawLeaf(canvas, Offset(w * 0.32, h * 0.05), -0.2, 0.9);
    drawLeaf(canvas, Offset(w * 0.35, h * 0.05), 0.0, 1.1);
    drawLeaf(canvas, Offset(w * 0.38, h * 0.05), 0.2, 0.85);
    drawLeaf(canvas, Offset(w * 0.35, h * 0.12), -0.1, 0.9);

    // 2. Leaf Mat on the floor (where the boy stands, around x = w * 0.32, y = h * 0.84)
    final matPaint = Paint()..color = const Color(0xFF81C784);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.32, h * 0.85), width: w * 0.32, height: h * 0.05),
      matPaint,
    );
    // Draw individual leaves on the mat
    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3;
      final lx = w * 0.32 + w * 0.12 * cos(angle);
      final ly = h * 0.85 + h * 0.02 * sin(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(lx, ly), width: w * 0.06, height: h * 0.025),
        leafDarkGreen,
      );
    }

    // 3. CHILD (Boy, left side: x = w * 0.32)
    final cx = w * 0.32;
    final cy = h * 0.50; // Head center

    // Boy's Head
    canvas.drawCircle(Offset(cx, cy), w * 0.07, skinPaint);
    // Boy's Hair
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.07),
      pi * 1.1,
      pi * 1.0,
      true,
      hairPaint,
    );
    // Boy's Face details (eyes looking forward/up, smiling)
    canvas.drawArc(Rect.fromCenter(center: Offset(cx + w * 0.02, cy - h * 0.005), width: w * 0.02, height: h * 0.01), pi, pi, false, facePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(cx + w * 0.02, cy + h * 0.015), width: w * 0.02, height: h * 0.01), 0.1, pi - 0.2, false, facePaint);

    // Boy's Shirt (light green/yellow)
    final boyShirtPaint = Paint()..color = const Color(0xFFFFF176);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.05, cy + h * 0.07, w * 0.10, h * 0.15),
        const Radius.circular(5),
      ),
      boyShirtPaint,
    );
    // Boy's Hands folded in worship (anjali mudra)
    final handPaint = Paint()..color = const Color(0xFFFFE0B2);
    final handPath = Path()
      ..moveTo(cx + w * 0.03, cy + h * 0.10)
      ..lineTo(cx + w * 0.08, cy + h * 0.08)
      ..lineTo(cx + w * 0.09, cy + h * 0.13)
      ..lineTo(cx + w * 0.03, cy + h * 0.14)
      ..close();
    canvas.drawPath(handPath, handPaint);
    canvas.drawPath(handPath, Paint()..color = const Color(0xFFE0E0E0)..style = PaintingStyle.stroke..strokeWidth = 1);

    // Boy's Pants/Sarong (brown)
    final boyPantsPaint = Paint()..color = const Color(0xFFA1887F);
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.045, cy + h * 0.22, w * 0.09, h * 0.12), boyPantsPaint);
    // Boy's feet standing on leaf mat
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - w * 0.04, cy + h * 0.33, w * 0.035, h * 0.02), const Radius.circular(2)), skinPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + w * 0.005, cy + h * 0.33, w * 0.035, h * 0.02), const Radius.circular(2)), skinPaint);


    // 4. GRANDFATHER (Siya, right side: x = w * 0.65)
    final gx = w * 0.65;
    final gy = h * 0.32; // Head center

    // Grandfather's Head
    canvas.drawCircle(Offset(gx, gy), w * 0.08, skinPaint);
    // Grandfather's White Hair (bald on top, white hair on sides)
    final whiteHairPaint = Paint()..color = const Color(0xFFF5F5F5);
    canvas.drawCircle(Offset(gx - w * 0.075, gy - h * 0.01), w * 0.035, whiteHairPaint);
    canvas.drawCircle(Offset(gx + w * 0.075, gy - h * 0.01), w * 0.035, whiteHairPaint);
    canvas.drawCircle(Offset(gx - w * 0.05, gy - h * 0.05), w * 0.03, whiteHairPaint);
    canvas.drawCircle(Offset(gx + w * 0.05, gy - h * 0.05), w * 0.03, whiteHairPaint);
    
    // Eyes & Smile & Moustache
    canvas.drawArc(Rect.fromCenter(center: Offset(gx - w * 0.025, gy - h * 0.01), width: w * 0.02, height: h * 0.01), pi, pi, false, facePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(gx + w * 0.025, gy - h * 0.01), width: w * 0.02, height: h * 0.01), pi, pi, false, facePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(gx, gy + h * 0.015), width: w * 0.03, height: h * 0.02), 0.1, pi - 0.2, false, facePaint);
    // White Moustache
    final moustachePath = Path()
      ..moveTo(gx - w * 0.03, gy + h * 0.01)
      ..quadraticBezierTo(gx, gy + h * 0.025, gx + w * 0.03, gy + h * 0.01)
      ..quadraticBezierTo(gx, gy + h * 0.015, gx - w * 0.03, gy + h * 0.01)
      ..close();
    canvas.drawPath(moustachePath, whiteHairPaint);

    // Grandfather's Shirt (white)
    final shirtPaint = Paint()..color = const Color(0xFFECEFF1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(gx - w * 0.07, gy + h * 0.08, w * 0.14, h * 0.16),
        const Radius.circular(6),
      ),
      shirtPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(gx - w * 0.07, gy + h * 0.08, w * 0.14, h * 0.16),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFCFD8DC)..style = PaintingStyle.stroke..strokeWidth = 1,
    );

    // Grandfather's White Sarong
    final sarongPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(gx - w * 0.065, gy + h * 0.24, w * 0.13, h * 0.27), sarongPaint);
    canvas.drawRect(Rect.fromLTWH(gx - w * 0.065, gy + h * 0.24, w * 0.13, h * 0.27), Paint()..color = const Color(0xFFB0BEC5)..style = PaintingStyle.stroke..strokeWidth = 1);
    // Blue sash/belt on sarong
    canvas.drawRect(Rect.fromLTWH(gx - w * 0.068, gy + h * 0.24, w * 0.136, h * 0.025), Paint()..color = const Color(0xFF37474F));

    // Grandfather's feet
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(gx - w * 0.05, gy + h * 0.50, w * 0.04, h * 0.02), const Radius.circular(2)), skinPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(gx + w * 0.01, gy + h * 0.50, w * 0.04, h * 0.02), const Radius.circular(2)), skinPaint);

    // 5. Blessing Arm applying oil (Grandfather's right arm reaching to boy's head)
    final armPaint = Paint()
      ..color = const Color(0xFFFFE0B2)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(gx - w * 0.06, gy + h * 0.10), Offset(cx + w * 0.04, cy - h * 0.02), armPaint);
    // Blessing hand on head
    canvas.drawCircle(Offset(cx + w * 0.04, cy - h * 0.02), w * 0.015, skinPaint);

    // 6. Left arm holding Flat Oil Bowl
    canvas.drawLine(Offset(gx + w * 0.06, gy + h * 0.10), Offset(gx - w * 0.02, gy + h * 0.18), armPaint);
    // Oil bowl
    final bowlPaint = Paint()..color = const Color(0xFF8D6E63);
    canvas.drawOval(Rect.fromCenter(center: Offset(gx - w * 0.02, gy + h * 0.18), width: w * 0.10, height: h * 0.025), bowlPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(gx - w * 0.02, gy + h * 0.18), width: w * 0.08, height: h * 0.015), Paint()..color = const Color(0xFFFFD54F)); // oil inside
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// 11. TRADITIONAL WORK BAG – avurudu_work
// ─────────────────────────────────────────────────────────────────────────────
class WorkBagNodePainter extends CustomPainter {
  const WorkBagNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft sky backdrop gradient circle
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFE0F7FA), // Light cyan/blue sky
          const Color(0xFFFFF9C4), // Warm morning sun glow
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: w * 0.5));
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.48, skyPaint);

    // 2. Green background hills/bushes
    final bushPaint = Paint()..color = const Color(0xFF81C784); // pastel green
    canvas.drawCircle(Offset(w * 0.2, h * 0.65), w * 0.25, bushPaint);
    canvas.drawCircle(Offset(w * 0.85, h * 0.65), w * 0.22, bushPaint);

    // 3. Ground / Path
    final groundPaint = Paint()..color = const Color(0xFFA5D6A7);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.75, w, h * 0.25), groundPaint);

    final pathPaint = Paint()..color = const Color(0xFFFFF176); // yellow brick path
    final path = Path()
      ..moveTo(w * 0.15, h * 0.78)
      ..quadraticBezierTo(w * 0.45, h * 0.76, w * 0.85, h * 0.82)
      ..lineTo(w * 0.88, h * 0.88)
      ..quadraticBezierTo(w * 0.45, h * 0.84, w * 0.12, h * 0.88)
      ..close();
    canvas.drawPath(path, pathPaint);

    // 4. House Doorway on the left (x = w * 0.05 to w * 0.40)
    final housePaint = Paint()..color = const Color(0xFFFFCC80); // warm light orange wall
    canvas.drawRect(Rect.fromLTWH(0, h * 0.30, w * 0.38, h * 0.48), housePaint);
    
    // Roof (triangular slice)
    final roofPaint = Paint()..color = const Color(0xFFE57373); // reddish roof tile color
    final roofPath = Path()
      ..moveTo(0, h * 0.30)
      ..lineTo(w * 0.20, h * 0.18)
      ..lineTo(w * 0.42, h * 0.30)
      ..close();
    canvas.drawPath(roofPath, roofPaint);

    // Door Frame
    final doorFramePaint = Paint()..color = const Color(0xFF8D6E63);
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.22, h * 0.36), doorFramePaint);
    // Door inner opening (dark brown/black to show interior depth)
    final doorInnerPaint = Paint()..color = const Color(0xFF3E2723);
    canvas.drawRect(Rect.fromLTWH(w * 0.11, h * 0.45, w * 0.16, h * 0.33), doorInnerPaint);

    // 5. MOTHER (Amma) standing at doorway (x = w * 0.16)
    final mx = w * 0.16;
    final my = h * 0.52;
    // Head
    canvas.drawCircle(Offset(mx, my), w * 0.045, Paint()..color = const Color(0xFFFFE0B2));
    // Hair bun
    final hairPaint = Paint()..color = const Color(0xFF212121);
    canvas.drawArc(Rect.fromCircle(center: Offset(mx, my), radius: w * 0.045), pi, pi, true, hairPaint);
    canvas.drawCircle(Offset(mx - w * 0.04, my), w * 0.018, hairPaint); // bun on left/back
    // Blouse / Dress (red/pink)
    final mDressPaint = Paint()..color = const Color(0xFFE91E63);
    canvas.drawRect(Rect.fromLTWH(mx - w * 0.035, my + h * 0.04, w * 0.07, h * 0.16), mDressPaint);
    // Face details
    final mFacePaint = Paint()
      ..color = const Color(0xFF4E342E)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawArc(Rect.fromCenter(center: Offset(mx, my + h * 0.01), width: w * 0.02, height: h * 0.01), 0.1, pi - 0.2, false, mFacePaint);
    // Waving Hand
    final waveArmPaint = Paint()
      ..color = const Color(0xFFFFE0B2)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(mx + w * 0.03, my + h * 0.05), Offset(mx + w * 0.06, my - h * 0.01), waveArmPaint); // arm waving up
    canvas.drawCircle(Offset(mx + w * 0.06, my - h * 0.01), w * 0.012, Paint()..color = const Color(0xFFFFE0B2)); // hand

    // 6. CHILD standing next to Mother (x = w * 0.25)
    final cx = w * 0.26;
    final cy = h * 0.60;
    // Head
    canvas.drawCircle(Offset(cx, cy), w * 0.038, Paint()..color = const Color(0xFFFFE0B2));
    // Hair
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.038), pi, pi, true, hairPaint);
    // Dress / Shirt (yellow)
    final cDressPaint = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.025, cy + h * 0.035, w * 0.05, h * 0.10), cDressPaint);
    // Face detail (smile)
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy + h * 0.01), width: w * 0.015, height: h * 0.008), 0.1, pi - 0.2, false, mFacePaint);
    // Waving Hand
    canvas.drawLine(Offset(cx + w * 0.02, cy + h * 0.04), Offset(cx + w * 0.05, cy + h * 0.00), waveArmPaint); // arm waving up
    canvas.drawCircle(Offset(cx + w * 0.05, cy + h * 0.00), w * 0.01, Paint()..color = const Color(0xFFFFE0B2));

    // 7. FATHER (Thatha) leaving for work (x = w * 0.68)
    final fx = w * 0.68;
    final fy = h * 0.46;
    // Head
    canvas.drawCircle(Offset(fx, fy), w * 0.05, Paint()..color = const Color(0xFFFFE0B2));
    // Hair
    canvas.drawArc(Rect.fromCircle(center: Offset(fx, fy), radius: w * 0.05), pi, pi, true, hairPaint);
    // Eyes & Smile
    canvas.drawArc(Rect.fromCenter(center: Offset(fx - w * 0.015, fy - h * 0.005), width: w * 0.015, height: h * 0.008), pi, pi, false, mFacePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(fx + w * 0.015, fy - h * 0.005), width: w * 0.015, height: h * 0.008), pi, pi, false, mFacePaint);
    canvas.drawArc(Rect.fromCenter(center: Offset(fx, fy + h * 0.01), width: w * 0.025, height: h * 0.015), 0.1, pi - 0.2, false, mFacePaint);

    // Office Shirt (light blue)
    final fShirtPaint = Paint()..color = const Color(0xFF4DD0E1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(fx - w * 0.055, fy + h * 0.05, w * 0.11, h * 0.15),
        const Radius.circular(4),
      ),
      fShirtPaint,
    );
    // Trousers (grey)
    final fPantsPaint = Paint()..color = const Color(0xFF78909C);
    canvas.drawRect(Rect.fromLTWH(fx - w * 0.05, fy + h * 0.20, w * 0.10, h * 0.14), fPantsPaint);
    // Feet
    final shoePaint = Paint()..color = const Color(0xFF3E2723);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(fx - w * 0.05, fy + h * 0.33, w * 0.04, h * 0.02), const Radius.circular(2)), shoePaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(fx + w * 0.01, fy + h * 0.33, w * 0.04, h * 0.02), const Radius.circular(2)), shoePaint);

    // Waving back hand (left arm pointing back towards family)
    final fArmPaint = Paint()
      ..color = const Color(0xFFFFE0B2)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(fx - w * 0.045, fy + h * 0.08), Offset(fx - w * 0.09, fy + h * 0.02), fArmPaint);
    canvas.drawCircle(Offset(fx - w * 0.09, fy + h * 0.02), w * 0.012, Paint()..color = const Color(0xFFFFE0B2));

    // Holding work bag hand (right arm pointing down/forward)
    canvas.drawLine(Offset(fx + w * 0.045, fy + h * 0.08), Offset(fx + w * 0.085, fy + h * 0.16), fArmPaint);
    
    // Work Bag (briefcase/traditional bag)
    final bagPaint = Paint()..color = const Color(0xFF8D6E63);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(fx + w * 0.06, fy + h * 0.16, w * 0.09, h * 0.08),
        const Radius.circular(3),
      ),
      bagPaint,
    );
    // Bag handle
    final bagHandlePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromLTWH(fx + w * 0.075, fy + h * 0.13, w * 0.06, h * 0.06),
      pi,
      pi,
      false,
      bagHandlePaint,
    );

    // Cute decorative sun in corner
    final sunPaint = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(Offset(w * 0.88, h * 0.18), w * 0.08, sunPaint);
    // Sun rays
    final rayPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      final start = Offset(w * 0.88 + w * 0.11 * cos(angle), h * 0.18 + w * 0.11 * sin(angle));
      final end = Offset(w * 0.88 + w * 0.14 * cos(angle), h * 0.18 + w * 0.14 * sin(angle));
      canvas.drawLine(start, end, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class HearthNodePainter extends CustomPainter {
  const HearthNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.50;

    // ── STOVE BASE / HEARTH (Terracotta Clay U-shape Lipa) ──
    final stovePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.2, -0.3),
        radius: 0.8,
        colors: const [
          Color(0xFFD7CCC8), // Light clay/ash
          Color(0xFFA1887F), // Mid clay terracotta
          Color(0xFF5D4037), // Dark clay shadow
        ],
      ).createShader(Rect.fromLTWH(w * 0.15, h * 0.40, w * 0.70, h * 0.45));

    // Draw the U-shaped clay stove body opening frontwards
    final stovePath = Path()
      ..moveTo(w * 0.18, h * 0.82)
      ..lineTo(w * 0.18, h * 0.52)
      ..quadraticBezierTo(w * 0.18, h * 0.42, w * 0.30, h * 0.42) // left top shoulder
      ..lineTo(w * 0.70, h * 0.42) // top edge
      ..quadraticBezierTo(w * 0.82, h * 0.42, w * 0.82, h * 0.52) // right top shoulder
      ..lineTo(w * 0.82, h * 0.82)
      // inside arch opening for firewood
      ..lineTo(w * 0.72, h * 0.82)
      ..lineTo(w * 0.72, h * 0.58)
      ..quadraticBezierTo(cx, h * 0.48, w * 0.28, h * 0.58)
      ..lineTo(w * 0.28, h * 0.82)
      ..close();
    canvas.drawPath(stovePath, stovePaint);

    // Stove rim outlines
    canvas.drawPath(
      stovePath,
      Paint()
        ..color = const Color(0xFF4E342E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // The dark ash cavity inside the stove
    final cavityPath = Path()
      ..moveTo(w * 0.28, h * 0.82)
      ..lineTo(w * 0.28, h * 0.58)
      ..quadraticBezierTo(cx, h * 0.48, w * 0.72, h * 0.58)
      ..lineTo(w * 0.72, h * 0.82)
      ..close();
    canvas.drawPath(cavityPath, Paint()..color = const Color(0xFF2D150B));

    // Three support stones on top (for placing pots)
    final stonePaint = Paint()..color = const Color(0xFF78909C);
    // Left stone
    canvas.drawOval(Rect.fromLTWH(w * 0.18, h * 0.38, w * 0.12, h * 0.08), stonePaint);
    // Center back stone
    canvas.drawOval(Rect.fromLTWH(cx - w * 0.07, h * 0.35, w * 0.14, h * 0.08), stonePaint);
    // Right stone
    canvas.drawOval(Rect.fromLTWH(w * 0.70, h * 0.38, w * 0.12, h * 0.08), stonePaint);

    // ── FIREWOOD LOGS (දැව කොටන්) ──
    final woodPaint = Paint()
      ..shader = LinearGradient(
        colors: const [Color(0xFF795548), Color(0xFF3E2723)],
      ).createShader(Rect.fromLTWH(w * 0.25, h * 0.65, w * 0.50, h * 0.20));

    // Left log (angled right-up)
    canvas.save();
    canvas.translate(cx, h * 0.74);
    canvas.rotate(-pi / 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.25, -h * 0.04, w * 0.32, h * 0.08),
        const Radius.circular(4),
      ),
      woodPaint,
    );
    // Log cut-end circle (terracotta rings)
    canvas.drawCircle(Offset(-w * 0.25, 0), h * 0.04, Paint()..color = const Color(0xFFA1887F));
    canvas.drawCircle(Offset(-w * 0.25, 0), h * 0.02, Paint()..color = const Color(0xFF5D4037));
    canvas.restore();

    // Right log (angled left-up)
    canvas.save();
    canvas.translate(cx, h * 0.74);
    canvas.rotate(pi / 10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.07, -h * 0.04, w * 0.32, h * 0.08),
        const Radius.circular(4),
      ),
      woodPaint,
    );
    // Log cut-end circle
    canvas.drawCircle(Offset(w * 0.25, 0), h * 0.04, Paint()..color = const Color(0xFFA1887F));
    canvas.drawCircle(Offset(w * 0.25, 0), h * 0.02, Paint()..color = const Color(0xFF5D4037));
    canvas.restore();

    // ── GLOWING FIRE FLAME ──
    // Outer flame (large orange)
    final outerFlame = Path()
      ..moveTo(cx, h * 0.76)
      ..cubicTo(cx - w * 0.18, h * 0.76, cx - w * 0.05, h * 0.38, cx, h * 0.38)
      ..cubicTo(cx + w * 0.05, h * 0.38, cx + w * 0.18, h * 0.76, cx, h * 0.76)
      ..close();
    
    canvas.drawPath(
      outerFlame,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: const [Color(0xFFE65100), Color(0xFFFF9100)],
        ).createShader(Rect.fromLTWH(cx - w * 0.18, h * 0.38, w * 0.36, h * 0.38)),
    );

    // Inner flame (bright yellow)
    final innerFlame = Path()
      ..moveTo(cx, h * 0.76)
      ..cubicTo(cx - w * 0.10, h * 0.76, cx - w * 0.03, h * 0.48, cx, h * 0.48)
      ..cubicTo(cx + w * 0.03, h * 0.48, cx + w * 0.10, h * 0.76, cx, h * 0.76)
      ..close();
    
    canvas.drawPath(
      innerFlame,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: const [Color(0xFFFF9100), Color(0xFFFFEA00)],
        ).createShader(Rect.fromLTWH(cx - w * 0.10, h * 0.48, w * 0.20, h * 0.28)),
    );

    // Sparkles
    canvas.drawCircle(Offset(cx - 15, h * 0.44), 3, Paint()..color = const Color(0xFFFFEA00));
    canvas.drawCircle(Offset(cx + 12, h * 0.40), 2.5, Paint()..color = const Color(0xFFFFEA00));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BetelLeafNodePainter extends CustomPainter {
  const BetelLeafNodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;

    // Background soft glow
    final glowPaint = Paint()
      ..color = const Color(0xFFC8E6C9).withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, cy), w * 0.45, glowPaint);

    // 1. Position and sizes of the 3 leaves in the sheaf (pointing downwards)
    final leftCenter = Offset(cx - w * 0.12, cy + h * 0.08);
    final rightCenter = Offset(cx + w * 0.12, cy + h * 0.08);
    final centerCenter = Offset(cx, cy + h * 0.02);

    final leftSize = w * 0.36;
    final rightSize = w * 0.36;
    final centerSize = w * 0.42;

    final leftAngle = -pi / 8;
    final rightAngle = pi / 8;
    const centerAngle = 0.0;

    // Helper to calculate exact stem cleft coordinate at top of leaf
    Offset getCleftPoint(Offset leafCenter, double s, double angle) {
      // Cleft is at (0, -s * 0.4) relative to leaf center
      final ry = -s * 0.4;
      final rotatedX = -ry * sin(angle);
      final rotatedY = ry * cos(angle);
      return Offset(leafCenter.dx + rotatedX, leafCenter.dy + rotatedY);
    }

    final tieCenter = Offset(cx, cy - h * 0.32);
    final leftCleft = getCleftPoint(leftCenter, leftSize, leftAngle);
    final rightCleft = getCleftPoint(rightCenter, rightSize, rightAngle);
    final centerCleft = getCleftPoint(centerCenter, centerSize, centerAngle);

    // Draw Stems connecting leaves to the tie center (drawn behind leaves)
    final stemPaint = Paint()
      ..color = const Color(0xFF1B5E20)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(leftCleft, tieCenter, stemPaint);
    canvas.drawLine(rightCleft, tieCenter, stemPaint);
    canvas.drawLine(centerCleft, tieCenter, stemPaint);

    // 2. Draw Leaves (Back left, Back right, then Front center)
    _drawBetelLeaf(canvas, leftCenter, leftSize, leftAngle);
    _drawBetelLeaf(canvas, rightCenter, rightSize, rightAngle);
    _drawBetelLeaf(canvas, centerCenter, centerSize, centerAngle);

    // 3. Draw a cute golden thread/ribbon tying the stems at the top
    final tiePaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final tieFillPaint = Paint()..color = const Color(0xFFFFC107);

    // Draw center knot
    canvas.drawCircle(tieCenter, 4.5, tieFillPaint);
    canvas.drawCircle(tieCenter, 4.5, tiePaint);

    // Bow loops
    final leftLoopPath = Path()
      ..moveTo(tieCenter.dx, tieCenter.dy)
      ..cubicTo(tieCenter.dx - 12, tieCenter.dy - 10, tieCenter.dx - 18, tieCenter.dy + 2, tieCenter.dx, tieCenter.dy)
      ..close();
    canvas.drawPath(leftLoopPath, tieFillPaint);
    canvas.drawPath(leftLoopPath, tiePaint);

    final rightLoopPath = Path()
      ..moveTo(tieCenter.dx, tieCenter.dy)
      ..cubicTo(tieCenter.dx + 12, tieCenter.dy - 10, tieCenter.dx + 18, tieCenter.dy + 2, tieCenter.dx, tieCenter.dy)
      ..close();
    canvas.drawPath(rightLoopPath, tieFillPaint);
    canvas.drawPath(rightLoopPath, tiePaint);

    // Ribbon tails hanging down
    canvas.drawLine(tieCenter, Offset(tieCenter.dx - 9, tieCenter.dy + 12), tiePaint);
    canvas.drawLine(tieCenter, Offset(tieCenter.dx + 9, tieCenter.dy + 12), tiePaint);
  }

  void _drawBetelLeaf(Canvas canvas, Offset center, double size, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    // Deep forest green leaf body with radial gradient for depth
    final leafPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        radius: 0.85,
        colors: const [
          Color(0xFF2E7D32), // Vibrant fresh green
          Color(0xFF1B5E20), // Deep forest green border
          Color(0xFF0F380F), // Dark edge
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: size));

    final path = Path()
      ..moveTo(0, -size * 0.4)
      ..cubicTo(-size * 0.48, -size * 0.5, -size * 0.58, -size * 0.15, -size * 0.5, size * 0.12)
      ..cubicTo(-size * 0.42, size * 0.38, -size * 0.18, size * 0.54, 0, size * 0.6)
      ..cubicTo(size * 0.18, size * 0.54, size * 0.42, size * 0.38, size * 0.5, size * 0.12)
      ..cubicTo(size * 0.58, -size * 0.15, size * 0.48, -size * 0.5, 0, -size * 0.4)
      ..close();

    canvas.drawPath(path, leafPaint);

    // Border outline for definition
    final borderPaint = Paint()
      ..color = const Color(0xFF0F380F).withOpacity(0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, borderPaint);

    // Soft blurred lime-green shading along veins
    final shadingPaint = Paint()
      ..color = const Color(0xFF81C784).withOpacity(0.38)
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Thin crisp light-yellow/lime vein lines
    final veinPaint = Paint()
      ..color = const Color(0xFFE8F5E9)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Central vein
    final centralVein = Path()
      ..moveTo(0, -size * 0.36)
      ..lineTo(0, size * 0.56);

    // Lateral curved veins running parallel to the margins (concentric arcs)
    final lateralVeins = Path()
      // Upper pair
      ..moveTo(0, -size * 0.18)
      ..quadraticBezierTo(-size * 0.28, -size * 0.25, -size * 0.42, -size * 0.1)
      ..moveTo(0, -size * 0.18)
      ..quadraticBezierTo(size * 0.28, -size * 0.25, size * 0.42, -size * 0.1)
      
      // Middle pair
      ..moveTo(0, 0.0)
      ..quadraticBezierTo(-size * 0.38, -size * 0.05, -size * 0.46, size * 0.22)
      ..moveTo(0, 0.0)
      ..quadraticBezierTo(size * 0.38, -size * 0.05, size * 0.46, size * 0.22)

      // Lower pair
      ..moveTo(0, size * 0.18)
      ..quadraticBezierTo(-size * 0.28, size * 0.22, -size * 0.28, size * 0.44)
      ..moveTo(0, size * 0.18)
      ..quadraticBezierTo(size * 0.28, size * 0.22, size * 0.28, size * 0.44);

    // Draw soft shade highlights first
    canvas.drawPath(centralVein, shadingPaint);
    canvas.drawPath(lateralVeins, shadingPaint);

    // Draw crisp veins on top
    canvas.drawPath(centralVein, veinPaint);
    canvas.drawPath(lateralVeins, veinPaint);

    // Glossy leaf shine reflection
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    final highlightPath = Path()
      ..moveTo(-size * 0.12, -size * 0.25)
      ..quadraticBezierTo(-size * 0.32, -size * 0.05, -size * 0.22, size * 0.18)
      ..quadraticBezierTo(-size * 0.10, -size * 0.05, -size * 0.12, -size * 0.25)
      ..close();
    canvas.drawPath(highlightPath, highlightPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// UNIFIED AVURUDU GARDEN LANDSCAPE PAINTER (Based on Theme 6 / Punnya Kaalaya)
// ─────────────────────────────────────────────────────────────────────────────
class AvuruduGardenPainter extends CustomPainter {
  final bool showStupa;
  final bool showSun;
  final bool showMoon;
  final bool showStars;
  final bool showKohaBird;
  final bool showClouds;
  
  final Color skyTopColor;
  final Color skyMidColor;
  final Color skyBotColor;
  final Color backHillTopColor;
  final Color backHillBotColor;
  final Color foreHillTopColor;
  final Color foreHillBotColor;
  final List<Color>? flowerColors;

  const AvuruduGardenPainter({
    this.showStupa = false,
    this.showSun = true,
    this.showMoon = false,
    this.showStars = false,
    this.showKohaBird = false,
    this.showClouds = true,
    this.skyTopColor = const Color(0xFFB3E5FC),
    this.skyMidColor = const Color(0xFFE1F5FE),
    this.skyBotColor = const Color(0xFFFFF9C4),
    this.backHillTopColor = const Color(0xFFAED581),
    this.backHillBotColor = const Color(0xFF9CCC65),
    this.foreHillTopColor = const Color(0xFFC5E1A5),
    this.foreHillBotColor = const Color(0xFF81C784),
    this.flowerColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Sky Gradient
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          skyTopColor,
          skyMidColor,
          skyBotColor,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTRB(0, 0, w, h * 0.7));
    canvas.drawRect(Rect.fromLTRB(0, 0, w, h * 0.7), skyPaint);

    // 2. Stars (if showStars is true)
    if (showStars) {
      final starPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.fill;
      final starCenters = [
        Offset(w * 0.35, h * 0.08),
        Offset(w * 0.45, h * 0.14),
        Offset(w * 0.60, h * 0.07),
        Offset(w * 0.72, h * 0.13),
        Offset(w * 0.90, h * 0.09),
      ];
      for (final center in starCenters) {
        final path = Path()
          ..moveTo(center.dx, center.dy - 6)
          ..lineTo(center.dx + 1.5, center.dy - 1.5)
          ..lineTo(center.dx + 6, center.dy)
          ..lineTo(center.dx + 1.5, center.dy + 1.5)
          ..lineTo(center.dx, center.dy + 6)
          ..lineTo(center.dx - 1.5, center.dy + 1.5)
          ..lineTo(center.dx - 6, center.dy)
          ..lineTo(center.dx - 1.5, center.dy - 1.5)
          ..close();
        canvas.drawPath(path, starPaint);
      }
    }

    // 3. Sun (if showSun is true)
    if (showSun) {
      final sunPaint = Paint()
        ..color = const Color(0xFFFFF176)
        ..style = PaintingStyle.fill;
      final sunGlowPaint = Paint()
        ..color = const Color(0xFFFFF59D).withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(w * 0.15, h * 0.12), 48, sunGlowPaint);
      canvas.drawCircle(Offset(w * 0.15, h * 0.12), 32, sunPaint);
    }

    // 4. Moon (if showMoon is true)
    if (showMoon) {
      final moonPaint = Paint()
        ..color = const Color(0xFFFFF9C4)
        ..style = PaintingStyle.fill;
      final moonGlowPaint = Paint()
        ..color = const Color(0xFFFFF9C4).withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      
      final moonCenter = Offset(w * 0.15, h * 0.12);
      canvas.drawCircle(moonCenter, 42, moonGlowPaint);

      final moonPath = Path()
        ..moveTo(moonCenter.dx - 12, moonCenter.dy - 24)
        ..quadraticBezierTo(moonCenter.dx + 12, moonCenter.dy, moonCenter.dx + 6, moonCenter.dy + 24)
        ..quadraticBezierTo(moonCenter.dx - 6, moonCenter.dy + 12, moonCenter.dx - 12, moonCenter.dy - 24)
        ..close();
      canvas.drawPath(moonPath, moonPaint);
    }

    // 5. Koha Birds (if showKohaBird is true)
    if (showKohaBird) {
      final birdPaint = Paint()
        ..color = const Color(0xFF0D47A1).withValues(alpha: 0.25)
        ..style = PaintingStyle.fill;
      
      final birdPath1 = Path()
        ..moveTo(w * 0.65, h * 0.12)
        ..quadraticBezierTo(w * 0.67, h * 0.09, w * 0.70, h * 0.13)
        ..quadraticBezierTo(w * 0.72, h * 0.09, w * 0.74, h * 0.12)
        ..quadraticBezierTo(w * 0.70, h * 0.16, w * 0.65, h * 0.12)
        ..close();
      canvas.drawPath(birdPath1, birdPaint);

      final birdPath2 = Path()
        ..moveTo(w * 0.42, h * 0.08)
        ..quadraticBezierTo(w * 0.44, h * 0.05, w * 0.47, h * 0.09)
        ..quadraticBezierTo(w * 0.49, h * 0.05, w * 0.51, h * 0.08)
        ..quadraticBezierTo(w * 0.47, h * 0.12, w * 0.42, h * 0.08)
        ..close();
      canvas.drawPath(birdPath2, birdPaint);
    }

    // 6. Clouds
    if (showClouds) {
      final cloudPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..style = PaintingStyle.fill;
      
      // Cloud 1
      canvas.drawCircle(Offset(w * 0.5, h * 0.1), 20, cloudPaint);
      canvas.drawCircle(Offset(w * 0.54, h * 0.09), 24, cloudPaint);
      canvas.drawCircle(Offset(w * 0.46, h * 0.11), 16, cloudPaint);
      canvas.drawRect(Rect.fromLTRB(w * 0.44, h * 0.1, w * 0.56, h * 0.13), cloudPaint);

      // Cloud 2
      canvas.drawCircle(Offset(w * 0.8, h * 0.15), 16, cloudPaint);
      canvas.drawCircle(Offset(w * 0.83, h * 0.14), 20, cloudPaint);
      canvas.drawCircle(Offset(w * 0.77, h * 0.16), 12, cloudPaint);
      canvas.drawRect(Rect.fromLTRB(w * 0.75, h * 0.15, w * 0.85, h * 0.18), cloudPaint);
    }

    // 7. Stupa (Only if showStupa is true, drawn in background of distant hill)
    if (showStupa) {
      final stupaBaseY = h * 0.52;
      final stupaCenterX = w * 0.82;
      
      final stupaPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      final stupaShadowPaint = Paint()
        ..color = Colors.grey.shade200
        ..style = PaintingStyle.fill;
      final stupaOutline = Paint()
        ..color = const Color(0xFF5D4037).withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      // Base steps
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(stupaCenterX, stupaBaseY), width: 70, height: 8), const Radius.circular(2)), stupaPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(stupaCenterX, stupaBaseY - 6), width: 60, height: 6), const Radius.circular(1)), stupaPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(stupaCenterX, stupaBaseY), width: 70, height: 8), const Radius.circular(2)), stupaOutline);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(stupaCenterX, stupaBaseY - 6), width: 60, height: 6), const Radius.circular(1)), stupaOutline);

      // Dome
      final domeRect = Rect.fromLTRB(stupaCenterX - 22, stupaBaseY - 48, stupaCenterX + 22, stupaBaseY - 6);
      canvas.drawArc(domeRect, pi, pi, true, stupaPaint);
      canvas.drawArc(domeRect, pi, pi, true, stupaOutline);
      canvas.drawArc(domeRect, pi, pi / 2, true, stupaShadowPaint);
      canvas.drawArc(domeRect, pi, pi / 2, true, stupaOutline);

      // Square box
      final boxRect = Rect.fromLTRB(stupaCenterX - 7, stupaBaseY - 58, stupaCenterX + 7, stupaBaseY - 48);
      canvas.drawRect(boxRect, stupaPaint);
      canvas.drawRect(boxRect, stupaOutline);

      // Spire
      final spirePath = Path()
        ..moveTo(stupaCenterX - 4, stupaBaseY - 58)
        ..lineTo(stupaCenterX, stupaBaseY - 78)
        ..lineTo(stupaCenterX + 4, stupaBaseY - 58)
        ..close();
      canvas.drawPath(spirePath, stupaPaint);
      canvas.drawPath(spirePath, stupaOutline);

      // Golden Pinnacle
      final goldPaint = Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(stupaCenterX, stupaBaseY - 80), 3.0, goldPaint);
    }

    // 8. Distant Hill
    final backHillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          backHillTopColor,
          backHillBotColor,
        ],
      ).createShader(Rect.fromLTRB(0, h * 0.45, w, h));
    final backHillPath = Path()
      ..moveTo(0, h * 0.55)
      ..quadraticBezierTo(w * 0.4, h * 0.48, w * 0.75, h * 0.52)
      ..quadraticBezierTo(w * 0.9, h * 0.54, w, h * 0.5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(backHillPath, backHillPaint);

    // --- Cute Cartoon Trees (Aesthetic from video) ---
    void drawTree(Canvas canvas, double tx, double ty, double scale) {
      final trunkPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: const [Color(0xFF8D6E63), Color(0xFF5D4037)],
        ).createShader(Rect.fromLTWH(tx - 8 * scale, ty, 16 * scale, 65 * scale));

      final trunkPath = Path()
        ..moveTo(tx - 6 * scale, ty + 65 * scale)
        ..lineTo(tx - 4 * scale, ty)
        ..lineTo(tx + 4 * scale, ty)
        ..lineTo(tx + 6 * scale, ty + 65 * scale)
        ..close();
      canvas.drawPath(trunkPath, trunkPaint);

      // Overlapping round foliage circles
      final leafPaint1 = Paint()..color = const Color(0xFF81C784); // Soft pastel green
      final leafPaint2 = Paint()..color = const Color(0xFF66BB6A);
      final leafPaint3 = Paint()..color = const Color(0xFF4CAF50);

      canvas.drawCircle(Offset(tx - 18 * scale, ty - 5 * scale), 26 * scale, leafPaint3);
      canvas.drawCircle(Offset(tx + 18 * scale, ty - 5 * scale), 26 * scale, leafPaint2);
      canvas.drawCircle(Offset(tx, ty - 25 * scale), 32 * scale, leafPaint1);

      // Red apples
      final applePaint = Paint()..color = const Color(0xFFEF5350);
      canvas.drawCircle(Offset(tx - 12 * scale, ty - 12 * scale), 3.5 * scale, applePaint);
      canvas.drawCircle(Offset(tx + 14 * scale, ty - 4 * scale), 3.5 * scale, applePaint);
      canvas.drawCircle(Offset(tx + 2 * scale, ty - 22 * scale), 3.5 * scale, applePaint);
      canvas.drawCircle(Offset(tx - 4 * scale, ty - 2 * scale), 3.5 * scale, applePaint);
    }

    // Left tree
    drawTree(canvas, w * 0.15, h * 0.50, 1.0);
    // Right tree
    if (!showStupa) {
      drawTree(canvas, w * 0.85, h * 0.50, 0.95);
    } else {
      drawTree(canvas, w * 0.68, h * 0.52, 0.8);
    }

    // --- Cute Purple Picket Fence (Aesthetic from video) ---
    final fencePaint = Paint()..color = const Color(0xFFE8EAF6); // Soft lavender-white
    final fenceOutlinePaint = Paint()
      ..color = const Color(0xFFC5CAE9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final double fenceY = h * 0.53;
    final double fenceHeight = 32.0;
    final double slatWidth = 7.0;
    final double spacing = 14.0;

    // Draw horizontal rails
    canvas.drawRect(Rect.fromLTWH(0, fenceY + 8, w, 4), fencePaint);
    canvas.drawRect(Rect.fromLTWH(0, fenceY + 8, w, 4), fenceOutlinePaint);
    canvas.drawRect(Rect.fromLTWH(0, fenceY + 20, w, 4), fencePaint);
    canvas.drawRect(Rect.fromLTWH(0, fenceY + 20, w, 4), fenceOutlinePaint);

    // Draw vertical slats
    for (double x = 4; x < w; x += slatWidth + spacing) {
      final path = Path()
        ..moveTo(x, fenceY + fenceHeight)
        ..lineTo(x, fenceY + 5)
        ..lineTo(x + slatWidth / 2, fenceY)
        ..lineTo(x + slatWidth, fenceY + 5)
        ..lineTo(x + slatWidth, fenceY + fenceHeight)
        ..close();
      canvas.drawPath(path, fencePaint);
      canvas.drawPath(path, fenceOutlinePaint);
    }

    // 9. Foreground Hill
    final foreHillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          foreHillTopColor,
          foreHillBotColor,
        ],
      ).createShader(Rect.fromLTRB(0, h * 0.55, w, h));
    final foreHillPath = Path()
      ..moveTo(0, h * 0.6)
      ..quadraticBezierTo(w * 0.35, h * 0.65, w * 0.65, h * 0.58)
      ..quadraticBezierTo(w * 0.85, h * 0.54, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(foreHillPath, foreHillPaint);

    // 10. Cute background tufts
    final plantOutlinePaint = Paint()
      ..color = const Color(0xFF33691E).withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    final tuft1 = Path()
      ..moveTo(w * 0.2, h * 0.58)
      ..quadraticBezierTo(w * 0.18, h * 0.54, w * 0.16, h * 0.55)
      ..moveTo(w * 0.2, h * 0.58)
      ..quadraticBezierTo(w * 0.2, h * 0.53, w * 0.2, h * 0.53)
      ..moveTo(w * 0.2, h * 0.58)
      ..quadraticBezierTo(w * 0.22, h * 0.54, w * 0.24, h * 0.55);
    canvas.drawPath(tuft1, plantOutlinePaint);

    final tuft2 = Path()
      ..moveTo(w * 0.7, h * 0.56)
      ..quadraticBezierTo(w * 0.68, h * 0.52, w * 0.65, h * 0.53)
      ..moveTo(w * 0.7, h * 0.56)
      ..quadraticBezierTo(w * 0.7, h * 0.51, w * 0.7, h * 0.51)
      ..moveTo(w * 0.7, h * 0.56)
      ..quadraticBezierTo(w * 0.72, h * 0.52, w * 0.75, h * 0.53);
    canvas.drawPath(tuft2, plantOutlinePaint);

    // 11. Grass flowers
    final flowerPaint = Paint()..style = PaintingStyle.fill;
    final flowerCenters = [
      Offset(w * 0.1, h * 0.85),
      Offset(w * 0.22, h * 0.78),
      Offset(w * 0.45, h * 0.9),
      Offset(w * 0.72, h * 0.82),
      Offset(w * 0.88, h * 0.88),
    ];
    final defaultColors = [
      Colors.pink.shade300,
      Colors.amber.shade400,
      Colors.red.shade300,
      Colors.pink.shade300,
      Colors.white,
    ];
    final activeFlowerColors = flowerColors ?? defaultColors;

    for (int i = 0; i < flowerCenters.length; i++) {
      final center = flowerCenters[i];
      flowerPaint.color = activeFlowerColors[i % activeFlowerColors.length];
      canvas.drawCircle(Offset(center.dx - 3, center.dy), 3, flowerPaint);
      canvas.drawCircle(Offset(center.dx + 3, center.dy), 3, flowerPaint);
      canvas.drawCircle(Offset(center.dx, center.dy - 3), 3, flowerPaint);
      canvas.drawCircle(Offset(center.dx, center.dy + 3), 3, flowerPaint);
      flowerPaint.color = const Color(0xFFFFD54F);
      canvas.drawCircle(center, 2, flowerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AvuruduGardenPainter oldDelegate) {
    return oldDelegate.showStupa != showStupa ||
        oldDelegate.showSun != showSun ||
        oldDelegate.showMoon != showMoon ||
        oldDelegate.showStars != showStars ||
        oldDelegate.showKohaBird != showKohaBird ||
        oldDelegate.skyTopColor != skyTopColor ||
        oldDelegate.skyMidColor != skyMidColor ||
        oldDelegate.skyBotColor != skyBotColor ||
        oldDelegate.backHillTopColor != backHillTopColor ||
        oldDelegate.backHillBotColor != backHillBotColor ||
        oldDelegate.foreHillTopColor != foreHillTopColor ||
        oldDelegate.foreHillBotColor != foreHillBotColor;
  }
}
