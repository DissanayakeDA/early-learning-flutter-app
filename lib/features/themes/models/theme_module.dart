import 'theme_activity.dart';

class ThemeModule {
  final String id;
  final String title;
  final String sinhalaTitle;
  final String icon; // Emoji character or asset icon path
  final String? background;
  final String description;
  final List<ThemeActivity> activities;
  final bool isLocked;

  ThemeModule({
    required this.id,
    required this.title,
    required this.sinhalaTitle,
    required this.icon,
    this.background,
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
