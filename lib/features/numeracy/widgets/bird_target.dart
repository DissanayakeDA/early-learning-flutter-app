import 'package:flutter/material.dart';

import 'game_motion.dart';

class BirdTarget extends StatefulWidget {
  const BirdTarget({
    required this.birdIndex,
    required this.isFed,
    required this.onFed,
    super.key,
  });

  final int birdIndex;
  final bool isFed;
  final void Function(int birdIndex, int seedIndex) onFed;

  @override
  State<BirdTarget> createState() => _BirdTargetState();
}

class _BirdTargetState extends State<BirdTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;
  bool _showSparkle = false;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 0.88), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.88, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  void _onAccept(int seedIndex) {
    widget.onFed(widget.birdIndex, seedIndex);
    _bounceCtrl.forward(from: 0);
    setState(() => _showSparkle = true);
    Future.delayed(const Duration(milliseconds: 750), () {
      if (mounted) setState(() => _showSparkle = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => !widget.isFed,
      onAcceptWithDetails: (details) => _onAccept(details.data),
      builder: (context, candidateData, _) {
        final isHovering = candidateData.isNotEmpty && !widget.isFed;
        return AnimatedBuilder(
          animation: _bounceAnim,
          builder: (context, child) => Transform.scale(
            scale: _bounceAnim.value,
            child: child,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              PulseGlow(
                active: isHovering,
                borderRadius: 40,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isHovering
                        ? Colors.yellow.withOpacity(0.35)
                        : Colors.transparent,
                    border: isHovering
                        ? Border.all(
                            color: const Color(0xFFFFD700),
                            width: 2.5,
                          )
                        : null,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: HoverFloat(
                    delay: Duration(milliseconds: widget.birdIndex * 200),
                    amplitude: widget.isFed ? 0 : 4,
                    child: Image.asset(
                      'assets/images/math-func/bird.jpg',
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (widget.isFed)
                Positioned(
                  bottom: -6,
                  right: -6,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Image.asset(
                      'assets/images/math-func/seed.jpg',
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              if (_showSparkle)
                const Positioned(
                  top: -10,
                  child: Text('✨', style: TextStyle(fontSize: 26)),
                ),
            ],
          ),
        );
      },
    );
  }
}
