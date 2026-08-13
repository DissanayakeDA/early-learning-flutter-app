import 'package:flutter/material.dart';

/// A small bouncing arrow + "tap" icon that hints the child to tap an object.
///
/// Place it just above (or beside) the object you want to draw attention to,
/// and hide it (e.g. via `visible: false`) once the child has interacted.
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

/// A bold, animated black arrow that bounces up and down to draw a child's
/// attention to a tappable object. More visible than [TapHintArrow] against
/// light, busy backgrounds.
class BlackTapHintArrow extends StatefulWidget {
  const BlackTapHintArrow({super.key, this.visible = true});

  final bool visible;

  @override
  State<BlackTapHintArrow> createState() => _BlackTapHintArrowState();
}

class _BlackTapHintArrowState extends State<BlackTapHintArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bob;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _bob = Tween<double>(begin: 0, end: 14).animate(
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
          animation: _bob,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _bob.value),
            child: child,
          ),
          child: const Icon(
            Icons.keyboard_double_arrow_down_rounded,
            color: Colors.black,
            size: 40,
          ),
        ),
      ),
    );
  }
}

/// An animated upward arrow that repeatedly travels from a starting point
/// toward a target, hinting that the child should drag an object from one
/// place to another (e.g. drag a seed up to a bird).
class DragHintArrow extends StatefulWidget {
  const DragHintArrow({
    super.key,
    this.visible = true,
    this.travel = 70,
    this.color = Colors.black,
    this.pointDown = false,
  });

  final bool visible;

  /// How far (in logical pixels) the arrow travels each cycle.
  final double travel;

  final Color color;

  /// When true, the arrow points downward and travels downward, hinting
  /// that the child should drag an object down to a target below it.
  final bool pointDown;

  @override
  State<DragHintArrow> createState() => _DragHintArrowState();
}

class _DragHintArrowState extends State<DragHintArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    _progress = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _fade = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 25),
    ]).animate(_controller);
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
          builder: (context, child) => Opacity(
            opacity: _fade.value,
            child: Transform.translate(
              offset: Offset(
                0,
                (widget.pointDown ? 1 : -1) * widget.travel * _progress.value,
              ),
              child: child,
            ),
          ),
          child: Icon(
            widget.pointDown
                ? Icons.arrow_downward_rounded
                : Icons.arrow_upward_rounded,
            color: widget.color,
            size: 36,
          ),
        ),
      ),
    );
  }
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
