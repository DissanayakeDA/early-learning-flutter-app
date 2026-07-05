import 'package:flutter/material.dart';

import '../models/sort_item.dart';
import 'game_motion.dart';
import '../../../core/assets/app_assets.dart';

class DraggableSortItem extends StatelessWidget {
  final SortItem item;
  final VoidCallback onDragCanceled;
  final double size;

  const DraggableSortItem({
    required this.item,
    required this.onDragCanceled,
    this.size = 68,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final image = Image(image: AppAssets.image(
      item.imagePath),
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    return Draggable<SortItem>(
      data: item,
      onDraggableCanceled: (_, __) => onDragCanceled(),
      feedback: DragLiftFeedback(child: image),
      childWhenDragging: Opacity(opacity: 0.25, child: image),
      child: HoverFloat(amplitude: 3, child: image),
    );
  }
}
