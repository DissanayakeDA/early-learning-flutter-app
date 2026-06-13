import 'package:flutter/material.dart';

/// Small pill showing the child's total star count, used across the
/// Little Explorer screens (map, zone detail, activity player).
class ExplorerStarsBadge extends StatelessWidget {
  const ExplorerStarsBadge({required this.stars, super.key});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
          const SizedBox(width: 4),
          Text(
            '$stars',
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
