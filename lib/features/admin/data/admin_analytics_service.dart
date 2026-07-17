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
    );
  }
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
