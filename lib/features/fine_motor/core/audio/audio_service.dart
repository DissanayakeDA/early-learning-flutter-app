import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/enums.dart';

/// Central app voice service.
///
/// Sinhala and Tamil demo videos already contain recorded narration, so TTS is
/// kept silent for those languages to avoid double audio. English demo videos
/// do not contain recorded English narration, therefore English mode uses the
/// device Flutter TTS voice as a safe fallback.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final FlutterTts _tts = FlutterTts();

  bool _enabled = true;
  AppLanguage _language = AppLanguage.sinhala;

  bool get enabled => _enabled;
  set enabled(bool v) {
    _enabled = v;
    if (!v) {
      stop();
    }
  }

  Future<void> init() async {
    await _applyChildFriendlyEnglishVoiceSettings();
    await _tts.awaitSpeakCompletion(false);
  }

  Future<void> setAppLanguage(AppLanguage language) async {
    _language = language;

    // Only English uses Flutter TTS. Sinhala/Tamil narration stays inside the
    // recorded demo videos.
    if (_language == AppLanguage.english) {
      await _applyChildFriendlyEnglishVoiceSettings();
    } else {
      await stop();
    }
  }

  /// Applies a slow, clear, gentle English TTS voice for 3-year-old children.
  ///
  /// The female voice selection depends on the child's device. This method
  /// first tries to choose an available female English voice. If the device
  /// does not expose voice metadata, it safely falls back to the default
  /// English voice while keeping the slower child-friendly speed.
  Future<void> _applyChildFriendlyEnglishVoiceSettings() async {
    await _tts.setLanguage('en-US');
    await _selectFemaleEnglishVoiceIfAvailable();

    // Slow and clear for preschool children. Keep this lower than the default
    // because the demo instructions must be easy to understand.
    await _tts.setSpeechRate(0.30);
    await _tts.setPitch(1.08);
    await _tts.setVolume(1.0);
  }

  Future<void> _selectFemaleEnglishVoiceIfAvailable() async {
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;

      Map<String, String>? bestVoice;

      for (final voice in voices) {
        if (voice is! Map) continue;

        final name = (voice['name'] ?? '').toString();
        final locale = (voice['locale'] ?? voice['language'] ?? '').toString();
        final gender = (voice['gender'] ?? '').toString();

        final nameLower = name.toLowerCase();
        final localeLower = locale.toLowerCase();
        final genderLower = gender.toLowerCase();

        final isEnglish = localeLower.startsWith('en');
        if (!isEnglish || name.isEmpty || locale.isEmpty) continue;

        final candidate = <String, String>{
          'name': name,
          'locale': locale,
        };

        final isFemaleByGender = genderLower.contains('female') ||
            genderLower.contains('woman') ||
            genderLower.contains('women');

        final isFemaleByName = nameLower.contains('female') ||
            nameLower.contains('woman') ||
            nameLower.contains('women') ||
            nameLower.contains('samantha') ||
            nameLower.contains('susan') ||
            nameLower.contains('karen') ||
            nameLower.contains('victoria') ||
            nameLower.contains('tessa') ||
            nameLower.contains('fiona') ||
            nameLower.contains('serena') ||
            nameLower.contains('zira') ||
            nameLower.contains('jenny') ||
            nameLower.contains('aria') ||
            nameLower.contains('ava') ||
            nameLower.contains('emma') ||
            nameLower.contains('sara') ||
            nameLower.contains('sarah') ||
            nameLower.contains('hazel') ||
            nameLower.contains('moira') ||
            nameLower.contains('linda');

        if (isFemaleByGender || isFemaleByName) {
          await _tts.setVoice(candidate);
          return;
        }

        bestVoice ??= candidate;
      }

      // Safe fallback: use any English voice if a clearly female voice is not
      // available on the device.
      if (bestVoice != null) {
        await _tts.setVoice(bestVoice);
      }
    } catch (_) {
      // Some devices do not expose voice lists. Keep default English TTS.
    }
  }

  /// Speaks only when the selected app language is English.
  ///
  /// This prevents Flutter TTS from speaking over Sinhala/Tamil recorded demo
  /// videos, while giving the silent `_english.mp4` clips an English voice.
  Future<void> say(String text) async {
    final message = text.trim();
    if (!_enabled || message.isEmpty || _language != AppLanguage.english) return;

    await _tts.stop();
    await _applyChildFriendlyEnglishVoiceSettings();
    await _tts.speak(message);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
