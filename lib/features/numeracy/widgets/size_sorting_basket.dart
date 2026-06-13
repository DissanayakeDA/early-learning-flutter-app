import 'package:flutter/material.dart';

import '../models/size_item.dart';

class SizeSortingBasket extends StatefulWidget {
  const SizeSortingBasket({
    required this.category,
    required this.droppedItems,
    required this.onCorrectDrop,
    // Pass the available height so the basket scales to fit
    this.maxHeight,
    super.key,
  });

  final SizeCategory category;
  final List<SizeItem> droppedItems;
  final void Function(SizeItem item) onCorrectDrop;
  final double? maxHeight;

  @override
  State<SizeSortingBasket> createState() => _SizeSortingBasketState();
}

class _SizeSortingBasketState extends State<SizeSortingBasket>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleCtrl;
  bool _showSparkle = false;

  bool get _isBig => widget.category == SizeCategory.big;

  // Natural (unscaled) sizes — the big basket reads noticeably larger than
  // the small one, and the small basket's card height is kept compact.
  // Includes room for the "✓ count" badge shown once an item is dropped.
  double get _naturalHeight =>
      _isBig ? (62 + 6 + 190.0 + 26) : (40 + 6 + 64.0 + 22);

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
    // Scale everything proportionally so the basket never exceeds maxHeight
    final double naturalH = _naturalHeight;
    final double maxH = widget.maxHeight ?? naturalH;
    final double scale = (maxH / naturalH).clamp(0.5, 1.0);

    final double basketW = (_isBig ? 230.0 : 96.0) * scale;
    final double basketH = (_isBig ? 190.0 : 64.0) * scale;
    final Color labelColor =
        _isBig ? const Color(0xFFFF6B6B) : const Color(0xFF4ECDC4);
    final double labelSize = (_isBig ? 62.0 : 44.0) * scale;
    final double labelFontSize = (_isBig ? 12.0 : 10.0) * scale.clamp(0.7, 1.0);

    return DragTarget<SizeItem>(
      onWillAcceptWithDetails: (d) => d.data.category == widget.category,
      onAcceptWithDetails: (d) {
        widget.onCorrectDrop(d.data);
        _triggerSparkle();
      },
      builder: (context, candidateData, _) {
        final isHovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isHovering
                ? Colors.yellow.withOpacity(0.28)
                : Colors.transparent,
            border: isHovering
                ? Border.all(color: const Color(0xFFFFD700), width: 3)
                : Border.all(color: Colors.transparent, width: 3),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: SizedBox(
            height: maxH,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Size label circle
                    Container(
                      width: labelSize,
                      height: labelSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: labelColor,
                        border: Border.all(color: Colors.white, width: 2.0),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isBig ? 'ලොකු' : 'කුඩා',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: labelFontSize,
                            height: 1.1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: 4 * scale),
                    // Basket image
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomCenter,
                      children: [
                        Image.asset(
                          'assets/images/math-func/basket.png',
                          width: basketW,
                          height: basketH,
                          fit: BoxFit.fill,
                        ),
                        // Dropped items inside basket
                        Positioned(
                          bottom: 8 * scale,
                          left: 0,
                          right: 0,
                          height: basketH * 0.65,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.bottomCenter,
                            children: widget.droppedItems
                                .asMap()
                                .entries
                                .map((entry) {
                              final i = entry.key;
                              final item = entry.value;
                              final double xOffset = (i % 2) * 18.0 - 9.0;
                              final double yOffset = (i ~/ 2) * 7.0;
                              final double sz = (_isBig ? 36.0 : 24.0) * scale;
                              return Positioned(
                                bottom: yOffset,
                                left: basketW / 2 - sz / 2 + xOffset,
                                child: Transform.rotate(
                                  angle: (i % 2 == 0) ? -0.18 : 0.18,
                                  child: Image.asset(
                                    item.imagePath,
                                    width: sz,
                                    height: sz,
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
                        margin: EdgeInsets.only(top: 4 * scale),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8 * scale,
                          vertical: 2 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D8B6F),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${widget.droppedItems.length} ✓',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: (_isBig ? 12.0 : 10.0) * scale,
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
                        child: const Text('✨', style: TextStyle(fontSize: 40)),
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
