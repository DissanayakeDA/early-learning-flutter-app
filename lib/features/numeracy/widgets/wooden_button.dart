import 'package:flutter/material.dart';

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
            color: const Color(0xFFDE9B52), // Base wooden color
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: const Color(0xFF5C3A21), width: 4), // Dark brown border
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF5C3A21), // Dark brown shadow for 3D effect
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Inner highlights to simulate wood volume
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                        color: Colors.white.withOpacity(0.3), width: 2),
                    bottom: BorderSide(
                        color: Colors.black.withOpacity(0.1), width: 2),
                  ),
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF4A2F1D), // Dark brown text
                    letterSpacing: 1.5,
                    shadows: [
                      Shadow(
                        color: Colors.white.withOpacity(0.4),
                        offset: const Offset(1, 1),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
