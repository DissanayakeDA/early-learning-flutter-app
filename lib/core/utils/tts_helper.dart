import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsHelper {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isInitialized = false;
  static String _currentLanguage = "si-LK";

  /// Tracks the start and end offsets of the currently spoken word.
  /// Used for karaoke-style text highlighting.
  static final ValueNotifier<List<int>> currentWordRange = ValueNotifier([0, 0]);
  static String currentText = "";
  static DateTime? _lastSpeakTime;

  static Future<void> init() async {
    if (_isInitialized) return;
    await setLanguage("si-LK"); // Default to Sinhala
    await _flutterTts.setSpeechRate(0.45); // Slightly faster
    await _flutterTts.setPitch(1.65); // High pitch, but not too extreme
    await _flutterTts.setVolume(1.0);
    
    // Set up progress and completion handlers for text highlighting
    _flutterTts.setProgressHandler((String text, int startOffset, int endOffset, String word) {
      if (text == currentText) {
        currentWordRange.value = [startOffset, endOffset];
      }
    });
    
    _flutterTts.setCompletionHandler(() {
      currentWordRange.value = [0, 0];
      currentText = "";
    });
    
    _flutterTts.setCancelHandler(() {
      currentWordRange.value = [0, 0];
      currentText = "";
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
      await _flutterTts.speak(text);
    } catch (e) {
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
