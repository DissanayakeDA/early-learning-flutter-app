import 'explorer_activity.dart';

class ExplorerZone {
  ExplorerZone({
    required this.id,
    required this.title,
    required this.englishTitle,
    required this.icon,
    required this.description,
    required this.color,
    required this.activities,
  });

  final String id;
  final String title;
  final String englishTitle;
  final String icon;
  final String description;
  final int color;
  final List<ExplorerActivity> activities;

  double get progress {
    if (activities.isEmpty) return 0;
    return activities.where((activity) => activity.isCompleted).length /
        activities.length;
  }
}
