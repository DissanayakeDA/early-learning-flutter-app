import 'package:flutter/material.dart';
import '../../../core/assets/app_assets.dart';

/// Renders an asset that may be raster (.png/.jpg) or vector (.svg),
/// picking the right widget automatically. Falls back to [fallback]
/// (a gradient by default) if the asset fails to load.
class GameAsset extends StatelessWidget {
  const GameAsset(
    this.path, {
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackColors,
    this.errorBuilder,
    super.key,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final List<Color>? fallbackColors;
  // Accepted for drop-in compatibility with Image.asset call sites; used as
  // the fallback for raster assets (SVG always uses the gradient fallback).
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  bool get _isSvg => path.toLowerCase().endsWith('.svg');

  Widget _fallback() => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                fallbackColors ?? const [Color(0xFFB39DDB), Color(0xFF80DEEA)],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_isSvg) {
      return AppAssets.svg(
        path,
        fit: fit,
        width: width,
        height: height,
        placeholderBuilder: (_) => _fallback(),
      );
    }
    return Image(image: AppAssets.image(
      path),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder ?? (_, __, ___) => _fallback(),
    );
  }
}
