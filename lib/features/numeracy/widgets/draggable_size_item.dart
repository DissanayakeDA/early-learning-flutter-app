import 'package:flutter/material.dart';

import '../models/size_item.dart';

class DraggableSizeItem extends StatelessWidget {
  const DraggableSizeItem({
    required this.item,
    required this.onDragCanceled,
    this.size,
    super.key,
  });

  final SizeItem item;
  final VoidCallback onDragCanceled;
  // Explicit override; if null, defaults to 72 (big) / 52 (small)
  final double? size;

  @override
  Widget build(BuildContext context) {
    final double sz =
        size ?? (item.category == SizeCategory.big ? 72.0 : 52.0);

    final image = Image.asset(
      item.imagePath,
      width: sz,
      height: sz,
      fit: BoxFit.contain,
    );

    return Draggable<SizeItem>(
      data: item,
      onDraggableCanceled: (_, __) => onDragCanceled(),
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.25,
          child: Opacity(opacity: 0.88, child: image),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: image),
      child: image,
    );
  }
}
