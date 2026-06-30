import 'package:audioplayers/audioplayers.dart';
import 'math_dub.dart';

/// Singleton background music player for the math activity environment.
/// Plays `bg-song.mpeg` on loop at low volume so it sits behind voice-overs
/// and game sound effects. Persists across all math screens until explicitly
/// stopped (when the child exits the math section). It automatically lowers
/// its volume when a voice-over is playing.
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
      await _player.play(AssetSource('images/math-func/audio/bg-song.mpeg'));
      _playing = true;
      MathDub.isSpeaking.addListener(_onSpeakChanged);
    } catch (_) {}
  }

  /// Stop the background music.
  static Future<void> stop() async {
    if (!_playing) return;
    try {
      MathDub.isSpeaking.removeListener(_onSpeakChanged);
      await _player.stop();
      _playing = false;
    } catch (_) {}
  }

  static void _onSpeakChanged() {
    if (MathDub.isSpeaking.value) {
      _player.setVolume(0.02); // Duck volume when speaking
    } else {
      _player.setVolume(0.15); // Restore normal low volume
    }
  }
}
