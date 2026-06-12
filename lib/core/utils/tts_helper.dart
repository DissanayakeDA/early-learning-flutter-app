import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsHelper {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _isInitialized = false;
  static String _currentLanguage = "si-LK";

  static Future<void> init() async {
    if (_isInitialized) return;
    await setLanguage("si-LK"); // Default to Sinhala
    await _flutterTts.setSpeechRate(0.38); // Soft, slow speech rate for kids
    await _flutterTts.setPitch(1.35); // Cute high-pitched child/babish voice
    await _flutterTts.setVolume(1.0);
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
    await init();
    try {
      await _flutterTts.stop();
      if (languageCode != null && languageCode != _currentLanguage) {
        await setLanguage(languageCode);
      }
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint("TTS Speak Error: $e");
    }
  }

  static Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint("TTS Stop Error: $e");
    }
  }
}
