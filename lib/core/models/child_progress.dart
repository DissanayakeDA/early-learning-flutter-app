import 'package:isar_community/isar.dart';

part 'child_progress.g.dart';

@collection
class ChildProgress {
  ChildProgress();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String childId;

  late List<String> completedThemes;
  
  // E.g. {"Healthy Helper": 1, "Number Explorer": 2}
  // Isar doesn't natively support Map<String, int>, so we can store it as JSON string or two lists
  late List<String> badgeNames;
  late List<int> badgeCounts;

  int totalScore = 0;

  // JSON serialization
  factory ChildProgress.fromJson(Map<String, dynamic> json) {
    return ChildProgress()
      ..childId = json['child_id'] as String
      ..completedThemes = (json['completed_themes'] as List).cast<String>()
      ..badgeNames = (json['badge_names'] as List).cast<String>()
      ..badgeCounts = (json['badge_counts'] as List).cast<int>()
      ..totalScore = json['total_score'] as int? ?? 0;
  }

  Map<String, dynamic> toJson() => {
        'child_id': childId,
        'completed_themes': completedThemes,
        'badge_names': badgeNames,
        'badge_counts': badgeCounts,
        'total_score': totalScore,
      };
}
