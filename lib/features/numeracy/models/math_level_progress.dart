/// Mirrors the JSON returned by `GET /math/progress/:childId`.
class MathLevelProgress {
  const MathLevelProgress({
    required this.activityId,
    required this.slug,
    required this.title,
    required this.order,
    required this.completed,
    required this.unlocked,
    required this.stars,
  });

  final String activityId;
  final String slug;
  final String title;
  final int order;
  final bool completed;
  final bool unlocked;
  final int stars;

  factory MathLevelProgress.fromJson(Map<String, dynamic> json) {
    return MathLevelProgress(
      activityId: json['activityId'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      unlocked: json['unlocked'] as bool? ?? false,
      stars: json['stars'] as int? ?? 0,
    );
  }
}
