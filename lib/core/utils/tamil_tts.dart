import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../audio/media_focus.dart';

/// Tamil text-to-speech, used where no recorded Tamil voice-over exists (for
/// example, a story's title on the cover page). Mirrors [EnglishTts]'s simple
/// speak/stop interface but keeps voice selection minimal since Tamil device
/// voices are far less varied than English ones.
class TamilTts {
  TamilTts._();

  static FlutterTts? _tts;
  static bool _ready = false;

  /// Token used to mute the background music while this engine is speaking.
  static const Object _focusToken = 'tamilTts';

  static Future<FlutterTts> _engine() async {
    if (_ready && _tts != null) return _tts!;
    final tts = FlutterTts();
    try { await tts.setLanguage('ta-IN'); } catch (_) {}
    try { await tts.setSpeechRate(0.38); } catch (_) {}
    try { await tts.setPitch(1.05); } catch (_) {}
    try { await tts.setVolume(1.0); } catch (_) {}
    // Release the music hold whenever speech ends, is cancelled, or errors.
    tts.setCompletionHandler(() => MediaFocus.release(_focusToken));
    tts.setCancelHandler(() => MediaFocus.release(_focusToken));
    tts.setErrorHandler((_) => MediaFocus.release(_focusToken));
    _tts = tts;
    _ready = true;
    return tts;
  }

  /// Speak [text] and return immediately.
  static Future<void> speak(String text) async {
    try {
      final tts = await _engine();
      try { await tts.stop(); } catch (_) {}
      MediaFocus.acquire(_focusToken);
      await tts.speak(text);
    } catch (e) {
      MediaFocus.release(_focusToken);
      debugPrint('TamilTts: speak error: $e');
    }
  }

  /// Stop any current speech.
  static Future<void> stop() async {
    MediaFocus.release(_focusToken);
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
