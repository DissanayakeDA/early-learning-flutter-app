import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../models/shape_types.dart';
import '../widgets/draggable_shape_piece.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shape_drop_outline.dart';
import '../widgets/shared_next_button.dart';

class ShapePuzzleScene extends StatefulWidget {
  const ShapePuzzleScene({super.key});

  @override
  State<ShapePuzzleScene> createState() => _ShapePuzzleSceneState();
}

class _ShapePuzzleSceneState extends State<ShapePuzzleScene>
    with TickerProviderStateMixin {
  final Set<ShapeType> _matched = {};

  late final ShapeAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;

  bool _completed = false;
  String _subtitle = 'හැඩ හරි තැනට ගැළෙමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';

  @override
  void initState() {
    super.initState();
    _attempt = ShapeAttempt(
      activityId: 'NUM_SHAPE_PUZZLE_001',
      ageBand: '3-4',
      concept: 'shape_matching',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 480));
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeIn),
    );
    Future.delayed(const Duration(milliseconds: 200),
        () { if (mounted) _entranceCtrl.forward(); });
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    super.dispose();
  }

  void _onShapeMatched(ShapeType type) {
    _attempt.shapesPlaced++;
    setState(() {
      _matched.add(type);
      _subtitle = 'හොඳයි! දිගටම ගැළෙමු! 👍';
    });
    if (_matched.length == ShapeType.values.length) {
      _attempt.recordCompletion();
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() {
          _completed = true;
          _subtitle = 'හරිම හොඳයි! හැඩ හතරම හරි තැනට ගැලපුවා. 🎉';
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
      });
    }
  }

  void _onWrongDrop() {
    if (_completed) return;
    _attempt.wrongDrops++;
    setState(() {
      _subtitle = 'තව වරක් උත්සාහ කරමු. එකම හැඩය හොයාගමු. 🤔';
    });
  }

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
                  colors: [Color(0xFFB39DDB), Color(0xFF80DEEA)],
                ),
              ),
            ),
          ),
          Container(color: const Color(0xFF673AB7).withOpacity(0.12)),
          SafeArea(
            child: OrientationBuilder(
              builder: (ctx, orientation) => orientation == Orientation.portrait
                  ? _portraitLayout()
                  : _landscapeLayout(),
            ),
          ),
          if (_completed) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  // ── Portrait ────────────────────────────────────────────────────────────────

  Widget _portraitLayout() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final double h = constraints.maxHeight;
        final double w = constraints.maxWidth;
        final double mascotH = (h * 0.14).clamp(56.0, 86.0);
        final double piecesH = (h * 0.16).clamp(68.0, 100.0);
        const double vPad = 10, gap = 8;
        final double gridH = h - vPad * 2 - mascotH - gap * 2 - piecesH;
        final double cellSize = ((gridH - 12) / 2).clamp(60.0, 180.0);
        final double clampedCell = ((w - 44) / 2).clamp(60.0, cellSize);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: vPad),
            MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
            const SizedBox(height: gap),
            Expanded(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: _buildOutlinesGrid(clampedCell),
                ),
              ),
            ),
            const SizedBox(height: gap),
            SizedBox(height: piecesH, child: _buildPiecesRow()),
            const SizedBox(height: vPad),
          ],
        );
      },
    );
  }

  // ── Landscape ───────────────────────────────────────────────────────────────

  Widget _landscapeLayout() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final double h = constraints.maxHeight;
        final double w = constraints.maxWidth;
        final double cellSize = ((h - 28) / 2).clamp(50.0, 130.0);
        final double gridW = cellSize * 2 + 16;
        final double rightW = w - gridW - 24;

        return Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: _buildOutlinesGrid(cellSize),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                    ),
                    const SizedBox(height: 10),
                    _buildPiecesRow(wrap: true),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOutlinesGrid(double cellSize) {
    final types = ShapeType.values;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShapeDropOutline(
              shapeType: types[0],
              isMatched: _matched.contains(types[0]),
              onAccept: () => _onShapeMatched(types[0]),
              size: cellSize,
            ),
            const SizedBox(width: 12),
            ShapeDropOutline(
              shapeType: types[1],
              isMatched: _matched.contains(types[1]),
              onAccept: () => _onShapeMatched(types[1]),
              size: cellSize,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShapeDropOutline(
              shapeType: types[2],
              isMatched: _matched.contains(types[2]),
              onAccept: () => _onShapeMatched(types[2]),
              size: cellSize,
            ),
            const SizedBox(width: 12),
            ShapeDropOutline(
              shapeType: types[3],
              isMatched: _matched.contains(types[3]),
              onAccept: () => _onShapeMatched(types[3]),
              size: cellSize,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPiecesRow({bool wrap = false}) {
    final pieces = ShapeType.values.map((t) {
      return ClipRect(
        child: SlideTransition(
          position: _entranceSlide,
          child: FadeTransition(
            opacity: _entranceFade,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: DraggableShapePiece(
                key: ValueKey(t),
                type: t,
                isPlaced: _matched.contains(t),
                onDragCanceled: _onWrongDrop,
              ),
            ),
          ),
        ),
      );
    }).toList();

    if (wrap) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: pieces,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: pieces,
    );
  }

  // ── Success overlay ─────────────────────────────────────────────────────────

  Widget _buildSuccessOverlay() {
    return Stack(
      children: [
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _successCtrl,
            builder: (_, __) {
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
            child: SharedNextButton(onPressed: () => Navigator.of(context).pop()),
          ),
        ),
      ],
    );
  }
}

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
