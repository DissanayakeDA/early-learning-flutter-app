import 'package:flutter/material.dart';

class SharedNextButton extends StatefulWidget {
  const SharedNextButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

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
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFDE9B52),
            border: Border.all(color: const Color(0xFF5C3A21), width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF5C3A21),
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_forward_rounded,
            color: Color(0xFF4A2F1D),
            size: 26,
          ),
        ),
      ),
    );
  }
}
