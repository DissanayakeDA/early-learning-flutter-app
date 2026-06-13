// Plain data models mirroring the analytics endpoints
// (GET /analytics/children/:childId/summary and .../report).

/// Headline totals across every learning area.
class ChildSummary {
  const ChildSummary({
    required this.totalPoints,
    required this.totalActivities,
    required this.activitiesCompleted,
    required this.totalSessions,
    required this.totalTimeSeconds,
    required this.overallSuccessRate,
  });

  final int totalPoints;
  final int totalActivities;
  final int activitiesCompleted;
  final int totalSessions;
  final int totalTimeSeconds;
  final double overallSuccessRate; // 0..1

  factory ChildSummary.fromJson(Map<String, dynamic> json) {
    return ChildSummary(
      totalPoints: _int(json['totalPoints']),
      totalActivities: _int(json['totalActivities']),
      activitiesCompleted: _int(json['activitiesCompleted']),
      totalSessions: _int(json['totalSessions']),
      totalTimeSeconds: _int(json['totalTimeSeconds']),
      overallSuccessRate: _double(json['overallSuccessRate']),
    );
  }

  static const empty = ChildSummary(
    totalPoints: 0,
    totalActivities: 0,
    activitiesCompleted: 0,
    totalSessions: 0,
    totalTimeSeconds: 0,
    overallSuccessRate: 0,
  );
}

/// One learning area's aggregated stats plus its rule-based verdict.
class DomainStat {
  const DomainStat({
    required this.domain,
    required this.sessions,
    required this.passes,
    required this.successRate,
    required this.avgTriesToPass,
    required this.avgDurationSeconds,
    required this.points,
    required this.level,
    required this.message,
  });

  final String domain; // MATH | LITERACY | HEALTH | EXPLORER | GENERAL
  final int sessions;
  final int passes;
  final double successRate; // 0..1
  final double avgTriesToPass;
  final int avgDurationSeconds;
  final int points;
  final String level; // strength | steady | focus
  final String message;

  factory DomainStat.fromJson(Map<String, dynamic> json) {
    return DomainStat(
      domain: json['domain'] as String? ?? 'GENERAL',
      sessions: _int(json['sessions']),
      passes: _int(json['passes']),
      successRate: _double(json['successRate']),
      avgTriesToPass: _double(json['avgTriesToPass']),
      avgDurationSeconds: _int(json['avgDurationSeconds']),
      points: _int(json['points']),
      level: json['level'] as String? ?? 'steady',
      message: json['message'] as String? ?? '',
    );
  }
}

/// The full report payload: per-domain stats split into strengths / focus areas.
class ChildReport {
  const ChildReport({
    required this.domains,
    required this.strengths,
    required this.focusAreas,
  });

  final List<DomainStat> domains;
  final List<DomainStat> strengths;
  final List<DomainStat> focusAreas;

  factory ChildReport.fromJson(Map<String, dynamic> json) {
    List<DomainStat> parse(String key) =>
        (json[key] as List<dynamic>? ?? const [])
            .map((e) => DomainStat.fromJson(e as Map<String, dynamic>))
            .toList();
    return ChildReport(
      domains: parse('domains'),
      strengths: parse('strengths'),
      focusAreas: parse('focusAreas'),
    );
  }

  static const empty = ChildReport(domains: [], strengths: [], focusAreas: []);
}

int _int(dynamic v) => (v as num?)?.toInt() ?? 0;
double _double(dynamic v) => (v as num?)?.toDouble() ?? 0;
