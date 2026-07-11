import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

// class ActivityVideos {
//   ActivityVideos._();

//   static const Map<String, String> _sinhalaByActivityId = {
//     'sound_animal': 'assets/videos/popups/sinhala/sound_animal_sinhala.mp4',
//     'sound_vehicle': 'assets/videos/popups/sinhala/sound_vehicle_sinhala.mp4',
//     'sound_nature': 'assets/videos/popups/sinhala/sound_nature_sinhala.mp4',
//     'sound_home': 'assets/videos/popups/sinhala/sound_home_sinhala.mp4',
//     'sound_replay': 'assets/videos/popups/sinhala/sound_replay_sinhala.mp4',
//     'sp_tap_picture': 'assets/videos/popups/sinhala/sp_tap_picture_sinhala.mp4',
//     'sp_bubble': 'assets/videos/popups/sinhala/sp_tap_picture_sinhala.mp4',
//     'sp_two_choice': 'assets/videos/popups/sinhala/sp_tap_picture_sinhala.mp4',
//     'sp_four_choice': 'assets/videos/popups/sinhala/sp_four_choice_sinhala.mp4',
//     'sp_hidden_sound': 'assets/videos/popups/sinhala/sp_hidden_sound_sinhala.mp4',
//     'rh_clap_tap': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
//     'rh_drum': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
//     'rh_slow_fast': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
//     'rh_rhyme': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
//     'rh_animal': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
//     'sd_same': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
//     'sd_diff': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
//     'sd_dif': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
//     'sd_loud_soft': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
//     'sd_replay': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
//     'sd_memory': 'assets/videos/popups/sinhala/sd_memory_sinhala.mp4',
//     'ps_beginning': 'assets/videos/popups/sinhala/ps_beginning_sinhala.mp4',
//     'ps_story_01': 'assets/videos/popups/sinhala/ps_story_01_sinhala.mp4',
//     'ps_story_02': 'assets/videos/popups/sinhala/ps_story_02_sinhala.mp4',
//     'ps_story_03': 'assets/videos/popups/sinhala/ps_story_03_sinhala.mp4',
//     'ps_next': 'assets/videos/popups/sinhala/ps_next_sinhala.mp4',
//     'ps_tell': 'assets/videos/popups/sinhala/ps_tell_sinhala.mp4',
//     'ps_memory': 'assets/videos/popups/sinhala/ps_memory_sinhala.mp4',
//     'bk_cover': 'assets/videos/popups/sinhala/bk_cover_sinhala.mp4',
//     'bk_turn': 'assets/videos/popups/sinhala/bk_turn_sinhala.mp4',
//     'bk_area': 'assets/videos/popups/sinhala/bk_area_sinhala.mp4',
//     'bk_read': 'assets/videos/popups/sinhala/bk_read_sinhala.mp4',
//     'bk_choose': 'assets/videos/popups/sinhala/bk_choose_sinhala.mp4',
//     'vd_same_fruit': 'assets/videos/popups/sinhala/vd_same_fruit_sinhala.mp4',
//     'vd_same_animal': 'assets/videos/popups/sinhala/vd_same_animal_sinhala.mp4',
//     'vd_diff': 'assets/videos/popups/sinhala/vd_dif_sinhala.mp4',
//     'vd_dif': 'assets/videos/popups/sinhala/vd_dif_sinhala.mp4',
//     'vd_sort_fruit_animal': 'assets/videos/popups/sinhala/vd_sort_fruit_animal_sinhala.mp4',
//     'vd_sort_home': 'assets/videos/popups/sinhala/vd_sort_home_sinhala.mp4',
//     'vd_memory': 'assets/videos/popups/sinhala/vd_memory_sinhala.mp4',
//     'vd_scan_shape': 'assets/videos/popups/sinhala/vd_scan_shape_sinhala.mp4',
//     'vd_scan_symbol': 'assets/videos/popups/sinhala/vd_scan_symbol_sinhala.mp4',
//     'lt_target': 'assets/videos/popups/sinhala/lt_target_sinhala.mp4',
//     'lt_sound': 'assets/videos/popups/sinhala/lt_sound_sinhala.mp4',
//     'lt_picture': 'assets/videos/popups/sinhala/lt_picture_sinhala.mp4',
//     'lt_shadow': 'assets/videos/popups/sinhala/lt_shadow_sinhala.mp4',
//     'lt_odd': 'assets/videos/popups/sinhala/lt_odd_sinhala.mp4',
//     'lt_picture_drag': 'assets/videos/popups/sinhala/lt_picture_drag_sinhala.mp4',
//     'lt_memory': 'assets/videos/popups/sinhala/lt_memory_sinhala.mp4',
//     'wp_match': 'assets/videos/popups/sinhala/wp_match_sinhala.mp4',
//     'wp_listen': 'assets/videos/popups/sinhala/wp_listen_sinhala.mp4',
//     'wp_market': 'assets/videos/popups/sinhala/wp_market_sinhala.mp4',
//     'wp_home': 'assets/videos/popups/sinhala/wp_home_sinhala.mp4',
//     'wp_memory': 'assets/videos/popups/sinhala/wp_memory_sinhala.mp4',
//   };

//   static const Map<String, String> byActivityId = _sinhalaByActivityId;

//   static String? assetFor(String activityId, AppLanguage language) {
//     // Only Sinhala popup videos were provided by the user, so all languages
//     // reuse the same popup clip for the matching activity when available.
//     return _sinhalaByActivityId[activityId];
//   }
// }









class ActivityVideos {
  ActivityVideos._();

  static const Map<String, String> _sinhalaByActivityId = {
    'sound_animal': 'assets/videos/popups/sinhala/sound_animal_sinhala.mp4',
    'sound_vehicle': 'assets/videos/popups/sinhala/sound_vehicle_sinhala.mp4',
    'sound_nature': 'assets/videos/popups/sinhala/sound_nature_sinhala.mp4',
    'sound_home': 'assets/videos/popups/sinhala/sound_home_sinhala.mp4',
    'sound_replay': 'assets/videos/popups/sinhala/sound_replay_sinhala.mp4',
    'sp_tap_picture': 'assets/videos/popups/sinhala/sp_tap_picture_sinhala.mp4',
    'sp_bubble': 'assets/videos/popups/sinhala/sp_tap_picture_sinhala.mp4',
    'sp_two_choice': 'assets/videos/popups/sinhala/sp_tap_picture_sinhala.mp4',
    'sp_four_choice': 'assets/videos/popups/sinhala/sp_four_choice_sinhala.mp4',
    'sp_hidden_sound': 'assets/videos/popups/sinhala/sp_hidden_sound_sinhala.mp4',
    'rh_clap_tap': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
    'rh_drum': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
    'rh_slow_fast': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
    'rh_rhyme': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
    'rh_animal': 'assets/videos/popups/sinhala/rh_rhyme_sinhala.mp4',
    'sd_same': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
    'sd_diff': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
    'sd_dif': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
    'sd_loud_soft': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
    'sd_replay': 'assets/videos/popups/sinhala/sd_replay_sinhala.mp4',
    'sd_memory': 'assets/videos/popups/sinhala/sd_memory_sinhala.mp4',
    'ps_beginning': 'assets/videos/popups/sinhala/ps_beginning_sinhala.mp4',
    'ps_story_01': 'assets/videos/popups/sinhala/ps_story_01_sinhala.mp4',
    'ps_story_02': 'assets/videos/popups/sinhala/ps_story_02_sinhala.mp4',
    'ps_story_03': 'assets/videos/popups/sinhala/ps_story_03_sinhala.mp4',
    'ps_next': 'assets/videos/popups/sinhala/ps_next_sinhala.mp4',
    'ps_tell': 'assets/videos/popups/sinhala/ps_tell_sinhala.mp4',
    'ps_memory': 'assets/videos/popups/sinhala/ps_memory_sinhala.mp4',
    'bk_cover': 'assets/videos/popups/sinhala/bk_cover_sinhala.mp4',
    'bk_turn': 'assets/videos/popups/sinhala/bk_turn_sinhala.mp4',
    'bk_area': 'assets/videos/popups/sinhala/bk_area_sinhala.mp4',
    'bk_read': 'assets/videos/popups/sinhala/bk_read_sinhala.mp4',
    'bk_choose': 'assets/videos/popups/sinhala/bk_choose_sinhala.mp4',
    'vd_same_fruit': 'assets/videos/popups/sinhala/vd_same_fruit_sinhala.mp4',
    'vd_same_animal': 'assets/videos/popups/sinhala/vd_same_animal_sinhala.mp4',
    'vd_diff': 'assets/videos/popups/sinhala/vd_dif_sinhala.mp4',
    'vd_dif': 'assets/videos/popups/sinhala/vd_dif_sinhala.mp4',
    'vd_sort_fruit_animal': 'assets/videos/popups/sinhala/vd_sort_fruit_animal_sinhala.mp4',
    'vd_sort_home': 'assets/videos/popups/sinhala/vd_sort_home_sinhala.mp4',
    'vd_memory': 'assets/videos/popups/sinhala/vd_memory_sinhala.mp4',
    'vd_scan_shape': 'assets/videos/popups/sinhala/vd_scan_shape_sinhala.mp4',
    'vd_scan_symbol': 'assets/videos/popups/sinhala/vd_scan_symbol_sinhala.mp4',
    'lt_target': 'assets/videos/popups/sinhala/lt_target_sinhala.mp4',
    'lt_sound': 'assets/videos/popups/sinhala/lt_sound_sinhala.mp4',
    'lt_picture': 'assets/videos/popups/sinhala/lt_picture_sinhala.mp4',
    'lt_shadow': 'assets/videos/popups/sinhala/lt_shadow_sinhala.mp4',
    'lt_odd': 'assets/videos/popups/sinhala/lt_odd_sinhala.mp4',
    'lt_picture_drag': 'assets/videos/popups/sinhala/lt_picture_drag_sinhala.mp4',
    'lt_memory': 'assets/videos/popups/sinhala/lt_memory_sinhala.mp4',
    'wp_match': 'assets/videos/popups/sinhala/wp_match_sinhala.mp4',
    'wp_listen': 'assets/videos/popups/sinhala/wp_listen_sinhala.mp4',
    'wp_market': 'assets/videos/popups/sinhala/wp_market_sinhala.mp4',
    'wp_home': 'assets/videos/popups/sinhala/wp_home_sinhala.mp4',
    'wp_memory': 'assets/videos/popups/sinhala/wp_memory_sinhala.mp4',
  };

  static const Map<String, String> byActivityId = _sinhalaByActivityId;

  static String? assetFor(String activityId, AppLanguage language) {
    if (language != AppLanguage.sinhala) return null;
    return _sinhalaByActivityId[activityId];
  }

}
