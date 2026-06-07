import 'package:flutter/material.dart';

import '../models/shape_types.dart';

const _kColors = {
  ShapeType.triangle: Color(0xFFFF8F00),
  ShapeType.square: Color(0xFF8E6DB4),
  ShapeType.circle: Color(0xFFFFB300),
  ShapeType.rectangle: Color(0xFF26A69A),
};

const _kLabels = {
  ShapeType.triangle: 'ත්‍රිකෝණය',
  ShapeType.square: 'හතරැස',
  ShapeType.circle: 'වෘත්තය',
  ShapeType.rectangle: 'දිගහතරැස',
};

class ShapeDropOutline extends StatefulWidget {
  const ShapeDropOutline({
    required this.shapeType,
    required this.isMatched,
    required this.onAccept,
    this.size = 100.0,
    super.key,
  });

  final ShapeType shapeType;
  final bool isMatched;
  final VoidCallback onAccept;
  final double size;

  @override
  State<ShapeDropOutline> createState() => _ShapeDropOutlineState();
}

class _ShapeDropOutlineState extends State<ShapeDropOutline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleCtrl;
  bool _showSparkle = false;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
  }

  @override
  void dispose() {
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _triggerSparkle() {
    setState(() => _showSparkle = true);
    _sparkleCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 750),
        () { if (mounted) setState(() => _showSparkle = false); });
  }

  @override
  Widget build(BuildContext context) {
    final double sz = widget.size;
    final color = _kColors[widget.shapeType]!;
    final label = _kLabels[widget.shapeType]!;

    return DragTarget<ShapeType>(
      onWillAcceptWithDetails: (d) =>
          d.data == widget.shapeType && !widget.isMatched,
      onAcceptWithDetails: (_) {
        widget.onAccept();
        _triggerSparkle();
      },
      builder: (ctx, candidates, _) {
        final bool isHovering = candidates.isNotEmpty;
        return SizedBox(
          width: sz,
          height: sz,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Card background
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: sz,
                height: sz,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: isHovering
                      ? RadialGradient(
                          colors: [Colors.white, color.withOpacity(0.3)],
                          radius: 0.8,
                        )
                      : RadialGradient(
                          colors: [Colors.white, const Color(0xFFE3F2FD)],
                          radius: 1.0,
                        ),
                  border: Border.all(
                    color: isHovering ? color : color.withOpacity(0.6),
                    width: isHovering ? 4 : 2.5,
                  ),
                  boxShadow: isHovering
                      ? [
                          BoxShadow(
                            color: color.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 4,
                          )
                        ]
                      : [
                          const BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                ),
              ),

              // Shape visual
              widget.isMatched
                  ? _FilledShape(type: widget.shapeType, size: sz, color: color)
                  : _OutlineShape(type: widget.shapeType, size: sz, color: color),



              // Sparkle
              if (_showSparkle)
                AnimatedBuilder(
                  animation: _sparkleCtrl,
                  builder: (_, __) {
                    final t = _sparkleCtrl.value;
                    final opacity =
                        (t < 0.5 ? t / 0.5 : (1 - t) / 0.5).clamp(0.0, 1.0);
                    return Opacity(
                      opacity: opacity,
                      child: Text('✨',
                          style: TextStyle(fontSize: sz * 0.45)),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

// ── Outline shape (empty state) ───────────────────────────────────────────────

class _OutlineShape extends StatelessWidget {
  const _OutlineShape(
      {required this.type, required this.size, required this.color});
  final ShapeType type;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double s = size * 0.68;
    switch (type) {
      case ShapeType.circle:
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
            border: Border.all(color: color.withOpacity(0.8), width: 4),
          ),
        );
      case ShapeType.square:
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.12),
            color: color.withOpacity(0.15),
            border: Border.all(color: color.withOpacity(0.8), width: 4),
          ),
        );
      case ShapeType.rectangle:
        return Container(
          width: s * 1.38,
          height: s * 0.72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.12),
            color: color.withOpacity(0.15),
            border: Border.all(color: color.withOpacity(0.8), width: 4),
          ),
        );
      case ShapeType.triangle:
        return SizedBox(
          width: s,
          height: s,
          child: CustomPaint(painter: _TriangleOutlinePainter(color: color)),
        );
    }
  }
}

// ── Filled shape (matched state) ──────────────────────────────────────────────

class _FilledShape extends StatelessWidget {
  const _FilledShape(
      {required this.type, required this.size, required this.color});
  final ShapeType type;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double s = size * 0.68;
    switch (type) {
      case ShapeType.circle:
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.55),
                  blurRadius: 14,
                  spreadRadius: 2)
            ],
          ),
        );
      case ShapeType.square:
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.08),
            color: color,
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.55),
                  blurRadius: 14,
                  spreadRadius: 2)
            ],
          ),
        );
      case ShapeType.rectangle:
        return Container(
          width: s * 1.38,
          height: s * 0.72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.06),
            color: color,
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.55),
                  blurRadius: 14,
                  spreadRadius: 2)
            ],
          ),
        );
      case ShapeType.triangle:
        return SizedBox(
          width: s,
          height: s,
          child: CustomPaint(painter: _TriangleFilledPainter(color: color)),
        );
    }
  }
}

// ── Triangle painters ─────────────────────────────────────────────────────────

class _TriangleOutlinePainter extends CustomPainter {
  const _TriangleOutlinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(0.15)
          ..style = PaintingStyle.fill);
    canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _TriangleOutlinePainter old) =>
      old.color != color;
}

class _TriangleFilledPainter extends CustomPainter {
  const _TriangleFilledPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _TriangleFilledPainter old) =>
      old.color != color;
}
