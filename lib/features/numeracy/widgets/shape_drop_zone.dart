import 'package:flutter/material.dart';

import '../models/shape_types.dart';

class ShapeDropZone extends StatefulWidget {
  const ShapeDropZone({
    required this.shapeType,
    required this.isPlaced,
    required this.onAccept,
    super.key,
  });

  final ShapeType shapeType;
  final bool isPlaced;
  final VoidCallback onAccept;

  @override
  State<ShapeDropZone> createState() => _ShapeDropZoneState();
}

class _ShapeDropZoneState extends State<ShapeDropZone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkCtrl;
  bool _showSparkle = false;

  @override
  void initState() {
    super.initState();
    _sparkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _sparkCtrl.dispose();
    super.dispose();
  }

  void _onAccepted() {
    widget.onAccept();
    setState(() => _showSparkle = true);
    _sparkCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showSparkle = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPlaced) {
      return _sparkleLayer();
    }

    return DragTarget<ShapeType>(
      onWillAcceptWithDetails: (d) => d.data == widget.shapeType,
      onAcceptWithDetails: (_) => _onAccepted(),
      builder: (context, candidateData, _) {
        return Stack(
          children: [
            Positioned.fill(
                child: _outline(isHovering: candidateData.isNotEmpty)),
            if (_showSparkle) _sparkleLayer(),
          ],
        );
      },
    );
  }

  Widget _sparkleLayer() {
    return Center(
      child: AnimatedBuilder(
        animation: _sparkCtrl,
        builder: (_, __) {
          final t = _sparkCtrl.value;
          final opacity = (t < 0.5 ? t / 0.5 : (1 - t) / 0.5).clamp(0.0, 1.0);
          return Opacity(
            opacity: opacity,
            child: const Text('✨', style: TextStyle(fontSize: 38)),
          );
        },
      ),
    );
  }

  Widget _outline({required bool isHovering}) {
    final borderColor =
        isHovering ? const Color(0xFFFFD700) : Colors.white.withOpacity(0.80);
    final fillColor = isHovering
        ? Colors.yellow.withOpacity(0.22)
        : Colors.white.withOpacity(0.14);
    final strokeW = isHovering ? 3.5 : 2.5;

    switch (widget.shapeType) {
      case ShapeType.triangle:
        return CustomPaint(
          painter: _TriangleOutlinePainter(
            borderColor: borderColor,
            fillColor: fillColor,
            strokeWidth: strokeW,
          ),
          size: Size.infinite,
        );
      case ShapeType.circle:
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fillColor,
            border: Border.all(color: borderColor, width: strokeW),
          ),
        );
      case ShapeType.square:
      case ShapeType.rectangle:
        return Container(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: borderColor, width: strokeW),
          ),
        );
    }
  }
}

class _TriangleOutlinePainter extends CustomPainter {
  final Color borderColor;
  final Color fillColor;
  final double strokeWidth;

  const _TriangleOutlinePainter({
    required this.borderColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, strokeWidth)
      ..lineTo(size.width - strokeWidth, size.height - strokeWidth)
      ..lineTo(strokeWidth, size.height - strokeWidth)
      ..close();

    canvas.drawPath(
        path,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TriangleOutlinePainter old) =>
      old.borderColor != borderColor || old.strokeWidth != strokeWidth;
}
