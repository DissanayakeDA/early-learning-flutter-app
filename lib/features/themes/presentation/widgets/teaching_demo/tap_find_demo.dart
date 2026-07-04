import 'package:flutter/material.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../models/theme_activity.dart';
import 'demo_choreography.dart';

/// Auto-plays one round of a "tap the right thing" game: a pulsing
/// highlight appears on a generic target, an animated fingertip taps it,
/// narrated by the activity's voicePrompt, then hands off to the real game.
///
/// Used for activities whose core gesture is "find/tap the correct item"
/// (hidden-object search, sky-item picking, sequenced taps, sorting-by-tap,
/// counting, multiple-choice selection) — the demo teaches the tapping
/// gesture generically rather than reproducing each game's specific art.
class TapFindDemo extends DemoChoreography {
  const TapFindDemo();

  @override
  Widget build(BuildContext context, ThemeActivity activity, VoidCallback onDone) {
    return _TapFindDemoView(activity: activity, onDone: onDone);
  }
}

class _TapFindDemoView extends StatefulWidget {
  final ThemeActivity activity;
  final VoidCallback onDone;

  const _TapFindDemoView({required this.activity, required this.onDone});

  @override
  State<_TapFindDemoView> createState() => _TapFindDemoViewState();
}

class _TapFindDemoViewState extends State<_TapFindDemoView>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _tapController;
  late final Animation<double> _pulseAnim;
  late final Animation<double> _tapAnim;

  @override
  void initState() {
    super.initState();

    ThemeSounds.play(
      'audio/themes/${widget.activity.id}_prompt.mp3',
      text: widget.activity.voicePrompt,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.2)
        .animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _tapAnim = CurvedAnimation(parent: _tapController, curve: Curves.easeInOut);

    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _tapController.forward();
    });

    _tapController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) widget.onDone();
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _tapController.dispose();
    ThemeSounds.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final targetCenter = Offset(width * 0.5, height * 0.5);
            const targetSize = 100.0;

            return Stack(
              children: [
                Positioned(
                  top: 24,
                  left: 16,
                  right: 16,
                  child: Text(
                    widget.activity.voicePrompt,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (width > 600) ? 22 : 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[900],
                    ),
                  ),
                ),
                Positioned(
                  left: targetCenter.dx - targetSize / 2,
                  top: targetCenter.dy - targetSize / 2,
                  child: AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (context, child) => Transform.scale(
                      scale: _pulseAnim.value,
                      child: child,
                    ),
                    child: Container(
                      width: targetSize,
                      height: targetSize,
                      decoration: BoxDecoration(
                        color: Colors.amber[200],
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.amber[700]!, width: 4),
                      ),
                      alignment: Alignment.center,
                      child: const Text('✨', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _tapAnim,
                  builder: (context, child) {
                    final start = Offset(targetCenter.dx + 90, targetCenter.dy + 140);
                    final pos = Offset.lerp(start, targetCenter, _tapAnim.value)!;
                    final scale = _tapAnim.value > 0.85 ? 0.8 : 1.0;
                    return Positioned(
                      left: pos.dx - 20,
                      top: pos.dy - 20,
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                  child: const Text('👆', style: TextStyle(fontSize: 40)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
