import 'package:audioplayers/audioplayers.dart';
import 'math_dub.dart';
import '../../../core/assets/app_assets.dart';

/// Singleton background music player, started once at app launch (see
/// `main.dart`) so it plays behind every screen in the app, not just the
/// numeracy section it originated from. Plays `bg-song.mpeg` on loop at low
/// volume so it sits behind voice-overs and game sound effects, and it
/// automatically ducks its volume while a numeracy voice-over is speaking.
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
      await _player.play(AppAssets.audioSource('images/math-func/audio/bg-song.mpeg'));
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
