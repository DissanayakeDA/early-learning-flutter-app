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
