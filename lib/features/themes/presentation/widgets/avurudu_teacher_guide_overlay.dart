import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

enum AvuruduGuideAction { tap, drag }

enum TeacherGuideType { pointer, crayon, wand, magnifyingGlass, ear, hand }

class AvuruduTeacherGuideConfig {
  static bool showLegacySpeechBubble = false;
  static bool showActivityNames = true;
  static bool showActivityText = false;
}

/// Absorbs all touches beneath it while [locked] is true, with a subtle dim
/// and a small pulsing speaker badge, so kids can't act on a step before its
/// intro narration has finished playing.
class AvuruduNarrationLock extends StatefulWidget {
  final bool locked;

  const AvuruduNarrationLock({super.key, required this.locked});

  @override
  State<AvuruduNarrationLock> createState() => _AvuruduNarrationLockState();
}

class _AvuruduNarrationLockState extends State<AvuruduNarrationLock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }


  // Note: this widget does not position itself — wrap call sites with
  // `Positioned.fill(child: AvuruduNarrationLock(...))` inside the game's Stack.
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.locked,
      child: AnimatedOpacity(
        opacity: widget.locked ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: AbsorbPointer(
          absorbing: widget.locked,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(color: Colors.black.withValues(alpha: 0.04)),
              ),
              Positioned(
                top: 70,
                left: 0,
                right: 0,
                child: Center(
                  child: ScaleTransition(
                    scale: Tween(begin: 0.85, end: 1.05).animate(
                      CurvedAnimation(
                          parent: _pulseCtrl, curve: Curves.easeInOut),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showAvuruduTeacherGuide(
  BuildContext context, {
  AvuruduGuideAction action = AvuruduGuideAction.tap,
  TeacherGuideType guideType = TeacherGuideType.pointer,
  Alignment start = const Alignment(0.0, 0.15),
  Alignment end = const Alignment(0.0, 0.15),
  List<Alignment> targets = const [],
  String? demoEmoji,
  Duration duration = const Duration(milliseconds: 4200),
  VoidCallback? onDismissed,
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => AvuruduTeacherGuideOverlay(
      action: action,
      guideType: guideType,
      start: start,
      end: end,
      targets: targets,
      demoEmoji: demoEmoji,
      duration: duration,
      onDismissed: () {
        entry.remove();
        onDismissed?.call();
      },
    ),
  );

  overlay.insert(entry);
}

class AvuruduTeacherGuideOverlay extends StatefulWidget {
  final AvuruduGuideAction action;
  final TeacherGuideType guideType;
  final Alignment start;
  final Alignment end;
  final List<Alignment> targets;
  final String? demoEmoji;
  final Duration duration;
  final VoidCallback? onDismissed;

  const AvuruduTeacherGuideOverlay({
    super.key,
    this.action = AvuruduGuideAction.tap,
    this.guideType = TeacherGuideType.pointer,
    this.start = const Alignment(0.0, 0.15),
    this.end = const Alignment(0.0, 0.15),
    this.targets = const [],
    this.demoEmoji,
    this.duration = const Duration(milliseconds: 4200),
    this.onDismissed,
  });

  @override
  State<AvuruduTeacherGuideOverlay> createState() =>
      _AvuruduTeacherGuideOverlayState();
}

class _AvuruduTeacherGuideOverlayState extends State<AvuruduTeacherGuideOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _motionCtrl;
  late final AnimationController _entryCtrl;
  late final Animation<Alignment> _position;
  late final Animation<double> _scale;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 180),
    )..forward();
    _motionCtrl = AnimationController(
      vsync: this,
      duration: widget.action == AvuruduGuideAction.drag
          ? const Duration(milliseconds: 1250)
          : const Duration(milliseconds: 980),
    )..repeat(reverse: widget.action == AvuruduGuideAction.drag);

    _position = AlignmentTween(begin: widget.start, end: widget.end).animate(
      CurvedAnimation(parent: _motionCtrl, curve: Curves.easeInOutCubic),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.82), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 0.82, end: 1.0), weight: 55),
    ]).animate(CurvedAnimation(parent: _motionCtrl, curve: Curves.easeInOut));

    Future.delayed(widget.duration, _hide);
  }

  Future<void> _hide() async {
    if (!mounted || !_visible) return;
    setState(() => _visible = false);
    await _entryCtrl.reverse();
    widget.onDismissed?.call();
  }

  @override
  void dispose() {
    _motionCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  Widget _buildGuideIcon() {
    Widget inner;
    switch (widget.guideType) {
      case TeacherGuideType.crayon:
        inner = const Text('🖍️', style: TextStyle(fontSize: 38));
        break;
      case TeacherGuideType.wand:
        inner = const Text('🪄', style: TextStyle(fontSize: 38));
        break;
      case TeacherGuideType.magnifyingGlass:
        inner = const Text('🔍', style: TextStyle(fontSize: 38));
        break;
      case TeacherGuideType.ear:
        inner = const Text('🎵', style: TextStyle(fontSize: 38));
        break;
      case TeacherGuideType.hand:
        inner = const Text('✋', style: TextStyle(fontSize: 38));
        break;
      case TeacherGuideType.pointer:
        inner = const Icon(
          CupertinoIcons.hand_point_right_fill,
          color: Color(0xFFFFB703),
          size: 38,
        );
    }
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFC107), width: 3.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: inner),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible && _entryCtrl.isDismissed) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: FadeTransition(
        opacity: _entryCtrl,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _hide,
          onPanStart: (_) => _hide(),
          child: Container(
            color: Colors.black.withValues(alpha: 0.10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;

                // Convert Alignment to screen offsets for the path painter
                final startOffset = Offset(
                  (widget.start.x + 1) / 2 * w,
                  (widget.start.y + 1) / 2 * h,
                );
                final endOffset = Offset(
                  (widget.end.x + 1) / 2 * w,
                  (widget.end.y + 1) / 2 * h,
                );

                return Stack(
                  children: [
                    // Finger Gym-style path painter for drag guides
                    if (widget.action == AvuruduGuideAction.drag)
                      AnimatedBuilder(
                        animation: _motionCtrl,
                        builder: (context, _) {
                          final progress = Curves.easeInOutCubic
                              .transform(_motionCtrl.value.clamp(0.0, 1.0));
                          return Positioned.fill(
                            child: CustomPaint(
                              painter: _GuidePathPainter(
                                start: startOffset,
                                end: endOffset,
                                progress: progress,
                              ),
                            ),
                          );
                        },
                      ),
                    for (final target in _targetAlignments)
                      Align(
                        alignment: target,
                        child: _TargetBlink(action: widget.action),
                      ),
                    AnimatedBuilder(
                      animation: _motionCtrl,
                      builder: (context, child) {
                        return Align(
                          alignment: _position.value,
                          child: Transform.scale(
                            scale: widget.action == AvuruduGuideAction.tap
                                ? _scale.value
                                : 1.0,
                            child: child,
                          ),
                        );
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          if (widget.action == AvuruduGuideAction.tap)
                            const _TapPulse(),
                          if (widget.demoEmoji != null)
                            Positioned(
                              top: -54,
                              child: Transform.rotate(
                                angle: widget.action == AvuruduGuideAction.drag
                                    ? -0.35
                                    : 0,
                                child: Text(
                                  widget.demoEmoji!,
                                  style: const TextStyle(
                                    fontSize: 48,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          _buildGuideIcon(),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Alignment> get _targetAlignments {
    if (widget.targets.isNotEmpty) return widget.targets;
    if (widget.action == AvuruduGuideAction.drag) {
      return [widget.start, widget.end];
    }
    return [widget.start];
  }
}

class _GuidePathPainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final double progress;

  const _GuidePathPainter({
    required this.start,
    required this.end,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final finger = Offset.lerp(start, end, progress)!;
    final pulse = progress < 0.5 ? progress * 2 : (1 - progress) * 2;

    // Glow circles at the start and end
    final startGlowPaint = Paint()
      ..color = const Color(0xFFFFC107).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final endGlowPaint = Paint()
      ..color = const Color(0xFFFFC107).withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(start, 34 + (pulse * 8), startGlowPaint);
    canvas.drawCircle(end, 38 + (pulse * 10), endGlowPaint);

    // Thick outer amber path line and thin white inner path line are commented out to remove the yellow line underneath the hand animation as requested.
    /*
    final amberPaint = Paint()
      ..color = const Color(0xFFFFC107).withValues(alpha: 0.92)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, finger, amberPaint);

    final whitePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, finger, whitePaint);

    if (progress > 0.08) {
      final angle = (end - start).direction;
      const arrowLen = 14.0;
      final p1 = finger + Offset(math.cos(angle + math.pi - 0.45), math.sin(angle + math.pi - 0.45)) * arrowLen;
      final p2 = finger + Offset(math.cos(angle + math.pi + 0.45), math.sin(angle + math.pi + 0.45)) * arrowLen;
      final arrowPaint = Paint()
        ..color = const Color(0xFFFFC107).withValues(alpha: 0.95)
        ..style = PaintingStyle.fill;
      final arrowPath = Path()
        ..moveTo(finger.dx, finger.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    }
    */
  }

  @override
  bool shouldRepaint(covariant _GuidePathPainter old) =>
      old.progress != progress || old.start != start || old.end != end;
}

class _TargetBlink extends StatelessWidget {

  final AvuruduGuideAction action;

  const _TargetBlink({required this.action});

  @override
  Widget build(BuildContext context) {
    final size = action == AvuruduGuideAction.drag ? 64.0 : 54.0;
    return Stack(
      alignment: Alignment.center,
      children: [
        const _TapPulse(size: 54, spread: 34),
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.22),
            border: Border.all(
              color: const Color(0xFFFFC107),
              width: 3,
            ),
          ),
        ),
      ],
    );
  }
}

/// A small, always-on pulsing ring used to highlight the single next unfound
/// target in a scene (e.g. the koha bird, then each flower) after the
/// one-time [AvuruduTeacherGuideOverlay] has dismissed. Place it directly
/// inside/around the target widget; it never intercepts taps.
class AvuruduNextTargetHint extends StatelessWidget {
  final double size;

  const AvuruduNextTargetHint({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: [
          _TapPulse(size: size, spread: 30),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.18),
              border: Border.all(
                color: const Color(0xFFFFC107),
                width: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TapPulse extends StatefulWidget {
  final double size;
  final double spread;

  const _TapPulse({
    this.size = 82,
    this.spread = 42,
  });

  @override
  State<_TapPulse> createState() => _TapPulseState();
}

class _TapPulseState extends State<_TapPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_ctrl.value);
        return Container(
          width: widget.size + widget.spread * t,
          height: widget.size + widget.spread * t,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 1 - t),
              width: 3,
            ),
          ),
        );
      },
    );
  }
}
