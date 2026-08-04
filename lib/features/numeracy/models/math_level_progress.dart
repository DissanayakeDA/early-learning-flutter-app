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
    this.flagged = false,
    this.useAlternate = false,
  });

  final String activityId;
  final String slug;
  final String title;
  final int order;
  final bool completed;
  final bool unlocked;
  final int stars;

  /// True once the child has struggled repeatedly on this activity — the
  /// parent has been alerted and the level list should offer an activity-bank
  /// alternate instead of the same scene.
  final bool flagged;

  /// The backend's own answer to "serve the alternate?" for the next play.
  /// `startAttempt` returns the authoritative value; this is the fallback the
  /// level list uses when that call fails.
  final bool useAlternate;

  factory MathLevelProgress.fromJson(Map<String, dynamic> json) {
    return MathLevelProgress(
      activityId: json['activityId'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      unlocked: json['unlocked'] as bool? ?? false,
      stars: json['stars'] as int? ?? 0,
      flagged: json['flagged'] as bool? ?? false,
      useAlternate: json['useAlternate'] as bool? ?? false,
    );
  }
}
