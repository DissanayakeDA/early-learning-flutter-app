import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';

// class ActivityVisuals {
//   const ActivityVisuals._();

//   static String imageForActivity(String activityId, {String? fallback}) {
//     return _imageByActivityId[activityId] ?? fallback ?? ImgAssets.uiPanda;
//   }

//   static const Map<String, String> _imageByActivityId = {
//     // හඬ අහලා රූපය
//     'sound_animal': ImgAssets.animalsDog,
//     'sound_vehicle': ImgAssets.vehiclesBus,
//     'sound_nature': ImgAssets.soundRainSound,
//     'sound_home': ImgAssets.soundKnockTheDoorSound,
//     'sound_replay': ImgAssets.soundBellSound,
//     'sp_tap_picture': ImgAssets.screensSoundToPictureMatching,
//     'sp_bubble': ImgAssets.screensSoundToPictureMatching,
//     'sp_two_choice': ImgAssets.screensSoundToPictureMatching,
//     'sp_four_choice': ImgAssets.screensSoundToPictureMatching,
//     'sp_hidden_sound': ImgAssets.soundBellSound,

//     // තාලය හඳුනමු
//     'rh_clap_tap': ImgAssets.soundClapSound,
//     'rh_drum': ImgAssets.instrumentsDrum,
//     'rh_slow_fast': ImgAssets.soundTableTapSound,
//     'rh_rhyme': ImgAssets.screensRhythmAwareness,
//     'rh_animal': ImgAssets.animalsBunny,

//     // එක වගේ හඬ
//     'sd_same': ImgAssets.soundBellSound,
//     'sd_diff': ImgAssets.soundClapSound,
//     'sd_loud_soft': ImgAssets.soundThunderSound,
//     'sd_replay': ImgAssets.soundPageTurningSound,
//     'sd_memory': ImgAssets.screensSameOrDifferentSounds,

//     // පින්තූර කතාව
//     'ps_beginning': ImgAssets.storiesStory0101,
//     'ps_story_01': ImgAssets.storiesStory0101,
//     'ps_story_02': ImgAssets.storiesStory0201,
//     'ps_story_03': ImgAssets.storiesStory0301,
//     'ps_next': ImgAssets.storiesStory0102,
//     'ps_tell': ImgAssets.screensPictureStoryBuilder,
//     'ps_memory': ImgAssets.storiesStory0103,

//     // පොත බලමු
//     'bk_cover': ImgAssets.screensBookCoverFront,
//     'bk_turn': ImgAssets.storiesStory0102,
//     'bk_area': ImgAssets.screensBookExploration,
//     'bk_read': ImgAssets.storiesStory0202,
//     'bk_choose': ImgAssets.screensBookExploration,

//     // රූප හඳුනමු
//     'vd_same_fruit': ImgAssets.fruitsMango,
//     'vd_same_animal': ImgAssets.animalsDog,
//     'vd_diff': ImgAssets.animalsButterfly,
//     'vd_sort_fruit_animal': ImgAssets.fruitsApple,
//     'vd_sort_home': ImgAssets.soundKnockTheDoorSound,
//     'vd_memory': ImgAssets.screensPictureRecognitionAndVisualDiscrimination,
//     'vd_scan_shape': ImgAssets.screensPictureRecognitionAndVisualDiscrimination,
//     'vd_scan_symbol': ImgAssets.soundBellSound,

//     // අකුරු හොයමු
//     'lt_target': ImgAssets.sinhalaLettersLetterAYanna,
//     'lt_sound': ImgAssets.sinhalaLettersLetterTaYanna,
//     'lt_picture': ImgAssets.sinhalaLettersLetterMaYanna,
//     'lt_shadow': ImgAssets.sinhalaLettersLetterGaYanna,
//     'lt_odd': ImgAssets.sinhalaLettersLetterRaYanna,
//     'lt_picture_drag': ImgAssets.sinhalaLettersLetterAYanna,
//     'lt_memory': ImgAssets.screensSinhalaLetterSearch,

//     // වචන ගළපමු
//     'wp_match': ImgAssets.fruitsMango,
//     'wp_listen': ImgAssets.animalsBird,
//     'wp_market': ImgAssets.fruitsBanana,
//     'wp_home': ImgAssets.soundKnockTheDoorSound,
//     'wp_memory': ImgAssets.screensWordPictureMatching,
//   };
// }










class ActivityVisuals {
  const ActivityVisuals._();

  static String imageForActivity(String activityId, {String? fallback}) {
    return _imageByActivityId[activityId] ?? fallback ?? ImgAssets.uiPanda;
  }

  static const Map<String, String> _imageByActivityId = {
    // හඬ අහලා රූපය
    'sound_animal': ImgAssets.animalsDog,
    'sound_vehicle': ImgAssets.vehiclesBus,
    'sound_nature': ImgAssets.soundRainSound,
    'sound_home': ImgAssets.soundKnockTheDoorSound,
    'sound_replay': ImgAssets.soundBellSound,
    'sp_tap_picture': ImgAssets.screensSoundToPictureMatching,
    'sp_bubble': ImgAssets.screensSoundToPictureMatching,
    'sp_two_choice': ImgAssets.screensSoundToPictureMatching,
    'sp_four_choice': ImgAssets.screensSoundToPictureMatching,
    'sp_hidden_sound': ImgAssets.soundBellSound,

    // තාලය හඳුනමු
    'rh_clap_tap': ImgAssets.soundClapSound,
    'rh_drum': ImgAssets.instrumentsDrum,
    'rh_slow_fast': ImgAssets.soundTableTapSound,
    'rh_rhyme': ImgAssets.screensRhythmAwareness,
    'rh_animal': ImgAssets.animalsBunny,

    // එක වගේ හඬ
    'sd_same': ImgAssets.soundBellSound,
    'sd_diff': ImgAssets.soundClapSound,
    'sd_loud_soft': ImgAssets.soundThunderSound,
    'sd_replay': ImgAssets.soundPageTurningSound,
    'sd_memory': ImgAssets.screensSameOrDifferentSounds,

    // පින්තූර කතාව
    'ps_beginning': ImgAssets.storiesStory0101,
    'ps_story_01': ImgAssets.storiesStory0101,
    'ps_story_02': ImgAssets.storiesStory0201,
    'ps_story_03': ImgAssets.storiesStory0301,
    'ps_next': ImgAssets.storiesStory0102,
    'ps_tell': ImgAssets.screensPictureStoryBuilder,
    'ps_memory': ImgAssets.storiesStory0103,

    // පොත බලමු
    'bk_cover': ImgAssets.screensBookCoverFront,
    'bk_turn': ImgAssets.storiesStory0102,
    'bk_area': ImgAssets.screensBookExploration,
    'bk_read': ImgAssets.storiesStory0202,
    'bk_choose': ImgAssets.screensBookExploration,

    // රූප හඳුනමු
    'vd_same_fruit': ImgAssets.fruitsMango,
    'vd_same_animal': ImgAssets.animalsDog,
    'vd_diff': ImgAssets.animalsButterfly,
    'vd_sort_fruit_animal': ImgAssets.fruitsApple,
    'vd_sort_home': ImgAssets.soundKnockTheDoorSound,
    'vd_memory': ImgAssets.screensPictureRecognitionAndVisualDiscrimination,
    'vd_scan_shape': ImgAssets.screensPictureRecognitionAndVisualDiscrimination,
    'vd_scan_symbol': ImgAssets.soundBellSound,

    // අකුරු හොයමු
    'lt_target': ImgAssets.sinhalaLettersLetterAYanna,
    'lt_sound': ImgAssets.sinhalaLettersLetterTaYanna,
    'lt_picture': ImgAssets.sinhalaLettersLetterMaYanna,
    'lt_shadow': ImgAssets.sinhalaLettersLetterGaYanna,
    'lt_odd': ImgAssets.sinhalaLettersLetterRaYanna,
    'lt_picture_drag': ImgAssets.sinhalaLettersLetterAYanna,
    'lt_memory': ImgAssets.screensSinhalaLetterSearch,

    // වචන ගළපමු
    'wp_match': ImgAssets.fruitsMango,
    'wp_listen': ImgAssets.animalsBird,
    'wp_market': ImgAssets.fruitsBanana,
    'wp_home': ImgAssets.soundKnockTheDoorSound,
    'wp_memory': ImgAssets.screensWordPictureMatching,
  };
}
