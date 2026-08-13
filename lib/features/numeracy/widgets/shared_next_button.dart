import 'package:flutter/material.dart';

import 'math_theme.dart';

class SharedNextButton extends StatefulWidget {
  const SharedNextButton({super.key, required this.onPressed, this.size = 52});

  final VoidCallback onPressed;

  /// Diameter of the circular button. Defaults to 52.
  final double size;

  @override
  State<SharedNextButton> createState() => _SharedNextButtonState();
}

class _SharedNextButtonState extends State<SharedNextButton> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: mathGreenCircleDecoration(),
          child: Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white,
            size: widget.size * 0.5,
          ),
        ),
      ),
    );
  }
}
