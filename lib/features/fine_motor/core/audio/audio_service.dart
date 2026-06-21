import '../../domain/entities/enums.dart';

/// App voice prompts are intentionally disabled.
///
/// The Sinhala demo videos already contain their own recorded voice.
/// Keeping this service as a safe no-op prevents any extra TTS/app voice
/// from playing over the video audio, without changing the rest of the app.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  bool _enabled = false;

  bool get enabled => _enabled;
  set enabled(bool v) => _enabled = false;

  Future<void> init() async {}

  Future<void> setAppLanguage(AppLanguage language) async {}

  /// Intentionally silent. Video audio still plays through [video_player].
  Future<void> say(String text) async {}

  Future<void> stop() async {}
}
