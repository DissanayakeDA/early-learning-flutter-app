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
    _paintSoftBackground(canvas, size);
    _paintGuideLetter(canvas, size);
    _paintStrokeGuides(canvas, size);
    _paintUserTrace(canvas);
  }

  void _paintSoftBackground(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFF7EA).withOpacity(0.55)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.52),
      size.shortestSide * 0.36,
      paint,
    );
  }

  void _paintGuideLetter(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: letter.char,
        style: TextStyle(
          color: const Color(0xFF94A3B8).withOpacity(0.16),
          fontSize: size.shortestSide * 0.62,
          fontWeight: FontWeight.w900,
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
    if (!letter.hasStrokePaths) return;

    final entries = <_ParsedStrokePath>[];
    Rect? totalBounds;

    for (var index = 0; index < letter.strokes.length; index++) {
      final path = _parseStrokePath(letter.strokes[index]);
      if (path == null) continue;

      final bounds = path.getBounds();
      if (bounds.width <= 0 || bounds.height <= 0) continue;

      entries.add(_ParsedStrokePath(index: index, path: path));
      totalBounds = totalBounds == null
          ? bounds
          : totalBounds!.expandToInclude(bounds);
    }

    if (entries.isEmpty || totalBounds == null) return;

    final padding = size.shortestSide * 0.11;
    final availableWidth = math.max(1.0, size.width - padding * 2);
    final availableHeight = math.max(1.0, size.height - padding * 2);

    final scale = math.min(
      availableWidth / totalBounds!.width,
      availableHeight / totalBounds!.height,
    );

    final dx = (size.width - totalBounds.width * scale) / 2 -
        totalBounds.left * scale;
    final dy = (size.height - totalBounds.height * scale) / 2 -
        totalBounds.top * scale;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    for (final entry in entries) {
      final isActiveStroke = entry.index == activeStrokeIndex;

      final guidePaint = Paint()
        ..color = isActiveStroke
            ? const Color(0xFF475569).withOpacity(0.78)
            : const Color(0xFF94A3B8).withOpacity(0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15 / scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(entry.path, guidePaint);
    }

    canvas.restore();
  }

  void _paintUserTrace(Canvas canvas) {
    if (tracePoints.length < 2) return;

    final tracePaint = Paint()
      ..color = const Color(0xFFF97316)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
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
        final midPoint = Offset(
          (previousPoint.dx + point.dx) / 2,
          (previousPoint.dy + point.dy) / 2,
        );

        tracePath.quadraticBezierTo(
          previousPoint.dx,
          previousPoint.dy,
          midPoint.dx,
          midPoint.dy,
        );
      }

      previousPoint = point;
    }

    canvas.drawPath(tracePath, tracePaint);
  }

  Path? _parseStrokePath(LetterStrokeModel stroke) {
    if (!stroke.hasPath) return null;

    try {
      return parseSvgPathData(stroke.svgPath);
    } catch (_) {
      return null;
    }
  }

  @override
  bool shouldRepaint(covariant LetterPracticePainter oldDelegate) {
    return oldDelegate.letter != letter ||
        oldDelegate.tracePoints != tracePoints ||
        oldDelegate.activeStrokeIndex != activeStrokeIndex;
  }
}

class _ParsedStrokePath {
  const _ParsedStrokePath({
    required this.index,
    required this.path,
  });

  final int index;
  final Path path;
}


