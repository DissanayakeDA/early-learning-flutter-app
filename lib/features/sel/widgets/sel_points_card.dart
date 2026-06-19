import 'package:flutter/material.dart';

import '../models/sel_summary.dart';
import 'heart_progress_widget.dart';

class SelPointsCard extends StatelessWidget {
  const SelPointsCard({required this.summary, super.key});

  final SelSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFD54F), width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (summary.childName.isNotEmpty) ...[
            Text(
              summary.childName,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4E342E),
              ),
            ),
            const SizedBox(width: 6),
          ],
          HeartProgressWidget(points: summary.points, size: 28),
          const SizedBox(width: 4),
          Text(
            '${summary.points}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFFE53935),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFECB3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${summary.completionPercent}%',
              style: const TextStyle(
                fontSize: 12,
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
