import 'package:flutter/material.dart';

class CutePaintBucket extends StatelessWidget {
  final Color color;
  final double size;
  final bool isSelected;
  final bool isDone;

  const CutePaintBucket({
    super.key,
    required this.color,
    this.size = 65,
    this.isSelected = false,
    this.isDone = false,
  });

  @override
  Widget build(BuildContext context) {
    // Generate desaturated light body color for the bucket base
    final hsl = HSLColor.fromColor(color);
    final bucketBodyColor = hsl
        .withLightness((hsl.lightness * 1.25).clamp(0.8, 0.95))
        .withSaturation((hsl.saturation * 0.45).clamp(0.2, 0.6))
        .toColor();

    return Opacity(
      opacity: isDone ? 0.45 : 1.0,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: _CutePaintBucketPainter(
                paintColor: color,
                bucketColor: bucketBodyColor,
                isSelected: isSelected,
              ),
            ),
            if (isDone)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CutePaintBucketPainter extends CustomPainter {
  final Color paintColor;
  final Color bucketColor;
  final bool isSelected;

  _CutePaintBucketPainter({
    required this.paintColor,
    required this.bucketColor,
    required this.isSelected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Draw select indicator glow if selected
    if (isSelected) {
      final glowPaint = Paint()
        ..color = paintColor.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.52, glowPaint);

      final borderPaint = Paint()
        ..color = paintColor.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.48, borderPaint);
    }

    // Canvas scaling to match bounds
    // We leave a 5% margin to prevent clipping of drips and splashes
    final double pad = w * 0.05;
    final double cw = w - 2 * pad;
    final double ch = h - 2 * pad;

    canvas.save();
    canvas.translate(pad, pad);

    // ─────────────────────────────────────────────────────────────────────────
    // DRAW BUCKET
    // ─────────────────────────────────────────────────────────────────────────
    // Bucket dimensions:
    // Left: cw * 0.1, Right: cw * 0.65
    // Top: ch * 0.45, Bottom: ch * 0.9
    final bucketPaint = Paint()
      ..color = bucketColor
      ..style = PaintingStyle.fill;

    final bucketStroke = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path bucketPath = Path();
    bucketPath.moveTo(cw * 0.1, ch * 0.45); // Top-left
    bucketPath.lineTo(cw * 0.6, ch * 0.45); // Top-right
    bucketPath.quadraticBezierTo(cw * 0.62, ch * 0.45, cw * 0.56, ch * 0.88); // Right side
    bucketPath.quadraticBezierTo(cw * 0.55, ch * 0.9, cw * 0.5, ch * 0.9); // Bottom curve
    bucketPath.lineTo(cw * 0.2, ch * 0.9); // Bottom-left
    bucketPath.quadraticBezierTo(cw * 0.15, ch * 0.9, cw * 0.14, ch * 0.88); // Left bottom curve
    bucketPath.close();

    canvas.drawPath(bucketPath, bucketPaint);
    canvas.drawPath(bucketPath, bucketStroke);

    // Bucket Top Rim Oval (shows depth)
    final rimPaint = Paint()
      ..color = bucketColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    final Rect rimRect = Rect.fromLTRB(cw * 0.1, ch * 0.42, cw * 0.6, ch * 0.48);
    canvas.drawOval(rimRect, rimPaint);
    canvas.drawOval(rimRect, bucketStroke);

    // Paint level inside the rim
    final innerPaintLevel = Paint()
      ..color = paintColor
      ..style = PaintingStyle.fill;
    final Rect innerPaintRect = Rect.fromLTRB(cw * 0.12, ch * 0.44, cw * 0.58, ch * 0.48);
    canvas.drawOval(innerPaintRect, innerPaintLevel);

    // ─────────────────────────────────────────────────────────────────────────
    // DRAW SPLASH & DRIPS
    // ─────────────────────────────────────────────────────────────────────────
    final paintFill = Paint()
      ..color = paintColor
      ..style = PaintingStyle.fill;

    // Big heart/organic splash coming out from top left of bucket
    final Path splashPath = Path();
    splashPath.moveTo(cw * 0.2, ch * 0.45);
    // Splash going up-left:
    splashPath.cubicTo(cw * 0.05, ch * 0.35, cw * -0.05, ch * 0.1, cw * 0.18, ch * 0.12);
    splashPath.cubicTo(cw * 0.28, ch * 0.13, cw * 0.35, ch * 0.25, cw * 0.32, ch * 0.45);
    splashPath.close();
    canvas.drawPath(splashPath, paintFill);
    canvas.drawPath(splashPath, bucketStroke);

    // Secondary smaller splash drop next to it
    final Path miniSplashPath = Path();
    miniSplashPath.moveTo(cw * 0.3, ch * 0.45);
    miniSplashPath.cubicTo(cw * 0.28, ch * 0.32, cw * 0.38, ch * 0.2, cw * 0.42, ch * 0.35);
    miniSplashPath.cubicTo(cw * 0.44, ch * 0.42, cw * 0.35, ch * 0.45, cw * 0.3, ch * 0.45);
    canvas.drawPath(miniSplashPath, paintFill);
    canvas.drawPath(miniSplashPath, bucketStroke);

    // Flying sparkles/drops
    final sparklesPaint = Paint()
      ..color = paintColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cw * -0.04, ch * 0.25), 3, sparklesPaint);
    canvas.drawCircle(Offset(cw * -0.04, ch * 0.25), 3, bucketStroke..strokeWidth = 1.2);
    
    canvas.drawCircle(Offset(cw * 0.08, ch * 0.04), 2.5, sparklesPaint);
    canvas.drawCircle(Offset(cw * 0.08, ch * 0.04), 2.5, bucketStroke..strokeWidth = 1.2);

    // Drips down the front of the bucket
    final Path dripPath = Path();
    dripPath.moveTo(cw * 0.22, ch * 0.47);
    dripPath.quadraticBezierTo(cw * 0.25, ch * 0.62, cw * 0.25, ch * 0.64);
    dripPath.arcToPoint(Offset(cw * 0.3, ch * 0.64), radius: Radius.circular(cw * 0.025), largeArc: true);
    dripPath.quadraticBezierTo(cw * 0.3, ch * 0.47, cw * 0.34, ch * 0.47);
    canvas.drawPath(dripPath, paintFill);
    canvas.drawPath(dripPath, bucketStroke..strokeWidth = 2.5);

    // ─────────────────────────────────────────────────────────────────────────
    // DRAW BUCKET FACE
    // ─────────────────────────────────────────────────────────────────────────
    // Center of bucket body: x ~ cw*0.35, y ~ ch*0.68
    final double eyeY = ch * 0.68;
    final double leftEyeX = cw * 0.26;
    final double rightEyeX = cw * 0.44;

    final facePaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.fill;

    // Eyes
    canvas.drawCircle(Offset(leftEyeX, eyeY), 3.5, facePaint);
    canvas.drawCircle(Offset(rightEyeX, eyeY), 3.5, facePaint);
    // Eye Highlights
    final eyeHighlightPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(leftEyeX - 1.2, eyeY - 1.2), 1.2, eyeHighlightPaint);
    canvas.drawCircle(Offset(rightEyeX - 1.2, eyeY - 1.2), 1.2, eyeHighlightPaint);

    // Happy Mouth
    final Path mouthPath = Path();
    mouthPath.moveTo(cw * 0.31, ch * 0.73);
    mouthPath.quadraticBezierTo(cw * 0.35, ch * 0.79, cw * 0.39, ch * 0.73);
    mouthPath.quadraticBezierTo(cw * 0.35, ch * 0.74, cw * 0.31, ch * 0.73);
    canvas.drawPath(mouthPath, facePaint);

    // Cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF85A1).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset(leftEyeX - 4.5, eyeY + 2.5), width: 6, height: 4), cheekPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(rightEyeX + 4.5, eyeY + 2.5), width: 6, height: 4), cheekPaint);

    // ─────────────────────────────────────────────────────────────────────────
    // DRAW PAINT BRUSH (PENCIL/BRUSH)
    // ─────────────────────────────────────────────────────────────────────────
    // Positioned to the right: x ~ cw*0.7 to cw*0.95
    // Height: ch*0.25 to ch*0.85
    // Handle, Metal Band, Bristles, Paint Tip
    
    // Wooden Handle
    final handlePaint = Paint()
      ..color = const Color(0xFFE5A93B) // Light brown wood
      ..style = PaintingStyle.fill;
    final Path handlePath = Path();
    handlePath.moveTo(cw * 0.77, ch * 0.7);
    handlePath.quadraticBezierTo(cw * 0.75, ch * 0.85, cw * 0.78, ch * 0.88); // Tip
    handlePath.quadraticBezierTo(cw * 0.82, ch * 0.88, cw * 0.83, ch * 0.7);
    handlePath.close();
    canvas.drawPath(handlePath, handlePaint);
    canvas.drawPath(handlePath, bucketStroke..strokeWidth = 2.2);

    // Silver/Metal Ferrule (Band)
    final ferrulePaint = Paint()
      ..color = const Color(0xFF90E0EF) // Cute light blue metallic
      ..style = PaintingStyle.fill;
    final Rect ferruleRect = Rect.fromLTRB(cw * 0.72, ch * 0.52, cw * 0.88, ch * 0.7);
    canvas.drawRRect(RRect.fromRectAndRadius(ferruleRect, const Radius.circular(3)), ferrulePaint);
    canvas.drawRRect(RRect.fromRectAndRadius(ferruleRect, const Radius.circular(3)), bucketStroke..strokeWidth = 2.2);

    // Cute face on the Brush ferrule
    final double brushEyeY = ch * 0.6;
    final double brushLeftEyeX = cw * 0.76;
    final double brushRightEyeX = cw * 0.84;
    canvas.drawCircle(Offset(brushLeftEyeX, brushEyeY), 1.8, facePaint);
    canvas.drawCircle(Offset(brushRightEyeX, brushEyeY), 1.8, facePaint);
    canvas.drawCircle(Offset(brushLeftEyeX - 0.5, brushEyeY - 0.5), 0.5, eyeHighlightPaint);
    canvas.drawCircle(Offset(brushRightEyeX - 0.5, brushEyeY - 0.5), 0.5, eyeHighlightPaint);

    final Path brushMouthPath = Path();
    brushMouthPath.moveTo(cw * 0.78, ch * 0.64);
    brushMouthPath.quadraticBezierTo(cw * 0.8, ch * 0.67, cw * 0.82, ch * 0.64);
    canvas.drawPath(brushMouthPath, bucketStroke..strokeWidth = 1.2..style = PaintingStyle.stroke);

    // Bristles (Base)
    final bristlePaint = Paint()
      ..color = const Color(0xFFFFE5B4) // Tan/cream hair
      ..style = PaintingStyle.fill;
    final Path bristlePath = Path();
    bristlePath.moveTo(cw * 0.73, ch * 0.52);
    bristlePath.lineTo(cw * 0.71, ch * 0.32);
    bristlePath.quadraticBezierTo(cw * 0.8, ch * 0.25, cw * 0.89, ch * 0.32);
    bristlePath.lineTo(cw * 0.87, ch * 0.52);
    bristlePath.close();
    canvas.drawPath(bristlePath, bristlePaint);
    canvas.drawPath(bristlePath, bucketStroke..strokeWidth = 2.2);

    // Paint Tip on bristles (Wet paint matching the selected color)
    final Path wetPaintTipPath = Path();
    wetPaintTipPath.moveTo(cw * 0.71, ch * 0.32);
    wetPaintTipPath.quadraticBezierTo(cw * 0.8, ch * 0.25, cw * 0.89, ch * 0.32);
    // Drips/irregular shapes on bristles
    wetPaintTipPath.lineTo(cw * 0.88, ch * 0.38);
    wetPaintTipPath.quadraticBezierTo(cw * 0.85, ch * 0.45, cw * 0.81, ch * 0.4);
    wetPaintTipPath.quadraticBezierTo(cw * 0.77, ch * 0.44, cw * 0.73, ch * 0.36);
    wetPaintTipPath.close();
    canvas.drawPath(wetPaintTipPath, paintFill);
    canvas.drawPath(wetPaintTipPath, bucketStroke..strokeWidth = 2.2);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CutePaintBucketPainter oldDelegate) {
    return oldDelegate.paintColor != paintColor ||
        oldDelegate.bucketColor != bucketColor ||
        oldDelegate.isSelected != isSelected;
  }
}
