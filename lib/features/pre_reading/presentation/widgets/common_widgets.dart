import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';

class AppColors {
  static const sky = Color(0xFF6EC6FF);
  static const skyDeep = Color(0xFF1E9BE3);
  static const meadow = Color(0xFF7CC243);
  static const sun = Color(0xFFFFC83D);
  static const sunDeep = Color(0xFFFF9E1B);
  static const berry = Color(0xFFFF6B8B);
  static const berryDeep = Color(0xFFE84D6F);
  static const grape = Color(0xFF9B6DFF);
  static const mint = Color(0xFF35D0BA);
  static const tangerine = Color(0xFFFF8A3D);
  static const cream = Color(0xFFFFF8E7);
  static const ink = Color(0xFF4A3B2A);

  static const playful = <Color>[berry, sun, sky, mint, grape, tangerine, meadow];
}

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.floatingActionButton,
    this.backgroundAsset = ImgAssets.uiMeadowOpen,
    this.darkScrim = 0.08,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final String backgroundAsset;
  final double darkScrim;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: appBar == null,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            backgroundAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFF8C9), Color(0xFFE4F4FF), Color(0xFFFFE7F0)],
                ),
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(darkScrim)),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, required this.color, required this.onTap, this.size = 48, this.tooltip});
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final child = Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 5,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: size, height: size, child: Icon(icon, color: Colors.white, size: size * .56)),
      ),
    );
    return tooltip == null ? child : Tooltip(message: tooltip!, child: child);
  }
}

class BigRoundButton extends StatelessWidget {
  const BigRoundButton({super.key, required this.label, required this.icon, required this.onTap, this.color});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 30),
      label: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        backgroundColor: color ?? AppColors.skyDeep,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
    );
  }
}

class ActivityBodyPanel extends StatelessWidget {
  const ActivityBodyPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.78),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ReadablePrompt extends StatelessWidget {
  const ReadablePrompt({super.key, required this.text, this.color, this.icon, this.fontSize = 21});
  final String text;
  final Color? color;
  final IconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.skyDeep;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withOpacity(.45), width: 3),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: accent, size: fontSize + 7),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.ink, fontSize: fontSize, fontWeight: FontWeight.w900, height: 1.18),
            ),
          ),
        ],
      ),
    );
  }
}

class MascotHeader extends StatelessWidget {
  const MascotHeader({super.key, required this.title, required this.subtitle, this.asset = ImgAssets.uiPandaWave});
  final String title;
  final String subtitle;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return FrostedCard(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Hero(tag: 'mascot', child: Image.asset(asset, width: 78, height: 78, fit: BoxFit.contain)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: AppColors.ink)),
                const SizedBox(height: 3),
                Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink.withOpacity(.82))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FrostedCard extends StatelessWidget {
  const FrostedCard({super.key, required this.child, this.padding = const EdgeInsets.all(12), this.margin, this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: color ?? Colors.white.withOpacity(.90),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(.09), blurRadius: 15, offset: const Offset(0, 7))],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ImageCard extends StatelessWidget {
  const ImageCard({super.key, required this.asset, required this.label, this.onTap, this.selected = false, this.color, this.showLabel = true});
  final String asset;
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final Color? color;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.skyDeep;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? accent.withOpacity(.23) : Colors.white.withOpacity(.94),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: selected ? accent : Colors.white, width: selected ? 5 : 3),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.10), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, __, ___) => Icon(Icons.image_rounded, size: 62, color: accent))),
            if (showLabel) ...[
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.ink)),
            ],
          ],
        ),
      ),
    );
  }
}

class Dots extends StatelessWidget {
  const Dots({super.key, required this.count, required this.active, this.color = Colors.white});
  final int count;
  final int active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count,
        (i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: i < active ? color : color.withOpacity(.35)),
        ),
      ),
    );
  }
}

class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({super.key, required this.show});
  final bool show;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));

  @override
  void didUpdateWidget(covariant CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.value == 0) return const SizedBox.shrink();
          return Stack(
            children: List.generate(20, (i) {
              final x = (i * 41 % 100) / 100;
              final y = 1 - _controller.value * (0.68 + (i % 4) * .08);
              final size = 22 + (i % 3) * 8.0;
              return Positioned(
                left: MediaQuery.sizeOf(context).width * x,
                top: MediaQuery.sizeOf(context).height * y,
                child: Opacity(opacity: (1 - _controller.value).clamp(0, 1).toDouble(), child: Text(i.isEven ? '⭐' : '✨', style: TextStyle(fontSize: size))),
              );
            }),
          );
        },
      ),
    );
  }
}
