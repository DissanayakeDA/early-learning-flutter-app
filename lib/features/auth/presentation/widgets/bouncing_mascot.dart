import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A friendly emoji mascot that gently bounces and wiggles forever — the kind
/// of small, looping motion that delights young children without distracting.
class BouncingMascot extends StatefulWidget {
  const BouncingMascot({
    super.key,
    this.emoji = '🐰',
    this.size = 76,
  });

  final String emoji;
  final double size;

  @override
  State<BouncingMascot> createState() => _BouncingMascotState();
}

class _BouncingMascotState extends State<BouncingMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final dy = -10 * math.sin(t * math.pi); // hop up then down
        final tilt = (t - 0.5) * 0.18; // slight side-to-side wiggle
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: tilt,
            child: Container(
              width: widget.size + 28,
              height: widget.size + 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Text(
                widget.emoji,
                style: TextStyle(fontSize: widget.size),
              ),
            ),
          ),
        );
      },
    );
  }
}
