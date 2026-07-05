import 'package:flutter/material.dart';

import '../models/size_item.dart';
import 'game_motion.dart';
import '../../../core/assets/app_assets.dart';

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
    final double sz = size ?? (item.category == SizeCategory.big ? 92.0 : 68.0);

    final image = Image(image: AppAssets.image(
      item.imagePath),
      width: sz,
      height: sz,
      fit: BoxFit.contain,
    );

    return Draggable<SizeItem>(
      data: item,
      onDraggableCanceled: (_, __) => onDragCanceled(),
      feedback: DragLiftFeedback(child: image),
      childWhenDragging: Opacity(opacity: 0.25, child: image),
      child: HoverFloat(amplitude: 3, child: image),
    );
  }
}
