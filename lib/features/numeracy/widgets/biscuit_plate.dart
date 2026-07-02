import 'package:flutter/material.dart';

import 'game_motion.dart';
import '../../../core/assets/app_assets.dart';

class BiscuitPlate extends StatefulWidget {
  final int biscuitCount;
  final VoidCallback onTap;

  /// Set to true once this plate has been tapped and confirmed correct —
  /// shows a celebratory glow, checkmark badge, and a victory pop animation.
  final bool isCorrect;

  const BiscuitPlate({
    super.key,
    required this.biscuitCount,
    required this.onTap,
    this.isCorrect = false,
  });

  @override
  State<BiscuitPlate> createState() => _BiscuitPlateState();
}

class _BiscuitPlateState extends State<BiscuitPlate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 1),
    ]).animate(
        CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant BiscuitPlate old) {
    super.didUpdateWidget(old);
    if (widget.isCorrect && !old.isCorrect) {
      _bounceController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) => setState(() => _pressed = value);

  void _handleTap() {
    _bounceController.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedBuilder(
        animation: _bounceAnim,
        builder: (context, child) => Transform.scale(
          scale: _bounceAnim.value,
          child: child,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: HoverFloat(
            amplitude: 4,
            child: PulseGlow(
            active: widget.isCorrect,
            color: const Color(0xFF66BB6A),
            borderRadius: 70,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedScale(
                  scale: _pressed ? 0.94 : 1.0,
                  duration: const Duration(milliseconds: 110),
                  curve: Curves.easeOut,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.9),
                      border: Border.all(
                        color: widget.isCorrect
                            ? const Color(0xFF66BB6A)
                            : (_pressed
                                ? const Color(0xFFFFD54F)
                                : Colors.grey.shade300),
                        width: widget.isCorrect ? 5 : 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Image(image: AppAssets.image(
                        'assets/images/math-func/${widget.biscuitCount}biscuits.jpg'),
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                if (widget.isCorrect)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF66BB6A),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
