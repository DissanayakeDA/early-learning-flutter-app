import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'game_background.dart';

/// One node on a [BrightStepsLevelMap] road.
class BrightStepsNodeData {
  final int id;
  final String title;
  final String emoji;
  final Color color;
  final bool completed;
  final bool unlocked;

  const BrightStepsNodeData({
    required this.id,
    required this.title,
    required this.emoji,
    required this.color,
    required this.completed,
    required this.unlocked,
  });
}

/// Reusable BrightSteps-style level map: a winding road through a
/// scrollable scenic background, with level nodes and a car that rides
/// from one node to the next when a level is completed.
///
/// The car starts parked at the last-completed node (or node 0) and
/// animates to the tapped node whenever [onLevelTap] reports a transition.
class BrightStepsLevelMap extends StatefulWidget {
  const BrightStepsLevelMap({
    super.key,
    required this.title,
    required this.levels,
    required this.onLevelTap,
    this.childName,
    this.points,
    this.backgroundImageAsset,
  });

  final String title;
  final List<BrightStepsNodeData> levels;

  /// Name shown in the top-left corner badge (e.g. the logged-in child's name).
  final String? childName;

  /// Points shown in the top-right corner badge.
  final int? points;
  
  /// Optional background image asset.
  final String? backgroundImageAsset;

  /// Called when an unlocked, not-yet-completed level is tapped.
  /// Return `true` if the activity was completed, so the map can refresh
  /// and show a reward snack bar.
  final Future<bool> Function(int index) onLevelTap;

  @override
  State<BrightStepsLevelMap> createState() => _BrightStepsLevelMapState();
}

class _BrightStepsLevelMapState extends State<BrightStepsLevelMap> {
  static const double _nodeR = 46.0;
  static const double _levelHeight = 220.0;

  bool _busy = false;

  double _canvasHeight() => widget.levels.length * _levelHeight + 300.0;

  Offset _pos(int i, double width, double height) {
    final n = widget.levels.length;
    final dx = width / 2 + math.sin(i * 1.3) * (width * 0.32);
    final dy = height - 160 - (i * _levelHeight);
    return Offset(dx, n == 0 ? height / 2 : dy);
  }

  Future<void> _handleTap(int i) async {
    if (_busy) return;
    final lv = widget.levels[i];
    if (!lv.unlocked) return;

    setState(() => _busy = true);
    try {
      final completed = await widget.onLevelTap(i);
      if (!mounted) return;
      if (completed && !lv.completed) _showCompletionSnack(lv);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showCompletionSnack(BrightStepsNodeData lv) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${lv.emoji}  ${lv.title} සම්පූර්ණයි!  ⭐',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        backgroundColor: lv.color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5BA3D9),
      body: Stack(
        children: [
          _buildBackground(),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = _canvasHeight();
                final positions = List.generate(
                  widget.levels.length,
                  (i) => _pos(i, width, height),
                );

                return SingleChildScrollView(
                  reverse: true,
                  physics: const BouncingScrollPhysics(),
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _buildRoad(width, height, positions),
                        ..._buildDecorations(height),
                        ..._buildNodes(positions),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          _buildHeader(),
          _buildChildBadge(),
          _buildPointsBadge(),
        ],
      ),
    );
  }

  Widget _buildBackground() => Positioned.fill(
        child: widget.backgroundImageAsset != null 
            ? GameAsset(
                widget.backgroundImageAsset!,
                fit: BoxFit.cover,
              )
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF5BA3D9),
                      Color(0xFFA8D8EA),
                      Color(0xFFD4EDDA),
                      Color(0xFF7CB342),
                    ],
                    stops: [0.0, 0.32, 0.58, 1.0],
                  ),
                ),
              ),
      );

  Widget _buildRoad(double width, double height, List<Offset> positions) => CustomPaint(
        size: Size(width, height),
        painter: _RoadPainter(points: positions),
      );

  List<Widget> _buildDecorations(double h) {
    return [
      Positioned(top: 55, right: 36, child: const _SunWidget()),
      Positioned(top: 130, left: 32, child: const _RainbowWidget()),
      Positioned(top: 95, left: 20, child: const _CloudWidget(size: 88)),
      Positioned(top: 200, right: 48, child: const _CloudWidget(size: 66)),
      Positioned(top: h * 0.30, left: 14, child: const _CloudWidget(size: 78)),
      Positioned(top: h * 0.50, right: 28, child: const _CloudWidget(size: 68)),
      Positioned(top: h * 0.72, left: 10, child: const _CloudWidget(size: 76)),
      Positioned(bottom: 80, left: 7, child: const _TreeWidget()),
      Positioned(bottom: h * 0.18, right: 7, child: const _TreeWidget()),
      Positioned(bottom: h * 0.36, left: 12, child: const _TreeWidget()),
      Positioned(bottom: h * 0.54, right: 10, child: const _TreeWidget()),
      Positioned(top: h * 0.24, left: 24, child: const Text('🦋', style: TextStyle(fontSize: 26))),
      Positioned(top: h * 0.46, right: 32, child: const Text('🦋', style: TextStyle(fontSize: 22))),
      Positioned(top: h * 0.64, left: 28, child: const Text('🌸', style: TextStyle(fontSize: 24))),
      Positioned(top: h * 0.84, right: 44, child: const Text('🌻', style: TextStyle(fontSize: 28))),
      Positioned(top: h * 0.94, left: 18, child: const Text('🐝', style: TextStyle(fontSize: 22))),
    ];
  }

  List<Widget> _buildNodes(List<Offset> positions) {
    return List.generate(widget.levels.length, (i) {
      final p = positions[i];
      return Positioned(
        left: p.dx - _nodeR,
        top: p.dy - _nodeR,
        child: _LevelNodeWidget(
          level: widget.levels[i],
          radius: _nodeR,
          onTap: () => _handleTap(i),
        ),
      );
    });
  }

  Widget _buildChildBadge() {
    final name = widget.childName;
    if (name == null || name.isEmpty) return const SizedBox.shrink();
    return Positioned(
      bottom: 24,
      left: 14,
      child: _CornerBadge(
        icon: Icons.face_rounded,
        iconColor: const Color(0xFF8E24AA),
        label: name,
      ),
    );
  }

  Widget _buildPointsBadge() {
    final points = widget.points;
    if (points == null) return const SizedBox.shrink();
    return Positioned(
      bottom: 24,
      right: 14,
      child: _CornerBadge(
        icon: Icons.star_rounded,
        iconColor: const Color(0xFFFFD700),
        label: '$points',
      ),
    );
  }

  Widget _buildHeader() => Positioned(
        top: MediaQuery.of(context).padding.top + 14,
        left: 20,
        right: 20,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF37474F)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFE53935),
                        letterSpacing: 1.0,
                        shadows: [
                          Shadow(color: Colors.white, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

// ─── Road painter ────────────────────────────────────────────────────────────

class _RoadPainter extends CustomPainter {
  final List<Offset> points;
  const _RoadPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = _catmullRom(points);

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x28000000)
        ..strokeWidth = 42
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFCE9B2E)
        ..strokeWidth = 40
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF5E0A0)
        ..strokeWidth = 30
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final metric = path.computeMetrics().first;
    double dist = 0;
    const dashLen = 18.0, gapLen = 15.0;
    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.72)
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    while (dist < metric.length) {
      canvas.drawPath(metric.extractPath(dist, dist + dashLen), dashPaint);
      dist += dashLen + gapLen;
    }
  }

  Path _catmullRom(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i > 0 ? i - 1 : i];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[i + 2 < pts.length ? i + 2 : i + 1];

      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.points != points;
}

// ─── Level node ──────────────────────────────────────────────────────────────

class _LevelNodeWidget extends StatefulWidget {
  final BrightStepsNodeData level;
  final double radius;
  final VoidCallback onTap;

  const _LevelNodeWidget({
    required this.level,
    required this.radius,
    required this.onTap,
  });

  @override
  State<_LevelNodeWidget> createState() => _LevelNodeWidgetState();
}

class _LevelNodeWidgetState extends State<_LevelNodeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounce;
  late Animation<double> _scaleAnim;

  bool get _shouldBounce => widget.level.unlocked && !widget.level.completed;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _scaleAnim = Tween<double>(begin: 1.00, end: 1.14)
        .animate(CurvedAnimation(parent: _bounce, curve: Curves.easeInOut));

    if (_shouldBounce) _bounce.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_LevelNodeWidget old) {
    super.didUpdateWidget(old);
    if (_shouldBounce) {
      if (!_bounce.isAnimating) _bounce.repeat(reverse: true);
    } else {
      _bounce.animateTo(0.0, duration: const Duration(milliseconds: 200));
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lv = widget.level;
    final d = widget.radius * 2;
    final locked = !lv.unlocked;
    final nodeColor = locked ? const Color(0xFFB0BEC5) : lv.color;

    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: d,
          height: d + 44,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                width: d,
                height: d,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: nodeColor,
                  border: Border.all(
                    color: lv.completed ? const Color(0xFFFFD700) : Colors.white,
                    width: lv.completed ? 5.5 : 4.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: nodeColor.withOpacity(0.52),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(child: _nodeContent(lv, locked)),
              ),
              Positioned(
                top: -9,
                right: -9,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0x44000000), blurRadius: 5, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${lv.id}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: d + 6,
                left: -20,
                right: -20,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.88),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(color: Color(0x22000000), blurRadius: 5),
                      ],
                    ),
                    child: Text(
                      lv.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF37474F),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nodeContent(BrightStepsNodeData lv, bool locked) {
    if (locked) {
      return const Text('🔒', style: TextStyle(fontSize: 28));
    }
    if (lv.completed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(lv.emoji, style: const TextStyle(fontSize: 24)),
          const Text('⭐', style: TextStyle(fontSize: 14)),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(lv.emoji, style: const TextStyle(fontSize: 26)),
        const Text(
          'GO!',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: [Shadow(color: Color(0x55000000), blurRadius: 4)],
          ),
        ),
      ],
    );
  }
}

// ─── Corner badge (child name / points) ─────────────────────────────────────

class _CornerBadge extends StatelessWidget {
  const _CornerBadge({required this.icon, required this.iconColor, required this.label});

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x30000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF37474F),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Decorative widgets ──────────────────────────────────────────────────────

class _CloudWidget extends StatelessWidget {
  final double size;
  const _CloudWidget({required this.size});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.8,
        height: size,
        child: CustomPaint(painter: _CloudPainter()),
      );
}

class _CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size sz) {
    final p = Paint()..color = Colors.white.withOpacity(0.93);
    final w = sz.width, h = sz.height;
    void circ(double x, double y, double r) => canvas.drawCircle(Offset(x, y), r, p);
    circ(w * 0.50, h * 0.58, h * 0.40);
    circ(w * 0.22, h * 0.62, h * 0.32);
    circ(w * 0.72, h * 0.60, h * 0.30);
    circ(w * 0.36, h * 0.34, h * 0.30);
    circ(w * 0.60, h * 0.30, h * 0.28);
  }

  @override
  bool shouldRepaint(_CloudPainter _) => false;
}

class _SunWidget extends StatelessWidget {
  const _SunWidget();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(86, 86), painter: _SunPainter());
}

class _SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size sz) {
    final c = Offset(sz.width / 2, sz.height / 2);
    final r = sz.width / 2;

    final rayPaint = Paint()
      ..color = const Color(0xFFFFD740)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      canvas.drawLine(
        c + Offset(math.cos(a) * r * 0.64, math.sin(a) * r * 0.64),
        c + Offset(math.cos(a) * r * 0.96, math.sin(a) * r * 0.96),
        rayPaint,
      );
    }
    canvas.drawCircle(c, r * 0.54, Paint()..color = const Color(0xFFFFCA28));
    canvas.drawCircle(c, r * 0.47, Paint()..color = const Color(0xFFFFF176));
    canvas.drawCircle(c + Offset(-r * 0.15, -r * 0.15), r * 0.16,
        Paint()..color = Colors.white.withOpacity(0.55));
  }

  @override
  bool shouldRepaint(_SunPainter _) => false;
}

class _RainbowWidget extends StatelessWidget {
  const _RainbowWidget();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(210, 100), painter: _RainbowPainter());
}

class _RainbowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size sz) {
    const colors = [
      Color(0xFFFF1744),
      Color(0xFFFF9100),
      Color(0xFFFFEA00),
      Color(0xFF00E676),
      Color(0xFF2979FF),
      Color(0xFFAA00FF),
    ];
    for (int i = 0; i < colors.length; i++) {
      final r = sz.height - i * (sz.height / colors.length) * 0.88;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(sz.width / 2, sz.height), width: r * 2, height: r * 2),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i].withOpacity(0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RainbowPainter _) => false;
}

class _TreeWidget extends StatelessWidget {
  const _TreeWidget();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(52, 90), painter: _TreePainter());
}

class _TreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size sz) {
    final w = sz.width, h = sz.height;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.36, h * 0.56, w * 0.28, h * 0.44),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF8D6E63),
    );

    final layers = [
      (h * 0.58, w * 0.44, const Color(0xFF66BB6A)),
      (h * 0.42, w * 0.38, const Color(0xFF4CAF50)),
      (h * 0.26, w * 0.29, const Color(0xFF388E3C)),
    ];
    for (final (oy, r, color) in layers) {
      canvas.drawCircle(Offset(w / 2, oy), r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_TreePainter _) => false;
}
