import 'package:flutter/material.dart';

import 'game_motion.dart';

class TappableShapeObject extends StatefulWidget {
  const TappableShapeObject({
    required this.emoji,
    required this.isCircle,
    required this.isSelected,
    required this.onTap,
    this.size = 64.0,
    super.key,
  });

  final String emoji;
  final bool isCircle;
  final bool isSelected;
  final VoidCallback onTap;
  final double size;

  @override
  State<TappableShapeObject> createState() => _TappableShapeObjectState();
}

class _TappableShapeObjectState extends State<TappableShapeObject>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleCtrl;
  bool _showSparkle = false;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
  }

  @override
  void didUpdateWidget(covariant TappableShapeObject oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      setState(() => _showSparkle = true);
      _sparkleCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _showSparkle = false);
      });
    }
  }

  @override
  void dispose() {
    _sparkleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          HoverFloat(
            amplitude: widget.isSelected ? 0 : 3,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: widget.isSelected ? BoxShape.circle : BoxShape.rectangle,
                borderRadius:
                    widget.isSelected ? null : BorderRadius.circular(16),
                color: Colors.white.withOpacity(0.85),
                border: Border.all(
                  color: widget.isSelected
                      ? const Color(0xFFFFD700)
                      : Colors.white,
                  width: widget.isSelected ? 5 : 2,
                ),
                boxShadow: widget.isSelected
                    ? [
                        const BoxShadow(
                            color: Color(0xFFFFD700),
                            blurRadius: 18,
                            spreadRadius: 3)
                      ]
                    : [
                        const BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 3))
                      ],
              ),
              child: Center(
                child: Text(widget.emoji,
                    style: TextStyle(fontSize: widget.size * 0.55)),
              ),
            ),
          ),
          if (_showSparkle)
            AnimatedBuilder(
              animation: _sparkleCtrl,
              builder: (context, _) {
                final t = _sparkleCtrl.value;
                final opacity =
                    (t < 0.5 ? t / 0.5 : (1 - t) / 0.5).clamp(0.0, 1.0);
                return Opacity(
                  opacity: opacity,
                  child: const Text('✨', style: TextStyle(fontSize: 30)),
                );
              },
            ),
        ],
      ),
    );
  }
}
