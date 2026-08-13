import 'package:flutter/material.dart';

import '../models/shape_types.dart';
import 'game_motion.dart';

const _pieceColors = {
  ShapeType.triangle: Color(0xFFFF7043),
  ShapeType.square: Color(0xFF9C6FDB),
  ShapeType.circle: Color(0xFFFFB300),
  ShapeType.rectangle: Color(0xFF26A69A),
};

class DraggableShapePiece extends StatelessWidget {
  const DraggableShapePiece({
    required this.type,
    required this.isPlaced,
    required this.onDragCanceled,
    this.size = 56.0,
    super.key,
  });

  final ShapeType type;
  final bool isPlaced;
  final VoidCallback onDragCanceled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _pieceColors[type]!;
    final shape = _buildShape(color, size);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 280),
      opacity: isPlaced ? 0.0 : 1.0,
      child: isPlaced
          ? SizedBox(width: _slotWidth, height: size)
          : Draggable<ShapeType>(
              data: type,
              onDraggableCanceled: (_, __) => onDragCanceled(),
              feedback: DragLiftFeedback(
                  scale: 1.22, child: _buildShape(color, size)),
              childWhenDragging: Opacity(opacity: 0.28, child: shape),
              child: HoverFloat(amplitude: 3, child: shape),
            ),
    );
  }

  double get _slotWidth => type == ShapeType.rectangle ? size * 1.45 : size;

  Widget _buildShape(Color color, double sz) {
    switch (type) {
      case ShapeType.triangle:
        return SizedBox(
          width: sz,
          height: sz,
          child: CustomPaint(painter: _SolidTrianglePainter(color: color)),
        );
      case ShapeType.square:
        return _boxShape(color: color, width: sz, height: sz, radius: 6);
      case ShapeType.circle:
        return Container(
          width: sz,
          height: sz,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.38),
                  blurRadius: 8,
                  offset: const Offset(0, 3)),
            ],
          ),
        );
      case ShapeType.rectangle:
        return _boxShape(
            color: color, width: sz * 1.45, height: sz * 0.68, radius: 5);
    }
  }

  Widget _boxShape({
    required Color color,
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.38),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
    );
  }
}

class _SolidTrianglePainter extends CustomPainter {
  final Color color;
  const _SolidTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 2)
      ..lineTo(size.width - 2, size.height - 2)
      ..lineTo(2, size.height - 2)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
