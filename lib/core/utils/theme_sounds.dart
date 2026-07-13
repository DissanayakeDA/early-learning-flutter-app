import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../audio/media_focus.dart';
import '../localization/localized_text.dart';
import '../localization/theme_localizer.dart';
import 'tts_helper.dart';
import '../assets/app_assets.dart';

class ThemeSounds {
  ThemeSounds._();

  static bool get isEnglish => AppLanguageScope.code == 'en';

  static final AudioPlayer _player = _makePlayer();

  /// Dedicated lightweight player for correct-answer dings.
  /// Kept separate so it never interrupts the narration player.
  static final AudioPlayer _dingPlayer =
      AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  static AudioPlayer _makePlayer() {
    final player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    // Theme activity voice prompts (and their correct/wrong feedback) play
    // through this player — mute the background music while they sound.
    MediaFocus.bindAudioPlayer(player, tag: 'themeSounds');
    return player;
  }

  static const Set<String> _tamilThemeSounds = {
    // Christmas
    'christmas_completed.mp3',
    // Christmas
    'christmas_correct.mp3',
    // Christmas
    'christmas_listening_completed.mp3',
    // Christmas
    'christmas_listening_wrong.mp3',
    // Christmas
    'christmas_listening_knock.mp3',
    // Christmas
    'christmas_listening_gift.mp3',
    // Christmas
    'christmas_listening_bell.mp3',
    // Christmas
    'christmas_listening_prompt.mp3',
    // Christmas
    'christmas_sharing_completed.mp3',
    // Christmas
    'christmas_sharing_prompt.mp3',
    // Christmas
    'christmas_size_completed.mp3',
    // Christmas
    'christmas_size_prompt.mp3',
    // Christmas
    'christmas_memory_completed.mp3',
    // Christmas
    'christmas_memory_prompt.mp3',
    // Christmas
    'christmas_shadow_completed.mp3',
    // Christmas
    'christmas_shadow_prompt.mp3',
    // Christmas
    'christmas_pattern_completed.mp3',
    // Christmas
    'christmas_pattern_prompt.mp3',
    // Christmas
    'christmas_drawing_completed.mp3',
    // Christmas
    'christmas_drawing_prompt.mp3',
    // Christmas
    'christmas_finding_completed.mp3',
    // Christmas
    'christmas_finding_prompt.mp3',
    // Christmas
    'christmas_sorting_completed.mp3',
    // Christmas
    'christmas_sorting_prompt.mp3',
    // Christmas
    'christmas_counting_completed.mp3',
    // Christmas
    'christmas_counting_correct.mp3',
    // Christmas
    'christmas_counting_prompt.mp3',
    // Eid
    'eid_listening_completed.mp3',
    // Eid
    'eid_listening_correct.mp3',
    // Eid
    'eid_listening_wrong.mp3',
    // Eid
    'eid_listening_prompt.mp3',
    // Eid
    'eid_counting_completed.mp3',
    // Eid
    'eid_counting_prompt.mp3',
    // Eid
    'eid_memory_completed.mp3',
    // Eid
    'eid_memory_wrong.mp3',
    // Eid
    'eid_memory_correct.mp3',
    // Eid
    'eid_memory_prompt.mp3',
    // Eid
    'eid_shadow_completed.mp3',
    // Eid
    'eid_shadow_correct.mp3',
    // Eid
    'eid_shadow_prompt.mp3',
    // Eid
    'eid_drawing_completed.mp3',
    // Eid
    'eid_drawing_incomplete.mp3',
    // Eid
    'eid_drawing_correct.mp3',
    // Eid
    'eid_drawing_wrong.mp3',
    // Eid
    'eid_drawing_prompt.mp3',
    // Eid
    'eid_deeds_completed.mp3',
    // Eid
    'eid_deeds_wrong.mp3',
    // Eid
    'eid_deeds_correct.mp3',
    // Eid
    'eid_deeds_prompt.mp3',
    // Eid
    'eid_charity_completed.mp3',
    // Eid
    'eid_charity_coin_instruction.mp3',
    // Eid
    'eid_charity_prompt.mp3',
    // Eid
    'eid_iftar_completed.mp3',
    // Eid
    'eid_iftar_correct.mp3',
    // Eid
    'eid_iftar_prompt.mp3',
    // Eid
    'eid_mosque_completed.mp3',
    // Eid
    'eid_mosque_placed.mp3',
    // Eid
    'eid_mosque_prompt.mp3',
    // Eid
    'eid_moon_completed.mp3',
    // Eid
    'eid_moon_wrong.mp3',
    // Eid
    'eid_moon_prompt.mp3',
    // Vesak
    'vesak_drawing_complete.mp3',
    'vesak_drawing_prompt.mp3',
    'vesak_sorting_complete.mp3',
    'vesak_sorting_wrong.mp3',
    'vesak_sorting_correct.mp3',
    'vesak_sorting_prompt.mp3',
    'vesak_sharing_prompt.mp3',
    'vesak_size_prompt.mp3',
    'vesak_memory_prompt.mp3',
    'vesak_shadow_prompt.mp3',
    'vesak_pattern_prompt.mp3',
    'vesak_finding_correct.mp3',
    'vesak_finding_prompt.mp3',
    'vesak_listening_complete.mp3',
    'vesak_listening_wrong.mp3',
    'vesak_listening_correct.mp3',
    'vesak_listening_drum.mp3',
    'vesak_listening_bell.mp3',
    'vesak_listening_sadhu.mp3',
    'vesak_listening_prompt.mp3',
    'vesak_counting_complete.mp3',
    'vesak_counting_prompt.mp3',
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
    'avurudu_prep_completed.mp3',
    'avurudu_prep_wrong_color.mp3',
    'avurudu_prep_pots_start.mp3',
    'avurudu_prep_window_prompt.mp3',
    'avurudu_prep_door_painted.mp3',
    'avurudu_prep_roof_painted.mp3',
    'avurudu_prep_walls_painted.mp3',
    'avurudu_prep_paint_start.mp3',
    'avurudu_prep_cleaning_done.mp3',
    'avurudu_prep_arrange_start.mp3',
    'avurudu_prep_left_chair_placed.mp3',
    'avurudu_prep_chairs_placed.mp3',
    'avurudu_prep_vase_placed.mp3',
    'avurudu_koha_completed.mp3',
    'avurudu_koha_flowers_found.mp3',
    'avurudu_koha_one_left.mp3',
    'avurudu_koha_found.mp3',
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
  static final ValueNotifier<bool> isAudioPlaying = ValueNotifier<bool>(false);
  static int _playbackSessionId = 0;

  static String getLocalizedPath(String path) {
    if (AppLanguageScope.code == 'ta' && path.startsWith('audio/themes/')) {
      final filename = path.substring('audio/themes/'.length);
      if (_tamilThemeSounds.contains(filename)) {
        return 'audio/themes/tamil/$filename';
      }
    }
    return path;
  }

  static Future<Duration> play(String path, {String? text}) async {
    final sessionId = ++_playbackSessionId;
    isAudioPlaying.value = true;
    Duration duration = const Duration(seconds: 3);

    try {
      await _player.stop();
      await TtsHelper.stop();

      final isThemeSound = path.startsWith('audio/themes/');
      final filename = isThemeSound ? path.split('/').last : '';
      final bool isPhysical = _tamilThemeSounds.contains(filename) ||
          _tamilThemeSounds.contains(filename.replaceAll('.mp4', '.mp3')) ||
          filename == 'avurudu_prep_prompt.mp4';
      final bool useTts = isThemeSound && !isPhysical;
      final bool isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';

      final stopwatch = Stopwatch()..start();
      if ((useTts || isEnglish) && !isSinhala) {
        final speakText = text ?? ThemeLocalizer.getSpeechTextForPath(path);
        if (speakText != null && speakText.isNotEmpty) {
          final String ttsLang = AppLanguageScope.code == 'ta'
              ? 'ta-IN'
              : AppLanguageScope.code == 'en'
                  ? 'en-US'
                  : 'si-LK';
          await TtsHelper.speak(speakText, languageCode: ttsLang);
          stopwatch.stop();
          final elapsed = stopwatch.elapsedMilliseconds;
          duration = Duration(milliseconds: elapsed > 2000 ? elapsed : 2000);
          return duration;
        }
      }

      final resolvedPath = getLocalizedPath(path);
      await _player.play(AppAssets.audioSource(resolvedPath));
      stopwatch.stop();

      try {
        final fileDuration = await _player.getDuration();
        if (fileDuration != null && fileDuration.inMilliseconds > 1500) {
          duration = fileDuration + const Duration(milliseconds: 300);
          return duration;
        }
      } catch (_) {}

      // Fallbacks
      if (filename == 'eid_mosque_prompt.mp3') {
        duration = const Duration(milliseconds: 10500);
      } else if (filename == 'eid_moon_prompt.mp3') {
        duration = const Duration(milliseconds: 10500);
      } else if (filename == 'eid_iftar_prompt.mp3') {
        duration = const Duration(milliseconds: 9500);
      } else if (filename == 'eid_charity_prompt.mp3') {
        duration = const Duration(milliseconds: 8500);
      } else if (filename == 'eid_counting_prompt.mp3') {
        duration = const Duration(milliseconds: 9500);
      } else if (filename == 'eid_listening_prompt.mp3') {
        duration = const Duration(milliseconds: 9200);
      } else {
        duration = const Duration(seconds: 8);
      }
    } catch (e) {
      debugPrint("ThemeSounds Error playing audio $path: $e");
    } finally {
      Future.delayed(duration, () {
        if (sessionId == _playbackSessionId) {
          isAudioPlaying.value = false;
        }
      });
    }
    return duration;
  }

  static Future<void> stop() async {
    _playbackSessionId++;
    isAudioPlaying.value = false;
    try {
      await _player.stop();
      await TtsHelper.stop();
    } catch (_) {}
  }

  /// Plays the generic correct ding via the shared narration player.
  /// Use this in games that route all audio through ThemeSounds.play().
  static Future<Duration> playCorrectDing() => play('audio/correct.mp3');

  /// Plays a short correct-answer ding using a dedicated side-channel player
  /// so it never stops or interrupts ongoing narration.
  /// Use this in avurudu games (and any other game with their own _audioPlayer)
  /// where you want instant feedback without cutting the voice line.
  static Future<void> playCorrectDingEffect() async {
    try {
      await _dingPlayer.stop();
      await _dingPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
    } catch (e) {
      debugPrint('ThemeSounds ding error: $e');
    }
  }

  /// Plays the generic wrong buzz
  static Future<Duration> playWrongBuzz() => play('audio/wrong.mp3');

  /// Plays the Sinhala "correct/success" voice clip: "සුපිරි! ඒක හරි තැන."
  static Future<Duration> playCorrectVoice() => play(
        'audio/themes/vesak_sorting_correct.mp3',
        text: ThemeLocalizer.translate('correct_voice', 'නියමයි! හරිම!'),
      );

  /// Plays the Sinhala "wrong/error" voice clip: "අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!"
  static Future<Duration> playWrongVoice() {
    if (AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta') {
      return playWrongBuzz();
    }
    return play(
      'audio/themes/avurudu_work_wrong.mp3',
      text: ThemeLocalizer.translate(
          'wrong_voice', 'අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!'),
    );
  }

  /// Plays the Sinhala "wrong sky/finding" voice clip: "අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු."
  static Future<Duration> playWrongSkyVoice() {
    if (AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta') {
      return playWrongBuzz();
    }
    return play(
      'audio/themes/avurudu_moon_wrong.mp3',
      text: ThemeLocalizer.translate(
          'wrong_sky_voice', 'අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු.'),
    );
  }

  /// Plays a prompt sound and returns its actual duration (or a fallback if TTS is used).
  static Future<Duration> playPrompt(String path, {String? text}) {
    return play(path, text: text);
  }
}
