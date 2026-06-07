import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../models/shape_types.dart';
import '../widgets/draggable_shape_piece.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import 'shape_puzzle_scene.dart';

// ─────────────────────────────────────────────────────────────────────────────
// House geometry – everything expressed as fractions of houseW (W).
// House height H = W × _kHRatio.
// ─────────────────────────────────────────────────────────────────────────────
const double _kHRatio = 0.82;          // H = W × this
const double _kRoofBaseY = 0.40;       // roof base at H × this  (= W × 0.328)

// Square window slot (left wall)
const double _kSqLeft   = 0.07;        // fraction of W
const double _kSqTop    = 0.46;        // fraction of H
const double _kSqSize   = 0.25;        // fraction of W (square in pixels)

// Circle window slot (center wall)
const double _kCircCX   = 0.52;        // fraction of W
const double _kCircCY   = 0.63;        // fraction of H
const double _kCircR    = 0.11;        // fraction of W

// Rectangle door slot (right wall)
const double _kDoorLeft = 0.70;        // fraction of W
const double _kDoorTop  = 0.44;        // fraction of H
const double _kDoorW    = 0.24;        // fraction of W
const double _kDoorH    = 0.56;        // fraction of H

// Drop-zone detection – generous so small fingers hit reliably
const double _kDoorLeftHit  = 0.66;
const double _kCircRHit     = 0.14;    // slightly larger than drawn radius
const double _kSqLeftHit    = 0.03;
const double _kSqRightHit   = 0.36;
const double _kSqSizeHit    = 0.28;    // slightly taller

// Placed-shape fill colours
const _kFill = {
  ShapeType.triangle  : Color(0xFFFF8F00), // amber (matches roof)
  ShapeType.square    : Color(0xFF8E6DB4), // muted purple
  ShapeType.circle    : Color(0xFFFFB300), // golden amber
  ShapeType.rectangle : Color(0xFF26A69A), // teal
};

// ─────────────────────────────────────────────────────────────────────────────

class BuildShapeHouseScene extends StatefulWidget {
  const BuildShapeHouseScene({super.key});

  @override
  State<BuildShapeHouseScene> createState() => _BuildShapeHouseSceneState();
}

class _BuildShapeHouseSceneState extends State<BuildShapeHouseScene>
    with TickerProviderStateMixin {

  final Set<ShapeType> _placed = {};
  ShapeType? _hoveringZone;           // which zone is the drag currently over
  late final ShapeAttempt _attempt;

  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;


  bool _completed = false;
  String _subtitle = 'හැඩ ගෙදරට ගෙනියන්න! කුට්ටි ගෙදර හදමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';

  @override
  void initState() {
    super.initState();
    _attempt = ShapeAttempt(
      activityId: 'NUM_SHAPE_HOUSE_001',
      ageBand: '3-5',
      concept: 'shape_recognition',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeIn),
    );
    Future.delayed(const Duration(milliseconds: 250),
        () { if (mounted) _entranceCtrl.forward(); });
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    super.dispose();
  }

  // ── Zone detection removed in favor of individual DragTargets ──

  // ── Actions ────────────────────────────────────────────────────────────────

  void _onShapePlaced(ShapeType type) {
    _attempt.shapesPlaced++;
    setState(() {
      _placed.add(type);
      _hoveringZone = null;
      _subtitle = 'හොඳයි! දිගටම ගෙදර හදමු! 🏠';
    });
    if (_placed.length == ShapeType.values.length) {
      _attempt.recordCompletion();
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        setState(() {
          _completed = true;
          _subtitle = 'ගෙදර ඉදිකළා! ඉතාම ලස්සනයි! 🎉';
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
      });
    }
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.wrongDrops++;
    setState(() {
      _hoveringZone = null;
      _subtitle = 'ආයෙ උත්සාහ කරමු. හරි තැනට දාන්න. 🤔';
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameAsset(
            'assets/images/math-func/bird-garden.svg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF64B5F6), Color(0xFF81D4FA)],
                ),
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.15)),
          SafeArea(
            child: OrientationBuilder(
              builder: (context, orientation) => orientation == Orientation.portrait
                  ? _portraitLayout()
                  : _landscapeLayout(),
            ),
          ),
          if (_completed) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  // ── Portrait ───────────────────────────────────────────────────────────────

  Widget _portraitLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double h = constraints.maxHeight;
        final double mascotH = (h * 0.15).clamp(60.0, 90.0);
        final double shapesH = (h * 0.17).clamp(72.0, 105.0);
        const double vPad = 10;
        const double gap = 8;
        final double houseAreaH = h - vPad * 2 - mascotH - gap * 2 - shapesH;
        // House W = available screen width minus padding; H = W × kHRatio
        final double houseW = (constraints.maxWidth - 32).clamp(100.0, 500.0);
        final double houseH = houseW * _kHRatio;
        // If house is taller than area, shrink W so it fits
        final double finalW =
            (houseAreaH < houseH) ? houseAreaH / _kHRatio : houseW;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: vPad),
            SizedBox(
              height: mascotH,
              child: MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
            ),
            const SizedBox(height: gap),
            Expanded(
              child: Center(child: _buildHouseWidget(finalW)),
            ),
            const SizedBox(height: gap),
            SizedBox(height: shapesH, child: _buildPiecesRow(horizontal: true)),
            const SizedBox(height: vPad),
          ],
        );
      },
    );
  }

  // ── Landscape ──────────────────────────────────────────────────────────────

  Widget _landscapeLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double h = constraints.maxHeight;
        final double w = constraints.maxWidth;
        // House fits in the left portion, constrained by height
        final double houseH = (h - 16).clamp(120.0, 480.0);
        final double houseW = houseH / _kHRatio;
        final double rightW = w - houseW - 24;

        return Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildHouseWidget(houseW),
              const SizedBox(width: 16),
              SizedBox(
                width: rightW,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: MascotGuide(
                          text: _subtitle, imageAsset: _mascotAsset),
                    ),
                    const SizedBox(height: 10),
                    _buildPiecesRow(horizontal: false),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHouseWidget(double W) {
    final double H = W * _kHRatio;

    Widget buildTarget(ShapeType type, double left, double top, double width, double height) {
      return Positioned(
        left: left,
        top: top,
        width: width,
        height: height,
        child: DragTarget<ShapeType>(
          onWillAcceptWithDetails: (details) {
            if (details.data == type) {
              setState(() => _hoveringZone = type);
              return true;
            }
            return false;
          },
          onAcceptWithDetails: (details) {
            _onShapePlaced(details.data);
          },
          onLeave: (_) {
            if (_hoveringZone == type) {
              setState(() => _hoveringZone = null);
            }
          },
          builder: (_, __, ___) => const SizedBox.expand(),
        ),
      );
    }

    return SizedBox(
      width: W,
      height: H,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Static house drawing ──────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _HouseFramePainter(W: W, H: H)),
          ),

          // ── Hover glow (repaints only when zone changes) ──────────────────
          Positioned.fill(
            child: CustomPaint(
              painter: _HouseGlowPainter(
                  zone: _hoveringZone, W: W, H: H),
            ),
          ),

          // ── Filled shapes (appear when placed) ────────────────────────────
          if (_placed.contains(ShapeType.triangle))
            Positioned(
              left: 0, top: 0, width: W, height: H * _kRoofBaseY,
              child: CustomPaint(
                painter: _FilledRoofPainter(color: _kFill[ShapeType.triangle]!),
              ),
            ),

          if (_placed.contains(ShapeType.square))
            Positioned(
              left: W * _kSqLeft,
              top: H * _kSqTop,
              width: W * _kSqSize,
              height: W * _kSqSize,
              child: Container(
                decoration: BoxDecoration(
                  color: _kFill[ShapeType.square],
                  borderRadius: BorderRadius.circular(W * 0.025),
                ),
              ),
            ),

          if (_placed.contains(ShapeType.circle))
            Positioned(
              left: W * (_kCircCX - _kCircR),
              top: H * _kCircCY - W * _kCircR,
              width: W * _kCircR * 2,
              height: W * _kCircR * 2,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kFill[ShapeType.circle],
                ),
              ),
            ),

          if (_placed.contains(ShapeType.rectangle))
            Positioned(
              left: W * _kDoorLeft,
              top: H * _kDoorTop,
              width: W * _kDoorW,
              height: H * _kDoorH,
              child: Container(
                decoration: BoxDecoration(
                  color: _kFill[ShapeType.rectangle],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(W * 0.035),
                    topRight: Radius.circular(W * 0.035),
                  ),
                ),
              ),
            ),

          // ── Individual Drag Targets ────────────────────────────────────────
          if (!_placed.contains(ShapeType.triangle))
            buildTarget(ShapeType.triangle, 0, 0, W, H * _kRoofBaseY),
            
          if (!_placed.contains(ShapeType.square))
            buildTarget(
              ShapeType.square, 
              W * (_kSqLeft - 0.05), // expand target zone slightly
              H * (_kSqTop - 0.05), 
              W * (_kSqSize + 0.1), 
              W * (_kSqSize + 0.1)
            ),
            
          if (!_placed.contains(ShapeType.circle))
            buildTarget(
              ShapeType.circle, 
              W * (_kCircCX - _kCircR - 0.05), 
              H * (_kCircCY - 0.05) - W * _kCircR, 
              W * (_kCircR * 2 + 0.1), 
              W * (_kCircR * 2 + 0.1)
            ),
            
          if (!_placed.contains(ShapeType.rectangle))
            buildTarget(
              ShapeType.rectangle, 
              W * (_kDoorLeft - 0.05), 
              H * _kDoorTop, 
              W * (_kDoorW + 0.1), 
              H * _kDoorH
            ),
        ],
      ),
    );
  }

  // ── Draggable pieces row ───────────────────────────────────────────────────

  Widget _buildPiecesRow({required bool horizontal}) {
    final pieces = ShapeType.values.map((t) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontal ? 8 : 4,
          vertical: horizontal ? 0 : 4,
        ),
        child: ClipRect(
          child: SlideTransition(
            position: _entranceSlide,
            child: FadeTransition(
              opacity: _entranceFade,
              child: DraggableShapePiece(
                key: ValueKey(t),
                type: t,
                isPlaced: _placed.contains(t),
                onDragCanceled: _onDragCanceled,
              ),
            ),
          ),
        ),
      );
    }).toList();

    return horizontal
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: pieces,
          )
        : Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: pieces,
          );
  }

  void _showPartTwoTransition() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('නියමයි! 🌟',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text(
                'දැන් හැඩ ගැලපීමේ සෙල්ලම කරමු.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, height: 1.5),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7551C7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                          builder: (_) => const ShapePuzzleScene()),
                    );
                  },
                  child: const Text('ආරම්භ කරමු  ▶'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Success overlay ────────────────────────────────────────────────────────

  Widget _buildSuccessOverlay() {
    return Stack(
      children: [
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _successCtrl,
            builder: (context, _) {
              final t = _successCtrl.value;
              final opacity =
                  (t < 0.55 ? t / 0.55 : (1 - t) / 0.45).clamp(0.0, 1.0);
              return Opacity(
                opacity: opacity,
                child: const Stack(children: [
                  _Star(top: 0.10, left: 0.06, emoji: '⭐'),
                  _Star(top: 0.08, left: 0.76, emoji: '🌟'),
                  _Star(top: 0.18, left: 0.46, emoji: '✨'),
                  _Star(top: 0.28, left: 0.14, emoji: '⭐'),
                  _Star(top: 0.24, left: 0.68, emoji: '🌟'),
                  _Star(top: 0.38, left: 0.56, emoji: '✨'),
                  _Star(top: 0.44, left: 0.30, emoji: '⭐'),
                ]),
              );
            },
          ),
        ),
        Positioned(
          bottom: 24,
          right: 24,
          child: ScaleTransition(
            scale: _successAnim,
            child: SharedNextButton(onPressed: _showPartTwoTransition),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// House frame painter – draws the full house structure.
// All geometry constants are shared with the scene widget.
// ─────────────────────────────────────────────────────────────────────────────

class _HouseFramePainter extends CustomPainter {
  final double W, H;
  const _HouseFramePainter({required this.W, required this.H});

  @override
  void paint(Canvas canvas, Size size) {
    // ── Drop shadow ──────────────────────────────────────────────────────────
    final shadowPath = _housePath();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = Colors.black.withOpacity(0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
        ..style = PaintingStyle.fill,
    );

    // ── Wall (warm cream) ────────────────────────────────────────────────────
    canvas.drawRect(
      Rect.fromLTWH(0, H * _kRoofBaseY, W, H * (1 - _kRoofBaseY)),
      Paint()..color = const Color(0xFFFFF8E1),
    );

    // ── Roof (amber) ─────────────────────────────────────────────────────────
    canvas.drawPath(
      _roofPath(),
      Paint()..color = const Color(0xFFFF8F00),
    );

    // ── Chimney ──────────────────────────────────────────────────────────────
    final chimneyPaint = Paint()..color = const Color(0xFFBF360C);
    canvas.drawRect(
        Rect.fromLTWH(W * 0.21, H * 0.03, W * 0.09, H * 0.20), chimneyPaint);
    canvas.drawRect(
        Rect.fromLTWH(W * 0.19, H * 0.03, W * 0.13, H * 0.035),
        Paint()..color = const Color(0xFF8D2E0C));

    // ── Shape slot fills (light, to show "empty hole") ───────────────────────
    final slotFill = Paint()
      ..color = const Color(0xFFFFF9C4).withOpacity(0.70)
      ..style = PaintingStyle.fill;

    // Square window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(W * _kSqLeft, H * _kSqTop, W * _kSqSize, W * _kSqSize),
        Radius.circular(W * 0.025),
      ),
      slotFill,
    );

    // Circle window
    canvas.drawCircle(
        Offset(W * _kCircCX, H * _kCircCY), W * _kCircR, slotFill);

    // Door rectangle
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(
            W * _kDoorLeft, H * _kDoorTop, W * _kDoorW, H * _kDoorH),
        topLeft: Radius.circular(W * 0.035),
        topRight: Radius.circular(W * 0.035),
      ),
      slotFill,
    );

    // Inner roof triangle (indicates "put triangle here")
    canvas.drawPath(
      _innerRoofPath(),
      Paint()
        ..color = const Color(0xFFFFCC80).withOpacity(0.55)
        ..style = PaintingStyle.fill,
    );

    // ── Shape slot outlines ──────────────────────────────────────────────────
    final slotLine = Paint()
      ..color = const Color(0xFF757575)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(W * _kSqLeft, H * _kSqTop, W * _kSqSize, W * _kSqSize),
        Radius.circular(W * 0.025),
      ),
      slotLine,
    );

    // Square window-pane cross
    final sqCx = W * _kSqLeft + W * _kSqSize / 2;
    final sqMy = H * _kSqTop + W * _kSqSize / 2;
    final crossPaint = Paint()
      ..color = const Color(0xFF9E9E9E)
      ..strokeWidth = 1.2;
    canvas.drawLine(
        Offset(sqCx, H * _kSqTop), Offset(sqCx, H * _kSqTop + W * _kSqSize), crossPaint);
    canvas.drawLine(
        Offset(W * _kSqLeft, sqMy), Offset(W * _kSqLeft + W * _kSqSize, sqMy), crossPaint);

    // Circle
    canvas.drawCircle(
        Offset(W * _kCircCX, H * _kCircCY), W * _kCircR, slotLine);

    // Door
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(
            W * _kDoorLeft, H * _kDoorTop, W * _kDoorW, H * _kDoorH),
        topLeft: Radius.circular(W * 0.035),
        topRight: Radius.circular(W * 0.035),
      ),
      slotLine,
    );

    // Door knob
    canvas.drawCircle(
      Offset(W * (_kDoorLeft + 0.03), H * (_kDoorTop + _kDoorH * 0.52)),
      W * 0.012,
      Paint()..color = const Color(0xFF9E9E9E),
    );

    // Inner roof outline
    canvas.drawPath(
      _innerRoofPath(),
      Paint()
        ..color = Colors.white.withOpacity(0.70)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ── Overall house border ──────────────────────────────────────────────────
    final border = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(_roofPath(), border);
    canvas.drawRect(
      Rect.fromLTWH(0, H * _kRoofBaseY, W, H * (1 - _kRoofBaseY)),
      border,
    );
  }

  Path _housePath() => Path()
    ..moveTo(W * 0.50, 0)
    ..lineTo(W, H * _kRoofBaseY)
    ..lineTo(W, H)
    ..lineTo(0, H)
    ..lineTo(0, H * _kRoofBaseY)
    ..close();

  Path _roofPath() => Path()
    ..moveTo(W * 0.50, 0)
    ..lineTo(W, H * _kRoofBaseY)
    ..lineTo(0, H * _kRoofBaseY)
    ..close();

  Path _innerRoofPath() => Path()
    ..moveTo(W * 0.50, H * 0.05)
    ..lineTo(W * 0.90, H * 0.38)
    ..lineTo(W * 0.10, H * 0.38)
    ..close();

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Glow painter – highlights the currently hovered zone in gold.
// ─────────────────────────────────────────────────────────────────────────────

class _HouseGlowPainter extends CustomPainter {
  final ShapeType? zone;
  final double W, H;

  const _HouseGlowPainter({required this.zone, required this.W, required this.H});

  static const _glowColor = Color(0xFFFFD700);

  @override
  void paint(Canvas canvas, Size size) {
    if (zone == null) return;

    final fill = Paint()
      ..color = _glowColor.withOpacity(0.28)
      ..style = PaintingStyle.fill;

    final stroke = Paint()
      ..color = _glowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    switch (zone!) {
      case ShapeType.triangle:
        final path = Path()
          ..moveTo(W * 0.50, H * 0.01)
          ..lineTo(W * 0.98, H * _kRoofBaseY)
          ..lineTo(W * 0.02, H * _kRoofBaseY)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);

      case ShapeType.square:
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(W * _kSqLeft, H * _kSqTop, W * _kSqSize, W * _kSqSize),
          Radius.circular(W * 0.025),
        );
        canvas.drawRRect(r, fill);
        canvas.drawRRect(r, stroke);

      case ShapeType.circle:
        canvas.drawCircle(Offset(W * _kCircCX, H * _kCircCY), W * _kCircR, fill);
        canvas.drawCircle(Offset(W * _kCircCX, H * _kCircCY), W * _kCircR, stroke);

      case ShapeType.rectangle:
        final r = RRect.fromRectAndCorners(
          Rect.fromLTWH(W * _kDoorLeft, H * _kDoorTop, W * _kDoorW, H * _kDoorH),
          topLeft: Radius.circular(W * 0.035),
          topRight: Radius.circular(W * 0.035),
        );
        canvas.drawRRect(r, fill);
        canvas.drawRRect(r, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _HouseGlowPainter old) => old.zone != zone;
}

// ─────────────────────────────────────────────────────────────────────────────
// Filled roof painter (triangle covering the roof area when placed)
// ─────────────────────────────────────────────────────────────────────────────

class _FilledRoofPainter extends CustomPainter {
  final Color color;
  const _FilledRoofPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // This widget is positioned at (0,0) with width=W, height=H×kRoofBaseY.
    // The triangle apex is at centre-top, base is the full bottom edge.
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Star particle (success overlay)
// ─────────────────────────────────────────────────────────────────────────────

class _Star extends StatelessWidget {
  const _Star({required this.top, required this.left, required this.emoji});
  final double top, left;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.of(context).size;
    return Positioned(
      top: s.height * top,
      left: s.width * left,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}
