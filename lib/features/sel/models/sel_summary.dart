/// Mirrors the JSON returned by `GET /sel/summary/:childId`.
class SelSummary {
  const SelSummary({
    required this.childName,
    required this.points,
    this.completedActivities = 0,
    this.totalActivities = 0,
  });

  final String childName;
  final int points;
  final int completedActivities;
  final int totalActivities;

  /// Percentage of SEL activities completed, 0-100.
  int get completionPercent {
    if (totalActivities == 0) return 0;
    return ((completedActivities / totalActivities) * 100).round();
  }

  factory SelSummary.fromJson(Map<String, dynamic> json) {
    return SelSummary(
      childName: json['childName'] as String? ?? '',
      points: json['points'] as int? ?? 0,
      completedActivities: json['completedActivities'] as int? ?? 0,
      totalActivities: json['totalActivities'] as int? ?? 0,
    );
  }
}
