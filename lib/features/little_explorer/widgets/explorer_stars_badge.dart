import 'package:flutter/material.dart';

class ExplorerStarsBadge extends StatefulWidget {
  const ExplorerStarsBadge({required this.stars, super.key});

  final int stars;

  @override
  State<ExplorerStarsBadge> createState() => _ExplorerStarsBadgeState();
}

class _ExplorerStarsBadgeState extends State<ExplorerStarsBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow;

  @override
  void initState() {
    super.initState();
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glow,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_glow.value);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFFFF8E1),
                Color.lerp(
                    const Color(0xFFFFF8E1), const Color(0xFFFFECB3), t)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFFFD54F), width: 2),
            boxShadow: [
              BoxShadow(
                color:
                    const Color(0xFFFFD700).withValues(alpha: 0.25 + 0.2 * t),
                blurRadius: 10 + 6 * t,
                spreadRadius: 1 * t,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
          const SizedBox(width: 4),
          Text(
            '${widget.stars}',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFFE65100),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
