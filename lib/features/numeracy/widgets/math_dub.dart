import 'package:audioplayers/audioplayers.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/utils/english_tts.dart';

/// Plays voice-over clips ("dubs") for the numeracy activities.
///
/// Sinhala files live under `assets/images/math-func/audio/`.
/// Tamil files live under `assets/images/math-func/audio-tamil/activities/`.
/// English uses text-to-speech via [EnglishTts].
/// Missing files are swallowed silently so gameplay never breaks.
class MathDub {
  MathDub._();

  static bool get _isTamil => AppLanguageScope.code == 'ta';
  static bool get _isEnglish => AppLanguageScope.code == 'en';

  static Future<void> _tts(String text) => EnglishTts.speak(text);
  static Future<void> _ttsWait(String text) => EnglishTts.speakAndWait(text);

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.5);

  static Future<void> _play(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
    } catch (_) {}
  }

  /// Play a Sinhala clip but skip the first [ms] milliseconds (breath noise).
  static Future<void> _playSkip(String fileName, {int ms = 500}) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
      await _player.seek(Duration(milliseconds: ms));
    } catch (_) {}
  }

  static Future<void> _playTamil(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('images/math-func/audio-tamil/activities/$fileName'));
    } catch (_) {
      // Audio asset missing or platform audio unavailable — ignore.
    }
  }

  static Future<void> _playAndWait(String fileName) async {
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
      await done;
    } catch (_) {}
  }

  static Future<void> _playSkipAndWait(String fileName, {int ms = 500}) async {
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AssetSource('images/math-func/audio/$fileName'));
      await _player.seek(Duration(milliseconds: ms));
      await done;
    } catch (_) {}
  }

  static Future<void> _playAndWaitTamil(String fileName) async {
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AssetSource('images/math-func/audio-tamil/activities/$fileName'));
      await done;
    } catch (_) {
      // Audio asset missing or platform audio unavailable — ignore.
    }
  }

  // ── Age 3-4 activities ────────────────────────────────────────────────

  static Future<void> countFlowerIntro() =>
      _isEnglish ? _tts("Let's count the flowers! How many flowers are there?")
      : _isTamil ? _playTamil('count-flowers.m4a') : _play('count_flower.wav');

  static Future<void> flowerQuiz() =>
      (_isTamil || _isEnglish) ? Future.value() : _play('flower-quiz.wav');

  static Future<void> flowerEnd() =>
      _isEnglish ? _tts('Very good! Three flowers!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('flower-end.wav');

  static Future<void> birdFeedIntro() =>
      _isEnglish ? _tts('Give one food to each bird.')
      : _isTamil ? _playTamil('bird-feed.mp3') : _play('bird-feed.wav');

  static Future<void> birdFeedQuiz() =>
      (_isTamil || _isEnglish) ? Future.value() : _play('bird-feed-quiz.wav');

  static Future<void> birdFeedEnd() =>
      _isEnglish ? _tts('Very good! All three birds got their food.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('bird-feed-end.wav');

  static Future<void> biscuitCompareIntro() =>
      _isEnglish ? _tts('Pick the plate with more biscuits.')
      : _isTamil ? _playTamil('more-biscuits.m4a') : _play('biscuit-compare.wav');

  static Future<void> biscuitQuiz() =>
      (_isTamil || _isEnglish) ? Future.value() : _play('biscuit-quiz.wav');

  static Future<void> wrongBiscuit() =>
      _isEnglish ? _tts("Let's try again. Where are more biscuits?")
      : _isTamil ? _playTamil('try-again.mp3') : _play('wrong-biscuit.wav');

  static Future<void> biscuitEnd() =>
      _isEnglish ? _tts('Very good! This plate has more biscuits.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('biscuit-end.wav');

  static Future<void> fruitVegIntro() =>
      _isEnglish ? _tts('Put fruits in one basket and vegetables in another basket.')
      : _isTamil ? _playTamil('sort-fruit-veg.m4a') : _play('fruit-veg.wav');

  static Future<void> fruitVegQuiz() =>
      (_isTamil || _isEnglish) ? Future.value() : _play('fruit-veg-quiz.wav');

  static Future<void> wrongFruitSmall() =>
      _isEnglish ? _tts("Let's try again. This goes in the other basket.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('wrong-fruit-small.wav');

  static Future<void> veryGoodEnd() =>
      _isEnglish ? _tts('Very good! You sorted the fruits and vegetables correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('very-good-end.wav');

  static Future<void> bigSmallIntro() =>
      _isEnglish ? _tts('Put big things in the big basket and small things in the small basket.')
      : _isTamil ? _playTamil('big-small.mp3') : _play('big-small-sort.wav');

  static Future<void> bigSmallQuiz() =>
      (_isTamil || _isEnglish) ? Future.value() : _play('big-small-quiz.wav');

  static Future<void> wrongBigSmall() =>
      _isEnglish ? _tts("Let's look again. Is this big or small?")
      : _isTamil ? _playTamil('try-again.mp3') : _play('wrong-big-small.wav');

  static Future<void> bigSmallEnd() =>
      _isEnglish ? _tts('Very good! You sorted big and small things correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('big-small-end.wav');

  static Future<void> catShapeIntro() =>
      _isEnglish ? _tts("Let's build the cat's face! Put shapes in the right places.")
      : _isTamil ? _playTamil('shape-cat.mp3') : _play('cat-shape.wav');

  static Future<void> catShapeQuiz() =>
      (_isTamil || _isEnglish) ? Future.value() : _play('cat-shape-quiz.wav');

  static Future<void> catShapeEnd() =>
      _isEnglish ? _tts("You built the cat's face! Very beautiful!")
      : _isTamil ? _playTamil('very-good.mp3') : _play('cat-shape-end.wav');

  // ── Common feedback ─────────────────────────────────────────────────

  static Future<void> tryAgain() =>
      _isEnglish ? _tts("Let's try again!")
      : _isTamil ? _playTamil('try-again.mp3') : _play('try-again.wav');

  static Future<void> goodContinue() =>
      _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _play('good-continue.wav');

  static Future<void> activityComplete() =>
      _isEnglish ? _tts('Wonderful! You completed the activity!')
      : _isTamil ? _playTamil('lesson-complete.mp3') : _play('activity-complete.wav');

  // ── Age 4-5 activities ────────────────────────────────────────────────

  static Future<void> countMangoIntroThenQuiz() async {
    if (_isEnglish) {
      await _ttsWait("Let's count the mangoes. How many mangoes are there?");
    } else if (_isTamil) {
      await _playTamil('mango-count.mp3');
    } else {
      await _playAndWait('dub/ganan-kirime-uyana.wav');
      await _playSkip('dub/dub_120.wav');
    }
  }

  static Future<void> countMangoQuiz() =>
      _isEnglish ? _tts('How many mangoes are there?')
      : _isTamil ? _playTamil('mango-count.mp3') : _playSkip('dub/dub_120.wav');

  static Future<void> countMangoEnd() =>
      _isEnglish ? _tts('Very good! Seven mangoes!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_123.wav');

  static Future<void> countMangoWrong() =>
      _isEnglish ? _tts("Let's count again.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_124.wav');

  static Future<void> partialCorrect() =>
      _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _playSkip('dub/dub_122.wav');

  static Future<void> patternContinueIntroThenQuiz() async {
    if (_isEnglish) {
      await _ttsWait('Look at the pattern and choose what comes next.');
    } else if (_isTamil) {
      await _playTamil('pattern1.mp3');
    } else {
      await _playAndWait('dub/rata-mawatha.wav');
      await _play('dub/dub_130.wav');
    }
  }

  static Future<void> patternContinueQuiz() =>
      _isEnglish ? _tts('Look at the pattern and choose what comes next.')
      : _isTamil ? _playTamil('pattern1.mp3') : _play('dub/dub_130.wav');

  static Future<void> patternContinueEnd() =>
      _isEnglish ? _tts('Very good! The pattern is complete.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_138.wav');

  static Future<void> patternContinueCorrect() =>
      _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _play('dub/dub_131.wav');

  static Future<void> patternContinueWrong() =>
      _isEnglish ? _tts("Let's look again. Check the pattern.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_132.wav');

  static Future<void> patternFixQuiz() =>
      _isEnglish ? _tts('Put the missing piece in the right place to fix the broken pattern.')
      : _isTamil ? _playTamil('pattern-fix-broken.mp3') : _playSkip('dub/dub_104.wav');

  static Future<void> patternFixEnd() =>
      _isEnglish ? _tts('Great! You fixed the broken pattern.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_106.wav');

  static Future<void> patternFixWrong() =>
      _isEnglish ? _tts("Let's choose the right shape for the pattern to continue.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_107.wav');

  static Future<void> patternCreateQuiz() =>
      _isEnglish ? _tts('Choose items and create your own pattern.')
      : _isTamil ? _playTamil('your-own-pattern.m4a') : _play('dub/dub_78.wav');

  static Future<void> patternCreateEnd() =>
      _isEnglish ? _tts('Very good! You created a beautiful pattern.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_79.wav');

  static Future<void> patternCreateWrong() =>
      _isEnglish ? _tts("That's not a pattern. Place them one after another.")
      : _isTamil ? _playTamil('if-pattern-incorrect.mp3') : _play('one-more-time.wav');

  static Future<void> matchNumberQuiz() =>
      _isEnglish ? _tts('Put in the basket that matches number 5.')
      : _isTamil ? _playTamil('five-banana.mp3') : _play('dub/dub_143.wav');

  static Future<void> matchNumberEnd() =>
      _isEnglish ? _tts('Very good! The number matches the bananas.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_144.wav');

  static Future<void> matchNumberWrong() =>
      _isEnglish ? _tts("Let's count again. Pick the basket with the right number.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_145.wav');

  static Future<void> sortByColorIntroThenQuiz() async {
    if (_isEnglish) {
      await _ttsWait('Put red, yellow, and green things in the right circles.');
    } else if (_isTamil) {
      await _playTamil('sort-by-color.m4a');
    } else {
      await _playAndWait('dub/warga-kirime-pola.wav');
      await _playAndWait('dub/dub_111.wav');
      await _play('dub/dub_112.wav');
    }
  }

  static Future<void> sortByColorQuiz() =>
      _isEnglish ? _tts('Put red, yellow, and green things in the right circles.')
      : _isTamil ? _playTamil('sort-by-color.m4a') : _play('dub/dub_112.wav');

  static Future<void> sortByColorEnd() =>
      _isEnglish ? _tts('Very good! You sorted by color correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_114.wav');

  static Future<void> sortByColorWrong() =>
      _isEnglish ? _tts("Let's look again. What color is this?")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_124.wav');

  static Future<void> sortByShapeQuiz() =>
      _isEnglish ? _tts('Look at the shapes carefully and put them in the right box.')
      : _isTamil ? _playTamil('sort-by-shape.mp3') : _play('dub/dub_138.wav');

  static Future<void> sortByShapePartialCorrect() =>
      _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _playSkip('dub/dub_122.wav');

  static Future<void> sortByShapeEnd() =>
      _isEnglish ? _tts('Very good! You sorted by shape correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_141.wav');

  static Future<void> sortByShapeWrong() =>
      _isEnglish ? _tts("Let's try again. Find the same shape.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_140.wav');

  static Future<void> roundShapeIntroThenQuiz() async {
    if (_isEnglish) {
      await _ttsWait('Find three round things and tap them.');
    } else if (_isTamil) {
      await _playTamil('three-rounds.m4a');
    } else {
      await _playAndWait('dub/dub_43.wav');
      await _playSkip('dub/dub_44.wav');
    }
  }

  static Future<void> roundShapeQuiz() =>
      _isEnglish ? _tts('Find three round things and tap them.')
      : _isTamil ? _playTamil('three-rounds.m4a') : _playSkip('dub/dub_44.wav');

  static Future<void> roundShapeCorrect() =>
      _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _play('dub/dub_60.wav');

  static Future<void> roundShapeEnd() =>
      _isEnglish ? _tts('Very good! You found all three round shapes!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('very-good-end.wav');

  static Future<void> roundShapeWrong() =>
      _isEnglish ? _tts("Let's look again. Find the round shape.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_62.wav');

  static Future<void> positionUnderQuiz() =>
      _isEnglish ? _tts('Put the cat under the table.')
      : _isTamil ? _playTamil('cat-under-table.mp3') : _play('dub/dub_86.wav');

  static Future<void> positionUnderEnd() =>
      _isEnglish ? _tts('Very good! The cat is under the table.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_88.wav');

  static Future<void> positionUnderWrong() =>
      _isEnglish ? _tts("Let's try again. Under means below the table.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_89.wav');

  /// Plays dub_68 (intro) then dub_69 (quiz) for the "between leaves" activity.
  static Future<void> positionBetweenIntroThenQuiz() async {
    if (_isEnglish) {
      await _ttsWait('Put the flower between the two leaves.');
    } else if (_isTamil) {
      await _playTamil('flower-between.mp3');
    } else {
      await _playSkipAndWait('dub/dub_68.wav');
      await _playSkip('dub/dub_69.wav');
    }
  }

  /// Kept for backward compatibility — plays just the intro clip.
  static Future<void> positionBetweenQuiz() =>
      _isEnglish ? _tts('Put the flower between the two leaves.')
      : _isTamil ? _playTamil('flower-between.mp3') : _playSkip('dub/dub_68.wav');

  /// Played when the "position between leaves" activity is completed.
  static Future<void> positionBetweenEnd() =>
      _isEnglish ? _tts('Very good! The flower is between the two leaves.')
      : _isTamil ? _playTamil('very-good.mp3') : _playSkip('dub/dub_70.wav');
}
