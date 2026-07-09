import 'package:flutter/material.dart';

import 'math_theme.dart';

/// Floating "next" arrow shown in the bottom-right corner once an activity
/// is complete. Tapping it opens the completion popup.
///
/// Kept separate from the popup itself so the child can finish watching/
/// listening to the on-screen celebration before choosing to continue.
class NextArrowButton extends StatefulWidget {
  const NextArrowButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<NextArrowButton> createState() => _NextArrowButtonState();
}

class _NextArrowButtonState extends State<NextArrowButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 18,
      bottom: 18,
      child: SafeArea(
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, child) {
              final scale = _pressed ? 0.9 : _scaleAnim.value;
              final glowOpacity = _pressed ? 0.0 : _glowAnim.value * 0.65;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [kMathGreenTop, kMathGreenBottom],
                    ),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: kMathGreenBottom.withValues(alpha: glowOpacity),
                        blurRadius: 24,
                        spreadRadius: 6,
                      ),
                      BoxShadow(
                        color: Colors.amber.withValues(alpha: glowOpacity * 0.5),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
