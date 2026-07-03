import 'package:flutter/material.dart';

import 'game_motion.dart';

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
      feedback: DragLiftFeedback(child: seedImage),
      childWhenDragging: Opacity(opacity: 0.28, child: seedImage),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: HoverFloat(
            amplitude: 6,
            duration: const Duration(milliseconds: 1300),
            child: seedImage),
      ),
    );
  }
}
