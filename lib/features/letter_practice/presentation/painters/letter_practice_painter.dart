import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/models/letter_stroke_model.dart';
import '../../data/models/sinhala_letter_model.dart';

class LetterPracticePainter extends CustomPainter {
  const LetterPracticePainter({
    required this.letter,
    required this.tracePoints,
    required this.activeStrokeIndex,
  });

  final SinhalaLetterModel letter;
  final List<Offset?> tracePoints;
  final int activeStrokeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGuideLetter(canvas, size);
    _paintStrokeGuides(canvas, size);
    _paintUserTrace(canvas);
  }

  void _paintGuideLetter(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: letter.char,
        style: TextStyle(
          color: const Color(0xFF94A3B8).withValues(alpha: 0.22),
          fontSize: size.shortestSide * 0.62,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);

    final offset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );
    textPainter.paint(canvas, offset);
  }

  void _paintStrokeGuides(Canvas canvas, Size size) {
    if (!letter.hasStrokePaths) {
      return;
    }

    final scale = math.min(
      size.width / letter.canvasWidth,
      size.height / letter.canvasHeight,
    );
    final dx = (size.width - (letter.canvasWidth * scale)) / 2;
    final dy = (size.height - (letter.canvasHeight * scale)) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    for (var index = 0; index < letter.strokes.length; index++) {
      final stroke = letter.strokes[index];
      final path = _parseStrokePath(stroke);
      if (path == null) {
        continue;
      }

      final isActiveStroke = index == activeStrokeIndex;
      final guidePaint = Paint()
        ..color = isActiveStroke
            ? const Color(0xFF475569).withValues(alpha: 0.65)
            : const Color(0xFF94A3B8).withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 / scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(path, guidePaint);
    }

    canvas.restore();
  }

  void _paintUserTrace(Canvas canvas) {
    if (tracePoints.length < 2) {
      return;
    }

    final tracePaint = Paint()
      ..color = const Color(0xFFF97316)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final tracePath = Path();
    Offset? previousPoint;

    for (final point in tracePoints) {
      if (point == null) {
        previousPoint = null;
        continue;
      }

      if (previousPoint == null) {
        tracePath.moveTo(point.dx, point.dy);
      } else {
        tracePath.lineTo(point.dx, point.dy);
      }

      previousPoint = point;
    }

    canvas.drawPath(tracePath, tracePaint);
  }

  Path? _parseStrokePath(LetterStrokeModel stroke) {
    if (!stroke.hasPath) {
      return null;
    }

    try {
      return parseSvgPathData(stroke.svgPath);
    } catch (_) {
      return null;
    }
  }

  @override
  bool shouldRepaint(covariant LetterPracticePainter oldDelegate) {
    return true;
  }
}
