import 'package:flutter/material.dart';

import '../models/sort_item.dart';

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
    final image = Image.asset(
      item.imagePath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    return Draggable<SortItem>(
      data: item,
      onDraggableCanceled: (_, __) => onDragCanceled(),
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.25,
          child: Opacity(opacity: 0.9, child: image),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: image),
      child: image,
    );
  }
}
