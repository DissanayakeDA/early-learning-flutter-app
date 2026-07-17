import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/utils/english_tts.dart';
import '../../../core/assets/app_assets.dart';

/// Plays voice-over clips ("dubs") for the numeracy activities.
///
/// Sinhala files live under `assets/images/math-func/audio/`.
/// Tamil files live under `assets/images/math-func/audio-tamil/activities/`.
/// English uses text-to-speech via [EnglishTts].
/// Missing files are swallowed silently so gameplay never breaks.
class MathDub {
  MathDub._();

  static bool _playedIntermediate = false;
  static bool _playedWrongVoice = false;
  static void resetIntermediate() {
    _playedIntermediate = false;
    _playedWrongVoice = false;
  }

  static Future<void> _playWrongOnce(Future<void> Function() playVoice) async {
    if (_playedWrongVoice) return;
    _playedWrongVoice = true;
    await playVoice();
  }

  static bool get _isTamil => AppLanguageScope.code == 'ta';
  static bool get _isEnglish => AppLanguageScope.code == 'en';

  static Future<void> _tts(String text) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await EnglishTts.speakAndWait(text);
    } finally {
      isSpeaking.value = false;
      isQuizSpeaking.value = false;
    }
  }

  static FlutterTts? _tamilTts;
  static Future<FlutterTts> _getTamilTts() async {
    if (_tamilTts != null) return _tamilTts!;
    final tts = FlutterTts();
    try { await tts.setLanguage('ta-IN'); } catch (_) {}
    try { await tts.setSpeechRate(0.38); } catch (_) {}
    try { await tts.setPitch(1.0); } catch (_) {}
    _tamilTts = tts;
    return tts;
  }

  static Future<void> _ttsTamilWait(String text) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      final tts = await _getTamilTts();
      final completer = Completer<void>();
      tts.setCompletionHandler(() { if (!completer.isCompleted) completer.complete(); });
      tts.setErrorHandler((_) { if (!completer.isCompleted) completer.complete(); });
      await tts.speak(text);
      await completer.future;
    } catch (_) {
    } finally {
      isSpeaking.value = false;
      isQuizSpeaking.value = false;
    }
  }

  static Future<void> _ttsWait(String text) => _tts(text);

  static Future<void> welcomeMaths() =>
      _isEnglish ? _tts('Hello! Shall we go on a math adventure together?')
      : _isTamil ? _ttsTamilWait('வணக்கம்! நாம் ஒன்றாக கணித பயணம் செல்லலாமா?') 
      : _play('welcome_maths.wav');

  static final ValueNotifier<bool> isSpeaking = ValueNotifier(false);
  static final ValueNotifier<bool> isQuizSpeaking = ValueNotifier(false);

  static final AudioPlayer _player = () {
    final p = AudioPlayer();
    p.setReleaseMode(ReleaseMode.stop);
    p.setVolume(1.5);
    p.onPlayerComplete.listen((_) {
      isSpeaking.value = false;
      isQuizSpeaking.value = false;
    });
    return p;
  }();

  static Future<void> _play(String fileName) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      try { await EnglishTts.stop(); } catch (_) {}
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
    } catch (_) {}
  }

  /// Play a clip from an arbitrary asset path (relative to `assets/`),
  /// for clips that don't live under `images/math-func/audio/`.
  static Future<void> _playFullPath(String assetPath) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      try { await EnglishTts.stop(); } catch (_) {}
      await _player.play(AppAssets.audioSource(assetPath));
    } catch (_) {}
  }

  static Future<void> _playFullPathAndWait(String assetPath) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      try { await EnglishTts.stop(); } catch (_) {}
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource(assetPath));
      await done;
    } catch (_) {}
  }

  /// Play a Sinhala clip but skip the first [ms] milliseconds (breath noise).
  static Future<void> _playSkip(String fileName, {int ms = 500}) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      await _player.seek(Duration(milliseconds: ms));
    } catch (_) {}
  }

  static Future<void> _playTamil(String fileName) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      await _player.play(AppAssets.audioSource('images/math-func/audio-tamil/activities/$fileName'));
    } catch (e) {
      debugPrint('MathDub: Tamil audio failed for $fileName: $e');
    }
  }

  static Future<void> _playTamilAndWait(String fileName) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio-tamil/activities/$fileName'));
      await done;
    } catch (e) {
      debugPrint('MathDub: Tamil audio failed for $fileName: $e');
    }
  }

  static Future<void> _playAndWait(String fileName) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      await done;
    } catch (_) {}
  }

  static Future<void> _playSkipAndWait(String fileName, {int ms = 500}) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      await _player.seek(Duration(milliseconds: ms));
      await done;
    } catch (_) {}
  }


  static Future<void> playNewVoice(String fileName) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      try { await EnglishTts.stop(); } catch (_) {}
      await _player.play(AppAssets.audioSource('assets/images/new/$fileName'));
    } catch (_) {}
  }

  static Future<void> playNewVoiceAndWait(String fileName) async {
    isSpeaking.value = true;
    isQuizSpeaking.value = true;
    try {
      await _player.stop();
      try { await EnglishTts.stop(); } catch (_) {}
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('assets/images/new/$fileName'));
      await done;
    } catch (_) {}
  }

  static Future<void> playItemVoice(String id) {
    if (_isEnglish) return _tts(_kEnglishItemNames[id] ?? id);
    if (_isTamil) return _playFullPath('images/new/tamil/${_kTamilItemAudio[id] ?? '$id-tamil'}.mp3');

    return playNewVoice(_itemVoiceFileName(id));
  }

  static Future<void> playItemVoiceAndWait(String id) {
    if (_isEnglish) return _tts(_kEnglishItemNames[id] ?? id);
    if (_isTamil) return _playFullPathAndWait('images/new/tamil/${_kTamilItemAudio[id] ?? '$id-tamil'}.mp3');
    return playNewVoiceAndWait(_itemVoiceFileName(id));
  }

  static String _itemVoiceFileName(String id) {
    String filename;
    switch (id) {
      case 'banana':
        filename = 'kesel.mp4';
        break;
      case 'eggplant':
        filename = 'batu.mp4';
        break;
      case 'leafy':
        filename = 'gova.mp4';
        break;
      default:
        filename = '$id.mp4';
    }
    return filename;
  }

  static const Map<String, String> _kEnglishItemNames = {
    'apple': 'Apple',
    'banana': 'Banana',
    'mango': 'Mango',
    'carrot': 'Carrot',
    'eggplant': 'Eggplant',
    'leafy': 'Cabbage',
    'pumpkin': 'Pumpkin',
  };

  static const Map<String, String> _kTamilItemAudio = {
    'apple': 'apple-tamil',
    'banana': 'banana-tamil',
    'mango': 'mango-tamil',
    'carrot': 'carrot-tamil',
    'eggplant': 'eggplant-tamil',
    'leafy': 'cabbage-tamil',
    'pumpkin': 'pumpkin-tamil',
  };

  static Future<void> stop() async {
    try { await _player.stop(); } catch (_) {}
    try { await EnglishTts.stop(); } catch (_) {}
    isSpeaking.value = false;
    isQuizSpeaking.value = false;
  }

  // ── Age 3-4 activities ────────────────────────────────────────────────

  static Future<void> countFlowerIntro() {
    isQuizSpeaking.value = true;
    return _isEnglish ? _tts("Let's count the flowers! How many flowers are there?")
      : _isTamil ? _playTamil('count-flowers.mp3') : _play('count_flower.wav');
  }

  static Future<void> flowerQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('How many flowers are there? Count and tell me!')
      : _isTamil ? _playTamil('count-flowers.mp3')
      : _play('flower-quiz.wav');
  }

  static Future<void> flowerEnd() =>
      _isEnglish ? _tts('Very good! Three flowers!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('flower-end.wav');

  /// Plays once counting is finished (all items tapped), before the child
  /// picks an answer — shared by the flower and mango counting games.
  /// Sinhala and Tamil share the same recorded clip; English uses TTS.
  static Future<void> countContinue() =>
      _isEnglish ? _tts('Great counting! Now tap the right number!')
      : _playFullPathAndWait('images/new/count-continue.mp4');

  static Future<void> birdFeedIntro() {
    isQuizSpeaking.value = true;
    return _isEnglish ? _tts('Give one food to each bird.')
      : _isTamil ? _playTamil('bird-feed.mp3') : _play('bird-feed.wav');
  }

  static Future<void> birdFeedQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Give one food to each bird. Drag the food!')
      : _isTamil ? _playTamil('bird-feed.mp3')
      : _play('bird-feed-quiz.wav');
  }

  static Future<void> birdFeedEnd() =>
      _isEnglish ? _tts('Very good! All three birds got their food.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('bird-feed-end.wav');

  static Future<void> biscuitCompareIntro() {
    isQuizSpeaking.value = true;
    return _isEnglish ? _tts('Pick the plate with more biscuits.')
      : _isTamil ? _playTamil('more-biscuits.mp3') : _play('biscuit-compare.wav');
  }

  static Future<void> biscuitQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Which plate has more biscuits? Tap it!')
      : _isTamil ? _playTamil('more-biscuits.mp3')
      : _play('biscuit-quiz.wav');
  }

  static Future<void> wrongBiscuit() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's try again. Where are more biscuits?")
      : _isTamil ? _playTamil('try-again.mp3') : _play('wrong-biscuit.wav'));

  static Future<void> biscuitEnd() =>
      _isEnglish ? _tts('Very good! This plate has more biscuits.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('biscuit-end.wav');

  static Future<void> fruitVegIntro() {
    isQuizSpeaking.value = true;
    return _isEnglish ? _tts('Put fruits in one basket and vegetables in another basket.')
      : _isTamil ? _playTamil('sort-fruit-veg.mp3') : _play('fruit-veg.wav');
  }

  static Future<void> fruitVegQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Sort the fruits into the red basket and the vegetables into the green basket!')
      : _isTamil ? _playFullPath('images/new/tamil/fruit-veg-sort-tamil.mp3')
      : _playFullPath('images/new/new_fruitsort.mp3');
  }

  static Future<void> fruitVegQuizAndWait() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Sort the fruits into the red basket and the vegetables into the green basket!')
      : _isTamil ? _playFullPathAndWait('images/new/tamil/fruit-veg-sort-tamil.mp3')
      : _playFullPathAndWait('images/new/new_fruitsort.mp3');
  }

  static Future<void> wrongFruitSmall() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's try again. This goes in the other basket.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('wrong-fruit-small.wav'));

  static Future<void> veryGoodEnd() =>
      _isEnglish ? _tts('Very good! You sorted the fruits and vegetables correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('very-good-end.wav');

  static Future<void> bigSmallIntro() {
    isQuizSpeaking.value = true;
    return _isEnglish ? _tts('Put big things in the big basket and small things in the small basket.')
      : _isTamil ? _playTamil('big-small.mp3') : _play('big-small-sort.wav');
  }

  static Future<void> bigSmallQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Which one is big and which one is small? Sort them!')
      : _isTamil ? _playTamil('big-small.mp3')
      : _play('big-small-quiz.wav');
  }

  static Future<void> wrongBigSmall() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's look again. Is this big or small?")
      : _isTamil ? _playTamil('try-again.mp3') : _play('wrong-big-small.wav'));

  static Future<void> bigSmallEnd() =>
      _isEnglish ? _tts('Very good! You sorted big and small things correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('big-small-end.wav');

  static Future<void> catShapeIntro() {
    isQuizSpeaking.value = true;
    return _isEnglish ? _tts("Let's build the cat's face! Put shapes in the right places.")
      : _isTamil ? _playTamil('shape-cat.mp3') : _play('cat-shape.wav');
  }

  static Future<void> catShapeQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts("Put the shapes in the right places to build the cat's face!")
      : _isTamil ? _playTamil('shape-cat.mp3')
      : _play('cat-shape-quiz.wav');
  }

  static Future<void> catShapeEnd() =>
      _isEnglish ? _tts("You built the cat's face! Very beautiful!")
      : _isTamil ? _playTamil('very-good.mp3') : _play('cat-shape-end.wav');

  // ── Common feedback ─────────────────────────────────────────────────

  static Future<void> tryAgain() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's try again!")
      : _isTamil ? _playTamil('try-again.mp3') : _play('try-again.wav'));

  static Future<void> goodContinue() async {
    if (_playedIntermediate) return;
    _playedIntermediate = true;
    await _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _play('good-continue.wav');
  }

  static Future<void> activityComplete() =>
      _isEnglish ? _tts('Wonderful! You completed the activity!')
      : _isTamil ? _playTamil('lesson-complete.mp3') : _play('activity-complete.wav');

  // ── Age 4-5 activities ────────────────────────────────────────────────

  static Future<void> countMangoIntroThenQuiz() async {
    isQuizSpeaking.value = true;
    resetIntermediate();
    if (_isEnglish) {
      await _ttsWait("Let's count the mangoes. How many mangoes are there?");
    } else if (_isTamil) {
      await _playTamil('mango-count.mp3');
    } else {
      await _playAndWait('dub/ganan-kirime-uyana.wav');
      await _playSkip('dub/dub_120.wav');
    }
  }

  static Future<void> countMangoQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('How many mangoes are there?')
      : _isTamil ? _playTamil('mango-count.mp3') : _playSkip('dub/dub_120.wav');
  }

  static Future<void> countMangoEnd() =>
      _isEnglish ? _tts('Very good! Seven mangoes!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_123.wav');

  static Future<void> countMangoWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's count again.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_124.wav'));

  static Future<void> partialCorrect() async {
    if (_playedIntermediate) return;
    _playedIntermediate = true;
    await _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _playSkip('dub/dub_122.wav');
  }

  static Future<void> patternContinueIntroThenQuiz() async {
    isQuizSpeaking.value = true;
    resetIntermediate();
    if (_isEnglish) {
      await _ttsWait('Look at the pattern and choose what comes next.');
    } else if (_isTamil) {
      await _playTamil('pattern1.mp3');
    } else {
      await _playAndWait('dub/rata-mawatha.wav');
      await _play('dub/dub_130.wav');
    }
  }

  static Future<void> patternContinueQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Look at the pattern and choose what comes next.')
      : _isTamil ? _playTamil('pattern1.mp3') : _play('dub/dub_130.wav');
  }

  static Future<void> patternContinueEnd() =>
      _isEnglish ? _tts('Very good! The pattern is complete.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_138.wav');

  static Future<void> patternContinueCorrect() async {
    if (_playedIntermediate) return;
    _playedIntermediate = true;
    await _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _play('dub/dub_131.wav');
  }

  static Future<void> patternContinueWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's look again. Check the pattern.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_132.wav'));

  static Future<void> patternFixQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put the missing piece in the right place to fix the broken pattern.')
      : _isTamil ? _playTamil('pattern-fix-broken.mp3') : _playSkip('dub/dub_104.wav');
  }

  static Future<void> patternFixEnd() =>
      _isEnglish ? _tts('Great! You fixed the broken pattern.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_106.wav');

  static Future<void> patternFixWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's choose the right shape for the pattern to continue.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_107.wav'));

  static Future<void> patternCreateQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Choose items and create your own pattern.')
      : _isTamil ? _playTamil('your-own-pattern.mp3') : _play('dub/dub_78.wav');
  }

  static Future<void> patternCreateEnd() =>
      _isEnglish ? _tts('Very good! You created a beautiful pattern.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_79.wav');

  static Future<void> patternCreateWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("That's not a pattern. Place them one after another.")
      : _isTamil ? _playTamil('if-pattern-incorrect.mp3') : _play('one-more-time.wav'));

  static Future<void> matchNumberQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put in the basket that matches number 5.')
      : _isTamil ? _playTamil('five-banana.mp3') : _play('dub/dub_143.wav');
  }

  static Future<void> matchNumberEnd() =>
      _isEnglish ? _tts('Very good! The number matches the bananas.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_144.wav');

  static Future<void> matchNumberWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's count again. Pick the basket with the right number.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_145.wav'));

  static Future<void> sortByColorIntroThenQuiz() async {
    isQuizSpeaking.value = true;
    resetIntermediate();
    if (_isEnglish) {
      await _ttsWait('Put red, yellow, and green things in the right circles.');
    } else if (_isTamil) {
      await _playTamil('sort-by-color.mp3');
    } else {
      await _playAndWait('dub/warga-kirime-pola.wav');
      await _playAndWait('dub/dub_111.wav');
      await _play('dub/dub_112.wav');
    }
  }

  /// Halfway encouragement, played once a sorting activity hits exactly 3
  /// correct drops (used by sort-by-color and sort-by-shape).
  static Future<void> halfwayEncouragement() =>
      _isEnglish ? _tts("Great! Halfway there, keep going!")
      : _isTamil ? _playTamil('good-continue.mp3') : _play('play-half.wav');

  static Future<void> sortByColorQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put red, yellow, and green things in the right circles.')
      : _isTamil ? _playTamil('sort-by-color.mp3') : _play('dub/dub_112.wav');
  }

  static Future<void> sortByColorEnd() =>
      _isEnglish ? _tts('Very good! You sorted by color correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_114.wav');

  static Future<void> sortByColorWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's look again. What color is this?")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_124.wav'));

  static Future<void> sortByShapeQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Look at the shapes carefully and put them in the right box.')
      : _isTamil ? _playTamil('sort-by-shape.mp3') : _play('dub/dub_138.wav');
  }

  static Future<void> sortByShapePartialCorrect() async {
    if (_playedIntermediate) return;
    _playedIntermediate = true;
    await _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _playSkip('dub/dub_122.wav');
  }

  static Future<void> sortByShapeEnd() =>
      _isEnglish ? _tts('Very good! You sorted by shape correctly.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_141.wav');

  static Future<void> sortByShapeWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's try again. Find the same shape.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_140.wav'));

  static Future<void> roundShapeIntroThenQuiz() async {
    isQuizSpeaking.value = true;
    resetIntermediate();
    if (_isEnglish) {
      await _ttsWait('Find three round things and tap them.');
    } else if (_isTamil) {
      await _playTamil('three-rounds.mp3');
    } else {
      await playNewVoice('three_rounds.mp4');
    }
  }

  static Future<void> roundShapeQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Find three round things and tap them.')
      : _isTamil ? _playTamil('three-rounds.mp3') : playNewVoice('three_rounds.mp4');
  }

  static Future<void> roundShapeCorrect() async {
    if (_playedIntermediate) return;
    _playedIntermediate = true;
    await _isEnglish ? _tts('Good job! Keep going!')
      : _isTamil ? _playTamil('good-continue.mp3') : _play('dub/dub_60.wav');
  }

  static Future<void> roundShapeEnd() =>
      _isEnglish ? _tts('Very good! You found all three round shapes!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('very-good-end.wav');

  /// Generic "very good!" success voice — same Sinhala/Tamil clip as
  /// [roundShapeEnd], but with a language-neutral English line for
  /// activities where "round shapes" wouldn't make sense (e.g. the cat
  /// position game).
  static Future<void> genericVeryGood() =>
      _isEnglish ? _tts('Very good!')
      : _isTamil ? _playTamil('very-good.mp3') : _play('very-good-end.wav');

  static Future<void> roundShapeWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's look again. Find the round shape.")
      : _isTamil ? _playTamil('try-again.mp3') : _playSkip('dub/dub_62.wav'));

  static Future<void> positionUnderQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put the cat under the table.')
      : _isTamil ? _playTamil('cat-under-table.mp3') : _play('dub/dub_86.wav');
  }

  static Future<void> positionUnderEnd() =>
      _isEnglish ? _tts('Very good! The cat is under the table.')
      : _isTamil ? _playTamil('very-good.mp3') : _play('dub/dub_88.wav');

  static Future<void> positionUnderWrong() => _playWrongOnce(() =>
      _isEnglish ? _tts("Let's try again. Under means below the table.")
      : _isTamil ? _playTamil('try-again.mp3') : _play('dub/dub_89.wav'));

  static Future<void> catOnTableQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put the cat on the table.')
      : _isTamil ? _playFullPath('images/new/tamil/cat-on-tamil.mp3')
      : playNewVoice('cat_up.mp4');
  }

  static Future<void> catRightQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put the cat to the right side of the table.')
      : _isTamil ? _playFullPath('images/new/tamil/cat-right.mp3')
      : playNewVoice('cat_right.mp4');
  }

  static Future<void> catLeftQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put the cat to the left side of the table.')
      : _isTamil ? _playFullPath('images/new/tamil/cat-left.mp3')
      : playNewVoice('cat_left.mp4');
  }

  /// Plays dub_68 (intro) then dub_69 (quiz) for the "between leaves" activity.
  static Future<void> positionBetweenIntroThenQuiz() async {
    isQuizSpeaking.value = true;
    resetIntermediate();
    if (_isEnglish) {
      await _ttsWait('Put the flower between the two leaves.');
    } else if (_isTamil) {
      await _playTamil('flower-between.mp3');
    } else {
      await _playSkip('dub/dub_69.wav');
    }
  }

  /// Kept for backward compatibility — plays just the intro clip.
  static Future<void> positionBetweenQuiz() {
    isQuizSpeaking.value = true;
    resetIntermediate();
    return _isEnglish ? _tts('Put the flower between the two leaves.')
      : _isTamil ? _playTamil('flower-between.mp3') : _playSkip('dub/dub_69.wav');
  }

  /// Played when the "position between leaves" activity is completed.
  static Future<void> positionBetweenEnd() =>
      _isEnglish ? _tts('Very good! The flower is between the two leaves.')
      : _isTamil ? _playTamil('very-good.mp3') : _playSkip('dub/dub_70.wav');
}
