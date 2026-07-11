import 'package:flutter/material.dart';

import '../models/sort_item.dart';
import 'game_motion.dart';
import '../../../core/assets/app_assets.dart';

class DraggableSortItem extends StatelessWidget {
  final SortItem item;
  final VoidCallback onDragCanceled;
  final double size;
  final VoidCallback? onTap;

  /// True while this item's turn is being narrated (sequential blink after
  /// the quiz voice) — draws an amber glow so the child knows which item is
  /// currently being introduced.
  final bool highlighted;

  const DraggableSortItem({
    required this.item,
    required this.onDragCanceled,
    this.size = 68,
    this.onTap,
    this.highlighted = false,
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

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: highlighted ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: Container(
          decoration: highlighted
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.7),
                      blurRadius: 20,
                      spreadRadius: 6,
                    ),
                  ],
                )
              : null,
          child: Draggable<SortItem>(
            data: item,
            onDragStarted: onTap,
            onDraggableCanceled: (_, __) => onDragCanceled(),
            feedback: DragLiftFeedback(child: image),
            childWhenDragging: Opacity(opacity: 0.25, child: image),
            child: HoverFloat(amplitude: 3, child: image),
          ),
        ),
      ),
    );
  }
}
