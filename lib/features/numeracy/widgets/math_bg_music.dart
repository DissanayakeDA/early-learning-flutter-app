import 'package:audioplayers/audioplayers.dart';
import '../../../core/assets/app_assets.dart';

/// Singleton background music player for the math activity environment.
/// Plays `nature_bg.mp3` on loop at low volume so it sits behind voice-overs
/// and game sound effects. Persists across all math screens until explicitly
/// stopped (when the child exits the math section).
class MathBgMusic {
  MathBgMusic._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.loop);

  static bool _playing = false;

  /// Start the background music if not already playing.
  static Future<void> start() async {
    if (_playing) return;
    try {
      await _player.setVolume(0.15);
      await _player.play(AppAssets.audioSource('images/math-func/audio/nature_bg.mp3'));
      _playing = true;
    } catch (_) {}
  }

  /// Stop the background music.
  static Future<void> stop() async {
    if (!_playing) return;
    try {
      await _player.stop();
      _playing = false;
    } catch (_) {}
  }
}
