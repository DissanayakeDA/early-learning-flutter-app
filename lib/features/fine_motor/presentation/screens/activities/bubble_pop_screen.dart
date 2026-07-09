import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

/// Finger Gym — "Pop the bubbles / feed the fish / pick the seeds".
/// Tap accuracy & finger isolation. No timer, no failure: the child pops
/// targets at their own pace until all are gone.
class BubblePopScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  final bool autoPlayIntro;

  const BubblePopScreen({
    super.key,
    required this.activity,
    this.next,
    this.autoPlayIntro = true,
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
    with ActivityCompletion, TickerProviderStateMixin {
  @override
  Activity get activity => widget.activity;

  @override
  Activity? get next => widget.next;

  final _rng = math.Random();

  late final List<_Bubble> _bubbles;
  late final AnimationController _drift;
  late final AnimationController _hintDemo;

  final AudioPlayer _popSoundPlayer = AudioPlayer();

  bool _demoAlreadyShown = false;
  bool _demoFinished = true;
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

    _hintDemo = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _demoFinished = true);
        }
      });
  }

  @override
  void dispose() {
    _drift.dispose();
    _hintDemo.dispose();
    _popSoundPlayer.dispose();
    super.dispose();
  }

  bool get _isDemoPlaying => _demoAlreadyShown && !_demoFinished;

  void _startHintDemoAfterIntro() {
    if (!mounted || _demoAlreadyShown || _bubbles.isEmpty) return;

    setState(() {
      _demoAlreadyShown = true;
      _demoFinished = false;
    });

    _hintDemo.forward(from: 0);
  }

  List<_Bubble> get _demoBubbles {
    final visible = _bubbles.where((b) => !b.popped).take(3).toList();
    return visible.isEmpty ? _bubbles.take(1).toList() : visible;
  }

  Offset _bubbleCenter(_Bubble b, BoxConstraints c) {
    final left = b.pos.dx * (c.maxWidth - b.size);
    final top = (b.pos.dy + 0.02 * math.sin(_drift.value * 2 * math.pi)) *
        (c.maxHeight - b.size);

    return Offset(left + (b.size / 2), top + (b.size / 2));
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
    if (b.popped || _isDemoPlaying) return;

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
      autoPlayIntro: widget.autoPlayIntro,
      onIntroComplete: _startHintDemoAfterIntro,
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
                final demoTargets = _isDemoPlaying
                    ? [
                        for (final b in _demoBubbles) _bubbleCenter(b, c),
                      ]
                    : <Offset>[];

                return Stack(
                  children: [
                    AbsorbPointer(
                      absorbing: _isDemoPlaying,
                      child: Stack(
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
                      ),
                    ),
                    if (_isDemoPlaying && demoTargets.isNotEmpty)
                      Positioned.fill(
                        child: _FingerGymDemoHintOverlay(
                          animation: _hintDemo,
                          targets: demoTargets,
                          color: AppColors.sun,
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


class _FingerGymDemoHintOverlay extends StatelessWidget {
  final Animation<double> animation;
  final List<Offset> targets;
  final Color color;

  const _FingerGymDemoHintOverlay({
    required this.animation,
    required this.targets,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          if (targets.isEmpty) return const SizedBox.shrink();

          final rawProgress = animation.value.clamp(0.0, 1.0).toDouble();
          final stepValue = rawProgress * targets.length;
          final stepIndex = stepValue
              .floor()
              .clamp(0, targets.length - 1)
              .toInt();
          final stepProgress =
              (stepValue - stepIndex).clamp(0.0, 1.0).toDouble();

          final target = targets[stepIndex];
          final start = stepIndex == 0
              ? target + const Offset(-72, -74)
              : targets[stepIndex - 1];

          final moveProgress = stepProgress < 0.55
              ? Curves.easeInOut.transform(stepProgress / 0.55)
              : 1.0;
          final tapProgress = stepProgress < 0.55
              ? 0.0
              : ((stepProgress - 0.55) / 0.45).clamp(0.0, 1.0);
          final pulse = math
              .sin(tapProgress * math.pi)
              .clamp(0.0, 1.0)
              .toDouble();
          final finger = Offset.lerp(start, target, moveProgress) ?? target;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _FingerGymDemoHintPainter(
                    target: target,
                    finger: finger,
                    progress: stepProgress,
                    pulse: pulse,
                    color: color,
                  ),
                ),
              ),
              Positioned(
                left: finger.dx - 28,
                top: finger.dy - 28 + (pulse * 5),
                child: Transform.scale(
                  scale: 1.0 - (pulse * 0.12),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.touch_app_rounded,
                      color: color,
                      size: 34,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FingerGymDemoHintPainter extends CustomPainter {
  final Offset target;
  final Offset finger;
  final double progress;
  final double pulse;
  final Color color;

  const _FingerGymDemoHintPainter({
    required this.target,
    required this.finger,
    required this.progress,
    required this.pulse,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final softGlowPaint = Paint()
      ..color = color.withOpacity(0.22)
      ..style = PaintingStyle.fill;

    final strongGlowPaint = Paint()
      ..color = color.withOpacity(0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    canvas.drawCircle(target, 34 + (pulse * 14), softGlowPaint);
    canvas.drawCircle(target, 30 + (pulse * 10), strongGlowPaint);

    if (progress < 0.55) {
      final trailPaint = Paint()
        ..color = color.withOpacity(0.55)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(finger, target, trailPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FingerGymDemoHintPainter oldDelegate) {
    return oldDelegate.target != target ||
        oldDelegate.finger != finger ||
        oldDelegate.progress != progress ||
        oldDelegate.pulse != pulse ||
        oldDelegate.color != color;
  }
}

