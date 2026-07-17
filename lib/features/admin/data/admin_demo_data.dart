import 'dart:math' as math;

import 'admin_analytics_service.dart';

/// Hand-authored sample [AdminOverview] for the insights screen, used when the
/// platform has no recorded usage yet (fresh install / empty database) or when
/// the admin opts to preview the dashboard while the server is unreachable.
///
/// Every number here is FAKE. The screen must always show its "sample data"
/// banner while rendering this, and must drop it the moment a real, non-empty
/// overview arrives.
///
/// [today] pins the end of the 30-day trend window (tests pass a fixed date);
/// defaults to the current date so the demo chart always looks live.
AdminOverview demoAdminOverview({DateTime? today}) {
  final end = today ?? DateTime.now();
  final endDay = DateTime(end.year, end.month, end.day);

  // Per-source daily baselines for the trend; weekends run hotter (kids are
  // home) and a seeded RNG adds deterministic day-to-day wobble.
  const trendBases = <String, int>{
    'stories': 14,
    'good_habits': 12,
    'little_explorer': 11,
    'healthy_me': 10,
    'fine_motor': 9,
    'numeracy': 7,
  };
  final rng = math.Random(7);
  final completionsByDay = <DayCounts>[
    for (var i = 29; i >= 0; i--)
      () {
        final date = endDay.subtract(Duration(days: i));
        final weekendBoost = date.weekday >= DateTime.saturday ? 1.5 : 1.0;
        return DayCounts(
          date: date,
          counts: [
            for (final entry in trendBases.entries)
              CountSlice(
                label: entry.key,
                count: (entry.value *
                        weekendBoost *
                        (0.7 + rng.nextDouble() * 0.6))
                    .round(),
              ),
          ],
        );
      }(),
  ];

  return AdminOverview(
    institutes: 4,
    users: 1830,
    children: 1620,
    usersByRole: const [
      CountSlice(label: 'PARENT', count: 1500),
      CountSlice(label: 'TEACHER', count: 280),
      CountSlice(label: 'INSTITUTE_ADMIN', count: 45),
      CountSlice(label: 'SUPER_ADMIN', count: 5),
    ],
    activeChildren: 1430,
    inactiveChildren: 190,
    activeWindowDays: 30,
    featureUsage: const [
      FeatureUsage(source: 'stories', plays: 414, timeSeconds: 90000),
      FeatureUsage(source: 'good_habits', plays: 360, timeSeconds: 71000),
      FeatureUsage(source: 'little_explorer', plays: 353, timeSeconds: 66000),
      FeatureUsage(source: 'healthy_me', plays: 352, timeSeconds: 61000),
      FeatureUsage(source: 'fine_motor', plays: 349, timeSeconds: 52000),
      FeatureUsage(source: 'numeracy', plays: 240, timeSeconds: 55000),
      FeatureUsage(source: 'letter_practice', plays: 120, timeSeconds: 30000),
      FeatureUsage(source: 'math', plays: 96, timeSeconds: 21000),
      FeatureUsage(source: 'sel', plays: 84, timeSeconds: 15000),
    ],
    topActivities: const [
      TopActivities(source: 'stories', items: [
        CountSlice(label: 'The Clever Hare', count: 62),
        CountSlice(label: 'Under the Mango Tree', count: 54),
        CountSlice(label: 'River Friends', count: 41),
        CountSlice(label: 'The Kind Elephant', count: 33),
      ]),
      TopActivities(source: 'good_habits', items: [
        CountSlice(label: 'Brush Your Teeth', count: 58),
        CountSlice(label: 'Wash Your Hands', count: 49),
        CountSlice(label: 'Tidy Up Time', count: 33),
      ]),
      TopActivities(source: 'little_explorer', items: [
        CountSlice(label: 'Jungle Sounds', count: 47),
        CountSlice(label: 'Beach Treasures', count: 39),
      ]),
      TopActivities(source: 'healthy_me', items: [
        CountSlice(label: 'Fruit Basket', count: 44),
        CountSlice(label: 'My Plate', count: 38),
      ]),
    ],
    completionsByDay: completionsByDay,
    childrenByAge: const [
      AgeCount(age: 3, count: 420),
      AgeCount(age: 4, count: 610),
      AgeCount(age: 5, count: 540),
      AgeCount(age: null, count: 50),
    ],
  );
}
