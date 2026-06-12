import 'health_activity.dart';

class HealthModule {
  final String id;
  final String title;
  final String sinhalaTitle;
  final String icon; // Emoji character or asset icon path
  final String description;
  final List<HealthActivity> activities;
  final bool isLocked;

  HealthModule({
    required this.id,
    required this.title,
    required this.sinhalaTitle,
    required this.icon,
    required this.description,
    required this.activities,
    this.isLocked = false,
  });

  double get progress {
    if (activities.isEmpty) return 0.0;
    final completedCount = activities.where((a) => a.isCompleted).length;
    return completedCount / activities.length;
  }
}
