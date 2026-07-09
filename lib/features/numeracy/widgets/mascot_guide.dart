import 'package:flutter/material.dart';

import 'math_dub.dart';
import '../../../core/assets/app_assets.dart';

class MascotGuide extends StatefulWidget {
  const MascotGuide({
    required this.text,
    this.imageAsset,
    this.onSoundTap,
    this.maxWidth = 380,
    super.key,
  });

  final String text;
  final String? imageAsset;

  /// When provided, the child can tap the mascot to replay the instruction as audio.
  final VoidCallback? onSoundTap;

  /// Maximum width of the mascot + speech bubble row. Increase this to let
  /// longer instructions fit on a single line.
  final double maxWidth;

  @override
  State<MascotGuide> createState() => _MascotGuideState();
}

class _MascotGuideState extends State<MascotGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -3, end: 3).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only the image is rendered, centered, and tappable for voice
    Widget mascot = widget.imageAsset != null
        ? AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
            child: Image(
              image: AppAssets.image(widget.imageAsset!),
              key: ValueKey(widget.imageAsset),
              width: 160,
              height: 160,
              fit: BoxFit.contain,
            ),
          )
        : const SizedBox.shrink();

    if (widget.onSoundTap != null) {
      mascot = GestureDetector(
        onTap: widget.onSoundTap,
        child: mascot,
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: AnimatedBuilder(
        animation: _floatAnim,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, _floatAnim.value),
          child: child,
        ),
        child: widget.imageAsset != null
            ? ValueListenableBuilder<bool>(
                valueListenable: MathDub.isSpeaking,
                builder: (context, isSpeaking, _) {
                  if (!isSpeaking) return mascot;
                  return Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topRight,
                    children: [
                      mascot,
                      Positioned(
                        right: -24,
                        top: -12,
                        child: AppAssets.lottie(
                          'assets/images/math-func/basic/voice.json',
                          width: 48,
                          height: 48,
                        ),
                      ),
                    ],
                  );
                },
              )
            : mascot,
      ),
    );
  }
}
