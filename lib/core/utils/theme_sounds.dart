import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../localization/localized_text.dart';
import '../localization/theme_localizer.dart';
import 'tts_helper.dart';

class ThemeSounds {
  ThemeSounds._();

  static bool get isEnglish => AppLanguageScope.code == 'en';

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.stop);

  static const Set<String> _tamilThemeSounds = {
    // Vesak
    'vesak_completed.mp3',

    // Deepawali
    'deepawali_completed.mp3',
    'deepawali_counting_diya_completed.mp3',
    'deepawali_counting_diya_prompt.mp3',
    'deepawali_counting_flower_completed.mp3',
    'deepawali_counting_flower_prompt.mp3',
    'deepawali_decorate_diya_prompt.mp3',
    'deepawali_drawing_rangoli_completed.mp3',
    'deepawali_drawing_rangoli_prompt.mp3',
    'deepawali_finding_diya_prompt.mp3',
    'deepawali_greeting_card_completed.mp3',
    'deepawali_greeting_card_prompt.mp3',
    'deepawali_listening_completed.mp3',
    'deepawali_listening_correct.mp3',
    'deepawali_listening_prompt.mp3',
    'deepawali_listening_wrong.mp3',
    'deepawali_memory_completed.mp3',
    'deepawali_memory_prompt.mp3',
    'deepawali_pattern_prompt.mp3',
    'deepawali_rangoli_color_completed.mp3',
    'deepawali_rangoli_color_prompt.mp3',
    'deepawali_shadow_completed.mp3',
    'deepawali_shadow_prompt.mp3',
    'deepawali_size_completed.mp3',
    'deepawali_size_prompt.mp3',
    'deepawali_sorting_diya_completed.mp3',
    'deepawali_sorting_diya_prompt.mp3',
    'deepawali_sweet_tray_completed.mp3',
    'deepawali_sweet_tray_prompt.mp3',

    // Avurudu
    'avurudu_koha_prompt.mp3',
    'avurudu_prep_prompt.mp3',
    'avurudu_moon_prompt.mp3',
    'avurudu_sort_prompt.mp3',
    'avurudu_temple_prompt.mp3',
    'avurudu_dawn_prompt.mp3',
    'avurudu_work_prompt.mp3',
    'avurudu_sweets_prompt.mp3',
    'avurudu_elders_prompt.mp3',
    'avurudu_plant_prompt.mp3',
  };

  static String getLocalizedPath(String path) {
    if (AppLanguageScope.code == 'ta' && path.startsWith('audio/themes/')) {
      final filename = path.substring('audio/themes/'.length);
      if (_tamilThemeSounds.contains(filename)) {
        return 'audio/themes/tamil/$filename';
      }
    }
    return path;
  }

  static Future<void> play(String path, {String? text}) async {
    try {
      await _player.stop();
      await TtsHelper.stop();
      
      if (isEnglish) {
        final speakText = text ?? ThemeLocalizer.getSpeechTextForPath(path);
        if (speakText != null && speakText.isNotEmpty) {
          await TtsHelper.speak(speakText, languageCode: 'en-US');
          return;
        }
      }

      final resolvedPath = getLocalizedPath(path);
      await _player.play(AssetSource(resolvedPath));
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
  static Future<void> playCorrectVoice() => play(
        'audio/themes/vesak_sorting_correct.mp3',
        text: ThemeLocalizer.translate('correct_voice', 'නියමයි! හරිම!'),
      );

  /// Plays the Sinhala "wrong/error" voice clip: "අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!"
  static Future<void> playWrongVoice() => play(
        'audio/themes/avurudu_work_wrong.mp3',
        text: ThemeLocalizer.translate(
            'wrong_voice', 'අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!'),
      );

  /// Plays the Sinhala "wrong sky/finding" voice clip: "අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු."
  static Future<void> playWrongSkyVoice() => play(
        'audio/themes/avurudu_moon_wrong.mp3',
        text: ThemeLocalizer.translate(
            'wrong_sky_voice', 'අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු.'),
      );
}
