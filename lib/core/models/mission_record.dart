import 'dart:math';

import 'package:isar/isar.dart';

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

  // Failed/wrong tries within this session. Together with [attempts] this lets the
  // backend report how hard an activity was for the child.
  int failedAttempts = 0;

  // Which learning area this record belongs to — drives the per-domain analytics.
  // One of: MATH, LITERACY, HEALTH, EXPLORER, GENERAL (mirrors backend LearningDomain).
  String domain = 'GENERAL';

  late DateTime lastPlayedAt;

  int durationSeconds = 0;

  // Paths to locally saved artifacts if any (e.g. voice recording, drawing)
  String? artifactLocalPath;

  // URL on server if synced
  String? artifactRemoteUrl;

  // Stable id minted once on the device. The analytics sync is keyed on it so a
  // record that is pushed more than once is never double-counted server-side.
  String clientRecordId = _generateClientRecordId();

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
      ..failedAttempts = json['failed_attempts'] as int? ?? 0
      ..domain = json['domain'] as String? ?? 'GENERAL'
      ..lastPlayedAt = DateTime.parse(json['last_played_at'] as String)
      ..durationSeconds = json['duration_seconds'] as int? ?? 0
      ..artifactLocalPath = json['artifact_local_path'] as String?
      ..artifactRemoteUrl = json['artifact_remote_url'] as String?
      ..clientRecordId =
          json['client_record_id'] as String? ?? _generateClientRecordId()
      ..isSynced = json['is_synced'] as bool? ?? false;
  }

  Map<String, dynamic> toJson() => {
        'mission_id': missionId,
        'theme_id': themeId,
        'child_id': childId,
        'score': score,
        'attempts': attempts,
        'is_completed': isCompleted,
        'failed_attempts': failedAttempts,
        'domain': domain,
        'last_played_at': lastPlayedAt.toIso8601String(),
        'duration_seconds': durationSeconds,
        'artifact_local_path': artifactLocalPath,
        'artifact_remote_url': artifactRemoteUrl,
        'client_record_id': clientRecordId,
        'is_synced': isSynced,
      };
}

/// A reasonably-unique id without pulling in the `uuid` package: microsecond
/// timestamp plus a random suffix. Uniqueness only needs to hold within one
/// device's unsynced records, which this comfortably satisfies.
String _generateClientRecordId() {
  final ts = DateTime.now().microsecondsSinceEpoch;
  final rand = Random().nextInt(1 << 32);
  return 'r_${ts}_$rand';
}
