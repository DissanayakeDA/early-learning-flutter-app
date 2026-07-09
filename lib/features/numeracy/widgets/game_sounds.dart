import 'package:audioplayers/audioplayers.dart';
import '../../../core/assets/app_assets.dart';

/// Plays short sound effects for the numeracy mini-games.
///
/// Looks for files under `assets/audio/` — add `tap.mp3`, `correct.mp3` and
/// `wrong.mp3` there (and list `assets/audio/` in pubspec.yaml, already done)
/// to enable them. Missing files are swallowed silently so gameplay never
/// breaks if a sound asset hasn't been added yet.
class GameSounds {
  GameSounds._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(0.5);

  static Future<void> _play(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AppAssets.audioSource('audio/$fileName'));
    } catch (_) {
      // Sound asset missing or platform audio unavailable — ignore.
    }
  }

  /// A light tap/click — for tapping objects in the scene (e.g. a flower).
  static Future<void> tap() => _play('tap.mp3');

  /// Played when the child picks the correct answer.
  static Future<void> correct() => _play('correct.mp3');

  /// Played when the child picks an incorrect answer.
  static Future<void> wrong() => _play('wrong.mp3');
}
