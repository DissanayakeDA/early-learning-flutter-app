import 'package:flutter/material.dart';

/// Wraps any game object with a gentle continuous "breathing" hover animation
/// (subtle scale + vertical bob) so idle pieces feel alive and inviting to touch.
class HoverFloat extends StatefulWidget {
  const HoverFloat({
    required this.child,
    this.amplitude = 4.0,
    this.duration = const Duration(milliseconds: 1800),
    this.delay = Duration.zero,
    super.key,
  });

  final Widget child;
  final double amplitude;
  final Duration duration;
  final Duration delay;

  @override
  State<HoverFloat> createState() => _HoverFloatState();
}

class _HoverFloatState extends State<HoverFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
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
      builder: (context, child) {
        final double t = Curves.easeInOut.transform(_ctrl.value);
        return Transform.translate(
          offset: Offset(0, -widget.amplitude * t),
          child: Transform.scale(
            scale: 1.0 + (0.04 * t),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// A soft pulsing golden glow ring — used to highlight a drop target while a
/// matching item is hovering over it, or to draw a child's eye to a tappable
/// object.
class PulseGlow extends StatefulWidget {
  const PulseGlow({
    required this.child,
    this.active = true,
    this.color = const Color(0xFFFFD700),
    this.borderRadius = 18,
    super.key,
  });

  final Widget child;
  final bool active;
  final Color color;
  final double borderRadius;

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    if (widget.active) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant PulseGlow old) {
    super.didUpdateWidget(old);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.active) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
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
      builder: (context, child) {
        final double t = widget.active ? _ctrl.value : 0.0;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: widget.active
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.35 + 0.25 * t),
                      blurRadius: 14 + 10 * t,
                      spreadRadius: 1 + 3 * t,
                    ),
                  ]
                : const [],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Standard "lift & glow" feedback for draggable game pieces — scales the
/// child up slightly, fades it in, and adds a soft drop shadow so dragged
/// items feel like they're floating above the scene.
class DragLiftFeedback extends StatelessWidget {
  const DragLiftFeedback({required this.child, this.scale = 1.18, super.key});

  final Widget child;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Transform.scale(
        scale: scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Opacity(opacity: 0.92, child: child),
        ),
      ),
    );
  }
}
