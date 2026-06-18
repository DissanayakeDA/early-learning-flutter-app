import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'tts_helper.dart';

class ThemeSounds {
  ThemeSounds._();

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop);

  static Future<void> play(String path) async {
    try {
      await _player.stop();
      await TtsHelper.stop();
      await _player.play(AssetSource(path));
    } catch (e) {
      debugPrint("ThemeSounds Error playing audio $path: $e");
    }
  }

  static Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  /// Plays the generic correct ding
  static Future<void> playCorrectDing() => play('audio/correct.mp3');

  /// Plays the generic wrong buzz
  static Future<void> playWrongBuzz() => play('audio/wrong.mp3');

  /// Plays the Sinhala "correct/success" voice clip: "සුපිරි! ඒක හරි තැන."
  static Future<void> playCorrectVoice() => play('audio/themes/vesak_sorting_correct.mp3');

  /// Plays the Sinhala "wrong/error" voice clip: "අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!"
  static Future<void> playWrongVoice() => play('audio/themes/avurudu_work_wrong.mp3');

  /// Plays the Sinhala "wrong sky/finding" voice clip: "අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු."
  static Future<void> playWrongSkyVoice() => play('audio/themes/avurudu_moon_wrong.mp3');
}
