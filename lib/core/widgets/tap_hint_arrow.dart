import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Resolves a widget's exact on-screen [Rect] via [GlobalKey] +
/// [RenderBox.localToGlobal]. Returns null if the key isn't attached yet
/// (not laid out, or already disposed).
Rect? _rectOf(GlobalKey key) {
  final context = key.currentContext;
  if (context == null || !context.mounted) return null;
  try {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.attached) return null;
    final topLeft = renderObject.localToGlobal(Offset.zero);
    return Rect.fromLTWH(topLeft.dx, topLeft.dy, renderObject.size.width,
        renderObject.size.height);
  } catch (_) {
    return null;
  }
}

/// A one-shot hint: a hand slides from [fromKey]'s widget to [toKey]'s
/// widget along a straight path, then fades out and stays gone — the
/// "animated path" pattern. Plays once per [visible] turning true, and
/// teaches the drag interaction immediately.
///
/// Both keys must belong to widgets already in the tree and laid out
/// (typically the drag source and its first empty drop target). Position
/// is computed fresh from the live render tree, so it's correct regardless
/// of where the two widgets sit in the layout — they don't need to share a
/// parent Stack.
class DragPathHint extends StatefulWidget {
  const DragPathHint({
    super.key,
    required this.fromKey,
    required this.toKey,
    this.visible = true,
    this.handSize = 44.0,
    this.startDelay = const Duration(seconds: 1),
  });

  final GlobalKey fromKey;
  final GlobalKey toKey;
  final bool visible;
  final double handSize;

  /// Wait this long after the hint becomes visible before the hand starts
  /// moving — gives the screen a moment to settle first.
  final Duration startDelay;

  @override
  State<DragPathHint> createState() => _DragPathHintState();
}

class _DragPathHintState extends State<DragPathHint>
    with SingleTickerProviderStateMixin {
  OverlayEntry? _entry;
  late final AnimationController _ctrl;
  bool _disposed = false;
  bool _visualVisible = false;
  int _showToken = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.visible) _scheduleShow();
  }

  @override
  void didUpdateWidget(covariant DragPathHint old) {
    super.didUpdateWidget(old);
    // Only react to [visible] flipping — never to a plain parent rebuild.
    // Re-showing on every rebuild puts the input-blocking overlay back after
    // the hint has already played, and a scene that rebuilds mid-drag (to glow
    // the hovered zone) would then have that overlay swallow the drag's
    // hit-test: the DragTarget under the finger never enters, so even a
    // correct drop is reported as canceled and nothing gets placed.
    if (widget.visible == old.visible) return;
    if (widget.visible) {
      _scheduleShow();
    } else {
      _showToken++; // cancel any pending delayed show
      _hide();
    }
  }

  void _scheduleShow() {
    final token = ++_showToken;
    // Never mutate the Overlay synchronously from didUpdateWidget/build —
    // that mutates a different Element mid-build ("Tried to build dirty
    // widget in the wrong build scope"). Always defer the first insert to
    // a post-frame callback, same as the delayed show below.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (token != _showToken) return;
      _insertBlockingEntry(token);
    });
    Future.delayed(widget.startDelay, () {
      if (token != _showToken) return; // superseded by a newer show request
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(token));
    });
  }

  void _insertBlockingEntry(int token) {
    if (_disposed || !mounted || _entry != null) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    _visualVisible = false;
    _entry = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: AbsorbPointer(
          absorbing: true,
          child: _visualVisible
              ? AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    final from = _rectOf(widget.fromKey);
                    final to = _rectOf(widget.toKey);
                    if (from == null || to == null) {
                      return const SizedBox.shrink();
                    }
                    return _DragPath(
                      from: from.center,
                      to: to.center,
                      progress: _ctrl.value,
                      handSize: widget.handSize,
                    );
                  },
                )
              : const SizedBox.expand(),
        ),
      ),
    );
    overlay.insert(_entry!);
  }

  void _show(int token) {
    if (token != _showToken) return;
    if (_disposed || !mounted) return;
    _insertBlockingEntry(token);
    // Bail (and retry next frame) if either anchor isn't laid out yet —
    // never bake a rect computed before the real layout settles.
    if (_rectOf(widget.fromKey) == null || _rectOf(widget.toKey) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(token));
      return;
    }

    _visualVisible = true;
    _entry?.markNeedsBuild();
    _ctrl.forward(from: 0).whenComplete(() {
      // Hold the finished pose briefly so the path reads, then clear it —
      // it only plays once per "visible" turning true.
      Future.delayed(const Duration(milliseconds: 250), _hide);
    });
  }

  void _hide() {
    _entry?.remove();
    _entry = null;
    if (mounted && !_disposed) {
      try {
        _ctrl.value = 0;
      } catch (_) {}
    }
  }

  @override
  void deactivate() {
    _hide();
    super.deactivate();
  }

  @override
  void dispose() {
    _disposed = true;
    _showToken++;
    _hide();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _DragPath extends StatelessWidget {
  const _DragPath({
    required this.from,
    required this.to,
    required this.progress,
    required this.handSize,
  });

  final Offset from;
  final Offset to;
  final double progress;
  final double handSize;

  @override
  Widget build(BuildContext context) {
    final handPos = Offset.lerp(from, to, progress)!;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArrowPainter(from: from, to: to, progress: progress),
          ),
        ),
        Positioned(
          left: handPos.dx - handSize / 2,
          top: handPos.dy - handSize / 2,
          width: handSize,
          height: handSize,
          child: Text('🖐️', style: TextStyle(fontSize: handSize * 0.8)),
        ),
      ],
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter({required this.from, required this.to, required this.progress});

  final Offset from;
  final Offset to;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final lineEnd = Offset.lerp(from, to, progress)!;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(from, lineEnd, shadowPaint);
    canvas.drawLine(from, lineEnd, paint);

    if (progress > 0.08) {
      final angle = (to - from).direction;
      const arrowLen = 14.0;
      final p1 = lineEnd +
          Offset(math.cos(angle + math.pi - 0.45),
                  math.sin(angle + math.pi - 0.45)) *
              arrowLen;
      final p2 = lineEnd +
          Offset(math.cos(angle + math.pi + 0.45),
                  math.sin(angle + math.pi + 0.45)) *
              arrowLen;
      final arrowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.fill;
      final path = Path()
        ..moveTo(lineEnd.dx, lineEnd.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();
      canvas.drawPath(path, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) =>
      old.progress != progress || old.from != from || old.to != to;
}

/// A small bouncing arrow + "tap" icon that hints the child to tap an
/// object. Place it inline (e.g. via `Positioned`) just above or beside the
/// object you want to draw attention to, and hide it (`visible: false`)
/// once the child has interacted.
class TapHintArrow extends StatefulWidget {
  const TapHintArrow({
    super.key,
    this.visible = true,
    this.color = const Color(0xFFFFC107),
  });

  final bool visible;
  final Color color;

  @override
  State<TapHintArrow> createState() => _TapHintArrowState();
}

class _TapHintArrowState extends State<TapHintArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bob;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _bob = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _fade = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: widget.visible ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _bob.value),
            child: Opacity(opacity: _fade.value, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_rounded, color: widget.color, size: 28),
              Icon(Icons.keyboard_double_arrow_down_rounded,
                  color: widget.color, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

/// Same as [TapHintArrow] but defaults to a dark/black-ish color for use
/// over light backgrounds.
class BlackTapHintArrow extends StatelessWidget {
  const BlackTapHintArrow({super.key, this.visible = true});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return TapHintArrow(visible: visible, color: const Color(0xFF424242));
  }
}

/// A continuously pulsing glow ring behind [child] — the same "tap me" look
/// used on Little Explorer's animal body-part hotspots (see
/// `animal_exploration_screen.dart`'s `_HotspotDot`/demo animation). Wrap any
/// tappable control that needs a hint; set [active] to false once the child
/// has interacted with it (the ring then simply stops rendering).
class PulseGlowHint extends StatefulWidget {
  const PulseGlowHint({
    super.key,
    required this.child,
    this.active = true,
    this.color = const Color(0xFFFFC107),
    this.borderRadius,
    this.handColor,
    this.handSize = 26,
    this.handInside = false,
  });

  final Widget child;
  final bool active;
  final Color color;
  final Color? handColor;
  final double handSize;
  final bool handInside;

  /// Shape of the glow to match [child]'s own shape — a rounded button
  /// should pass the same radius it uses; leave null for a circular glow
  /// (round icon/avatar-style buttons).
  final BorderRadius? borderRadius;

  @override
  State<PulseGlowHint> createState() => _PulseGlowHintState();
}

class _PulseGlowHintState extends State<PulseGlowHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // 0 -> 1 -> 0 across the cycle, so the glow breathes rather than
            // sawtooth-resets.
            final t = 1 - (_controller.value - 0.5).abs() * 2;
            return Transform.scale(
              scale: 1.0 + 0.04 * t,
              child: Container(
                decoration: BoxDecoration(
                  shape: widget.borderRadius == null
                      ? BoxShape.circle
                      : BoxShape.rectangle,
                  borderRadius: widget.borderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.15 + 0.35 * t),
                      blurRadius: 14 + 10 * t,
                      spreadRadius: 2 + 4 * t,
                    ),
                  ],
                ),
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
        // The bouncing "hand" icon — same touch_app treatment used by Little
        // Explorer's animal-hotspot demo — floats just above the hinted
        // control so it unmistakably reads as "tap here".
        Positioned(
          top: widget.handInside ? 0 : -22,
          left: widget.handInside ? 0 : null,
          right: widget.handInside ? 0 : null,
          bottom: widget.handInside ? 0 : null,
          child: IgnorePointer(
            child: Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  // Match the Sathun Hadunaganeema teaching motion: the hand
                  // travels from below the target, settles on the button, and
                  // then performs a short press before the cycle restarts.
                  final moveT = Curves.easeInOutCubic
                      .transform((t * 1.6).clamp(0.0, 1.0));
                  final tapT = ((t - 0.625) * 4.0).clamp(0.0, 1.0);
                  final tapScale = tapT < 0.5
                      ? 1.0 - 0.2 * (tapT * 2)
                      : 0.8 + 0.2 * ((tapT - 0.5) * 2);
                  final scale = widget.handInside ? tapScale : 1.0;
                  final offset = widget.handInside
                      ? Offset(0, (1 - moveT) * 64 + tapT * 8)
                      : Offset(0, -4 * (1 - (t - 0.5).abs() * 2));
                  return Transform.translate(
                    offset: offset,
                    child: Transform.scale(
                      scale: scale,
                      child: Icon(
                        Icons.touch_app_rounded,
                        color: widget.handColor ?? widget.color,
                        size: widget.handSize,
                        shadows: const [
                          Shadow(blurRadius: 12, color: Colors.black54),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Little Explorer's "Sathun Hadunageema" tap treatment: a large white
/// touch hand with a dark shadow over a pulsing target.
class AnimalTapHint extends StatelessWidget {
  const AnimalTapHint({
    super.key,
    required this.child,
    this.active = true,
    this.color = const Color(0xFFFFC107),
    this.borderRadius,
  });

  final Widget child;
  final bool active;
  final Color color;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) => PulseGlowHint(
        active: active,
        color: color,
        borderRadius: borderRadius,
        handColor: Colors.white.withValues(alpha: 0.95),
        handSize: 40,
        handInside: true,
        child: child,
      );
}

/// Standalone Sathun-style hand for an invisible tap zone.
class AnimalTapIndicator extends StatefulWidget {
  const AnimalTapIndicator({super.key, this.size = 40});

  final double size;

  @override
  State<AnimalTapIndicator> createState() => _AnimalTapIndicatorState();
}

class _AnimalTapIndicatorState extends State<AnimalTapIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final moveT =
              Curves.easeInOutCubic.transform((t * 1.6).clamp(0.0, 1.0));
          final tapT = ((t - 0.625) * 4.0).clamp(0.0, 1.0);
          final scale = tapT < 0.5
              ? 1.0 - 0.2 * (tapT * 2)
              : 0.8 + 0.2 * ((tapT - 0.5) * 2);
          return Transform.translate(
            offset: Offset(0, (1 - moveT) * 64 + tapT * 8),
            child: Transform.scale(
              scale: scale,
              child: Icon(
                Icons.touch_app_rounded,
                size: widget.size,
                color: Colors.white.withValues(alpha: 0.95),
                shadows: const [
                  Shadow(blurRadius: 12, color: Colors.black54),
                ],
              ),
            ),
          );
        },
      );
}
