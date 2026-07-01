import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../localization/localized_text.dart';
import '../assets/app_assets.dart';

class TitleAudio {
  TitleAudio._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop);

  static Future<void> play(String filename) async {
    try {
      await _player.stop();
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
