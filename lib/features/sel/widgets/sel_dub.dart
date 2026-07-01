import 'package:audioplayers/audioplayers.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/utils/english_tts.dart';
import '../../../core/assets/app_assets.dart';

/// Plays voice-over clips ("dubs") for the feelings (SEL) activities.
///
/// Sinhala files live under `assets/images/math-func/audio/`.
/// Tamil files live under `assets/images/math-func/audio-tamil/`.
/// Missing files are swallowed silently so gameplay never breaks.
class SelDub {
  SelDub._();

  static bool get _isTamil => AppLanguageScope.code == 'ta';
  static bool get _isEnglish => AppLanguageScope.code == 'en';

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.5);

  static final AudioPlayer _loopPlayer = AudioPlayer()
    ..setReleaseMode(ReleaseMode.loop)
    ..setVolume(1.5);

  static Future<void> _play(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
    } catch (_) {}
  }

  static Future<void> _playTamil(String fileName) async {
    try {
      await _player.stop();
      await _player.play(AppAssets.audioSource('images/math-func/audio-tamil/$fileName'));
    } catch (_) {}
  }

  static Future<void> _playAndWait(String fileName) async {
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      await done;
    } catch (_) {}
  }

  static Future<void> _playAndWaitTamil(String fileName) async {
    try {
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio-tamil/$fileName'));
      await done;
    } catch (_) {}
  }

  static Future<void> _playLoop(String fileName) async {
    try {
      await _loopPlayer.stop();
      await _loopPlayer.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
    } catch (_) {}
  }

  static Future<void> _stopLoop() async {
    try {
      await _loopPlayer.stop();
    } catch (_) {}
  }

  /// Plays the quiz clip, waits for it to finish, then (after a short pause)
  /// starts looping the answer-prompt clip. If [isCorrect] becomes true
  /// before the loop would start, the loop is skipped.
  static Future<void> quizThenAnsLoop({
    required String quizFile,
    required String ansLoopFile,
    required bool Function() isCorrect,
  }) async {
    if (_isTamil || _isEnglish) return;
    await _playAndWait(quizFile);
    await Future.delayed(const Duration(seconds: 1));
    if (!isCorrect()) _playLoop(ansLoopFile);
  }

  static Future<void> playFile(String fileName) =>
      (_isTamil || _isEnglish) ? Future.value() : _play(fileName);

  static Future<void> playFileAndWait(String fileName) =>
      (_isTamil || _isEnglish) ? Future.value() : _playAndWait(fileName);

  static Future<void> playLoopFile(String fileName) =>
      (_isTamil || _isEnglish) ? Future.value() : _playLoop(fileName);

  static Future<void> ansLoopStop() => _stopLoop();

  static Future<void> oneMoreTime() =>
      _isEnglish ? EnglishTts.speak("Let's try again!")
      : _isTamil ? _playTamil('activities/try-again.mp3') : _play('one-more-time.wav');

  static Future<void> playTamilFeeling(String fileName) =>
      _playTamil('feelings/$fileName');

  static Future<void> playTamilFeelingAndWait(String fileName) =>
      _playAndWaitTamil('feelings/$fileName');

  static Future<void> tamilGoodContinue() =>
      _playTamil('activities/good-continue.mp3');

  static Future<void> tamilVeryGood() =>
      _isEnglish ? EnglishTts.speak('Very good!')
      : _playTamil('activities/very-good.mp3');

  static Future<void> tamilLessonComplete() =>
      _isEnglish ? EnglishTts.speak('Wonderful! You completed the activity!')
      : _playTamil('activities/lesson-complete.mp3');

  /// English TTS: speak text and return immediately.
  static Future<void> englishSpeak(String text) => EnglishTts.speak(text);

  /// English TTS: speak text and wait until finished.
  static Future<void> englishSpeakAndWait(String text) => EnglishTts.speakAndWait(text);
}
