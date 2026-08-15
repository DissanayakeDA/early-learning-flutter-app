/// Mirrors the JSON returned by `POST /math/progress/:childId/attempt-start`.
///
/// Sent when the child opens (or replays) a numeracy activity, so the backend
/// can count the play as an attempt and tell the app which version to load.
class MathAttemptStart {
  const MathAttemptStart({
    required this.attemptNo,
    required this.useAlternate,
  });

  /// 1-based count of plays of this activity since the last clean run.
  final int attemptNo;

  /// True once the child has struggled repeatedly — load the activity-bank
  /// alternate instead of the activity they keep getting stuck on.
  final bool useAlternate;

  factory MathAttemptStart.fromJson(Map<String, dynamic> json) {
    return MathAttemptStart(
      attemptNo: json['attemptNo'] as int? ?? 1,
      useAlternate: json['useAlternate'] as bool? ?? false,
    );
  }
}
