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
    return Rect.fromLTWH(topLeft.dx, topLeft.dy, renderObject.size.width, renderObject.size.height);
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
    if (widget.visible && _entry == null) {
      _scheduleShow();
    } else if (!widget.visible && _entry != null) {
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
      final p1 = lineEnd + Offset(math.cos(angle + math.pi - 0.45), math.sin(angle + math.pi - 0.45)) * arrowLen;
      final p2 = lineEnd + Offset(math.cos(angle + math.pi + 0.45), math.sin(angle + math.pi + 0.45)) * arrowLen;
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
