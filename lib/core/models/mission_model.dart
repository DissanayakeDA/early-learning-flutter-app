import 'package:isar_community/isar.dart';

part 'mission_model.g.dart';

@collection
class MissionModel {
  MissionModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String missionId;

  @Index()
  late String themeId;

  late String activityType; // e.g., 'counting_game', 'listening_game', 'sorting_game'
  
  late List<String> learningOutcomes;
  
  int difficulty = 1;

  late List<String> evidenceTypes; // e.g., 'score', 'attempts', 'completion'
  
  int estimatedDurationMinutes = 1;

  // JSON serialization
  factory MissionModel.fromJson(Map<String, dynamic> json) {
    return MissionModel()
      ..missionId = json['mission_id'] as String
      ..themeId = json['theme_id'] as String
      ..activityType = json['activity_type'] as String
      ..learningOutcomes = (json['learning_outcomes'] as List).cast<String>()
      ..difficulty = json['difficulty'] as int? ?? 1
      ..evidenceTypes = (json['evidence_types'] as List).cast<String>()
      ..estimatedDurationMinutes = json['estimated_duration_minutes'] as int? ?? 1;
  }

  Map<String, dynamic> toJson() => {
        'mission_id': missionId,
        'theme_id': themeId,
        'activity_type': activityType,
        'learning_outcomes': learningOutcomes,
        'difficulty': difficulty,
        'evidence_types': evidenceTypes,
        'estimated_duration_minutes': estimatedDurationMinutes,
      };
}
