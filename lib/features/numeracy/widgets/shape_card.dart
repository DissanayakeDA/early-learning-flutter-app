import 'package:flutter/material.dart';

import '../models/shape_types.dart';
import 'game_motion.dart';

const _kColors = {
  ShapeType.triangle: Color(0xFFFF8F00),
  ShapeType.square: Color(0xFF8E6DB4),
  ShapeType.circle: Color(0xFFFFB300),
  ShapeType.rectangle: Color(0xFF26A69A),
};

class ShapeCard extends StatefulWidget {
  const ShapeCard({
    required this.shapeType,
    required this.onTap,
    this.size = 110.0,
    this.bounce = false,
    this.showBackground = true,
    super.key,
  });

  final ShapeType shapeType;
  final VoidCallback onTap;
  final double size;
  final bool bounce;
  final bool showBackground;

  @override
  State<ShapeCard> createState() => _ShapeCardState();
}

class _ShapeCardState extends State<ShapeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.95), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant ShapeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bounce && !oldWidget.bounce) {
      _bounceCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _kColors[widget.shapeType]!;
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _bounceAnim,
        builder: (context, child) =>
            Transform.scale(scale: _bounceAnim.value, child: child),
        child: HoverFloat(
          amplitude: 3,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: widget.showBackground
                ? BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: color, width: 4),
                    boxShadow: [
                      BoxShadow(
                          color: color.withOpacity(0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 6)),
                    ],
                  )
                : null,
            child: Center(child: _buildShape(color, widget.size * 0.55)),
          ),
        ),
      ),
    );
  }

  Widget _buildShape(Color color, double sz) {
    switch (widget.shapeType) {
      case ShapeType.circle:
        return Container(
          width: sz,
          height: sz,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        );
      case ShapeType.square:
        return Container(
          width: sz,
          height: sz,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(10)),
        );
      case ShapeType.rectangle:
        return Container(
          width: sz * 1.4,
          height: sz * 0.7,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(8)),
        );
      case ShapeType.triangle:
        return SizedBox(
          width: sz,
          height: sz,
          child: CustomPaint(painter: _TrianglePainter(color: color)),
        );
    }
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.color});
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
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter old) => old.color != color;
}
