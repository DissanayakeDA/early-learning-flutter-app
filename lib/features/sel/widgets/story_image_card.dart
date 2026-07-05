import 'package:flutter/material.dart';
import '../../../core/assets/app_assets.dart';

class StoryImageCard extends StatelessWidget {
  const StoryImageCard({
    super.key,
    required this.imageAsset,
    this.zoomScale = 1.0,
    this.zoomAlignment = Alignment.center,
  });

  final String imageAsset;
  final double zoomScale;
  final Alignment zoomAlignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: zoomScale),
        duration: const Duration(seconds: 2),
        curve: Curves.easeInOut,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            alignment: zoomAlignment,
            child: child,
          );
        },
        child: imageAsset.endsWith('.svg')
            ? AppAssets.svg(imageAsset, fit: BoxFit.cover)
            : Image(image: AppAssets.image(imageAsset),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: Colors.grey.shade200)),
      ),
    );
  }
}
