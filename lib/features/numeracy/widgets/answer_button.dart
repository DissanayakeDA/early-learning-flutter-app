import 'package:flutter/material.dart';

import 'game_motion.dart';

class AnswerButton extends StatefulWidget {
  const AnswerButton({
    required this.number,
    required this.onTap,
    this.enabled = true,
    this.dimmed,
    super.key,
  });

  final int number;
  final VoidCallback onTap;

  /// Whether tapping is allowed at all.
  final bool enabled;

  /// Whether to render the greyed-out/dimmed look. Defaults to mirroring
  /// [enabled] (the original behavior), but callers that only want to block
  /// taps — e.g. while a voice is playing — without visually disabling the
  /// button can pass `dimmed: false` alongside `enabled: false`.
  final bool? dimmed;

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
    final bool dimmed = widget.dimmed ?? !widget.enabled;
    final color = dimmed ? Colors.grey : _colors[(number - 1) % _colors.length];
    return GestureDetector(
      onTap: widget.enabled ? onTap : null,
      onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
      onTapUp: widget.enabled ? (_) => _setPressed(false) : null,
      onTapCancel: widget.enabled ? () => _setPressed(false) : null,
      child: AnimatedOpacity(
        opacity: dimmed ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: HoverFloat(
            amplitude: dimmed ? 0 : 3,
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
