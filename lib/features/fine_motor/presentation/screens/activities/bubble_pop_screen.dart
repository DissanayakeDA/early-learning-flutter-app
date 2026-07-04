import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';
import '../../../../../core/assets/app_assets.dart';

/// Finger Gym — "Pop the bubbles / feed the fish / pick the seeds".
/// Tap accuracy & finger isolation. No timer, no failure: the child pops
/// targets at their own pace until all are gone.
class BubblePopScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;

  const BubblePopScreen({
    super.key,
    required this.activity,
    this.next,
  });

  @override
  State<BubblePopScreen> createState() => _BubblePopScreenState();
}

class _Bubble {
  Offset pos;
  final double size;
  final Color color;
  final String sprite;
  bool popped = false;

  _Bubble(
    this.pos,
    this.size,
    this.color,
    this.sprite,
  );
}

class _BubblePopScreenState extends State<BubblePopScreen>
    with ActivityCompletion, SingleTickerProviderStateMixin {
  @override
  Activity get activity => widget.activity;

  @override
  Activity? get next => widget.next;

  final _rng = math.Random();

  late final List<_Bubble> _bubbles;
  late final AnimationController _drift;

  final AudioPlayer _popSoundPlayer = AudioPlayer();

  int _popped = 0;

  static const _sprites = [
    Assets.bee,
    Assets.butterfly,
    Assets.flower,
    Assets.star,
    Assets.fish,
    Assets.crab,
  ];

  @override
  void initState() {
    super.initState();

    final count = (widget.activity.config['count'] as int?) ?? 8;
    final minSize =
        (widget.activity.config['minSize'] as num?)?.toDouble() ?? 64.0;

    _bubbles = List.generate(count, (i) {
      return _Bubble(
        Offset(
          0.12 + _rng.nextDouble() * 0.76,
          0.12 + _rng.nextDouble() * 0.76,
        ),
        minSize + _rng.nextDouble() * 24,
        AppColors.playful[i % AppColors.playful.length],
        _sprites[i % _sprites.length],
      );
    });

    final speed = (widget.activity.config['speed'] as num?)?.toDouble() ?? 0.6;

    _drift = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: (4200 / speed).round(),
      ),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _drift.dispose();
    _popSoundPlayer.dispose();
    super.dispose();
  }

  Future<void> _playPopSound() async {
  try {
    await _popSoundPlayer.stop();
    await _popSoundPlayer.play(
      AppAssets.audioSource('audio/pop.wav'),
      volume: 1.0,
    );
  } catch (e) {
    debugPrint('Pop sound error: $e');
  }
}

  void _pop(_Bubble b) {
    if (b.popped) return;

    _playPopSound();

    setState(() {
      b.popped = true;
      _popped++;
    });

    // AudioService.instance.say('හරි!');

    if (_popped >= _bubbles.length) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;

        finishActivity(
          stars: 3,
          accuracy: 1.0,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow1,
      body: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: Colors.white,
            width: 4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, c) {
            return AnimatedBuilder(
              animation: _drift,
              builder: (context, _) {
                return Stack(
                  children: [
                    for (final b in _bubbles)
                      if (!b.popped)
                        Positioned(
                          left: b.pos.dx * (c.maxWidth - b.size),
                          top: (b.pos.dy +
                                  0.02 *
                                      math.sin(
                                        _drift.value * 2 * math.pi,
                                      )) *
                              (c.maxHeight - b.size),
                          width: b.size,
                          height: b.size,
                          child: GestureDetector(
                            onTap: () => _pop(b),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: b.color.withOpacity(0.35),
                                border: Border.all(
                                  color: b.color,
                                  width: 3,
                                ),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Image(image: AppAssets.image(b.sprite)),
                            ),
                          ),
                        ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}



