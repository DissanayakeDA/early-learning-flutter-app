/// Mirrors the JSON returned by `GET /math/summary/:childId`.
class MathSummary {
  const MathSummary({required this.childName, required this.points});

  final String childName;
  final int points;

  factory MathSummary.fromJson(Map<String, dynamic> json) {
    return MathSummary(
      childName: json['childName'] as String? ?? '',
      points: json['points'] as int? ?? 0,
    );
  }
}
