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
    default:
      return AvuruduKohaGame(activity: activity, module: module);
  }
}
