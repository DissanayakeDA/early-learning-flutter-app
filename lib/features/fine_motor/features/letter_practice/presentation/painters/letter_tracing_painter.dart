import 'package:flutter/material.dart';

import '../utils/letter_tracing_geometry.dart';

/// Paints the guided tracing board:
/// * a faint full outline of the letter so the child sees the target,
/// * the demonstration "ink" that fills in up to [demoDistance] while the
///   animation plays (with a moving pen head),
/// * the green ink the child has already traced correctly,
/// * a short red flash on the segment where the child went off-path / reversed.
class LetterTracingPainter extends CustomPainter {
  const LetterTracingPainter({
    required this.geometry,
    required this.demoDistance,
    required this.tracedDistance,
    required this.errorPoints,
    required this.showDemoPen,
  });

  /// Board-space geometry for the active letter.
  final LetterTracingGeometry geometry;

  /// How far the demo animation has revealed (board arc-length). 0 hides it.
  final double demoDistance;

  /// How far the child has correctly traced (board arc-length).
  final double tracedDistance;

  /// The most recent off-path points, drawn in red as a warning flash.
  final List<Offset> errorPoints;

  /// Whether to draw the moving pen head at the demo front.
  final bool showDemoPen;

  static const Color _outlineColor = Color(0x33475569);
  static const Color _demoColor = Color(0xFF1565C0);
  static const Color _doneColor = Color(0xFF0D8B6F);
  static const Color _errorColor = Color(0xFFDC2626);

  @override
  void paint(Canvas canvas, Size size) {
    if (geometry.isEmpty) {
      return;
    }

    _paintOutline(canvas);
    if (demoDistance > 0) {
      _paintProgressInk(
        canvas,
        upTo: demoDistance,
        color: _demoColor,
        strokeWidth: 14,
      );
    }
    if (tracedDistance > 0) {
      _paintProgressInk(
        canvas,
        upTo: tracedDistance,
        color: _doneColor,
        strokeWidth: 14,
      );
    }
    _paintErrorFlash(canvas);
    if (showDemoPen && demoDistance > 0) {
      _paintDemoPen(canvas);
    }
  }

  /// Faint dotted-feel guide of the entire letter.
  void _paintOutline(Canvas canvas) {
    final paint = Paint()
      ..color = _outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(_pathUpTo(double.infinity), paint);
  }

  /// Draws the letter ink filled in up to a given arc-length.
  void _paintProgressInk(
    Canvas canvas, {
    required double upTo,
    required Color color,
    required double strokeWidth,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(_pathUpTo(upTo), paint);
  }

  void _paintErrorFlash(Canvas canvas) {
    if (errorPoints.isEmpty) {
      return;
    }
    final paint = Paint()
      ..color = _errorColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (errorPoints.length == 1) {
      canvas.drawCircle(
          errorPoints.first, 5, paint..style = PaintingStyle.fill);
      return;
    }

    final path = Path()..moveTo(errorPoints.first.dx, errorPoints.first.dy);
    for (var i = 1; i < errorPoints.length; i++) {
      path.lineTo(errorPoints[i].dx, errorPoints[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  void _paintDemoPen(Canvas canvas) {
    final head = _pointAtDistance(demoDistance);
    if (head == null) {
      return;
    }
    canvas.drawCircle(
      head,
      11,
      Paint()..color = _demoColor.withValues(alpha: 0.25),
    );
    canvas.drawCircle(head, 6, Paint()..color = _demoColor);
  }

  /// Builds a poly-line path through the samples whose distance is <= [maxDistance].
  /// Breaks the line between separate contours so disconnected sub-paths are
  /// never joined.
  Path _pathUpTo(double maxDistance) {
    final path = Path();
    var started = false;
    var currentContour = -1;

    for (final sample in geometry.samples) {
      if (sample.distance > maxDistance) {
        break;
      }
      if (!started || sample.contour != currentContour) {
        path.moveTo(sample.point.dx, sample.point.dy);
        started = true;
        currentContour = sample.contour;
      } else {
        path.lineTo(sample.point.dx, sample.point.dy);
      }
    }
    return path;
  }

  Offset? _pointAtDistance(double distance) {
    Offset? last;
    for (final sample in geometry.samples) {
      if (sample.distance > distance) {
        break;
      }
      last = sample.point;
    }
    return last;
  }

  @override
  bool shouldRepaint(covariant LetterTracingPainter oldDelegate) {
    return oldDelegate.geometry != geometry ||
        oldDelegate.demoDistance != demoDistance ||
        oldDelegate.tracedDistance != tracedDistance ||
        oldDelegate.errorPoints != errorPoints ||
        oldDelegate.showDemoPen != showDemoPen;
  }
}
