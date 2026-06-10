import 'package:audioplayers/audioplayers.dart';

/// Plays a single looping background track for the numeracy mini-games.
///
/// Call [start] when a game scene opens and [stop] when it closes. Reuses one
/// player so switching scenes doesn't stack overlapping tracks.
class BackgroundMusic {
  BackgroundMusic._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.loop);

  static bool _playing = false;

  static Future<void> start({double volume = 0.4}) async {
    if (_playing) return;
    _playing = true;
    try {
      await _player.setVolume(volume);
      await _player.play(AssetSource('audio/main.mp3'));
    } catch (_) {
      // Music asset missing or platform audio unavailable — ignore.
    }
  }

  static Future<void> stop() async {
    if (!_playing) return;
    _playing = false;
    try {
      await _player.stop();
    } catch (_) {
      // Ignore — player may already be stopped.
    }
  }
}
