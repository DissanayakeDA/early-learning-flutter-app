import 'package:flutter/material.dart';

enum AvuruduGuideAction { tap, drag }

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
  final Alignment start;
  final Alignment end;
  final List<Alignment> targets;
  final String? demoEmoji;
  final Duration duration;
  final VoidCallback? onDismissed;

  const AvuruduTeacherGuideOverlay({
    super.key,
    this.action = AvuruduGuideAction.tap,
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
            child: Stack(
              children: [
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
                      if (widget.action == AvuruduGuideAction.drag)
                        const Positioned(
                          top: -84,
                          child: Icon(
                            Icons.keyboard_double_arrow_up_rounded,
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                      Container(
                        width: 74,
                        height: 74,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.92),
                          border: Border.all(
                            color: const Color(0xFFFFC107),
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.touch_app_rounded,
                          color: Color(0xFFE65100),
                          size: 42,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
