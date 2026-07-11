import 'package:flutter/material.dart';
import '../../../core/assets/app_assets.dart';

class PhotoAnswerCard extends StatefulWidget {
  const PhotoAnswerCard({
    super.key,
    this.imageAsset,
    required this.label,
    this.emojiStyle,
    required this.onTap,
    this.isSelected = false,
    this.width = 130,
    this.height = 160,
    this.showLabel = true,
    this.borderColor,
  });

  final String? imageAsset;
  final String label;
  final TextStyle? emojiStyle;
  final VoidCallback onTap;
  final bool isSelected;
  final double width;
  final double height;
  final Color? borderColor;

  /// When false, the image fills the whole card and the label strip is
  /// hidden — used for "guess the picture" style answers where the caption
  /// would give away the answer.
  final bool showLabel;

  @override
  State<PhotoAnswerCard> createState() => _PhotoAnswerCardState();
}

class _PhotoAnswerCardState extends State<PhotoAnswerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 100),
        lowerBound: 0.9,
        upperBound: 1.0);
    _animCtrl.value = 1.0;
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _animCtrl.reverse();
  void _onTapUp(TapUpDetails details) {
    _animCtrl.forward();
    widget.onTap();
  }

  void _onTapCancel() => _animCtrl.forward();

  @override
  Widget build(BuildContext context) {
    final bool hasImage =
        widget.imageAsset != null && widget.imageAsset!.isNotEmpty;
    final emoji = widget.label.split(' ').last;
    final text = hasImage
        ? widget.label
        : widget.label.replaceAll(RegExp(r'[^\w\s\u0B80-\u0BFF\u0D80-\u0DFF]'), '').trim();

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _animCtrl,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.isSelected ? (widget.borderColor ?? Colors.orange).withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.isSelected ? (widget.borderColor ?? Colors.orange) : Colors.white,
              width: 5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? (widget.borderColor ?? Colors.orange).withValues(alpha: 0.4)
                    : Colors.black.withValues(alpha: 0.15),
                blurRadius: widget.isSelected ? 16 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: widget.showLabel
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(19)),
                        child: hasImage
                            ? (widget.imageAsset!.endsWith('.svg')
                                ? AppAssets.svg(widget.imageAsset!,
                                    fit: BoxFit.cover)
                                : Image(image: AppAssets.image(widget.imageAsset!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.image, size: 60)))
                            : Center(
                                child: Text(
                                  emoji,
                                  style: widget.emojiStyle ??
                                      const TextStyle(
                                          fontSize: 54, height: 1.0),
                                ),
                              ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: widget.isSelected
                              ? (widget.borderColor ?? Colors.orange)
                              : const Color(0xFFFFF3E0),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(19)),
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: widget.isSelected
                                    ? Colors.white
                                    : Colors.brown.shade800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: hasImage
                      ? (widget.imageAsset!.endsWith('.svg')
                          ? AppAssets.svg(widget.imageAsset!,
                              fit: BoxFit.cover)
                          : Image(image: AppAssets.image(widget.imageAsset!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image, size: 60)))
                      : Center(
                          child: Text(
                            emoji,
                            style: widget.emojiStyle ??
                                const TextStyle(fontSize: 54, height: 1.0),
                          ),
                        ),
                ),
        ),
      ),
    );
  }
}
