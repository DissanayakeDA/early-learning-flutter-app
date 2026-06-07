import 'package:flutter/material.dart';

/// A playful number bubble that pops up over a tapped object, showing the
/// running count (1, 2, 3 …). Scales in with a bounce, holds briefly, then
/// fades up and away — like a little reward popping out of the object.
class TapCountBubble extends StatefulWidget {
  const TapCountBubble({required this.count, super.key});

  final int count;

  @override
  State<TapCountBubble> createState() => _TapCountBubbleState();
}

class _TapCountBubbleState extends State<TapCountBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _riseAndFade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.7), weight: 15),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _riseAndFade = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.55, 1.0, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Opacity(
          opacity: (1 - _riseAndFade.value).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -28 * _riseAndFade.value),
            child: Transform.scale(
              scale: _scale.value,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFD54F), Color(0xFFFF8A65)],
                  ),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  '${widget.count}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
