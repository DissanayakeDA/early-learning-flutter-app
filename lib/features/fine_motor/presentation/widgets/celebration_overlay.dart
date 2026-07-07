import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/app_strings_si.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../../../core/assets/app_assets.dart';
import 'blinking_button.dart';

/// Full-screen celebration shown when a child finishes an activity.
/// Positive reinforcement only — stars, confetti, mascot praise (spec 4.7, 11).
class CelebrationOverlay extends StatefulWidget {
  final int stars; // 1..3
  final VoidCallback onNext; // try another / next activity
  final VoidCallback onHome; // back to menu
  final bool hasNext;

  const CelebrationOverlay({
    super.key,
    required this.stars,
    required this.onNext,
    required this.onHome,
    this.hasNext = true,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 2));
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  @override
  void initState() {
    super.initState();
    _confetti.play();
    _pop.forward();
    AudioService.instance.say(widget.stars >= 2 ? Str.wellDone : Str.goodEffort);
  }

  @override
  void dispose() {
    _confetti.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(color: Colors.black.withOpacity(0.45)),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirection: math.pi / 2,
            emissionFrequency: 0.05,
            numberOfParticles: 18,
            maxBlastForce: 22,
            minBlastForce: 8,
            gravity: 0.25,
            colors: AppColors.playful,
          ),
        ),
        ScaleTransition(
          scale: CurvedAnimation(parent: _pop, curve: Curves.elasticOut),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image(image: AppAssets.image(Assets.pandaWave), height: 120),
                const SizedBox(height: 8),
                Text(
                  (widget.stars >= 2 ? Str.youDidIt : Str.goodEffort).l10n,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final earned = i < widget.stars;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: earned ? 1 : 0.35),
                        duration: Duration(milliseconds: 400 + i * 200),
                        curve: Curves.easeOutBack,
                        builder: (_, v, __) => Opacity(
                          opacity: earned ? 1 : 0.4,
                          child: Transform.scale(
                            scale: 0.6 + 0.6 * v,
                            child: Image(image: AppAssets.image(Assets.star), height: 64),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoundIconButton(
                      icon: Icons.home_rounded,
                      color: AppColors.sky,
                      onTap: widget.onHome,
                    ),
                    const SizedBox(width: 24),
                    if (widget.hasNext)
                      _RoundIconButton(
                        icon: Icons.arrow_forward_rounded,
                        color: AppColors.achieved,
                        big: true,
                        onTap: widget.onNext,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool big;
  const _RoundIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.big = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = big ? 84.0 : 68.0;
    return BlinkingButton(
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: Colors.white, size: big ? 44 : 36),
          ),
        ),
      ),
    );
  }
}
