import 'package:early_learning_flutter_app/features/admin/admin_insights_screen.dart';
import 'package:early_learning_flutter_app/features/admin/data/admin_analytics_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAnalyticsService extends AdminAnalyticsService {
  _FakeAnalyticsService(this.overview);

  final AdminOverview overview;

  @override
  Future<AdminOverview> fetchOverview() async => overview;
}

const _sample = AdminOverview(
  institutes: 4,
  users: 1830,
  children: 1620,
  usersByRole: [
    CountSlice(label: 'PARENT', count: 1500),
    CountSlice(label: 'TEACHER', count: 280),
    CountSlice(label: 'INSTITUTE_ADMIN', count: 45),
    CountSlice(label: 'SUPER_ADMIN', count: 5),
  ],
  activeChildren: 1430,
  inactiveChildren: 190,
  activeWindowDays: 30,
  featureUsage: [
    FeatureUsage(source: 'stories', plays: 414, timeSeconds: 90000),
    FeatureUsage(source: 'good_habits', plays: 360, timeSeconds: 71000),
    FeatureUsage(source: 'little_explorer', plays: 353, timeSeconds: 66000),
    FeatureUsage(source: 'healthy_me', plays: 352, timeSeconds: 61000),
    FeatureUsage(source: 'fine_motor', plays: 349, timeSeconds: 52000),
    FeatureUsage(source: 'letter_practice', plays: 120, timeSeconds: 30000),
  ],
  topActivities: [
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
);

void main() {
  testWidgets('insights screen renders donuts, bars and stat tiles',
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

    // Donut cards with prettified labels.
    expect(find.text('Most used features'), findsOneWidget);
    expect(find.text('Users by role'), findsOneWidget);
    expect(find.text('Account status'), findsOneWidget);
    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Institute Admins'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    // Sixth feature folds into "Other".
    expect(find.text('Other'), findsOneWidget);
    expect(find.text('Letter Practice'), findsNothing);

    // Top-activity bar cards with direct value labels.
    expect(find.text('Top Stories'), findsOneWidget);
    expect(find.text('Top Good Habits'), findsOneWidget);
    expect(find.text('The Clever Hare'), findsOneWidget);
    expect(find.text('62'), findsOneWidget);
  });

  testWidgets('insights screen copes with an empty platform', (tester) async {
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

    expect(find.textContaining('No usage recorded yet'), findsOneWidget);
  });
}
