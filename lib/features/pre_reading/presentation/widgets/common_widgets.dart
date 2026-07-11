import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:sinhala_pre_reading_app/core/constants/assets.dart';

// class AppColors {
//   static const sky = Color(0xFF6EC6FF);
//   static const skyDeep = Color(0xFF1E9BE3);
//   static const meadow = Color(0xFF7CC243);
//   static const sun = Color(0xFFFFC83D);
//   static const sunDeep = Color(0xFFFF9E1B);
//   static const berry = Color(0xFFFF6B8B);
//   static const berryDeep = Color(0xFFE84D6F);
//   static const grape = Color(0xFF9B6DFF);
//   static const mint = Color(0xFF35D0BA);
//   static const tangerine = Color(0xFFFF8A3D);
//   static const cream = Color(0xFFFFF8E7);
//   static const ink = Color(0xFF4A3B2A);

//   static const playful = <Color>[berry, sun, sky, mint, grape, tangerine, meadow];
// }

// class GradientScaffold extends StatelessWidget {
//   const GradientScaffold({
//     super.key,
//     required this.child,
//     this.appBar,
//     this.floatingActionButton,
//     this.backgroundAsset = ImgAssets.uiMeadowOpen,
//     this.darkScrim = 0.08,
//   });

//   final Widget child;
//   final PreferredSizeWidget? appBar;
//   final Widget? floatingActionButton;
//   final String backgroundAsset;
//   final double darkScrim;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       extendBodyBehindAppBar: appBar != null,
//       appBar: appBar,
//       floatingActionButton: floatingActionButton,
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           Image(
//             image: AppAssets.image(ImgAssets.backgroundAppBackground),
//             fit: BoxFit.cover,
//             alignment: Alignment.center,
//           ),
//           SafeArea(
//             child: Padding(
//               padding: EdgeInsets.only(
//                 top: appBar == null ? 0 : appBar!.preferredSize.height,
//               ),
//               child: child,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class CircleIconButton extends StatelessWidget {
//   const CircleIconButton({super.key, required this.icon, required this.color, required this.onTap, this.size = 48, this.tooltip});
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//   final double size;
//   final String? tooltip;

//   @override
//   Widget build(BuildContext context) {
//     final child = Material(
//       color: color,
//       shape: const CircleBorder(),
//       elevation: 5,
//       shadowColor: Colors.black26,
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(width: size, height: size, child: Icon(icon, color: Colors.white, size: size * .56)),
//       ),
//     );
//     return tooltip == null ? child : Tooltip(message: tooltip!, child: child);
//   }
// }

// class BigRoundButton extends StatelessWidget {
//   const BigRoundButton({super.key, required this.label, required this.icon, required this.onTap, this.color});
//   final String label;
//   final IconData icon;
//   final FutureOr<void> Function() onTap;
//   final Color? color;

//   @override
//   Widget build(BuildContext context) {
//     return Tooltip(
//       message: label,
//       child: FilledButton(
//         onPressed: () async => onTap(),
//         style: FilledButton.styleFrom(
//           backgroundColor: color ?? AppColors.skyDeep,
//           foregroundColor: Colors.white,
//           minimumSize: const Size(68, 62),
//           padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
//         ),
//         child: Icon(icon, size: 32),
//       ),
//     );
//   }
// }

// class ActivityBodyPanel extends StatelessWidget {
//   const ActivityBodyPanel({super.key, required this.child});
//   final Widget child;

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(30),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
//         child: Container(
//           width: double.infinity,
//           padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(.78),
//             borderRadius: BorderRadius.circular(30),
//             border: Border.all(color: Colors.white, width: 3),
//             boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 18, offset: const Offset(0, 8))],
//           ),
//           child: DefaultTextStyle.merge(
//             style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800),
//             child: child,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class ReadablePrompt extends StatelessWidget {
//   const ReadablePrompt({super.key, required this.text, this.color, this.icon, this.fontSize = 21});
//   final String text;
//   final Color? color;
//   final IconData? icon;
//   final double fontSize;

//   @override
//   Widget build(BuildContext context) {
//     final accent = color ?? AppColors.skyDeep;
//     if (icon == null) return const SizedBox.shrink();
//     return Tooltip(
//       message: text,
//       child: Center(
//         child: Container(
//           width: 58,
//           height: 58,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: Colors.white.withOpacity(.96),
//             border: Border.all(color: accent.withOpacity(.45), width: 3),
//             boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 12, offset: const Offset(0, 5))],
//           ),
//           child: Icon(icon, color: accent, size: fontSize + 7),
//         ),
//       ),
//     );
//   }
// }

// class MascotHeader extends StatelessWidget {
//   const MascotHeader({super.key, required this.title, required this.subtitle, this.asset = ImgAssets.uiPandaWave});
//   final String title;
//   final String subtitle;
//   final String asset;

//   @override
//   Widget build(BuildContext context) {
//     return FrostedCard(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(14),
//       child: Row(
//         children: [
//           Hero(tag: 'mascot', child: Image(image: AppAssets.image(asset), width: 78, height: 78, fit: BoxFit.contain)),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: AppColors.ink)),
//                 const SizedBox(height: 3),
//                 Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink.withOpacity(.82))),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class FrostedCard extends StatelessWidget {
//   const FrostedCard({super.key, required this.child, this.padding = const EdgeInsets.all(12), this.margin, this.color});
//   final Widget child;
//   final EdgeInsetsGeometry padding;
//   final EdgeInsetsGeometry? margin;
//   final Color? color;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: margin,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(28),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
//           child: Container(
//             padding: padding,
//             decoration: BoxDecoration(
//               color: color ?? Colors.white.withOpacity(.90),
//               borderRadius: BorderRadius.circular(28),
//               border: Border.all(color: Colors.white, width: 3),
//               boxShadow: [BoxShadow(color: Colors.black.withOpacity(.09), blurRadius: 15, offset: const Offset(0, 7))],
//             ),
//             child: child,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class ImageCard extends StatelessWidget {
//   const ImageCard({super.key, required this.asset, required this.label, this.onTap, this.selected = false, this.color, this.showLabel = false});
//   final String asset;
//   final String label;
//   final VoidCallback? onTap;
//   final bool selected;
//   final Color? color;
//   final bool showLabel;

//   @override
//   Widget build(BuildContext context) {
//     final accent = color ?? AppColors.skyDeep;
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(28),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 220),
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: selected ? accent.withOpacity(.23) : Colors.white.withOpacity(.94),
//           borderRadius: BorderRadius.circular(28),
//           border: Border.all(color: selected ? accent : Colors.white, width: selected ? 5 : 3),
//           boxShadow: [BoxShadow(color: Colors.black.withOpacity(.10), blurRadius: 12, offset: const Offset(0, 6))],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Expanded(child: Image(image: AppAssets.image(asset), fit: BoxFit.contain, errorBuilder: (_, __, ___) => Icon(Icons.image_rounded, size: 62, color: accent))),
//             if (showLabel) ...[
//               const SizedBox(height: 6),
//               Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.ink)),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// class Dots extends StatelessWidget {
//   const Dots({super.key, required this.count, required this.active, this.color = Colors.white});
//   final int count;
//   final int active;
//   final Color color;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       mainAxisSize: MainAxisSize.min,
//       children: List.generate(
//         count,
//         (i) => Container(
//           margin: const EdgeInsets.symmetric(horizontal: 2),
//           width: 8,
//           height: 8,
//           decoration: BoxDecoration(shape: BoxShape.circle, color: i < active ? color : color.withOpacity(.35)),
//         ),
//       ),
//     );
//   }
// }

// class BlinkingSpeakerButton extends StatefulWidget {
//   const BlinkingSpeakerButton({
//     super.key,
//     required this.onTap,
//     this.color = AppColors.mint,
//     this.size = 56,
//     this.icon = Icons.volume_up_rounded,
//     this.tooltip,
//   });

//   final FutureOr<void> Function() onTap;
//   final Color color;
//   final double size;
//   final IconData icon;
//   final String? tooltip;

//   @override
//   State<BlinkingSpeakerButton> createState() => _BlinkingSpeakerButtonState();
// }

// class _BlinkingSpeakerButtonState extends State<BlinkingSpeakerButton>
//     with SingleTickerProviderStateMixin {
//   bool _busy = false;

//   late final AnimationController _controller = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 900),
//   )..repeat(reverse: true);

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _handleTap() async {
//     if (_busy) return;
//     setState(() => _busy = true);
//     try {
//       await Future.sync(widget.onTap);
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final button = AnimatedBuilder(
//       animation: _controller,
//       builder: (context, child) {
//         final glow = 0.16 + (_controller.value * 0.28);
//         final scale = 1 + (_controller.value * 0.06);
//         return Transform.scale(
//           scale: scale,
//           child: Container(
//             width: widget.size,
//             height: widget.size,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: widget.color.withOpacity(glow),
//                   blurRadius: 18 + (_controller.value * 10),
//                   spreadRadius: 2 + (_controller.value * 3),
//                 ),
//               ],
//             ),
//             child: child,
//           ),
//         );
//       },
//       child: Material(
//         color: widget.color.withOpacity(.92),
//         shape: const CircleBorder(),
//         elevation: 5,
//         shadowColor: Colors.black26,
//         child: InkWell(
//           customBorder: const CircleBorder(),
//           onTap: _busy ? null : _handleTap,
//           child: SizedBox(
//             width: widget.size,
//             height: widget.size,
//             child: Icon(widget.icon, color: Colors.white, size: widget.size * .56),
//           ),
//         ),
//       ),
//     );

//     return widget.tooltip == null ? button : Tooltip(message: widget.tooltip!, child: button);
//   }
// }

// class CelebrationOverlay extends StatefulWidget {
//   const CelebrationOverlay({super.key, required this.show, this.onNext});
//   final bool show;
//   final VoidCallback? onNext;

//   @override
//   State<CelebrationOverlay> createState() => _CelebrationOverlayState();
// }

// class _CelebrationOverlayState extends State<CelebrationOverlay> with SingleTickerProviderStateMixin {
//   late final AnimationController _controller = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 650),
//   );

//   bool _dismissed = false;

//   @override
//   void didUpdateWidget(covariant CelebrationOverlay oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.show && !oldWidget.show) {
//       _dismissed = false;
//       _controller.forward(from: 0);
//     }
//     if (!widget.show && oldWidget.show) {
//       _dismissed = false;
//       _controller.reset();
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   void _closePopup() {
//     setState(() => _dismissed = true);
//     _controller.reset();
//   }

//   void _goHome() {
//     _closePopup();
//     Navigator.of(context).popUntil((route) => route.isFirst);
//   }

//   void _goNext() {
//     final next = widget.onNext;
//     _closePopup();
//     if (next != null) {
//       next();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!widget.show || _dismissed) return const SizedBox.shrink();

//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (context, _) {
//         final progress = _controller.value.clamp(0.0, 1.0).toDouble();
//         final value = Curves.elasticOut.transform(progress);
//         final fade = progress;
//         final width = MediaQuery.sizeOf(context).width;
//         final height = MediaQuery.sizeOf(context).height;

//         return Stack(
//           children: [
//             Positioned.fill(
//               child: Container(color: Colors.black.withOpacity(.10 * fade)),
//             ),
//             ...List.generate(18, (i) {
//               final x = (i * 47 % 100) / 100;
//               final y = .12 + ((_controller.value * (i % 5 + 2) * .09) % .64);
//               final size = 18 + (i % 3) * 8.0;
//               return Positioned(
//                 left: width * x,
//                 top: height * y,
//                 child: Opacity(
//                   opacity: (1 - _controller.value).clamp(0.0, .75).toDouble(),
//                   child: Transform.rotate(
//                     angle: _controller.value * 1.2,
//                     child: Text(i.isEven ? '🎉' : '✨', style: TextStyle(fontSize: size)),
//                   ),
//                 ),
//               );
//             }),
//             Center(
//               child: Opacity(
//                 opacity: fade,
//                 child: Transform.scale(
//                   scale: .76 + (value * .24),
//                   child: Container(
//                     width: width < 430 ? width * .78 : 330,
//                     padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(.97),
//                       borderRadius: BorderRadius.circular(34),
//                       border: Border.all(color: Colors.white, width: 4),
//                       boxShadow: [
//                         BoxShadow(color: Colors.black.withOpacity(.16), blurRadius: 28, offset: const Offset(0, 12)),
//                       ],
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Image(image: AppAssets.image(ImgAssets.animalsPanda), height: 86, fit: BoxFit.contain),
//                         const SizedBox(height: 6),
//                         const Text(
//                           'ඔයා කළා!',
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             fontSize: 31,
//                             fontWeight: FontWeight.w900,
//                             color: AppColors.ink,
//                             height: 1.05,
//                             decoration: TextDecoration.underline,
//                             decorationThickness: 2,
//                           ),
//                         ),
//                         const SizedBox(height: 14),
//                         const Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text('⭐', style: TextStyle(fontSize: 48)),
//                             SizedBox(width: 4),
//                             Text('⭐', style: TextStyle(fontSize: 48)),
//                             SizedBox(width: 4),
//                             Text('⭐', style: TextStyle(fontSize: 48)),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             _CelebrationRoundButton(icon: Icons.home_rounded, color: AppColors.skyDeep, onTap: _goHome),
//                             const SizedBox(width: 26),
//                             _CelebrationRoundButton(icon: Icons.arrow_forward_rounded, color: AppColors.meadow, onTap: widget.onNext == null ? _closePopup : _goNext),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class _CelebrationRoundButton extends StatelessWidget {
//   const _CelebrationRoundButton({required this.icon, required this.color, required this.onTap});
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: color,
//       shape: const CircleBorder(),
//       elevation: 5,
//       shadowColor: Colors.black26,
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(
//           width: 58,
//           height: 58,
//           child: Icon(icon, color: Colors.white, size: 34),
//         ),
//       ),
//     );
//   }
// }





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
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: AppAssets.image(ImgAssets.backgroundAppBackground),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: appBar == null ? 0 : appBar!.preferredSize.height,
              ),
              child: child,
            ),
          ),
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
  final FutureOr<void> Function() onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: FilledButton(
        onPressed: () async => onTap(),
        style: FilledButton.styleFrom(
          backgroundColor: color ?? AppColors.skyDeep,
          foregroundColor: Colors.white,
          minimumSize: const Size(68, 62),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
        child: Icon(icon, size: 32),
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
    if (icon == null) return const SizedBox.shrink();
    return Tooltip(
      message: text,
      child: Center(
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(.96),
            border: Border.all(color: accent.withOpacity(.45), width: 3),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 12, offset: const Offset(0, 5))],
          ),
          child: Icon(icon, color: accent, size: fontSize + 7),
        ),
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
          Hero(tag: 'mascot', child: Image(image: AppAssets.image(asset), width: 78, height: 78, fit: BoxFit.contain)),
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
  const ImageCard({super.key, required this.asset, required this.label, this.onTap, this.selected = false, this.color, this.showLabel = false});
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
            Expanded(child: Image(image: AppAssets.image(asset), fit: BoxFit.contain, errorBuilder: (_, __, ___) => Icon(Icons.image_rounded, size: 62, color: accent))),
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

class BlinkingSpeakerButton extends StatefulWidget {
  const BlinkingSpeakerButton({
    super.key,
    required this.onTap,
    this.color = AppColors.mint,
    this.size = 56,
    this.icon = Icons.volume_up_rounded,
    this.tooltip,
  });

  final FutureOr<void> Function() onTap;
  final Color color;
  final double size;
  final IconData icon;
  final String? tooltip;

  @override
  State<BlinkingSpeakerButton> createState() => _BlinkingSpeakerButtonState();
}

class _BlinkingSpeakerButtonState extends State<BlinkingSpeakerButton>
    with SingleTickerProviderStateMixin {
  bool _busy = false;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await Future.sync(widget.onTap);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow = 0.16 + (_controller.value * 0.28);
        final scale = 1 + (_controller.value * 0.06);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(glow),
                  blurRadius: 18 + (_controller.value * 10),
                  spreadRadius: 2 + (_controller.value * 3),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Material(
        color: widget.color.withOpacity(.92),
        shape: const CircleBorder(),
        elevation: 5,
        shadowColor: Colors.black26,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _busy ? null : _handleTap,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Icon(widget.icon, color: Colors.white, size: widget.size * .56),
          ),
        ),
      ),
    );

    return widget.tooltip == null ? button : Tooltip(message: widget.tooltip!, child: button);
  }
}

class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({super.key, required this.show, this.onNext});
  final bool show;
  final VoidCallback? onNext;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  bool _dismissed = false;

  @override
  void didUpdateWidget(covariant CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) {
      _dismissed = false;
      _controller.forward(from: 0);
    }
    if (!widget.show && oldWidget.show) {
      _dismissed = false;
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _closePopup() {
    setState(() => _dismissed = true);
    _controller.reset();
  }

  void _goHome() {
    _closePopup();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _goNext() {
    final next = widget.onNext;
    _closePopup();
    if (next != null) {
      next();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.show || _dismissed) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = _controller.value.clamp(0.0, 1.0).toDouble();
        final value = Curves.elasticOut.transform(progress);
        final fade = progress;
        final width = MediaQuery.sizeOf(context).width;
        final height = MediaQuery.sizeOf(context).height;

        return Stack(
          children: [
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(.10 * fade)),
            ),
            ...List.generate(18, (i) {
              final x = (i * 47 % 100) / 100;
              final y = .12 + ((_controller.value * (i % 5 + 2) * .09) % .64);
              final size = 18 + (i % 3) * 8.0;
              return Positioned(
                left: width * x,
                top: height * y,
                child: Opacity(
                  opacity: (1 - _controller.value).clamp(0.0, .75).toDouble(),
                  child: Transform.rotate(
                    angle: _controller.value * 1.2,
                    child: Text(i.isEven ? '🎉' : '✨', style: TextStyle(fontSize: size)),
                  ),
                ),
              );
            }),
            Center(
              child: Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: .76 + (value * .24),
                  child: Container(
                    width: width < 430 ? width * .78 : 330,
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.97),
                      borderRadius: BorderRadius.circular(34),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(.16), blurRadius: 28, offset: const Offset(0, 12)),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image(image: AppAssets.image(ImgAssets.animalsPanda), height: 86, fit: BoxFit.contain),
                        const SizedBox(height: 6),
                        const Text(
                          'ඔයා කළා!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 31,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                            height: 1.05,
                            decoration: TextDecoration.underline,
                            decorationThickness: 2,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('⭐', style: TextStyle(fontSize: 48)),
                            SizedBox(width: 4),
                            Text('⭐', style: TextStyle(fontSize: 48)),
                            SizedBox(width: 4),
                            Text('⭐', style: TextStyle(fontSize: 48)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _CelebrationRoundButton(icon: Icons.home_rounded, color: AppColors.skyDeep, onTap: _goHome),
                            const SizedBox(width: 26),
                            _CelebrationRoundButton(icon: Icons.arrow_forward_rounded, color: AppColors.meadow, onTap: widget.onNext == null ? _closePopup : _goNext),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CelebrationRoundButton extends StatelessWidget {
  const _CelebrationRoundButton({required this.icon, required this.color, required this.onTap});
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 5,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 58,
          height: 58,
          child: Icon(icon, color: Colors.white, size: 34),
        ),
      ),
    );
  }
}
