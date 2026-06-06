import 'package:flutter/material.dart';

class DraggableSeed extends StatelessWidget {
  const DraggableSeed({
    required this.seedIndex,
    required this.onDragFailed,
    super.key,
  });

  final int seedIndex;
  final VoidCallback onDragFailed;

  @override
  Widget build(BuildContext context) {
    final seedImage = Image.asset(
      'assets/images/math-func/seed.jpg',
      width: 72,
      height: 72,
      fit: BoxFit.contain,
    );

    return Draggable<int>(
      data: seedIndex,
      onDraggableCanceled: (_, __) => onDragFailed(),
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.25,
          child: Opacity(opacity: 0.88, child: seedImage),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.28, child: seedImage),
      child: seedImage,
    );
  }
}
