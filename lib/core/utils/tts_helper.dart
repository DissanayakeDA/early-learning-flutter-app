import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../audio/media_focus.dart';

class TtsHelper {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isInitialized = false;
  static String _currentLanguage = "si-LK";

  /// Token used to mute the background music while this engine is speaking.
  static const Object _focusToken = 'ttsHelper';

  /// Tracks the start and end offsets of the currently spoken word.
  /// Used for karaoke-style text highlighting.
  static final ValueNotifier<List<int>> currentWordRange = ValueNotifier([0, 0]);
  static String currentText = "";
  static DateTime? _lastSpeakTime;
  static VoidCallback? onComplete;

  static Future<void> init() async {
    if (_isInitialized) return;
    await setLanguage("si-LK"); // Default to Sinhala
    // Make `speak()` await actual speech completion so callers can reliably
    // wait for narration to finish before navigating (English TTS path).
    try {
      await _flutterTts.awaitSpeakCompletion(true);
    } catch (e) {
      debugPrint("TTS_DEBUG: awaitSpeakCompletion not supported: $e");
    }
    await _flutterTts.setSpeechRate(0.46); // Slightly slower for childlike pronunciation clarity (adjusted to be more natural)
    await _flutterTts.setPitch(1.30); // High pitch for cartoon/cute child voice style (adjusted from 1.85 to be less squeaky)
    await _flutterTts.setVolume(1.0);
    
    try {
      // Set to local voice to avoid emulator crashes due to network/internet requirements
      await _flutterTts.setVoice({"name": "si-lk-x-sin-local", "locale": "si-LK"});
    } catch (e) {
      debugPrint("TTS_DEBUG: Error setting local voice: $e");
    }
    
    try {
      final voices = await _flutterTts.getVoices;
      debugPrint("TTS_DEBUG: Available voices count: ${voices.length}");
      for (var v in voices) {
        if (v.toString().contains("si")) {
          debugPrint("TTS_DEBUG: Sinhala voice: $v");
        }
      }
    } catch (e) {
      debugPrint("TTS_DEBUG: Error getting voices: $e");
    }
    
    // Set up progress and completion handlers for text highlighting
    _flutterTts.setProgressHandler((String text, int startOffset, int endOffset, String word) {
      if (text == currentText) {
        currentWordRange.value = [startOffset, endOffset];
      }
    });
    
    _flutterTts.setCompletionHandler(() {
      MediaFocus.release(_focusToken);
      currentWordRange.value = [0, 0];
      currentText = "";
      if (onComplete != null) {
        onComplete!();
      }
    });

    _flutterTts.setCancelHandler(() {
      MediaFocus.release(_focusToken);
      currentWordRange.value = [0, 0];
      currentText = "";
      if (onComplete != null) {
        onComplete!();
      }
    });

    _flutterTts.setErrorHandler((msg) {
      MediaFocus.release(_focusToken);
      debugPrint("TTS Error: $msg");
      currentWordRange.value = [0, 0];
      currentText = "";
      if (onComplete != null) {
        onComplete!();
      }
    });

    _isInitialized = true;
  }

  static Future<void> setLanguage(String languageCode) async {
    try {
      bool isAvailable = await _flutterTts.isLanguageAvailable(languageCode);
      if (isAvailable) {
        await _flutterTts.setLanguage(languageCode);
        _currentLanguage = languageCode;
      } else {
        // Fallback for short language codes (e.g. "si", "ta", "en")
        String shortCode = languageCode.split('-')[0];
        bool isShortAvailable = await _flutterTts.isLanguageAvailable(shortCode);
        if (isShortAvailable) {
          await _flutterTts.setLanguage(shortCode);
          _currentLanguage = shortCode;
        } else {
          debugPrint("TTS Language not available: $languageCode");
        }
      }
    } catch (e) {
      debugPrint("TTS Language Setup Error: $e");
    }
  }

  static Future<void> speak(String text, {String? languageCode}) async {
    _lastSpeakTime = DateTime.now();
    await init();
    try {
      await _flutterTts.stop();
      currentText = text;
      currentWordRange.value = [0, 0]; // Reset highlight
      if (languageCode != null && languageCode != _currentLanguage) {
        await setLanguage(languageCode);
      }
      MediaFocus.acquire(_focusToken);
      await _flutterTts.speak(text);
    } catch (e) {
      MediaFocus.release(_focusToken);
      debugPrint("TTS Speak Error: $e");
    }
  }

  static Future<void> stop() async {
    if (_lastSpeakTime != null &&
        DateTime.now().difference(_lastSpeakTime!) < const Duration(milliseconds: 300)) {
      debugPrint("TTS: stop ignored to prevent race condition during page transition");
      return;
    }
    try {
      await _flutterFtsStop();
      MediaFocus.release(_focusToken);
      currentWordRange.value = [0, 0];
      currentText = "";
    } catch (e) {
      debugPrint("TTS Stop Error: $e");
    }
  }

  static Future<void> _flutterFtsStop() async {
    await _flutterTts.stop();
  }
}
