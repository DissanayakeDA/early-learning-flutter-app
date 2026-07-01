import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Tamil text-to-speech, used where no recorded Tamil voice-over exists (for
/// example, a story's title on the cover page). Mirrors [EnglishTts]'s simple
/// speak/stop interface but keeps voice selection minimal since Tamil device
/// voices are far less varied than English ones.
class TamilTts {
  TamilTts._();

  static FlutterTts? _tts;
  static bool _ready = false;

  static Future<FlutterTts> _engine() async {
    if (_ready && _tts != null) return _tts!;
    final tts = FlutterTts();
    try { await tts.setLanguage('ta-IN'); } catch (_) {}
    try { await tts.setSpeechRate(0.38); } catch (_) {}
    try { await tts.setPitch(1.05); } catch (_) {}
    try { await tts.setVolume(1.0); } catch (_) {}
    _tts = tts;
    _ready = true;
    return tts;
  }

  /// Speak [text] and return immediately.
  static Future<void> speak(String text) async {
    try {
      final tts = await _engine();
      try { await tts.stop(); } catch (_) {}
      await tts.speak(text);
    } catch (e) {
      debugPrint('TamilTts: speak error: $e');
    }
  }

  /// Stop any current speech.
  static Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
