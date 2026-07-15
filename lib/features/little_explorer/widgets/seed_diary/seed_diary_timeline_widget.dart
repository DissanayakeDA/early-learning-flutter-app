import 'package:flutter/material.dart';

import '../../../../core/localization/localized_text.dart';
import '../../data/seed_diary_observation_model.dart';
import 'seed_diary_observation_card.dart';

/// Horizontal-scroll strip of "Day N → status" chips built from the fetched
/// (oldest-first) observation list — sits below the calendar grid.
class SeedDiaryTimelineWidget extends StatelessWidget {
  const SeedDiaryTimelineWidget({
    required this.observations,
    this.color = const Color(0xFF558B2F),
    this.onTapDay,
    super.key,
  });

  final List<SeedDiaryObservation> observations;
  final Color color;
  final ValueChanged<SeedDiaryObservation>? onTapDay;

  @override
  Widget build(BuildContext context) {
    if (observations.isEmpty) return const SizedBox.shrink();
    final lang = AppLanguageScope.code;

    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: observations.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final observation = observations[index];
          return GestureDetector(
            onTap: onTapDay == null ? null : () => onTapDay!(observation),
            child: Container(
              width: 92,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: color.withValues(alpha: 0.2), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Day ${index + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SeedDiaryObservationImage(
                    observation: observation,
                    width: 52,
                    height: 52,
                    borderRadius: 14,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    observation.selectedLabelFor(lang),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF33433C),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
