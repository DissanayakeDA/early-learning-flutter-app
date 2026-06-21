import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../../features/auth/data/services/auth_service.dart';

/// Reads the activity-usage metering behind the parent progress dashboard:
/// per child, how many times each activity was played and how long in total.
/// Backed by `GET /activity-usage/:childId/summary` (parent-owned). Usage rows
/// are written server-side from the math/sel/activities completion paths.
class ProgressService {
  ProgressService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// GET /activity-usage/:childId/summary
  Future<ChildUsageSummary> fetchSummary(String childId) async {
    final token = await _authService.readToken();
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/activity-usage/$childId/summary'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProgressServiceException(
          'Could not load progress (HTTP ${response.statusCode}).');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ChildUsageSummary.fromJson(json);
  }
}

class ProgressServiceException implements Exception {
  const ProgressServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Aggregated usage for one child: overall totals plus per-activity and
/// per-feature-group breakdowns.
class ChildUsageSummary {
  const ChildUsageSummary({
    required this.totalPlays,
    required this.totalTimeSeconds,
    required this.bySource,
    required this.activities,
  });

  final int totalPlays;
  final int totalTimeSeconds;
  final List<SourceUsage> bySource;
  final List<ActivityUsageItem> activities;

  bool get isEmpty => activities.isEmpty;

  factory ChildUsageSummary.fromJson(Map<String, dynamic> json) {
    return ChildUsageSummary(
      totalPlays: (json['totalPlays'] as num?)?.toInt() ?? 0,
      totalTimeSeconds: (json['totalTimeSeconds'] as num?)?.toInt() ?? 0,
      bySource: ((json['bySource'] as List<dynamic>?) ?? const [])
          .map((e) => SourceUsage.fromJson(e as Map<String, dynamic>))
          .toList(),
      activities: ((json['activities'] as List<dynamic>?) ?? const [])
          .map((e) => ActivityUsageItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static const empty = ChildUsageSummary(
    totalPlays: 0,
    totalTimeSeconds: 0,
    bySource: [],
    activities: [],
  );
}

/// One activity's lifetime usage for a child.
class ActivityUsageItem {
  const ActivityUsageItem({
    required this.slug,
    required this.title,
    required this.source,
    required this.playCount,
    required this.totalTimeSeconds,
    required this.lastPlayedAt,
  });

  final String slug;
  final String title;
  final String source;
  final int playCount;
  final int totalTimeSeconds;
  final DateTime? lastPlayedAt;

  factory ActivityUsageItem.fromJson(Map<String, dynamic> json) {
    final last = json['lastPlayedAt'] as String?;
    return ActivityUsageItem(
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      source: json['source'] as String? ?? '',
      playCount: (json['playCount'] as num?)?.toInt() ?? 0,
      totalTimeSeconds: (json['totalTimeSeconds'] as num?)?.toInt() ?? 0,
      lastPlayedAt: last != null ? DateTime.tryParse(last) : null,
    );
  }
}

/// Roll-up of usage for one feature group (e.g. "math", "stories").
class SourceUsage {
  const SourceUsage({
    required this.source,
    required this.playCount,
    required this.totalTimeSeconds,
  });

  final String source;
  final int playCount;
  final int totalTimeSeconds;

  factory SourceUsage.fromJson(Map<String, dynamic> json) {
    return SourceUsage(
      source: json['source'] as String? ?? '',
      playCount: (json['playCount'] as num?)?.toInt() ?? 0,
      totalTimeSeconds: (json['totalTimeSeconds'] as num?)?.toInt() ?? 0,
    );
  }
}
