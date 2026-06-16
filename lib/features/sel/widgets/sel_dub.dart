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

  /// Plays [fileName] and waits until playback finishes (or fails).
  static Future<void> _playAndWait(String fileName) async {
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
      await done;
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

  /// Plays the quiz clip, waits for it to finish, then (after a short pause)
  /// starts looping the answer-prompt clip. If [isCorrect] becomes true
  /// before the loop would start, the loop is skipped.
  static Future<void> quizThenAnsLoop({
    required String quizFile,
    required String ansLoopFile,
    required bool Function() isCorrect,
  }) async {
    await _playAndWait(quizFile);
    await Future.delayed(const Duration(seconds: 1));
    if (!isCorrect()) _playLoop(ansLoopFile);
  }

  /// Plays a one-off clip by filename (e.g. an activity's "-end" clip).
  static Future<void> playFile(String fileName) => _play(fileName);

  /// Plays a one-off clip by filename and waits until it finishes.
  static Future<void> playFileAndWait(String fileName) =>
      _playAndWait(fileName);

  /// Starts looping a clip by filename.
  static Future<void> playLoopFile(String fileName) => _playLoop(fileName);

  /// Stops the looping answer prompt (shared across all SEL activities).
  static Future<void> ansLoopStop() => _stopLoop();

  /// Played on any wrong attempt, across activities.
  static Future<void> oneMoreTime() => _play('one-more-time.wav');
}
