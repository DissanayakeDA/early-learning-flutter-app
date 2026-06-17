import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';

/// Child-friendly English text-to-speech for math and feelings activities.
/// Uses a slower rate and slightly higher pitch for young learners.
class EnglishTts {
  EnglishTts._();

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static Completer<void>? _speaking;

  static Future<void> _init() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.25);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() {
      _speaking?.complete();
      _speaking = null;
    });
    _tts.setCancelHandler(() {
      _speaking?.complete();
      _speaking = null;
    });
    _tts.setErrorHandler((_) {
      _speaking?.complete();
      _speaking = null;
    });
    _ready = true;
  }

  /// Speak [text] and return immediately.
  static Future<void> speak(String text) async {
    await _init();
    await _tts.stop();
    _speaking = Completer<void>();
    await _tts.speak(text);
  }

  /// Speak [text] and wait until playback finishes.
  static Future<void> speakAndWait(String text) async {
    await _init();
    await _tts.stop();
    _speaking = Completer<void>();
    await _tts.speak(text);
    await _speaking?.future;
  }

  /// Stop any current speech.
  static Future<void> stop() async {
    await _tts.stop();
    _speaking?.complete();
    _speaking = null;
  }
}
