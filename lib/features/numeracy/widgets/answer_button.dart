import 'package:flutter/material.dart';

import 'game_motion.dart';
import 'math_theme.dart';

class AnswerButton extends StatefulWidget {
  const AnswerButton({
    required this.number,
    required this.onTap,
    super.key,
  });

  final int number;
  final VoidCallback onTap;

  @override
  State<AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<AnswerButton> {
  static const _colors = [
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFFFFAA00),
  ];

  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final int number = widget.number;
    final VoidCallback onTap = widget.onTap;
    final color = _colors[(number - 1) % _colors.length];
    return GestureDetector(
      onTap: onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: HoverFloat(
        amplitude: 3,
        duration: const Duration(milliseconds: 2000),
        delay: Duration(milliseconds: number * 150),
        child: SizedBox(
          width: 84,
          height: 84,
          child: mathGlassOption(
            accent: color,
            padding: EdgeInsets.zero,
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
