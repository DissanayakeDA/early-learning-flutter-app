import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'game_background.dart';
import 'math_header_bar.dart';
import 'math_loading_screen.dart';
import '../../../core/assets/app_assets.dart';

/// One node on a [BrightStepsLevelMap] road.
class BrightStepsNodeData {
  final int id;
  final String title;
  final String emoji;
  final String? imageAsset;
  final Color color;
  final bool completed;
  final bool unlocked;

  const BrightStepsNodeData({
    required this.id,
    required this.title,
    required this.emoji,
    this.imageAsset,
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
  static const double _nodeR = 62.0;
  static const double _levelHeight = 240.0;

  bool _busy = false;
  bool _showLoading = true;

  @override
  void initState() {
    super.initState();
    // Briefly cover the map with the cute loading screen while the
    // background image/SVG and layout settle, so the blue Scaffold
    // background never shows through on its own.
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showLoading = false);
    });
  }

  int get _firstRowNodes => widget.levels.length % 2 == 1 ? 1 : 2;

  double _canvasHeight() {
    final remaining = math.max(0, widget.levels.length - _firstRowNodes);
    final rows = widget.levels.isEmpty ? 0 : 1 + (remaining + 1) ~/ 2;
    return rows * _levelHeight + 300.0;
  }

  Offset _pos(int i, double width, double height) {
    final n = widget.levels.length;
    if (n == 0) return Offset(width / 2, height / 2);

    final leftX = width * 0.24;
    final rightX = width * 0.76;

    final row = (i < _firstRowNodes) ? 0 : 1 + (i - _firstRowNodes) ~/ 2;
    final isRowLeftToRight = (row % 2 == 0);
    final nodesInRow = (row == 0) ? _firstRowNodes : 2;
    final indexInRow = (row == 0) ? i : (i - _firstRowNodes) % 2;

    bool isLeft;
    if (isRowLeftToRight) {
      if (nodesInRow == 1) {
        isLeft = false;
      } else {
        isLeft = (indexInRow == 0);
      }
    } else {
      if (nodesInRow == 1) {
        isLeft = true;
      } else {
        isLeft = (indexInRow == 1);
      }
    }

    final dx = isLeft ? leftX : rightX;
    final dy = height - 160 - (row * _levelHeight);
    return Offset(dx, dy);
  }

  Future<void> _handleTap(int i) async {
    if (_busy) return;
    final lv = widget.levels[i];
    if (!lv.unlocked) return;

    setState(() => _busy = true);
    try {
      await widget.onLevelTap(i);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
                        _buildRoad(width, height, positions, widget.levels),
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
          AnimatedOpacity(
            duration: const Duration(milliseconds: 350),
            opacity: _showLoading ? 1.0 : 0.0,
            curve: Curves.easeOut,
            child: IgnorePointer(
              ignoring: !_showLoading,
              child: MathLoadingScreen(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() => Positioned.fill(
        child: Image(image: AppAssets.image(
          'assets/images/icons/home_page/background.jpeg'),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      );

  Widget _buildRoad(double width, double height, List<Offset> positions,
          List<BrightStepsNodeData> levels) =>
      CustomPaint(
        size: Size(width, height),
        painter: _RoadPainter(
          points: positions,
          completedSegments: [
            for (int i = 0; i < levels.length - 1; i++)
              levels[i].completed,
          ],
        ),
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
      Positioned(
          top: h * 0.24,
          left: 24,
          child: const Text('🦋', style: TextStyle(fontSize: 26))),
      Positioned(
          top: h * 0.46,
          right: 32,
          child: const Text('🦋', style: TextStyle(fontSize: 22))),
      Positioned(
          top: h * 0.64,
          left: 28,
          child: const Text('🌸', style: TextStyle(fontSize: 24))),
      Positioned(
          top: h * 0.84,
          right: 44,
          child: const Text('🌻', style: TextStyle(fontSize: 28))),
      Positioned(
          top: h * 0.94,
          left: 18,
          child: const Text('🐝', style: TextStyle(fontSize: 22))),
    ];
  }

  List<Widget> _buildNodes(List<Offset> positions) {
    return List.generate(widget.levels.length, (i) {
      final p = positions[i];
      final isLast = i == widget.levels.length - 1;

      Widget nodeWidget = _LevelNodeWidget(
        level: widget.levels[i],
        radius: _nodeR,
        onTap: () => _handleTap(i),
      );

      if (isLast) {
        nodeWidget = Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            nodeWidget,
            Positioned(
              top: -65,
              right: -35,
              child: AppAssets.lottie(
                'assets/images/math-func/basic/Flag Floating in Sky.json',
                width: 100,
                height: 100,
              ),
            ),
          ],
        );
      }

      return Positioned(
        left: p.dx - _nodeR,
        top: p.dy - _nodeR,
        child: nodeWidget,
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

  Widget _buildHeader() {
    final allCompleted = widget.levels.isNotEmpty && widget.levels.every((l) => l.completed);
    return Positioned(
      top: MediaQuery.of(context).padding.top + 6,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: MathHeaderBar(
          title: widget.title,
          points: widget.points,
          blinkBack: allCompleted,
        ),
      ),
    );
  }
}

// ─── Road painter ────────────────────────────────────────────────────────────

class _RoadPainter extends CustomPainter {
  final List<Offset> points;
  final List<bool> completedSegments;
  const _RoadPainter({required this.points, this.completedSegments = const []});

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

    // Draw green fill on completed segments
    if (completedSegments.isNotEmpty && points.length >= 2) {
      final metric = path.computeMetrics().first;
      final totalLen = metric.length;
      final segCount = points.length - 1;

      for (int i = 0; i < completedSegments.length && i < segCount; i++) {
        if (!completedSegments[i]) continue;
        final start = (i / segCount) * totalLen;
        final end = ((i + 1) / segCount) * totalLen;
        final segPath = metric.extractPath(start, end);

        canvas.drawPath(
          segPath,
          Paint()
            ..color = const Color(0xFF66BB6A)
            ..strokeWidth = 30
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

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
  bool shouldRepaint(_RoadPainter old) =>
      old.points != points || old.completedSegments != completedSegments;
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
    final nodeColor = locked ? const Color(0xFFBDBDBD) : lv.color;

    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: d,
          height: d,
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
                    color:
                        lv.completed ? const Color(0xFFFFD700) : Colors.white,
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
                child: ClipOval(
                  child: Center(child: _nodeContent(lv, locked)),
                ),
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
                      BoxShadow(
                          color: Color(0x44000000),
                          blurRadius: 5,
                          offset: Offset(0, 2)),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _nodeContent(BrightStepsNodeData lv, bool locked) {
    if (locked) {
      return Padding(
        padding: const EdgeInsets.all(14.0),
        child: Image(image: AppAssets.image(
          'assets/images/icons/activity/lock.png'),
          fit: BoxFit.contain,
        ),
      );
    }

    final Widget icon = lv.imageAsset != null
        ? Padding(
            padding: const EdgeInsets.all(10.0),
            child: Image(image: AppAssets.image(lv.imageAsset!), fit: BoxFit.contain),
          )
        : Text(lv.emoji, style: const TextStyle(fontSize: 30));

    if (lv.completed) {
      return Stack(
        alignment: Alignment.center,
        children: [
          icon,
          Positioned(
            bottom: 4,
            child: const Text('⭐', style: TextStyle(fontSize: 14)),
          ),
        ],
      );
    }
    return icon;
  }
}

// ─── Corner badge (child name / points) ─────────────────────────────────────

class _CornerBadge extends StatelessWidget {
  const _CornerBadge(
      {required this.icon, required this.iconColor, required this.label});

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
          BoxShadow(
              color: Color(0x30000000), blurRadius: 10, offset: Offset(0, 4)),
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
    void circ(double x, double y, double r) =>
        canvas.drawCircle(Offset(x, y), r, p);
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
        Rect.fromCenter(
            center: Offset(sz.width / 2, sz.height),
            width: r * 2,
            height: r * 2),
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