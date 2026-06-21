class VoiceRecordService {
  VoiceRecordService._();
  static final VoiceRecordService instance = VoiceRecordService._();

  String? lastRecordingPath;

  Future<bool> get hasPermission async => false;

  Future<String?> start(String activityId) async => null;

  Future<String?> stop() async => null;

  Future<bool> isRecording() async => false;

  Future<void> dispose() async {}
}
