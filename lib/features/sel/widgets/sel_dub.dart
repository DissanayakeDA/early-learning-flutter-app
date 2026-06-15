import 'package:audioplayers/audioplayers.dart';

/// Plays Sinhala voice-over clips ("dubs") for the feelings (SEL) activities.
///
/// Files live under `assets/images/math-func/audio/`. Missing files are
/// swallowed silently so gameplay never breaks if a dub hasn't been added.
class SelDub {
  SelDub._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.5);

  static final AudioPlayer _loopPlayer = AudioPlayer()
    ..setReleaseMode(ReleaseMode.loop)
    ..setVolume(1.5);

  static Future<void> _play(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
    } catch (_) {
      // Audio asset missing or platform audio unavailable — ignore.
    }
  }

  static Future<void> _playLoop(String fileName) async {
    try {
      await _loopPlayer.stop();
      await _loopPlayer.play(AssetSource('images/math-func/audio/$fileName'));
    } catch (_) {
      // Audio asset missing or platform audio unavailable — ignore.
    }
  }

  static Future<void> _stopLoop() async {
    try {
      await _loopPlayer.stop();
    } catch (_) {
      // Ignore.
    }
  }

  /// Asks the child the "help a friend" question, after the video ends.
  static Future<void> helpQuiz() => _play('help-quiz.wav');

  /// Continuously repeats the answer prompt while the child decides.
  static Future<void> helpAnsLoopStart() => _playLoop('help-ans.wav');

  /// Stops the looping answer prompt (shared across all SEL activities).
  static Future<void> ansLoopStop() => _stopLoop();

  /// Played when the "help a friend" activity is completed successfully.
  static Future<void> helpEnd() => _play('help-end.wav');

  /// Asks the child the "say sorry" question, after the video ends.
  static Future<void> sorryQuiz() => _play('sorry-quiz.wav');

  /// Continuously repeats the answer prompt while the child decides.
  static Future<void> sorryAnsLoopStart() => _playLoop('sorry-ans.wav');

  /// Played when the "say sorry" activity is completed successfully.
  static Future<void> sorryEnd() => _play('sorry-end.wav');

  /// Played on any wrong attempt, across activities.
  static Future<void> oneMoreTime() => _play('one-more-time.wav');
}
