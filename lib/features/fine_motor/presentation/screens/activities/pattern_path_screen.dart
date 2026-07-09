import 'package:flutter/material.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/audio/sfx_player.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

/// Pattern Path (spec 4.6). The child completes a repeating colour pattern
/// (AB, ABC, AABB) by dragging beads into the empty slots — rhythm & spacing
/// practice that underpins later handwriting.
class PatternPathScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  final bool autoPlayIntro;
  const PatternPathScreen({
    super.key,
    required this.activity,
    this.next,
    this.autoPlayIntro = true,
  });

  @override
  State<PatternPathScreen> createState() => _PatternPathScreenState();
}

class _PatternPathScreenState extends State<PatternPathScreen>
    with SingleTickerProviderStateMixin, ActivityCompletion {
  @override
  Activity get activity => widget.activity;
  @override
  Activity? get next => widget.next;

  // The full target sequence of colour indices, e.g. AB -> [0,1,0,1,0,1].
  late final List<int> _target;
  // Slots: filled colour index, or null if empty & awaiting the child.
  late final List<int?> _slots;
  late final List<Color> _palette;
  late final List<GlobalKey> _slotKeys;
  late final List<GlobalKey> _beadKeys;

  final GlobalKey _demoAreaKey = GlobalKey();
  late final AnimationController _demoController;

  bool _hintDemoReady = false;
  bool _demoFinished = true;
  int _demoStepIndex = 0;
  _DemoPath? _demoPath;

  bool get _isDemoPlaying => _hintDemoReady && !_demoFinished;

  List<int> get _demoSlotIndexes => [
        for (var i = 0; i < _slots.length; i++)
          if (_slots[i] == null) i,
      ];

  @override
  void initState() {
    super.initState();
    final pattern = (widget.activity.config['pattern'] as String?) ?? 'AB';
    _palette = AppColors.playful.take((widget.activity.config['colors'] as int?) ?? 2).toList();

    final unit = switch (pattern) {
      'ABC' => [0, 1, 2],
      'AABB' => [0, 0, 1, 1],
      'ABAB' => [0, 1, 0, 1],
      'ABBA' => [0, 1, 1, 0],
      'AAB' => [0, 0, 1],
      _ => [0, 1],
    };
    _target = [for (var r = 0; r < 3; r++) ...unit];
    // Show the first unit as a worked example, leave the rest empty.
    _slots = List<int?>.generate(
      _target.length,
      (i) => i < unit.length ? _target[i] : null,
    );

    _slotKeys = List<GlobalKey>.generate(_target.length, (_) => GlobalKey());
    _beadKeys = List<GlobalKey>.generate(_palette.length, (_) => GlobalKey());
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _demoController.dispose();
    super.dispose();
  }

  bool get _complete => !_slots.contains(null);

  void _startHintDemoAfterIntro() {
    if (_hintDemoReady || !mounted) return;

    setState(() {
      _hintDemoReady = true;
      _demoFinished = false;
      _demoStepIndex = 0;
      _demoPath = null;
    });

    _playNextDemoStep();
  }

  void _playNextDemoStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _demoFinished) return;

      final demoSlots = _demoSlotIndexes;
      if (_demoStepIndex >= demoSlots.length) {
        setState(() {
          _demoFinished = true;
          _demoPath = null;
        });
        return;
      }

      final path = _demoPathForSlot(demoSlots[_demoStepIndex]);
      if (path == null) {
        setState(() => _demoStepIndex++);
        _playNextDemoStep();
        return;
      }

      setState(() => _demoPath = path);
      _demoController.forward(from: 0).whenComplete(() {
        if (!mounted || _demoFinished) return;
        setState(() => _demoStepIndex++);
        _playNextDemoStep();
      });
    });
  }

  _DemoPath? _demoPathForSlot(int demoSlot) {
    if (demoSlot < 0 || demoSlot >= _target.length) return null;

    final demoColor = _target[demoSlot];
    if (demoColor < 0 || demoColor >= _beadKeys.length) return null;

    final start = _centerOf(_beadKeys[demoColor]);
    final end = _centerOf(_slotKeys[demoSlot]);

    if (start == null || end == null) return null;
    return _DemoPath(start: start, end: end);
  }

  Offset? _centerOf(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    final areaObject = _demoAreaKey.currentContext?.findRenderObject();

    if (renderObject is! RenderBox || areaObject is! RenderBox) return null;
    if (!renderObject.hasSize || !areaObject.hasSize) return null;

    final globalCenter = renderObject.localToGlobal(
      renderObject.size.center(Offset.zero),
    );
    return areaObject.globalToLocal(globalCenter);
  }

  void _drop(int slot, int colorIndex) {
    if (_isDemoPlaying) return;

    if (_target[slot] == colorIndex) {
      setState(() => _slots[slot] = colorIndex);
      AudioService.instance.say('හරි!');
      if (_complete) {
        Future.delayed(const Duration(milliseconds: 300),
            () => finishActivity(stars: 3, accuracy: 1.0));
      }
    } else {
      SfxPlayer.playOnce('audio/wrong.mp3');
      AudioService.instance.say(Str.trySlowly); // gentle, no penalty
    }
  }

  Widget _bead(Color c, {double size = 50}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [Colors.white.withOpacity(0.7), c],
            center: const Alignment(-0.4, -0.4),
            radius: 0.9,
          ),
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      autoPlayIntro: widget.autoPlayIntro,
      onHint: () => AudioService.instance.say(Str.promptRepeatPattern),
      onIntroComplete: _startHintDemoAfterIntro,
      body: Stack(
        key: _demoAreaKey,
        children: [
          AbsorbPointer(
            absorbing: _isDemoPlaying,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // The pattern string with empty slots as drag targets.
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _slots.length; i++)
                        _slots[i] != null
                            ? _bead(_palette[_slots[i]!])
                            : DragTarget<int>(
                                onAcceptWithDetails: (d) => _drop(i, d.data),
                                builder: (_, cand, __) => Container(
                                  key: _slotKeys[i],
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: cand.isNotEmpty
                                        ? AppColors.sun.withOpacity(0.4)
                                        : Colors.black12,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.inkSoft,
                                      width: 2,
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  child: const Icon(Icons.add, color: AppColors.inkSoft),
                                ),
                              ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                // The bead tray to drag from.
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.grape.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Wrap(
                    spacing: 16,
                    children: [
                      for (var i = 0; i < _palette.length; i++)
                        KeyedSubtree(
                          key: _beadKeys[i],
                          child: Draggable<int>(
                            data: i,
                            feedback: _bead(_palette[i], size: 60),
                            childWhenDragging: Opacity(opacity: 0.4, child: _bead(_palette[i])),
                            child: _bead(_palette[i]),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isDemoPlaying && _demoPath != null)
            Positioned.fill(
              child: _DemoHintOverlay(
                animation: _demoController,
                start: _demoPath!.start,
                end: _demoPath!.end,
                color: AppColors.sun,
              ),
            ),
        ],
      ),
    );
  }
}

class _DemoPath {
  final Offset start;
  final Offset end;

  const _DemoPath({required this.start, required this.end});
}

class _DemoHintOverlay extends StatelessWidget {
  final Animation<double> animation;
  final Offset start;
  final Offset end;
  final Color color;

  const _DemoHintOverlay({
    required this.animation,
    required this.start,
    required this.end,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final progress = Curves.easeInOut.transform(
            animation.value.clamp(0.0, 1.0).toDouble(),
          );
          final finger = Offset.lerp(start, end, progress) ?? end;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DemoHintPainter(
                    start: start,
                    end: end,
                    finger: finger,
                    progress: progress,
                    color: color,
                  ),
                ),
              ),
              Positioned(
                left: finger.dx - 28,
                top: finger.dy - 28,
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
            ],
          );
        },
      ),
    );
  }
}

class _DemoHintPainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final Offset finger;
  final double progress;
  final Color color;

  const _DemoHintPainter({
    required this.start,
    required this.end,
    required this.finger,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = progress < 0.5 ? progress * 2 : (1 - progress) * 2;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    final strongGlowPaint = Paint()
      ..color = color.withOpacity(0.42)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(start, 34 + (pulse * 8), glowPaint);
    canvas.drawCircle(end, 38 + (pulse * 10), strongGlowPaint);

    final pathPaint = Paint()
      ..color = color.withOpacity(0.95)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, finger, pathPaint);

    final whitePaint = Paint()
      ..color = Colors.white.withOpacity(0.88)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, finger, whitePaint);
  }

  @override
  bool shouldRepaint(covariant _DemoHintPainter oldDelegate) {
    return oldDelegate.start != start ||
        oldDelegate.end != end ||
        oldDelegate.finger != finger ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}


