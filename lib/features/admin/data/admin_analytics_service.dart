import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../auth/data/models/auth_models.dart';
import '../../auth/data/services/auth_service.dart';

/// Platform-wide aggregates behind the super-admin insights charts.
/// Mirrors the response of GET /analytics/admin/overview.
class AdminOverview {
  const AdminOverview({
    required this.institutes,
    required this.users,
    required this.children,
    required this.usersByRole,
    required this.activeChildren,
    required this.inactiveChildren,
    required this.activeWindowDays,
    required this.featureUsage,
    required this.topActivities,
    this.completionsByDay = const [],
    this.childrenByAge = const [],
    this.behavior = const BehaviorSummary(),
  });

  final int institutes;
  final int users;
  final int children;
  final List<CountSlice> usersByRole;
  final int activeChildren;
  final int inactiveChildren;
  final int activeWindowDays;
  final List<FeatureUsage> featureUsage;
  final List<TopActivities> topActivities;

  /// Daily activity-completion counts per feature source (the trend chart).
  /// Sparse — days with no completions are absent; empty on older backends.
  final List<DayCounts> completionsByDay;

  /// Children grouped by age; null age = profiles without an age set.
  final List<AgeCount> childrenByAge;

  /// Navigation/frustration rollup; empty on backends that predate it.
  final BehaviorSummary behavior;

  factory AdminOverview.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? const {};
    final status = json['accountStatus'] as Map<String, dynamic>? ?? const {};
    return AdminOverview(
      institutes: (totals['institutes'] as num?)?.toInt() ?? 0,
      users: (totals['users'] as num?)?.toInt() ?? 0,
      children: (totals['children'] as num?)?.toInt() ?? 0,
      usersByRole: [
        for (final e in json['usersByRole'] as List<dynamic>? ?? const [])
          CountSlice(
            label: (e as Map<String, dynamic>)['role'] as String? ?? '?',
            count: (e['count'] as num?)?.toInt() ?? 0,
          ),
      ],
      activeChildren: (status['active'] as num?)?.toInt() ?? 0,
      inactiveChildren: (status['inactive'] as num?)?.toInt() ?? 0,
      activeWindowDays: (status['windowDays'] as num?)?.toInt() ?? 30,
      featureUsage: [
        for (final e in json['featureUsage'] as List<dynamic>? ?? const [])
          FeatureUsage.fromJson(e as Map<String, dynamic>),
      ],
      topActivities: [
        for (final e in json['topActivities'] as List<dynamic>? ?? const [])
          TopActivities.fromJson(e as Map<String, dynamic>),
      ],
      completionsByDay: [
        for (final e in json['completionsByDay'] as List<dynamic>? ?? const [])
          DayCounts.fromJson(e as Map<String, dynamic>),
      ],
      childrenByAge: [
        for (final e in json['childrenByAge'] as List<dynamic>? ?? const [])
          AgeCount(
            age: ((e as Map<String, dynamic>)['age'] as num?)?.toInt(),
            count: (e['count'] as num?)?.toInt() ?? 0,
          ),
      ],
      behavior: BehaviorSummary.fromJson(
        json['behavior'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

/// Platform-wide behavioural rollup: back presses, mid-activity exits,
/// impatient double-taps and retries after a wrong answer.
///
/// An *attempt* is one time a child opened an activity; it either completed or
/// was abandoned, so `attempts = completedPlays + abandons`. Every rate below
/// divides by attempts, which is why none of them can exceed 100%.
class BehaviorSummary {
  const BehaviorSummary({
    this.attempts = 0,
    this.completedPlays = 0,
    this.backPresses = 0,
    this.rapidBacks = 0,
    this.abandons = 0,
    this.retries = 0,
    this.abandonRatePercent,
    this.signalMix = const [],
    this.byFeature = const [],
    this.topExitedActivities = const [],
    this.quitDepth = const [],
  });

  final int attempts;
  final int completedPlays;
  final int backPresses;
  final int rapidBacks;
  final int abandons;
  final int retries;

  /// Share of attempts left unfinished; null when nothing has been attempted.
  final int? abandonRatePercent;

  /// Signal counts by event type; [CountSlice.label] holds the type key.
  final List<CountSlice> signalMix;

  final List<FeatureBehavior> byFeature;
  final List<ExitedActivity> topExitedActivities;

  /// How far in children were when they left; [CountSlice.label] is the
  /// progress band ("21-40"), ordered shallowest first.
  final List<CountSlice> quitDepth;

  /// Whether there is anything to draw — the cards are hidden otherwise.
  bool get hasData => attempts > 0 && signalMix.isNotEmpty;

  factory BehaviorSummary.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? const {};
    return BehaviorSummary(
      attempts: (totals['attempts'] as num?)?.toInt() ?? 0,
      completedPlays: (totals['completedPlays'] as num?)?.toInt() ?? 0,
      backPresses: (totals['backPresses'] as num?)?.toInt() ?? 0,
      rapidBacks: (totals['rapidBacks'] as num?)?.toInt() ?? 0,
      abandons: (totals['abandons'] as num?)?.toInt() ?? 0,
      retries: (totals['retries'] as num?)?.toInt() ?? 0,
      abandonRatePercent: (totals['abandonRatePercent'] as num?)?.toInt(),
      signalMix: [
        for (final e in json['signalMix'] as List<dynamic>? ?? const [])
          CountSlice(
            label: (e as Map<String, dynamic>)['type'] as String? ?? '?',
            count: (e['count'] as num?)?.toInt() ?? 0,
          ),
      ],
      byFeature: [
        for (final e in json['byFeature'] as List<dynamic>? ?? const [])
          FeatureBehavior.fromJson(e as Map<String, dynamic>),
      ],
      topExitedActivities: [
        for (final e
            in json['topExitedActivities'] as List<dynamic>? ?? const [])
          ExitedActivity.fromJson(e as Map<String, dynamic>),
      ],
      quitDepth: [
        for (final e in json['quitDepth'] as List<dynamic>? ?? const [])
          CountSlice(
            label: (e as Map<String, dynamic>)['bucket'] as String? ?? '?',
            count: (e['count'] as num?)?.toInt() ?? 0,
          ),
      ],
    );
  }
}

/// One feature's behavioural profile — the "which areas frustrate children"
/// row. Rates are null when the feature has no recorded attempts.
class FeatureBehavior {
  const FeatureBehavior({
    required this.source,
    required this.attempts,
    required this.backPresses,
    required this.rapidBacks,
    required this.abandons,
    required this.retries,
    this.backPer100Attempts,
    this.abandonRatePercent,
  });

  final String source;
  final int attempts;
  final int backPresses;
  final int rapidBacks;
  final int abandons;
  final int retries;
  final double? backPer100Attempts;
  final int? abandonRatePercent;

  factory FeatureBehavior.fromJson(Map<String, dynamic> json) =>
      FeatureBehavior(
        source: json['source'] as String? ?? '?',
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        backPresses: (json['backPresses'] as num?)?.toInt() ?? 0,
        rapidBacks: (json['rapidBacks'] as num?)?.toInt() ?? 0,
        abandons: (json['abandons'] as num?)?.toInt() ?? 0,
        retries: (json['retries'] as num?)?.toInt() ?? 0,
        backPer100Attempts: (json['backPer100Attempts'] as num?)?.toDouble(),
        abandonRatePercent: (json['abandonRatePercent'] as num?)?.toInt(),
      );
}

/// An activity children leave unfinished most often.
class ExitedActivity {
  const ExitedActivity({
    required this.slug,
    required this.title,
    required this.source,
    required this.attempts,
    required this.abandons,
    required this.backPresses,
    this.abandonRatePercent,
  });

  final String slug;
  final String title;
  final String source;
  final int attempts;
  final int abandons;
  final int backPresses;
  final int? abandonRatePercent;

  factory ExitedActivity.fromJson(Map<String, dynamic> json) => ExitedActivity(
        slug: json['slug'] as String? ?? '?',
        title: json['title'] as String? ?? '?',
        source: json['source'] as String? ?? '?',
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        abandons: (json['abandons'] as num?)?.toInt() ?? 0,
        backPresses: (json['backPresses'] as num?)?.toInt() ?? 0,
        abandonRatePercent: (json['abandonRatePercent'] as num?)?.toInt(),
      );
}

/// One day of the completion trend: per-source counts for a calendar date.
class DayCounts {
  const DayCounts({required this.date, required this.counts});

  final DateTime date;

  /// Per-source completion counts; [CountSlice.label] holds the source key.
  final List<CountSlice> counts;

  factory DayCounts.fromJson(Map<String, dynamic> json) => DayCounts(
        date: DateTime.tryParse(json['date'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        counts: [
          for (final e in json['counts'] as List<dynamic>? ?? const [])
            CountSlice(
              label: (e as Map<String, dynamic>)['source'] as String? ?? '?',
              count: (e['count'] as num?)?.toInt() ?? 0,
            ),
        ],
      );
}

/// One age bucket of the children distribution; null age = not set.
class AgeCount {
  const AgeCount({required this.age, required this.count});

  final int? age;
  final int count;
}

/// One labelled count — a donut slice.
class CountSlice {
  const CountSlice({required this.label, required this.count});

  final String label;
  final int count;
}

class FeatureUsage {
  const FeatureUsage({
    required this.source,
    required this.plays,
    required this.timeSeconds,
  });

  final String source;
  final int plays;
  final int timeSeconds;

  factory FeatureUsage.fromJson(Map<String, dynamic> json) => FeatureUsage(
        source: json['source'] as String? ?? '?',
        plays: (json['plays'] as num?)?.toInt() ?? 0,
        timeSeconds: (json['timeSeconds'] as num?)?.toInt() ?? 0,
      );
}

class TopActivities {
  const TopActivities({required this.source, required this.items});

  final String source;
  final List<CountSlice> items;

  factory TopActivities.fromJson(Map<String, dynamic> json) => TopActivities(
        source: json['source'] as String? ?? '?',
        items: [
          for (final e in json['items'] as List<dynamic>? ?? const [])
            CountSlice(
              label: (e as Map<String, dynamic>)['title'] as String? ?? '?',
              count: (e['plays'] as num?)?.toInt() ?? 0,
            ),
        ],
      );
}

/// Fetches the super-admin overview. Reuses [AuthService]'s persisted token;
/// errors surface as [AuthException] to match the rest of the admin screens.
class AdminAnalyticsService {
  AdminAnalyticsService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _auth = authService ?? AuthService();

  final http.Client _client;
  final AuthService _auth;

  /// GET /analytics/admin/overview
  Future<AdminOverview> fetchOverview() async {
    final token = await _auth.readToken();
    final uri = Uri.parse('${ApiConfig.baseUrl}/analytics/admin/overview');

    final http.Response response;
    try {
      response = await _client.get(uri, headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      }).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const AuthException(
        'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. (Server timed out — is it running?)',
      );
    } catch (_) {
      throw const AuthException(
        'සම්බන්ධ විය නොහැක. ඔබගේ අන්තර්ජාල සම්බන්ධතාවය පරීක්ෂා කරන්න.\n'
        '(Could not reach the server.)',
      );
    }

    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AdminOverview.fromJson(decoded);
    }
    final message = decoded['message'];
    throw AuthException(
      message is String && message.isNotEmpty
          ? message
          : message is List && message.isNotEmpty
              ? message.map((e) => e.toString()).join('\n')
              : 'Something went wrong (HTTP ${response.statusCode}).',
    );
  }
}
