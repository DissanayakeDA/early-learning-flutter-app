import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../audio/media_focus.dart';
import '../localization/localized_text.dart';
import '../assets/app_assets.dart';
import 'english_tts.dart';

class TitleAudio {
  TitleAudio._();

  static final AudioPlayer _player = _makePlayer();

  static AudioPlayer _makePlayer() {
    final player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    // Screen/section title narration — mute the background music while it reads.
    MediaFocus.bindAudioPlayer(player, tag: 'titleAudio');
    return player;
  }

  static Future<void> play(String filename, {String? enText}) async {
    try {
      await _player.stop();
      if (AppLanguageScope.code == 'en') {
        if (enText != null) {
          await EnglishTts.speak(enText);
        }
        return;
      }
      final lang = AppLanguageScope.code == 'ta' ? 'tamil' : 'sinhala';
      await _player.play(AppAssets.audioSource('title-audio/$lang/$filename'));
    } catch (e) {
      debugPrint('TitleAudio error playing $filename: $e');
    }
  }

  static Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }
}
