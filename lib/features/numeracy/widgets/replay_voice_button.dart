import 'package:flutter/material.dart';

class ReplayVoiceButton extends StatefulWidget {
  const ReplayVoiceButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  State<ReplayVoiceButton> createState() => _ReplayVoiceButtonState();
}

class _ReplayVoiceButtonState extends State<ReplayVoiceButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.85,
      upperBound: 1.0,
    )..value = 1.0;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.volume_up_rounded,
            color: Color(0xFFFF7043),
            size: 22,
          ),
        ),
      ),
    );
  }
}
