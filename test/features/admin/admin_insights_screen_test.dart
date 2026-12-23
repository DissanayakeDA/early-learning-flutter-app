import 'package:early_learning_flutter_app/features/admin/admin_insights_screen.dart';
import 'package:early_learning_flutter_app/features/admin/data/admin_analytics_service.dart';
import 'package:early_learning_flutter_app/features/auth/data/models/auth_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAnalyticsService extends AdminAnalyticsService {
  _FakeAnalyticsService(this.overview);

  final AdminOverview overview;

  @override
  Future<AdminOverview> fetchOverview() async => overview;
}

class _ThrowingAnalyticsService extends AdminAnalyticsService {
  @override
  Future<AdminOverview> fetchOverview() async =>
      throw const AuthException('Could not reach the server.');
}

final _sample = AdminOverview(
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
    FeatureUsage(source: 'letter_practice', plays: 120, timeSeconds: 30000),
  ],
  topActivities: const [
    TopActivities(source: 'stories', items: [
      CountSlice(label: 'The Clever Hare', count: 62),
      CountSlice(label: 'Under the Mango Tree', count: 54),
      CountSlice(label: 'River Friends', count: 41),
    ]),
    TopActivities(source: 'good_habits', items: [
      CountSlice(label: 'Brush Your Teeth', count: 58),
      CountSlice(label: 'Wash Your Hands', count: 49),
    ]),
  ],
  completionsByDay: [
    DayCounts(date: DateTime(2026, 7, 10), counts: const [
      CountSlice(label: 'stories', count: 12),
      CountSlice(label: 'math', count: 8),
    ]),
    DayCounts(date: DateTime(2026, 7, 12), counts: const [
      CountSlice(label: 'stories', count: 20),
      CountSlice(label: 'good_habits', count: 5),
    ]),
    DayCounts(date: DateTime(2026, 7, 14), counts: const [
      CountSlice(label: 'sel', count: 9),
    ]),
  ],
  childrenByAge: const [
    AgeCount(age: 3, count: 420),
    AgeCount(age: 4, count: 610),
    AgeCount(age: 5, count: 540),
    AgeCount(age: null, count: 50),
  ],
);

/// Behaviour payload whose every rate is derivable from its own counts, so the
/// assertions below check the screen's arithmetic rather than echoing it.
const _behavior = BehaviorSummary(
  attempts: 1000,
  completedPlays: 800,
  backPresses: 1200,
  rapidBacks: 150,
  abandons: 200,
  retries: 300,
  abandonRatePercent: 20,
  signalMix: [
    CountSlice(label: 'BACK_PRESSED', count: 1200),
    CountSlice(label: 'RAPID_BACK', count: 150),
    CountSlice(label: 'ACTIVITY_ABANDONED', count: 200),
    CountSlice(label: 'RETRY_AFTER_FAIL', count: 300),
  ],
  byFeature: [
    FeatureBehavior(
      source: 'fine_motor',
      attempts: 500,
      backPresses: 800,
      rapidBacks: 100,
      abandons: 140,
      retries: 200,
      backPer100Attempts: 160.0,
      abandonRatePercent: 28,
    ),
    FeatureBehavior(
      source: 'stories',
      attempts: 500,
      backPresses: 400,
      rapidBacks: 50,
      abandons: 60,
      retries: 100,
      backPer100Attempts: 80.0,
      abandonRatePercent: 12,
    ),
  ],
  topExitedActivities: [
    ExitedActivity(
      slug: 'fine_motor:tracing_curves',
      title: 'Tracing Curves',
      source: 'fine_motor',
      attempts: 200,
      abandons: 60,
      backPresses: 120,
      abandonRatePercent: 30,
    ),
  ],
  quitDepth: [
    CountSlice(label: '0-20', count: 30),
    CountSlice(label: '21-40', count: 100),
    CountSlice(label: '41-60', count: 50),
    CountSlice(label: '61-80', count: 18),
    CountSlice(label: '81-99', count: 2),
  ],
);

/// [_sample] plus the behaviour rollup, kept separate so the usage-chart
/// assertions stay unaffected by the extra cards.
final _sampleWithBehavior = AdminOverview(
  institutes: _sample.institutes,
  users: _sample.users,
  children: _sample.children,
  usersByRole: _sample.usersByRole,
  activeChildren: _sample.activeChildren,
  inactiveChildren: _sample.inactiveChildren,
  activeWindowDays: _sample.activeWindowDays,
  featureUsage: _sample.featureUsage,
  topActivities: _sample.topActivities,
  completionsByDay: _sample.completionsByDay,
  childrenByAge: _sample.childrenByAge,
  behavior: _behavior,
);

void main() {
  testWidgets('insights screen renders bars, dots, donut, meter and tiles',
      (tester) async {
    // Tall viewport so the lazy ListView builds every chart card.
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: AdminInsightsScreen(service: _FakeAnalyticsService(_sample)),
    ));
    await tester.pumpAndSettle();

    // Stat tiles.
    expect(find.text('Institutes'), findsOneWidget);
    expect(find.text('Total plays'), findsOneWidget);

    // One card per form: trend, feature bars, session dot plot, role donut,
    // meter, age columns.
    expect(find.text('Daily activity'), findsOneWidget);
    expect(find.text('Most used features'), findsOneWidget);
    expect(find.text('Avg session length'), findsOneWidget);
    expect(find.text('Users by role'), findsOneWidget);
    expect(find.text('Account status'), findsOneWidget);
    expect(find.text('Children by age'), findsOneWidget);

    // Every feature appears in the bar chart, the dot plot, and (for sources
    // with completions) the trend legend — no folding into "Other".
    expect(find.text('Stories'), findsNWidgets(3));
    expect(find.text('Letter Practice'), findsNWidgets(2));
    expect(find.text('Other'), findsNothing);
    expect(find.text('Institute Admins'), findsOneWidget);

    // Trend legend carries sources absent from featureUsage (math, sel).
    expect(find.text('Math'), findsOneWidget);
    expect(find.text('SEL'), findsOneWidget);

    // Age columns: value on the cap, ordered bucket labels, null bucket last.
    expect(find.text('4 yrs'), findsOneWidget);
    expect(find.text('610'), findsOneWidget);
    expect(find.text('Not set'), findsOneWidget);

    // Dot plot carries direct duration values: 90000s / 414 plays ≈ 3.6 min.
    expect(find.text('3.6 min'), findsOneWidget);

    // Active-rate meter: 1430 of 1620 children ≈ 88%, with legend rows.
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);

    // Top-activity bar cards with direct value labels.
    expect(find.text('Top Stories'), findsOneWidget);
    expect(find.text('Top Good Habits'), findsOneWidget);
    expect(find.text('The Clever Hare'), findsOneWidget);
    expect(find.text('62'), findsOneWidget);
  });

  testWidgets('behaviour block renders rates derived from the counts',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: AdminInsightsScreen(
        service: _FakeAnalyticsService(_sampleWithBehavior),
      ),
    ));
    await tester.pumpAndSettle();

    // Its own section, distinct from the usage charts above.
    expect(find.text('Behaviour'), findsOneWidget);

    // Headline counters, including the platform-wide unfinished share.
    expect(find.text('Back presses'), findsOneWidget);
    expect(find.text('1200'), findsOneWidget);
    expect(find.text('Left unfinished'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('Impatient taps'), findsOneWidget);
    expect(find.text('Retries'), findsOneWidget);

    // One card per question the block answers.
    expect(find.text('Least finished features'), findsOneWidget);
    expect(find.text('Back taps per 100 opens'), findsOneWidget);
    expect(find.text('Where children give up'), findsOneWidget);
    expect(find.text('Most abandoned activities'), findsOneWidget);

    // Exit rates are shown as rates, so the heavily played feature does not
    // automatically lead: both have 500 attempts but 28% vs 12%.
    expect(find.text('28%'), findsOneWidget);
    expect(find.text('12%'), findsOneWidget);

    // Back taps normalised per 100 opens: 800/500 and 400/500.
    expect(find.text('160'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);

    // Drop-off bands, ordered, with the value on the column cap.
    expect(find.text('21-40%'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);

    // The worst activity carries both its count and its share of opens.
    expect(find.text('Tracing Curves'), findsOneWidget);
    expect(find.text('60 · 30%'), findsOneWidget);
  });

  testWidgets('behaviour block is absent when nothing has been recorded',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // _sample carries no behaviour payload at all.
    await tester.pumpWidget(MaterialApp(
      home: AdminInsightsScreen(service: _FakeAnalyticsService(_sample)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Behaviour'), findsNothing);
    expect(find.text('Least finished features'), findsNothing);
    expect(find.text('Where children give up'), findsNothing);
    // The usage charts are unaffected.
    expect(find.text('Most used features'), findsOneWidget);
  });

  testWidgets('empty platform falls back to sample data', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const empty = AdminOverview(
      institutes: 0,
      users: 0,
      children: 0,
      usersByRole: [],
      activeChildren: 0,
      inactiveChildren: 0,
      activeWindowDays: 30,
      featureUsage: [],
      topActivities: [],
    );
    await tester.pumpWidget(MaterialApp(
      home: AdminInsightsScreen(service: _FakeAnalyticsService(empty)),
    ));
    await tester.pumpAndSettle();

    // The demo dataset renders with the expected platform counts and no
    // sample-data banner.
    expect(find.textContaining('Sample data'), findsNothing);
    // 120 accounts (stat tile + role-donut total) and 135 children.
    expect(find.text('120'), findsNWidgets(2));
    expect(find.text('135'), findsOneWidget);
    expect(find.text('Daily activity'), findsOneWidget);
    expect(find.text('Most used features'), findsOneWidget);
    expect(find.text('Children by age'), findsOneWidget);
  });

  testWidgets('error view offers a sample-data preview', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: AdminInsightsScreen(service: _ThrowingAnalyticsService()),
    ));
    await tester.pumpAndSettle();

    // The error stays honest and first-class…
    expect(find.textContaining('Could not reach'), findsOneWidget);

    // …but the charts are previewable behind an explicit opt-in.
    await tester.tap(find.text('View sample data'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sample data'), findsNothing);
    expect(find.text('Institutes'), findsOneWidget);
    expect(find.text('Daily activity'), findsOneWidget);
  });
}
