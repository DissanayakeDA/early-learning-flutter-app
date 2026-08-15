import 'package:flutter_tts/flutter_tts.dart';

import '../data/repositories/progress_repository.dart';
import '../domain/entities/enums.dart';

/// Voice guidance used only by the newly added expansion activities.
/// Original activity/video narration behaviour remains untouched.
class ExpansionVoiceGuide {
  ExpansionVoiceGuide._();

  static final ExpansionVoiceGuide instance = ExpansionVoiceGuide._();

  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String text, AppLanguage language) async {
    final message = text.trim();
    if (message.isEmpty || !ProgressRepository.instance.audioOn) return;

    await _tts.stop();

    final locale = switch (language) {
      AppLanguage.sinhala => 'si-LK',
      AppLanguage.tamil => 'ta-IN',
      AppLanguage.english => 'en-US',
    };

    try {
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(language == AppLanguage.english ? 0.30 : 0.34);
      await _tts.setPitch(1.05);
      await _tts.setVolume(1.0);
      await _tts.speak(message);
    } catch (_) {
      // Some devices do not include Sinhala/Tamil TTS voices. The same
      // instruction is always shown visually, so the child is never blocked.
    }
  }

  Future<void> stop() => _tts.stop();
}
