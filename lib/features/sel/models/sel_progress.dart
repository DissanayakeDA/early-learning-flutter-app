/// Mirrors one entry from `GET /sel/progress/:childId`.
class SelActivityProgress {
  const SelActivityProgress({
    required this.slug,
    required this.completed,
  });

  final String slug;
  final bool completed;

  factory SelActivityProgress.fromJson(Map<String, dynamic> json) {
    return SelActivityProgress(
      slug: json['slug'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
    );
  }
}
