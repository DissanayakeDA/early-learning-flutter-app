import 'package:flutter/material.dart';

import 'game_motion.dart';

class AnswerButton extends StatefulWidget {
  const AnswerButton({
    required this.number,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final int number;
  final VoidCallback onTap;
  final bool enabled;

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
    final color = widget.enabled ? _colors[(number - 1) % _colors.length] : Colors.grey;
    return GestureDetector(
      onTap: widget.enabled ? onTap : null,
      onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
      onTapUp: widget.enabled ? (_) => _setPressed(false) : null,
      onTapCancel: widget.enabled ? () => _setPressed(false) : null,
      child: AnimatedOpacity(
        opacity: widget.enabled ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 150),
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: HoverFloat(
            amplitude: widget.enabled ? 3 : 0,
            duration: const Duration(milliseconds: 2000),
            delay: Duration(milliseconds: number * 150),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 0,
                      offset: const Offset(0, 5),
                    ),
                    const BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 8,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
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
      ),
    );
  }
}
