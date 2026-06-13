import 'package:flutter/material.dart';

import '../models/sel_summary.dart';
import 'heart_progress_widget.dart';

/// Small rounded card showing the child's name, heart points, and overall
/// SEL completion percentage. Used on the SEL home and sub-activity screens.
class SelPointsCard extends StatelessWidget {
  const SelPointsCard({required this.summary, super.key});

  final SelSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD54F), width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (summary.childName.isNotEmpty) ...[
            Text(
              summary.childName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE65100),
              ),
            ),
            const SizedBox(width: 8),
          ],
          HeartProgressWidget(points: summary.points, size: 36),
          const SizedBox(width: 6),
          Text(
            '${summary.points}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFFE53935),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${summary.completionPercent}%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Color(0xFFE65100),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
