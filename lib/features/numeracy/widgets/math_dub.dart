import 'package:audioplayers/audioplayers.dart';

/// Plays Sinhala voice-over clips ("dubs") for the numeracy activities.
///
/// Files live under `assets/images/math-func/audio/`. Missing files are
/// swallowed silently so gameplay never breaks if a dub hasn't been added.
class MathDub {
  MathDub._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.5);

  static Future<void> _play(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
    } catch (_) {
      // Audio asset missing or platform audio unavailable — ignore.
    }
  }

  /// Played when the child opens the "flower count" activity.
  static Future<void> countFlowerIntro() => _play('count_flower.wav');

  /// Asks the child the flower-counting question.
  static Future<void> flowerQuiz() => _play('flower-quiz.wav');

  /// Played when the flower-count activity is completed successfully.
  static Future<void> flowerEnd() => _play('flower-end.wav');

  /// Played when the child opens the "bird feeding" activity.
  static Future<void> birdFeedIntro() => _play('bird-feed.wav');

  /// Asks the child the bird-feeding question.
  static Future<void> birdFeedQuiz() => _play('bird-feed-quiz.wav');

  /// Played when the bird-feeding activity is completed successfully.
  static Future<void> birdFeedEnd() => _play('bird-feed-end.wav');

  /// Played when the child opens the "biscuit compare" activity.
  static Future<void> biscuitCompareIntro() => _play('biscuit-compare.wav');

  /// Asks the child the biscuit-compare question.
  static Future<void> biscuitQuiz() => _play('biscuit-quiz.wav');

  /// Played on a wrong attempt in the biscuit-compare activity.
  static Future<void> wrongBiscuit() => _play('wrong-biscuit.wav');

  /// Played when the biscuit-compare activity is completed successfully.
  static Future<void> biscuitEnd() => _play('biscuit-end.wav');

  /// Played when the child opens the "fruit/vegetable sort" activity.
  static Future<void> fruitVegIntro() => _play('fruit-veg.wav');

  /// Asks the child the fruit/vegetable-sort question.
  static Future<void> fruitVegQuiz() => _play('fruit-veg-quiz.wav');

  /// Played on a wrong attempt in the fruit/vegetable-sort activity.
  static Future<void> wrongFruitSmall() => _play('wrong-fruit-small.wav');

  /// Played when the fruit/vegetable-sort activity is completed successfully.
  static Future<void> veryGoodEnd() => _play('very-good-end.wav');

  /// Played when the child opens the "big/small sort" activity.
  static Future<void> bigSmallIntro() => _play('big-small-sort.wav');

  /// Asks the child the big/small-sort question.
  static Future<void> bigSmallQuiz() => _play('big-small-quiz.wav');

  /// Played on a wrong attempt in the big/small-sort activity.
  static Future<void> wrongBigSmall() => _play('wrong-big-small.wav');

  /// Played when the big/small-sort activity is completed successfully.
  static Future<void> bigSmallEnd() => _play('big-small-end.wav');

  /// Played when the child opens the "cat shape build" activity.
  static Future<void> catShapeIntro() => _play('cat-shape.wav');

  /// Asks the child the cat-shape-build question.
  static Future<void> catShapeQuiz() => _play('cat-shape-quiz.wav');

  /// Played when the cat-shape-build activity is completed successfully.
  static Future<void> catShapeEnd() => _play('cat-shape-end.wav');

  /// Played on any wrong attempt, across all activities.
  static Future<void> tryAgain() => _play('try-again.wav');

  /// Played on any correct step (before the activity is fully complete),
  /// across all activities.
  static Future<void> goodContinue() => _play('good-continue.wav');

  /// Played when the activity-complete popup appears, across all activities.
  static Future<void> activityComplete() => _play('activity-complete.wav');
}
