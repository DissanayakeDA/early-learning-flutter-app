import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Generates ordered guide points (in a unit 0..1 box) for strokes & shapes.
/// These are the pre-writing strokes named in the spec (section 4.3 / 4.4 / 6).
class GuidePaths {
  GuidePaths._();

  static List<Offset> forStroke(String stroke) {
    switch (stroke) {
      case 'vertical':
        return _line(const Offset(0.5, 0.08), const Offset(0.5, 0.92));
      case 'horizontal':
        return _line(const Offset(0.08, 0.5), const Offset(0.92, 0.5));
      case 'slant':
      case 'diagonal':
        return _line(const Offset(0.12, 0.88), const Offset(0.88, 0.12));
      case 'curve':
        return _curve();
      case 'wave':
        return _wave();
      case 'zigzag':
        return _zigzag();
      case 'spiral':
        return _spiral();
      default:
        return _line(const Offset(0.5, 0.08), const Offset(0.5, 0.92));
    }
  }

  static List<Offset> forShape(String shape) {
    switch (shape) {
      case 'circle':
        return _circle();
      case 'square':
        return _square();
      case 'triangle':
        return _triangle();
      case 'oval':
        return _oval();
      case 'rectangle':
        return _rectangle();
      case 'star':
        return _star();
      default:
        return _circle();
    }
  }

  static List<Offset> _line(Offset a, Offset b, [int n = 40]) =>
      List.generate(n + 1, (i) => Offset.lerp(a, b, i / n)!);

  static List<Offset> _curve() {
    // gentle river-like curve (quadratic-ish)
    return List.generate(60, (i) {
      final t = i / 59;
      final x = 0.1 + 0.8 * t;
      final y = 0.5 + 0.32 * math.sin(t * math.pi * 1.1);
      return Offset(x, y);
    });
  }

  static List<Offset> _wave() {
    return List.generate(80, (i) {
      final t = i / 79;
      final x = 0.08 + 0.84 * t;
      final y = 0.5 + 0.26 * math.sin(t * math.pi * 3);
      return Offset(x, y);
    });
  }

  static List<Offset> _zigzag() {
    const pts = [
      Offset(0.1, 0.8),
      Offset(0.3, 0.25),
      Offset(0.5, 0.8),
      Offset(0.7, 0.25),
      Offset(0.9, 0.8),
    ];
    final out = <Offset>[];
    for (var s = 0; s < pts.length - 1; s++) {
      out.addAll(_line(pts[s], pts[s + 1], 18));
    }
    return out;
  }

  static List<Offset> _spiral() {
    return List.generate(90, (i) {
      final t = i / 89;
      final ang = t * 4 * math.pi;
      final r = 0.42 * t;
      return Offset(0.5 + r * math.cos(ang), 0.5 + r * math.sin(ang));
    });
  }

  static List<Offset> _circle() {
    return List.generate(60, (i) {
      final a = -math.pi / 2 + (i / 59) * 2 * math.pi;
      return Offset(0.5 + 0.4 * math.cos(a), 0.5 + 0.4 * math.sin(a));
    });
  }

  static List<Offset> _square() {
    const c = [
      Offset(0.15, 0.15),
      Offset(0.85, 0.15),
      Offset(0.85, 0.85),
      Offset(0.15, 0.85),
      Offset(0.15, 0.15),
    ];
    final out = <Offset>[];
    for (var s = 0; s < c.length - 1; s++) {
      out.addAll(_line(c[s], c[s + 1], 16));
    }
    return out;
  }

  static List<Offset> _triangle() {
    const c = [
      Offset(0.5, 0.12),
      Offset(0.88, 0.85),
      Offset(0.12, 0.85),
      Offset(0.5, 0.12),
    ];
    final out = <Offset>[];
    for (var s = 0; s < c.length - 1; s++) {
      out.addAll(_line(c[s], c[s + 1], 20));
    }
    return out;
  }
  static List<Offset> _oval() {
    return List.generate(60, (i) {
      final a = -math.pi / 2 + (i / 59) * 2 * math.pi;
      return Offset(0.5 + 0.42 * math.cos(a), 0.5 + 0.28 * math.sin(a));
    });
  }

  static List<Offset> _rectangle() {
    const c = [
      Offset(0.12, 0.25),
      Offset(0.88, 0.25),
      Offset(0.88, 0.75),
      Offset(0.12, 0.75),
      Offset(0.12, 0.25),
    ];
    final out = <Offset>[];
    for (var s = 0; s < c.length - 1; s++) {
      out.addAll(_line(c[s], c[s + 1], 16));
    }
    return out;
  }

  static List<Offset> _star() {
    const points = 5;
    const outerR = 0.42;
    const innerR = 0.18;
    final corners = <Offset>[];
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final ang = -math.pi / 2 + (i * math.pi / points);
      corners.add(Offset(0.5 + r * math.cos(ang), 0.5 + r * math.sin(ang)));
    }
    corners.add(corners.first);
    final out = <Offset>[];
    for (var s = 0; s < corners.length - 1; s++) {
      out.addAll(_line(corners[s], corners[s + 1], 10));
    }
    return out;
  }
}

/// A reusable, error-tolerant tracing pad. The child drags along a dashed
/// guide; waypoints within [tolerance] px of the finger are marked covered.
/// When enough waypoints (>=85%) are covered the [onComplete] callback fires
/// with an accuracy 0..1. Going outside the path is never punished — the
/// child simply keeps going (spec: error-tolerant interactions).
class TracePad extends StatefulWidget {
  final List<Offset> unitGuide; // points in 0..1 space
  final double tolerance;
  final Color trailColor;
  final bool cutting; // scissors flavour for the Cutting module
  final bool enableHintDemo; // Line Land / Shape Garden only
  final Duration hintDemoDuration;
  final ValueChanged<double> onComplete;

  const TracePad({
    super.key,
    required this.unitGuide,
    required this.tolerance,
    required this.onComplete,
    this.trailColor = AppColors.berry,
    this.cutting = false,
    this.enableHintDemo = false,
    this.hintDemoDuration = const Duration(milliseconds: 2800),
  });

  @override
  State<TracePad> createState() => _TracePadState();
}

// new 02

class _TracePadState extends State<TracePad> with SingleTickerProviderStateMixin {
  final List<Offset> _trail = [];

  late List<bool> _covered;

  Size _size = Size.zero;

  bool _done = false;
  bool _started = false;
  bool _reachedEnd = false;
  bool _demoFinished = true;

  late final AnimationController _demoController;

  int _currentIndex = 0;

  Offset? _lastPoint;
  double _inkLengthPx = 0;

  // 100% complete වුණාම විතරයි complete වෙන්නේ.
  static const double _minInkRatio = 0.85;

  @override
  void initState() {
    super.initState();
    _demoController = AnimationController(
      vsync: this,
      duration: widget.hintDemoDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            _demoFinished = true;
          });
        }
      });
    _resetProgress();
    _startHintDemoIfNeeded();
  }

  @override
  void didUpdateWidget(covariant TracePad oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.hintDemoDuration != widget.hintDemoDuration) {
      _demoController.duration = widget.hintDemoDuration;
    }

    if (oldWidget.unitGuide != widget.unitGuide ||
        oldWidget.enableHintDemo != widget.enableHintDemo) {
      _resetProgress();
      _startHintDemoIfNeeded();
    }
  }

  @override
  void dispose() {
    _demoController.dispose();
    super.dispose();
  }

  void _startHintDemoIfNeeded() {
    _demoController.stop();
    _demoController.reset();

    if (!widget.enableHintDemo) {
      _demoFinished = true;
      return;
    }

    _demoFinished = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.enableHintDemo) return;
      _demoController.forward(from: 0);
    });
  }

  void _resetProgress() {
    _trail.clear();
    _covered = List<bool>.filled(widget.unitGuide.length, false);

    _done = false;
    _started = false;
    _reachedEnd = false;

    _currentIndex = 0;
    _lastPoint = null;
    _inkLengthPx = 0;
  }

  List<Offset> get _guidePx {
    return widget.unitGuide
        .map(
          (u) => Offset(
            u.dx * _size.width,
            u.dy * _size.height,
          ),
        )
        .toList();
  }

  double get _coverageRatio {
    if (_covered.isEmpty) return 0;
    final coveredCount = _covered.where((c) => c).length;
    return coveredCount / _covered.length;
  }

  void _handleStart(Offset local) {
    if (_done || widget.unitGuide.isEmpty) return;

    final guide = _guidePx;
    if (guide.isEmpty) return;

    // පළමු වතාවට green start marker එක ලඟින්ම පටන් ගන්නවා.
    // නමුත් ළමයා මැදදී finger එක අතහැරලා නැවත touch කළොත්,
    // දැනට නවත්තපු තැන / ඊළඟ guide point එක ලඟින් continue කරන්න ඉඩ දෙනවා.
    if (!_canStartOrResumeFrom(local, guide)) {
      return;
    }

    _started = true;
    _lastPoint = local;
    _trail.add(local);

    _tryAdvanceOnePoint(local);
    _markReachedEndIfNeeded(local, guide);

    setState(() {});
  }

  void _handleMove(Offset local) {
    if (_done || widget.unitGuide.isEmpty) return;

    if (!_started) {
      _handleStart(local);
      return;
    }

    final previous = _lastPoint;

    if (previous == null) {
      _lastPoint = local;
      return;
    }

    final dragDistance = (local - previous).distance;

    if (dragDistance < 1.0) return;

    _trail.add(local);
    _inkLengthPx += dragDistance;

    // Finger එක ඉක්මනට move උනත් guide points miss නොවෙන්න sample කරනවා.
    final steps = math.max(
      1,
      (dragDistance / 4).ceil(),
    );

    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final sample = Offset.lerp(previous, local, t)!;
      _tryAdvanceOnePoint(sample);
    }

    _lastPoint = local;

    final guide = _guidePx;
    _markReachedEndIfNeeded(local, guide);

    setState(() {});
  }

  void _handleEnd() {
    if (_done) return;

    if (_isFullyCompleted()) {
      _done = true;
      setState(() {});
      widget.onComplete(1.0);
      return;
    }

    _started = false;
    _lastPoint = null;

    setState(() {});
  }

  void _tryAdvanceOnePoint(Offset local) {
    final guide = _guidePx;

    if (_currentIndex >= guide.length) return;

    final targetPoint = guide[_currentIndex];
    final distance = (targetPoint - local).distance;

    // වැදගත්:
    // මෙතන එකවර points ගොඩක් cover කරන්නේ නෑ.
    // එක touch/sample එකෙන් cover වෙන්නේ next point එක විතරයි.
    if (distance <= widget.tolerance) {
      _covered[_currentIndex] = true;
      _currentIndex++;
    }
  }


  bool _canStartOrResumeFrom(Offset local, List<Offset> guide) {
    if (_currentIndex <= 0) {
      return (guide.first - local).distance <= widget.tolerance;
    }

    // Resume කිරීමේදී child එක touch කරන තැන exact next point එකම වෙන්න ඕන නැහැ.
    // කලින් covered point එක, current next point එක, හෝ ඒ අවට කුඩා window එකකින්
    // ආරම්භ කරලා ඉතිරි path එක continue කරන්න පුළුවන්.
    final from = math.max(0, _currentIndex - 3);
    final to = math.min(guide.length - 1, _currentIndex + 3);
    final resumeTolerance = widget.tolerance * 1.6;

    for (var i = from; i <= to; i++) {
      if ((guide[i] - local).distance <= resumeTolerance) {
        return true;
      }
    }

    return false;
  }

  void _markReachedEndIfNeeded(Offset local, List<Offset> guide) {
    if (guide.isEmpty || _currentIndex < guide.length) return;

    final endDistance = (guide.last - local).distance;

    if (endDistance <= widget.tolerance * 1.2) {
      _reachedEnd = true;
    }
  }

  bool _isFullyCompleted() {
    final guide = _guidePx;

    if (guide.isEmpty || _covered.isEmpty) return false;

    final allPointsCovered = _covered.every((c) => c);

    if (!allPointsCovered) return false;

    if (!_reachedEnd) return false;

    final guideLength = _guideLengthPx();

    if (guideLength <= 0) return false;

    final enoughDrawing = _inkLengthPx >= guideLength * _minInkRatio;

    return enoughDrawing;
  }

  double _guideLengthPx() {
    final guide = _guidePx;

    if (guide.length < 2) return 0;

    double length = 0;

    for (var i = 1; i < guide.length; i++) {
      length += (guide[i] - guide[i - 1]).distance;
    }

    return length;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _size = Size(c.maxWidth, c.maxHeight);

        final canDraw = !widget.enableHintDemo || _demoFinished;

        return GestureDetector(
          onPanStart: canDraw ? (d) => _handleStart(d.localPosition) : null,
          onPanUpdate: canDraw ? (d) => _handleMove(d.localPosition) : null,
          onPanEnd: canDraw ? (_) => _handleEnd() : null,
          onPanCancel: canDraw ? _handleEnd : null,
          child: CustomPaint(
            painter: _TracePainter(
              guide: _guidePx,
              covered: _covered,
              trail: _trail,
              trailColor: widget.trailColor,
              cutting: widget.cutting,
              tolerance: widget.tolerance,
              demoAnimation:
                  widget.enableHintDemo && !_demoFinished ? _demoController : null,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _TracePainter extends CustomPainter {
  final List<Offset> guide;
  final List<bool> covered;
  final List<Offset> trail;
  final Color trailColor;
  final bool cutting;
  final double tolerance;
  final Animation<double>? demoAnimation;

  _TracePainter({
    required this.guide,
    required this.covered,
    required this.trail,
    required this.trailColor,
    required this.cutting,
    required this.tolerance,
    this.demoAnimation,
  }) : super(repaint: demoAnimation);

  @override
  void paint(Canvas canvas, Size size) {
    if (guide.isEmpty) return;

    // Wide soft "road" under the guide so children have a forgiving target.
    final road = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = tolerance * 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roadPath = Path()..moveTo(guide.first.dx, guide.first.dy);
    for (final p in guide.skip(1)) {
      roadPath.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(roadPath, road);

    // Dashed centre guide (scissors dashes if cutting).
    final dash = Paint()
      ..color = AppColors.inkSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = cutting ? 5 : 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < guide.length - 1; i += 2) {
      canvas.drawLine(guide[i], guide[i + 1], dash);
    }

    // Covered portion glows in the trail colour (progress feedback).
    final coveredPaint = Paint()
      ..color = trailColor.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = tolerance * 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Path? seg;
    for (var i = 0; i < guide.length; i++) {
      if (covered[i]) {
        if (seg == null) {
          seg = Path()..moveTo(guide[i].dx, guide[i].dy);
        } else {
          seg.lineTo(guide[i].dx, guide[i].dy);
        }
      } else if (seg != null) {
        canvas.drawPath(seg, coveredPaint);
        seg = null;
      }
    }
    if (seg != null) canvas.drawPath(seg, coveredPaint);

    _paintHintDemo(canvas);

    // Start (green) and end (red) markers.
    canvas.drawCircle(guide.first, 16, Paint()..color = AppColors.achieved);
    canvas.drawCircle(guide.last, 16, Paint()..color = AppColors.berryDeep);
    final tp = TextPainter(
      text: const TextSpan(
          text: '▶',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, guide.first - Offset(tp.width / 2, tp.height / 2));
  }


  void _paintHintDemo(Canvas canvas) {
    final animation = demoAnimation;

    if (animation == null || guide.length < 2) return;

    final progress = Curves.easeInOut.transform(
      animation.value.clamp(0.0, 1.0).toDouble(),
    );
    final currentPoint = _pointAtProgress(progress);
    final pulse = 0.5 + (0.5 * math.sin(animation.value * math.pi * 8));

    final glowPaint = Paint()
      ..color = AppColors.achieved.withOpacity(0.22)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(guide.first, 34 + (pulse * 10), glowPaint);
    canvas.drawCircle(
      currentPoint,
      24 + (pulse * 7),
      Paint()
        ..color = trailColor.withOpacity(0.18)
        ..style = PaintingStyle.fill,
    );

    final demoPath = _partialPath(progress);
    canvas.drawPath(
      demoPath,
      Paint()
        ..color = trailColor.withOpacity(0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = tolerance * 0.56
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final shadow = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(currentPoint + const Offset(0, 4), 24, shadow);

    final finger = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.touch_app.codePoint),
        style: TextStyle(
          color: Colors.white,
          fontSize: 42,
          fontFamily: Icons.touch_app.fontFamily,
          package: Icons.touch_app.fontPackage,
          shadows: const [
            Shadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(1.5, 2.5),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    finger.paint(
      canvas,
      currentPoint - Offset(finger.width * 0.52, finger.height * 0.45),
    );
  }

  Offset _pointAtProgress(double progress) {
    if (guide.length == 1) return guide.first;

    final total = (guide.length - 1) * progress.clamp(0.0, 1.0).toDouble();
    final index = total.floor().clamp(0, guide.length - 2).toInt();
    final t = total - index;
    return Offset.lerp(guide[index], guide[index + 1], t)!;
  }

  Path _partialPath(double progress) {
    final path = Path()..moveTo(guide.first.dx, guide.first.dy);

    if (guide.length == 1) return path;

    final total = (guide.length - 1) * progress.clamp(0.0, 1.0).toDouble();
    final lastWholeIndex = total.floor().clamp(0, guide.length - 2).toInt();

    for (var i = 1; i <= lastWholeIndex; i++) {
      path.lineTo(guide[i].dx, guide[i].dy);
    }

    final t = total - lastWholeIndex;
    final end = Offset.lerp(guide[lastWholeIndex], guide[lastWholeIndex + 1], t)!;
    path.lineTo(end.dx, end.dy);

    return path;
  }

  @override
  bool shouldRepaint(covariant _TracePainter old) => true;
}


