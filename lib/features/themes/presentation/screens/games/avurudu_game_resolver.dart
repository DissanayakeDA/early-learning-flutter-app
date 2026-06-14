import 'package:flutter/material.dart';
import '../../../models/theme_module.dart';
import '../../../models/theme_activity.dart';
import '../theme_story_screen.dart';
import 'avurudu_dawn_game.dart';
import 'avurudu_elders_game.dart';
import 'avurudu_hearth_game.dart';
import 'avurudu_koha_game.dart';
import 'avurudu_moon_game.dart';
import 'avurudu_plant_game.dart';
import 'avurudu_sweets_game.dart';
import 'avurudu_temple_game.dart';
import 'avurudu_work_bag_game.dart';
import 'avurudu_work_game.dart';
import 'avurudu_prep_game.dart';
import 'eid_drawing_game.dart';
import 'eid_moon_game.dart';
import 'eid_mosque_game.dart';
import 'eid_charity_game.dart';
import 'eid_deeds_game.dart';
import 'eid_iftar_game.dart';
import 'eid_counting_game.dart';
import 'eid_listening_game.dart';
import 'eid_shadow_game.dart';
import 'eid_memory_game.dart';
import 'vesak_counting_game.dart';
import 'vesak_sorting_game.dart';
import 'vesak_listening_game.dart';
import 'vesak_finding_game.dart';
import 'vesak_drawing_game.dart';
import 'vesak_pattern_game.dart';
import 'vesak_shadow_game.dart';
import 'vesak_memory_game.dart';
import 'vesak_size_game.dart';
import 'vesak_sharing_game.dart';

import 'christmas_counting_game.dart';
import 'christmas_drawing_game.dart';
import 'christmas_finding_game.dart';
import 'christmas_listening_game.dart';
import 'christmas_memory_game.dart';
import 'christmas_pattern_game.dart';
import 'christmas_shadow_game.dart';
import 'christmas_sharing_game.dart';
import 'christmas_size_game.dart';
import 'christmas_sorting_game.dart';

import 'deepawali_counting_diya_game.dart';
import 'deepawali_counting_flower_game.dart';
import 'deepawali_decorate_diya_game.dart';
import 'deepawali_drawing_rangoli_game.dart';
import 'deepawali_finding_diya_game.dart';
import 'deepawali_finding_star_game.dart';
import 'deepawali_greeting_card_game.dart';
import 'deepawali_listening_game.dart';
import 'deepawali_memory_game.dart';
import 'deepawali_pattern_game.dart';
import 'deepawali_rangoli_color_game.dart';
import 'deepawali_shadow_game.dart';
import 'deepawali_size_game.dart';
import 'deepawali_sorting_diya_game.dart';
import 'deepawali_sweet_tray_game.dart';

Widget getGameScreen(ThemeActivity activity, ThemeModule module) {
  if (activity.gameType == ThemeGameType.storybook) {
    return ThemeStoryScreen(activity: activity);
  }
  switch (activity.id) {
    case 'avurudu_koha':
      return AvuruduKohaGame(activity: activity, module: module);
    case 'avurudu_prep':
      return AvuruduPrepGame(activity: activity, module: module);
    case 'avurudu_moon':
      return AvuruduMoonGame(activity: activity, module: module);
    case 'avurudu_dawn':
      return AvuruduHearthGame(activity: activity, module: module);
    case 'avurudu_temple':
      return AvuruduTempleGame(activity: activity, module: module);
    case 'avurudu_hearth':
      return AvuruduDawnGame(activity: activity, module: module);
    case 'avurudu_table':
      return AvuruduWorkGame(activity: activity, module: module);
    case 'avurudu_sweets':
      return AvuruduSweetsGame(activity: activity, module: module);
    case 'avurudu_elders':
      return AvuruduEldersGame(activity: activity, module: module);
    case 'avurudu_work':
      return AvuruduWorkBagGame(activity: activity, module: module);
    case 'avurudu_plant':
      return AvuruduPlantGame(activity: activity, module: module);

    // Eid Activities
    case 'eid_drawing':
      return EidDrawingGame(activity: activity, module: module);
    case 'eid_moon':
      return EidMoonGame(activity: activity, module: module);
    case 'eid_mosque':
      return EidMosqueGame(activity: activity, module: module);
    case 'eid_charity':
      return EidCharityGame(activity: activity, module: module);
    case 'eid_deeds':
      return EidDeedsGame(activity: activity, module: module);
    case 'eid_iftar':
      return EidIftarGame(activity: activity, module: module);
    case 'eid_counting':
      return EidCountingGame(activity: activity, module: module);
    case 'eid_listening':
      return EidListeningGame(activity: activity, module: module);
    case 'eid_shadow':
      return EidShadowGame(activity: activity, module: module);
    case 'eid_memory':
      return EidMemoryGame(activity: activity, module: module);

    // Vesak Activities
    case 'vesak_counting':
      return VesakCountingGame(activity: activity, module: module);
    case 'vesak_sorting':
      return VesakSortingGame(activity: activity, module: module);
    case 'vesak_listening':
      return VesakListeningGame(activity: activity, module: module);
    case 'vesak_finding':
      return VesakFindingGame(activity: activity, module: module);
    case 'vesak_drawing':
      return VesakDrawingGame(activity: activity, module: module);
    case 'vesak_pattern':
      return VesakPatternGame(activity: activity, module: module);
    case 'vesak_shadow':
      return VesakShadowGame(activity: activity, module: module);
    case 'vesak_memory':
      return VesakMemoryGame(activity: activity, module: module);
    case 'vesak_size':
      return VesakSizeGame(activity: activity, module: module);
    case 'vesak_sharing':
      return VesakSharingGame(activity: activity, module: module);

    // Christmas
    case 'christmas_counting':
      return ChristmasCountingGame(activity: activity, module: module);
    case 'christmas_sorting':
      return ChristmasSortingGame(activity: activity, module: module);
    case 'christmas_listening':
      return ChristmasListeningGame(activity: activity, module: module);
    case 'christmas_finding':
      return ChristmasFindingGame(activity: activity, module: module);
    case 'christmas_drawing':
      return ChristmasDrawingGame(activity: activity, module: module);
    case 'christmas_pattern':
      return ChristmasPatternGame(activity: activity, module: module);
    case 'christmas_shadow':
      return ChristmasShadowGame(activity: activity, module: module);
    case 'christmas_memory':
      return ChristmasMemoryGame(activity: activity, module: module);
    case 'christmas_size':
      return ChristmasSizeGame(activity: activity, module: module);
    case 'christmas_sharing':
      return ChristmasSharingGame(activity: activity, module: module);

    // Deepawali
    case 'deepawali_counting_diya':
      return DeepawaliCountingDiyaGame(activity: activity, module: module);
    case 'deepawali_counting_flower':
      return DeepawaliCountingFlowerGame(activity: activity, module: module);
    case 'deepawali_sorting_diya':
      return DeepawaliSortingDiyaGame(activity: activity, module: module);
    case 'deepawali_rangoli_color':
      return DeepawaliRangoliColorGame(activity: activity, module: module);
    case 'deepawali_sweet_tray':
      return DeepawaliSweetTrayGame(activity: activity, module: module);
    case 'deepawali_listening':
      return DeepawaliListeningGame(activity: activity, module: module);
    case 'deepawali_finding_diya':
      return DeepawaliFindingDiyaGame(activity: activity, module: module);
    case 'deepawali_finding_star':
      return DeepawaliFindingStarGame(activity: activity, module: module);
    case 'deepawali_pattern':
      return DeepawaliPatternGame(activity: activity, module: module);
    case 'deepawali_shadow':
      return DeepawaliShadowGame(activity: activity, module: module);
    case 'deepawali_memory':
      return DeepawaliMemoryGame(activity: activity, module: module);
    case 'deepawali_size':
      return DeepawaliSizeGame(activity: activity, module: module);
    case 'deepawali_drawing_rangoli':
      return DeepawaliDrawingRangoliGame(activity: activity, module: module);
    case 'deepawali_decorate_diya':
      return DeepawaliDecorateDiyaGame(activity: activity, module: module);
    case 'deepawali_greeting_card':
      return DeepawaliGreetingCardGame(activity: activity, module: module);
    default:
      return AvuruduKohaGame(activity: activity, module: module);
  }
}
