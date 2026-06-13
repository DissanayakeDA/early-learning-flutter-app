import 'package:flutter/material.dart';

import 'math_theme.dart';

class WoodenButton extends StatefulWidget {
  const WoodenButton({
    required this.text,
    required this.onTap,
    this.width,
    this.height,
    this.fontSize = 24.0,
    super.key,
  });

  final String text;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final double fontSize;

  @override
  State<WoodenButton> createState() => _WoodenButtonState();
}

class _WoodenButtonState extends State<WoodenButton> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final String text = widget.text;
    final VoidCallback onTap = widget.onTap;
    final double? width = widget.width;
    final double? height = widget.height;
    final double fontSize = widget.fontSize;

    return GestureDetector(
      onTap: onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: kMathCream,
            borderRadius: BorderRadius.circular(kMathOptionRadius),
            border: Border.all(color: kMathPinkBorder, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                color: kMathBrownText,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
