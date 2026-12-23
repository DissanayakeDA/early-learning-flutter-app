import 'package:isar_community/isar.dart';

part 'mission_record.g.dart';

@collection
class MissionRecord {
  MissionRecord();

  Id id = Isar.autoIncrement;

  @Index()
  late String missionId;

  @Index()
  late String themeId;

  late String childId;

  int score = 0;
  int attempts = 0;
  bool isCompleted = false;
  
  late DateTime lastPlayedAt;
  
  int durationSeconds = 0;

  // Paths to locally saved artifacts if any (e.g. voice recording, drawing)
  String? artifactLocalPath;
  
  // URL on server if synced
  String? artifactRemoteUrl;

  bool isSynced = false;

  // JSON serialization
  factory MissionRecord.fromJson(Map<String, dynamic> json) {
    return MissionRecord()
      ..missionId = json['mission_id'] as String
      ..themeId = json['theme_id'] as String
      ..childId = json['child_id'] as String
      ..score = json['score'] as int? ?? 0
      ..attempts = json['attempts'] as int? ?? 0
      ..isCompleted = json['is_completed'] as bool? ?? false
      ..lastPlayedAt = DateTime.parse(json['last_played_at'] as String)
      ..durationSeconds = json['duration_seconds'] as int? ?? 0
      ..artifactLocalPath = json['artifact_local_path'] as String?
      ..artifactRemoteUrl = json['artifact_remote_url'] as String?
      ..isSynced = json['is_synced'] as bool? ?? false;
  }

  Map<String, dynamic> toJson() => {
        'mission_id': missionId,
        'theme_id': themeId,
        'child_id': childId,
        'score': score,
        'attempts': attempts,
        'is_completed': isCompleted,
        'last_played_at': lastPlayedAt.toIso8601String(),
        'duration_seconds': durationSeconds,
        'artifact_local_path': artifactLocalPath,
        'artifact_remote_url': artifactRemoteUrl,
        'is_synced': isSynced,
      };
}
