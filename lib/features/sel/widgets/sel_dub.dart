import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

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

  /// Notified whenever a voice-over starts or finishes playing.
  static final ValueNotifier<bool> isSpeaking = ValueNotifier(false);

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.5);
  static final AudioPlayer _sfxPlayer = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop)
    ..setVolume(1.5);

  static bool _playedWrongVoice = false;
  static void resetWrongVoice() => _playedWrongVoice = false;

  // Track what file last played so replay works.
  static String? _lastQuizFile;
  static String? _lastAnsFile;

  static Future<void> _play(String fileName) async {
    try {
      await _player.stop();
      try { await EnglishTts.stop(); } catch (_) {}
      isSpeaking.value = true;
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      _player.onPlayerComplete.first.then((_) => isSpeaking.value = false);
    } catch (_) {}
  }

  static Future<void> _playTamil(String fileName) async {
    try {
      await _player.stop();
      isSpeaking.value = true;
      await _player.play(AppAssets.audioSource('images/math-func/audio-tamil/$fileName'));
      _player.onPlayerComplete.first.then((_) => isSpeaking.value = false);
    } catch (_) {}
  }

  static Future<void> _playAndWait(String fileName) async {
    try {
      await _player.stop();
      isSpeaking.value = true;
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      await done;
      isSpeaking.value = false;
    } catch (_) {}
  }

  static Future<void> _playAndWaitTamil(String fileName) async {
    try {
      await _player.stop();
      isSpeaking.value = true;
      final done = _player.onPlayerComplete.first;
      await _player.play(AppAssets.audioSource('images/math-func/audio-tamil/$fileName'));
      await done;
      isSpeaking.value = false;
    } catch (_) {}
  }

  static Future<void> _stopPlayer() async {
    try {
      await _player.stop();
      isSpeaking.value = false;
    } catch (_) {}
  }

  /// Plays the quiz clip, waits for it to finish, then plays the answer-prompt
  /// clip **once** (no longer loops). [isCorrect] is checked before playing
  /// the answer clip — if already correct, skip it.
  static Future<void> quizThenAnsLoop({
    required String quizFile,
    required String ansLoopFile,
    required bool Function() isCorrect,
  }) async {
    if (_isTamil || _isEnglish) return;
    _lastQuizFile = quizFile;
    _lastAnsFile = ansLoopFile;
    await _playAndWait(quizFile);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!isCorrect()) await _play(ansLoopFile);
  }

  static Future<void> playFileFrom(String fileName, Duration from) async {
    if (_isTamil || _isEnglish) return;
    try {
      await _player.stop();
      isSpeaking.value = true;
      await _player.play(AppAssets.audioSource('images/math-func/audio/$fileName'));
      await _player.seek(from);
      _player.onPlayerComplete.first.then((_) => isSpeaking.value = false);
    } catch (_) {}
  }

  static Future<void> playFile(String fileName) =>
      (_isTamil || _isEnglish) ? Future.value() : _play(fileName);

  static Future<void> playFileAndWait(String fileName) {
    resetWrongVoice();
    return (_isTamil || _isEnglish) ? Future.value() : _playAndWait(fileName);
  }

  /// Replay the answer-prompt clip (called when speaker icon is tapped).
  static Future<void> replayAnsAudio() async {
    if (_lastAnsFile != null && !_isTamil && !_isEnglish) {
      await _play(_lastAnsFile!);
    }
  }

  /// Replay the last quiz clip.
  static Future<void> replayQuizAudio() async {
    if (_lastQuizFile != null && !_isTamil && !_isEnglish) {
      await _play(_lastQuizFile!);
    }
  }

  static Future<void> ansLoopStop() => _stopPlayer();

  static Future<void> stopAll() async {
    await _stopPlayer();
    try { await EnglishTts.stop(); } catch (_) {}
  }

  /// No-op kept for back-compat.
  static Future<void> playLoopFile(String fileName) => Future.value();

  static Future<void> oneMoreTime() async {
    if (_playedWrongVoice) {
      try {
        await _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3'));
      } catch (_) {}
      return;
    }
    _playedWrongVoice = true;
    if (_isEnglish) {
      isSpeaking.value = true;
      try {
        await EnglishTts.speakAndWait("Let's try again!");
      } finally {
        isSpeaking.value = false;
      }
    } else if (_isTamil) {
      await _playTamil('activities/try-again.mp3');
    } else {
      await _play('one-more-time.wav');
    }
  }

  static Future<void> playTamilFeeling(String fileName) =>
      _playTamil('feelings/$fileName');

  static Future<void> playTamilFeelingAndWait(String fileName) {
    resetWrongVoice();
    return _playAndWaitTamil('feelings/$fileName');
  }

  static Future<void> tamilGoodContinue() =>
      _playTamil('activities/good-continue.mp3');

  static Future<void> tamilVeryGood() async {
    if (_isEnglish) {
      isSpeaking.value = true;
      try {
        await EnglishTts.speakAndWait('Very good!');
      } finally {
        isSpeaking.value = false;
      }
      return;
    }
    await _playAndWaitTamil('activities/very-good.mp3');
  }

  static Future<void> tamilLessonComplete() async {
    if (_isEnglish) {
      isSpeaking.value = true;
      try {
        await EnglishTts.speakAndWait('Wonderful! You completed the activity!');
      } finally {
        isSpeaking.value = false;
      }
      return;
    }
    await _playAndWaitTamil('activities/lesson-complete.mp3');
  }

  /// English TTS: speak text and return immediately.
  static Future<void> englishSpeak(String text) async {
    isSpeaking.value = true;
    try {
      await EnglishTts.speak(text);
    } finally {
      isSpeaking.value = false;
    }
  }

  /// English TTS: speak text and wait until finished.
  static Future<void> englishSpeakAndWait(String text) async {
    resetWrongVoice();
    isSpeaking.value = true;
    try {
      await EnglishTts.speakAndWait(text);
    } finally {
      isSpeaking.value = false;
    }
  }
}
