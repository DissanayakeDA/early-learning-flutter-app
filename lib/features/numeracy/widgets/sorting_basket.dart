import 'package:flutter/material.dart';

import '../models/sort_item.dart';
import 'game_motion.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/localization/localized_text.dart';

class SortingBasket extends StatefulWidget {
  const SortingBasket({
    required this.category,
    required this.imageAsset,
    required this.droppedItems,
    required this.onCorrectDrop,
    this.onWrongDrop,
    super.key,
  });

  final SortCategory category;
  final String imageAsset;
  final List<SortItem> droppedItems;
  final void Function(SortItem item) onCorrectDrop;
  final void Function(SortItem item)? onWrongDrop;

  @override
  State<SortingBasket> createState() => _SortingBasketState();
}

class _SortingBasketState extends State<SortingBasket>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleCtrl;
  bool _showSparkle = false;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void dispose() {
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _triggerSparkle() {
    setState(() => _showSparkle = true);
    _sparkleCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<SortItem>(
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) {
        if (details.data.category == widget.category) {
          widget.onCorrectDrop(details.data);
          _triggerSparkle();
        } else {
          widget.onWrongDrop?.call(details.data);
        }
      },
      builder: (context, candidateData, _) {
        final isHovering = candidateData.isNotEmpty;
        return PulseGlow(
          active: isHovering,
          borderRadius: 20,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: isHovering
                  ? Colors.yellow.withOpacity(0.25)
                  : Colors.transparent,
              border: isHovering
                  ? Border.all(color: const Color(0xFFFFD700), width: 3)
                  : Border.all(color: Colors.transparent, width: 3),
            ),
            padding: const EdgeInsets.all(8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        // The basket image
                        Image(image: AppAssets.image(
                          widget.imageAsset),
                          width: 130,
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                        if (widget.category == SortCategory.fruit)
                          Positioned(
                            bottom: 28,
                            child: Container(
                              width: 48,
                              height: 18,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD32F2F),
                                border: Border.all(color: const Color(0xFF5D1D1D), width: 2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        // The dropped items displayed inside/on top of the basket
                        Positioned(
                          bottom: 25,
                          left: 0,
                          right: 0,
                          height: 100, // Provide bounded height for items
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.bottomCenter,
                            children: widget.droppedItems
                                .asMap()
                                .entries
                                .map((entry) {
                              final i = entry.key;
                              final item = entry.value;
                              // Realistic offset calculation
                              final double xOffset = (i % 3) * 20.0 - 20.0;
                              final double yOffset = (i ~/ 3) * 12.0;
                              return Positioned(
                                bottom: yOffset,
                                left: 65 -
                                    20 +
                                    xOffset, // 65 is center of 130 width, 20 is half item width
                                child: Transform.rotate(
                                  angle: (i % 2 == 0)
                                      ? -0.15
                                      : 0.2, // slight rotation
                                  child: Image(image: AppAssets.image(
                                    item.imagePath),
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    if (widget.droppedItems.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D8B6F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${widget.droppedItems.length} ✓',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                  ],
                ),
                if (_showSparkle)
                  AnimatedBuilder(
                    animation: _sparkleCtrl,
                    builder: (context, _) {
                      final t = _sparkleCtrl.value;
                      final opacity =
                          (t < 0.5 ? t / 0.5 : (1 - t) / 0.5).clamp(0.0, 1.0);
                      return Opacity(
                        opacity: opacity,
                        child: const Text(
                          '✨',
                          style: TextStyle(fontSize: 52),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
