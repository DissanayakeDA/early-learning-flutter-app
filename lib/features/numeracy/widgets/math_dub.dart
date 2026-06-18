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

  /// Plays the "counting garden" title clip, then asks the question once it finishes.
  static Future<void> countMangoIntroThenQuiz() async {
    await _playAndWait('dub/ganan-kirime-uyana.wav');
    await _play('dub/dub_120.wav');
  }

  /// Played when the "count mango" activity is completed successfully.
  static Future<void> countMangoEnd() => _play('dub/dub_123.wav');

  /// Played on a wrong attempt in the "count mango" activity.
  static Future<void> countMangoWrong() => _play('dub/dub_124.wav');

  /// Played on any partial-correct step shared across multiple activities.
  static Future<void> partialCorrect() => _play('dub/dub_122.wav');

  /// Plays the "රටා මාවත" title clip, then asks the quiz question.
  static Future<void> patternContinueIntroThenQuiz() async {
    await _playAndWait('dub/rata-mawatha.wav');
    await _play('dub/dub_130.wav');
  }

  /// Played when the "pattern continue" activity is completed successfully.
  static Future<void> patternContinueEnd() => _play('dub/dub_138.wav');

  /// Played on a correct attempt in the "pattern continue" activity.
  static Future<void> patternContinueCorrect() => _play('dub/dub_131.wav');

  /// Played on a wrong attempt in the "pattern continue" activity.
  static Future<void> patternContinueWrong() => _play('dub/dub_132.wav');

  /// Asks the "රටාව හරි කරමු" (pattern fix) question.
  static Future<void> patternFixQuiz() => _play('dub/dub_104.wav');

  /// Played when the "pattern fix" activity is completed successfully.
  static Future<void> patternFixEnd() => _play('dub/dub_106.wav');

  /// Played on a wrong attempt in the "pattern fix" activity.
  static Future<void> patternFixWrong() => _play('dub/dub_107.wav');

  /// Asks the "රටාව හදමු" (pattern create) question.
  static Future<void> patternCreateQuiz() => _play('dub/dub_78.wav');

  /// Played when the "pattern create" activity is completed successfully.
  static Future<void> patternCreateEnd() => _play('dub/dub_79.wav');

  /// Played on a wrong attempt in the "pattern create" activity.
  static Future<void> patternCreateWrong() => _play('one-more-time.wav');

  /// Asks the "match number to basket" question.
  static Future<void> matchNumberQuiz() => _play('dub/dub_143.wav');

  /// Played when the "match number to basket" activity is completed successfully.
  static Future<void> matchNumberEnd() => _play('dub/dub_144.wav');

  /// Played on a wrong attempt in the "match number to basket" activity.
  static Future<void> matchNumberWrong() => _play('dub/dub_145.wav');

  /// Plays the "sorting market" intro then both quiz clips once each finishes.
  static Future<void> sortByColorIntroThenQuiz() async {
    await _playAndWait('dub/warga-kirime-pola.wav');
    await _playAndWait('dub/dub_111.wav');
    await _play('dub/dub_112.wav');
  }

  /// Played when the "sort by color" activity is completed successfully.
  static Future<void> sortByColorEnd() => _play('dub/dub_114.wav');

  /// Played on a wrong attempt in the "sort by color" activity.
  static Future<void> sortByColorWrong() => _play('dub/dub_124.wav');

  /// Asks the "sort by shape" (hada anuwa warga karamu) question.
  static Future<void> sortByShapeQuiz() => _play('dub/dub_138.wav');

  /// Played on a partial-correct step in the "sort by shape" activity.
  static Future<void> sortByShapePartialCorrect() => _play('dub/dub_122.wav');

  /// Played when the "sort by shape" activity is completed successfully.
  static Future<void> sortByShapeEnd() => _play('dub/dub_141.wav');

  /// Played on a wrong attempt in the "sort by shape" activity.
  static Future<void> sortByShapeWrong() => _play('dub/dub_140.wav');

  /// Plays the "round shape find" intro then asks the question once it finishes.
  static Future<void> roundShapeIntroThenQuiz() async {
    await _playAndWait('dub/dub_43.wav');
    await _play('dub/dub_44.wav');
  }

  /// Played on a correct tap in the "round shape find" activity.
  static Future<void> roundShapeCorrect() => _play('dub/dub_60.wav');

  /// Played when the "round shape find" activity is completed successfully.
  static Future<void> roundShapeEnd() => _play('very-good-end.wav');

  /// Played on a wrong tap in the "round shape find" activity.
  static Future<void> roundShapeWrong() => _play('dub/dub_62.wav');

  /// Asks the "පූසා මේසය යටට" (position under table) question.
  static Future<void> positionUnderQuiz() => _play('dub/dub_86.wav');

  /// Played when the "position under table" activity is completed successfully.
  static Future<void> positionUnderEnd() => _play('dub/dub_88.wav');

  /// Played on a wrong attempt in the "position under table" activity.
  static Future<void> positionUnderWrong() => _play('dub/dub_89.wav');

  /// Asks the "මල කොළ අතරට දාමු" (position between leaves) question.
  static Future<void> positionBetweenQuiz() => _play('dub/dub_68.wav');
}
