import 'dart:math' as math;

import 'admin_analytics_service.dart';

/// Hand-authored sample [AdminOverview] for the insights screen, used when the
/// platform has no recorded usage yet (fresh install / empty database) or when
/// the admin opts to preview the dashboard while the server is unreachable.
/// It is replaced the moment a real, non-empty overview arrives.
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
    users: 120,
    children: 135,
    usersByRole: const [
      CountSlice(label: 'PARENT', count: 97),
      CountSlice(label: 'TEACHER', count: 19),
      CountSlice(label: 'INSTITUTE_ADMIN', count: 3),
      CountSlice(label: 'SUPER_ADMIN', count: 1),
    ],
    activeChildren: 119,
    inactiveChildren: 16,
    activeWindowDays: 30,
    featureUsage: const [
      FeatureUsage(source: 'stories', plays: 414, timeSeconds: 90000),
      FeatureUsage(source: 'good_habits', plays: 360, timeSeconds: 71000),
      FeatureUsage(source: 'little_explorer', plays: 353, timeSeconds: 66000),
      FeatureUsage(source: 'healthy_me', plays: 352, timeSeconds: 61000),
      FeatureUsage(source: 'fine_motor', plays: 349, timeSeconds: 52000),
      FeatureUsage(source: 'numeracy', plays: 240, timeSeconds: 55000),
      FeatureUsage(source: 'letter_practice', plays: 118, timeSeconds: 30000),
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
      AgeCount(age: 3, count: 32),
      AgeCount(age: 4, count: 51),
      AgeCount(age: 5, count: 44),
      AgeCount(age: null, count: 8),
    ],
    behavior: _demoBehavior,
  );
}

/// Behaviour figures for the sample overview. Every number reconciles with the
/// `featureUsage` plays above: each feature's attempts are its plays plus its
/// abandons, and the totals are the column sums — so the rates the cards derive
/// are the ones a real dataset of this shape would produce.
const _demoBehavior = BehaviorSummary(
  attempts: 3008,
  completedPlays: 2366,
  backPresses: 3484,
  rapidBacks: 469,
  abandons: 642,
  retries: 604,
  abandonRatePercent: 21,
  signalMix: [
    CountSlice(label: 'BACK_PRESSED', count: 3484),
    CountSlice(label: 'RAPID_BACK', count: 469),
    CountSlice(label: 'ACTIVITY_ABANDONED', count: 642),
    CountSlice(label: 'RETRY_AFTER_FAIL', count: 604),
  ],
  byFeature: [
    FeatureBehavior(
      source: 'fine_motor',
      attempts: 485,
      backPresses: 791,
      rapidBacks: 129,
      abandons: 136,
      retries: 214,
      backPer100Attempts: 163.1,
      abandonRatePercent: 28,
    ),
    FeatureBehavior(
      source: 'little_explorer',
      attempts: 458,
      backPresses: 586,
      rapidBacks: 82,
      abandons: 105,
      retries: 118,
      backPer100Attempts: 127.9,
      abandonRatePercent: 23,
    ),
    FeatureBehavior(
      source: 'healthy_me',
      attempts: 435,
      backPresses: 426,
      rapidBacks: 51,
      abandons: 83,
      retries: 96,
      backPer100Attempts: 97.9,
      abandonRatePercent: 19,
    ),
    FeatureBehavior(
      source: 'good_habits',
      attempts: 439,
      backPresses: 421,
      rapidBacks: 48,
      abandons: 79,
      retries: 0,
      backPer100Attempts: 95.9,
      abandonRatePercent: 18,
    ),
    FeatureBehavior(
      source: 'numeracy',
      attempts: 316,
      backPresses: 423,
      rapidBacks: 61,
      abandons: 76,
      retries: 88,
      backPer100Attempts: 133.9,
      abandonRatePercent: 24,
    ),
    FeatureBehavior(
      source: 'stories',
      attempts: 476,
      backPresses: 305,
      rapidBacks: 22,
      abandons: 62,
      retries: 0,
      backPer100Attempts: 64.1,
      abandonRatePercent: 13,
    ),
    FeatureBehavior(
      source: 'letter_practice',
      attempts: 171,
      backPresses: 251,
      rapidBacks: 39,
      abandons: 53,
      retries: 47,
      backPer100Attempts: 146.8,
      abandonRatePercent: 31,
    ),
    FeatureBehavior(
      source: 'math',
      attempts: 128,
      backPresses: 189,
      rapidBacks: 28,
      abandons: 32,
      retries: 41,
      backPer100Attempts: 147.7,
      abandonRatePercent: 25,
    ),
    FeatureBehavior(
      source: 'sel',
      attempts: 100,
      backPresses: 92,
      rapidBacks: 9,
      abandons: 16,
      retries: 0,
      backPer100Attempts: 92.0,
      abandonRatePercent: 16,
    ),
  ],
  topExitedActivities: [
    ExitedActivity(
      slug: 'fine_motor:tracing_curves',
      title: 'Tracing Curves',
      source: 'fine_motor',
      attempts: 152,
      abandons: 48,
      backPresses: 96,
      abandonRatePercent: 32,
    ),
    ExitedActivity(
      slug: 'fine_motor:button_and_zip',
      title: 'Button and Zip',
      source: 'fine_motor',
      attempts: 137,
      abandons: 41,
      backPresses: 84,
      abandonRatePercent: 30,
    ),
    ExitedActivity(
      slug: 'letter_practice:letter_sounds',
      title: 'Letter Sounds',
      source: 'letter_practice',
      attempts: 108,
      abandons: 33,
      backPresses: 71,
      abandonRatePercent: 31,
    ),
    ExitedActivity(
      slug: 'little_explorer:jungle_sounds',
      title: 'Jungle Sounds',
      source: 'little_explorer',
      attempts: 121,
      abandons: 31,
      backPresses: 68,
      abandonRatePercent: 26,
    ),
    ExitedActivity(
      slug: 'fine_motor:cutting_practice',
      title: 'Cutting Practice',
      source: 'fine_motor',
      attempts: 96,
      abandons: 29,
      backPresses: 60,
      abandonRatePercent: 30,
    ),
    ExitedActivity(
      slug: 'numeracy:count_the_mangoes',
      title: 'Count the Mangoes',
      source: 'numeracy',
      attempts: 104,
      abandons: 26,
      backPresses: 55,
      abandonRatePercent: 25,
    ),
    ExitedActivity(
      slug: 'healthy_me:my_plate',
      title: 'My Plate',
      source: 'healthy_me',
      attempts: 118,
      abandons: 24,
      backPresses: 49,
      abandonRatePercent: 20,
    ),
    ExitedActivity(
      slug: 'math:build-shape-house',
      title: 'Shape House',
      source: 'math',
      attempts: 79,
      abandons: 19,
      backPresses: 41,
      abandonRatePercent: 24,
    ),
  ],
  quitDepth: [
    CountSlice(label: '0-20', count: 86),
    CountSlice(label: '21-40', count: 321),
    CountSlice(label: '41-60', count: 185),
    CountSlice(label: '61-80', count: 46),
    CountSlice(label: '81-99', count: 4),
  ],
);
