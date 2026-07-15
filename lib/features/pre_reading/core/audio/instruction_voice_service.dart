import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/audio/audio_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

/// Plays the instruction voice that matches the language selected by the child.
///
/// Sinhala instructions continue to use the existing MP4 audio path in
/// [ActivityVideoPopup]. Tamil uses the user-provided recordings, while English
/// uses the device's Flutter text-to-speech voice.
class InstructionVoiceService {
  InstructionVoiceService._();

  static final InstructionVoiceService instance = InstructionVoiceService._();

  final FlutterTts _tts = FlutterTts();

  static const Map<String, String> _tamilByActivityId = {
    'sound_animal': 'assets/audio/tamil/sound_animal_tamil.ogg',
    'sound_vehicle': 'assets/audio/tamil/sound_vehicle_tamil.ogg',
    'sound_nature': 'assets/audio/tamil/sound_nature_tamil.ogg',
    'sound_home': 'assets/audio/tamil/sound_home_tamil.ogg',
    'sound_replay': 'assets/audio/tamil/sound_replay_tamil.ogg',
    'sp_tap_picture': 'assets/audio/tamil/sp_tap_picture_tamil.ogg',
    'sp_bubble': 'assets/audio/tamil/sp_bubble_tamil.ogg',
    'sp_two_choice': 'assets/audio/tamil/sp_two_choice_tamil.ogg',
    'sp_four_choice': 'assets/audio/tamil/sp_four_choice_tamil.ogg',
    'sp_hidden_sound': 'assets/audio/tamil/sp_hidden_sound_tamil.ogg',
    'rh_clap_tap': 'assets/audio/tamil/rh_clap_tap_tamil.ogg',
    'rh_drum': 'assets/audio/tamil/rh_drum_tamil.ogg',
    'rh_slow_fast': 'assets/audio/tamil/rh_slow_fast_tamil.ogg',
    'rh_rhyme': 'assets/audio/tamil/rh_rhyme_tamil.ogg',
    'rh_animal': 'assets/audio/tamil/rh_animal_tamil.ogg',
    'sd_same': 'assets/audio/tamil/sd_same_tamil.ogg',
    'sd_diff': 'assets/audio/tamil/sd_dif_tamil.ogg',
    'sd_dif': 'assets/audio/tamil/sd_dif_tamil.ogg',
    'sd_loud_soft': 'assets/audio/tamil/sd_loud_soft_tamil.ogg',
    'sd_replay': 'assets/audio/tamil/sd_replay_tamil.ogg',
    'sd_memory': 'assets/audio/tamil/sd_memory_tamil.ogg',
    'ps_beginning': 'assets/audio/tamil/ps_beginning_tamil.ogg',
    'ps_story_01': 'assets/audio/tamil/ps_beginning_tamil.ogg',
    'ps_story_02': 'assets/audio/tamil/ps_story_02_tamil.ogg',
    'ps_story_03': 'assets/audio/tamil/ps_story_03_tamil.ogg',
    'ps_next': 'assets/audio/tamil/ps_next_tamil.ogg',
    'ps_tell': 'assets/audio/tamil/ps_tell_tamil.ogg',
    'ps_memory': 'assets/audio/tamil/ps_memory_tamil.ogg',
    'bk_cover': 'assets/audio/tamil/book_explore_tamil.ogg',
    'bk_turn': 'assets/audio/tamil/bk_turn_tamil.ogg',
    'bk_area': 'assets/audio/tamil/bk_area_tamil.ogg',
    'bk_read': 'assets/audio/tamil/bk_read_tamil.ogg',
    'bk_choose': 'assets/audio/tamil/bk_choose_tamil.ogg',
    'vd_same_fruit': 'assets/audio/tamil/vd_same_fruit_tamil.ogg',
    'vd_same_animal': 'assets/audio/tamil/vd_same_animal_tamil.ogg',
    'vd_diff': 'assets/audio/tamil/vd_dif_tamil.ogg',
    'vd_dif': 'assets/audio/tamil/vd_dif_tamil.ogg',
    'vd_sort_fruit_animal': 'assets/audio/tamil/visual_discrimination_tamil.ogg',
    'vd_sort_home': 'assets/audio/tamil/vd_sort_home_tamil.ogg',
    'vd_memory': 'assets/audio/tamil/vd_memory_tamil.ogg',
    'vd_scan_shape': 'assets/audio/tamil/vd_scan_shape_tamil.ogg',
    'vd_scan_symbol': 'assets/audio/tamil/vd_scan_symbol_tamil.ogg',
    'lt_target': 'assets/audio/tamil/lt_target_tamil.ogg',
    'lt_sound': 'assets/audio/tamil/lt_sound_tamil.ogg',
    'lt_picture': 'assets/audio/tamil/lt_picture_tamil.ogg',
    'lt_shadow': 'assets/audio/tamil/lt_shadow_tamil.ogg',
    'lt_odd': 'assets/audio/tamil/lt_odd_tamil.ogg',
    'lt_picture_drag': 'assets/audio/tamil/lt_picture_drag_tamil.ogg',
    'lt_memory': 'assets/audio/tamil/lt_memory_tamil.ogg',
    'wp_match': 'assets/audio/tamil/wp_match_tamil.ogg',
    'wp_listen': 'assets/audio/tamil/wp_listen_tamil.ogg',
    'wp_market': 'assets/audio/tamil/wp_market_tamil.ogg',
    'wp_home': 'assets/audio/tamil/wp_home_tamil.ogg',
    'wp_memory': 'assets/audio/tamil/word_picture_tamil.ogg',
  };

  static const Map<String, String> _englishByActivityId = {
    'sound_animal': 'Listen carefully to the animal sound. Then tap the matching picture.',
    'sound_vehicle': 'Listen carefully to the vehicle sound. Then tap the matching picture.',
    'sound_nature': 'Listen carefully to the nature sound. Then tap the matching picture.',
    'sound_home': 'Listen carefully to the sound from home. Then tap the matching picture.',
    'sound_replay': 'Tap the speaker to listen again, then choose the correct picture.',
    'sp_tap_picture': 'Listen to the sound and tap the matching picture.',
    'sp_bubble': 'Listen to the sound and choose the correct picture bubble.',
    'sp_two_choice': 'Listen to the sound and choose the correct picture from the two choices.',
    'sp_four_choice': 'Listen to the sound and choose the correct picture from the four choices.',
    'sp_hidden_sound': 'Listen carefully and find the picture that makes the sound.',
    'rh_clap_tap': 'Listen to the clap and tap pattern. Then copy the same rhythm.',
    'rh_drum': 'Listen to the drum pattern. Then tap the pads in the same order.',
    'rh_slow_fast': 'Listen to the rhythm and choose whether it is slow or fast.',
    'rh_rhyme': 'Listen to the rhyme and clap along with its rhythm.',
    'rh_animal': 'Listen to the animal friend’s rhythm and copy it.',
    'sd_same': 'Listen to both sounds and choose same when they match.',
    'sd_diff': 'Listen to both sounds and choose different when they do not match.',
    'sd_dif': 'Listen to both sounds and choose different when they do not match.',
    'sd_loud_soft': 'Listen carefully and choose whether the sound is loud or soft.',
    'sd_replay': 'Listen to the first and second sounds, then choose the correct answer.',
    'sd_memory': 'Listen to the sound pairs and remember which two sounds match.',
    'ps_beginning': 'Look at the pictures and choose what happens first.',
    'ps_story_01': 'Drag the morning story pictures into the correct order.',
    'ps_story_02': 'Drag the rainy-day story pictures into the correct order.',
    'ps_story_03': 'Drag the flower-growing story pictures into the correct order.',
    'ps_next': 'Look at the story and choose the picture that comes next.',
    'ps_tell': 'Look at the pictures and tell the story in your own words.',
    'ps_memory': 'Remember what happened at the beginning and at the end of the story.',
    'bk_cover': 'Look carefully and choose the front cover of the book.',
    'bk_turn': 'Tap or swipe to turn the page in the correct direction.',
    'bk_area': 'Tap the picture area, then tap the word area.',
    'bk_read': 'Listen carefully while the short story is read aloud.',
    'bk_choose': 'Choose a book from the bookshelf.',
    'vd_same_fruit': 'Find and match the two pictures of the same fruit.',
    'vd_same_animal': 'Find and match the two pictures of the same animal.',
    'vd_diff': 'Look carefully and tap the picture that is different.',
    'vd_dif': 'Look carefully and tap the picture that is different.',
    'vd_sort_fruit_animal': 'Drag each picture into the fruit group or the animal group.',
    'vd_sort_home': 'Look at the pictures and sort the household items correctly.',
    'vd_memory': 'Turn over the cards and find all the matching picture pairs.',
    'vd_scan_shape': 'Look across the row and find the round shape.',
    'vd_scan_symbol': 'Look across the row and find the bell symbol.',
    'lt_target': 'Look at the letters and tap the target letter.',
    'lt_sound': 'Listen to the letter sound and choose the matching letter.',
    'lt_picture': 'Match the letter with the picture whose word begins with that letter.',
    'lt_shadow': 'Match the same letter shown in different sizes.',
    'lt_odd': 'Look carefully and find the different letter.',
    'lt_picture_drag': 'Drag the correct beginning letter onto the matching picture.',
    'lt_memory': 'Turn over the cards and find all the matching letter pairs.',
    'wp_match': 'Drag each word onto its matching picture.',
    'wp_listen': 'Listen carefully and choose the matching word.',
    'wp_market': 'Match each market word with the correct fruit picture.',
    'wp_home': 'Match each household label with the correct picture.',
    'wp_memory': 'Turn over the cards and match each animal word with its picture.',
  };

  Future<void> play(String activityId, AppLanguage language) async {
    await stop();

    if (language == AppLanguage.tamil) {
      final asset = _tamilByActivityId[activityId];
      if (asset != null) {
        await AudioService.instance.playAsset(
          asset,
          maxDuration: const Duration(seconds: 30),
        );
      }
      return;
    }

    if (language == AppLanguage.english) {
      final prompt = _englishByActivityId[activityId] ??
          'Listen carefully and complete the activity.';
      await _speakEnglish(prompt);
    }
  }

  Future<void> _speakEnglish(String text) async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.42);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.05);
      await _tts.speak(text);
    } catch (error) {
      debugPrint('English instruction TTS unavailable: $error');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // TTS may not be initialized on every platform.
    }
    await AudioService.instance.stop();
  }
}
