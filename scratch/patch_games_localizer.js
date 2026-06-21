const fs = require('fs');
const path = require('path');

const GAMES_DIR = 'lib/features/themes/presentation/screens/games';
const files = fs.readdirSync(GAMES_DIR).filter(f => f.endsWith('.dart'));

const LOCALIZER_IMPORT = "import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';";

for (const file of files) {
  const filePath = path.join(GAMES_DIR, file);
  let content = fs.readFileSync(filePath, 'utf8');
  let modified = false;

  // 1. Add Localizer Import if missing
  if (content.includes("class ") && !content.includes(LOCALIZER_IMPORT)) {
    // Insert after standard material import
    content = content.replace(
      "import 'package:flutter/material.dart';",
      "import 'package:flutter/material.dart';\n" + LOCALIZER_IMPORT
    );
    modified = true;
  }

  // 2. Patch _playAudio method if it contains _audioPlayer
  if (content.includes("_audioPlayer") && content.includes("Future<void> _playAudio")) {
    const playAudioRegex = /Future<void> _playAudio\((String path|path)\) async \{(\s*)try \{(\s*)await _audioPlayer\.stop\(\);/;
    if (playAudioRegex.test(content)) {
      content = content.replace(playAudioRegex, (match, p1, p2, p3) => {
        return `Future<void> _playAudio(${p1}) async {${p2}try {${p3}await _audioPlayer.stop();${p2}if (ThemeSounds.isEnglish) {${p2}  await ThemeSounds.play(path);${p2}  return;${p2}}`;
      });
      modified = true;
      console.log(`Patched _playAudio in ${file}`);
    }
  }

  // 3. String replacements for specific games
  if (file === 'avurudu_koha_game.dart') {
    content = content
      .replace("'ගස් අතු අතර හැංගිලා ඉන්න කොහා කුරුල්ලාවයි, එරබදු මල් 2යි හොයාගමු!'", "ThemeLocalizer.translate('koha_prompt', 'ගස් අතු අතර හැංගිලා ඉන්න කොහා කුරුල්ලාවයි, එරබදු මල් 2යි හොයාගමු!')")
      .replace("'නියමයි! ඔයා කොහා කුරුල්ලාවයි මල් ටිකයි හොයාගත්තා!'", "ThemeLocalizer.translate('koha_completed', 'නියමයි! ඔයා කොහා කුරුල්ලාවයි මල් ටිකයි හොයාගත්තා!')")
      .replace("'කෝහා 🐦'", "ThemeLocalizer.translate('koha_item_koha', 'කෝහා 🐦')")
      .replace("'එරබදු මල් 🌸'", "ThemeLocalizer.translate('koha_item_flower', 'එරබදු මල් 🌸')")
      .replace("'මල් වට්ටිය 🌸'", "ThemeLocalizer.translate('koha_target', 'මල් වට්ටිය 🌸')");
    modified = true;
  }

  if (file === 'avurudu_prep_game.dart') {
    content = content
      .replace('"මිදුලේ තියෙන කුණු රොඩු අතුගාලා කුණු බාල්දියට දාමු!"', "ThemeLocalizer.translate('prep_step1', 'මිදුලේ තියෙන කුණු රොඩු අතුගාලා කුණු බාල්දියට දාමු!')")
      .replace('"දැන් පෝච්චි දෙක ලස්සන පාටවලින් පාට කරමු!"', "ThemeLocalizer.translate('prep_step2', 'දැන් පෝච්චි දෙක ලස්සන පාටවලින් පාට කරමු!')")
      .replace('"හරිම ලස්සනයි! පිරිසිදු කිරීම් සහ පෝච්චි පාට කිරීම් ඔක්කොම ඉවරයි!"', "ThemeLocalizer.translate('prep_completed', 'හරිම ලස්සනයි! පිරිසිදු කිරීම් සහ පෝච්චි පාට කිරීම් ඔක්කොම ඉවරයි!')")
      .replace("'කුණු බාල්දිය'", "ThemeLocalizer.translate('prep_trash_bin', 'කුණු බාල්දිය')")
      .replace("'කුණු රොඩු'", "ThemeLocalizer.translate('prep_dirt', 'කුණු රොඩු')");
    modified = true;
  }

  if (file === 'avurudu_moon_game.dart') {
    content = content
      .replace('"අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න!"', "ThemeLocalizer.translate('moon_prompt', 'අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න!')")
      .replace('"සුපිරි! ඔයා අලුත් හඳ, තරු සහ වලාකුළු හැමදේම හොයාගත්තා!"', "ThemeLocalizer.translate('moon_completed', 'සුපිරි! ඔයා අලුත් හඳ, තරු සහ වලාකුළු හැමදේම හොයාගත්තා!')");
    modified = true;
  }

  if (file === 'avurudu_hearth_game.dart') {
    content = content
      .replace("'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු!'", "ThemeLocalizer.translate('hearth_prompt', 'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු!')")
      .replace("'සුපිරි! කිරි ඉතිරුණා! සතුටුදායක අවුරුද්දක්!'", "ThemeLocalizer.translate('hearth_completed', 'සුපිරි! කිරි ඉතිරුණා! සතුටුදායක අවුරුද්දක්!')")
      .replace("'ළිප 🔥'", "ThemeLocalizer.translate('hearth_item_hearth', 'ළිප 🔥')")
      .replace("'දර 🪵'", "ThemeLocalizer.translate('hearth_item_wood', 'දර 🪵')")
      .replace("'කිරි මුට්ටිය 🍶'", "ThemeLocalizer.translate('hearth_item_pot', 'කිරි මුට්ටිය 🍶')");
    modified = true;
  }

  if (file === 'avurudu_dawn_game.dart') {
    content = content
      .replace('"අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය බඩු ටික වර්ග කරලා එකතු කරමු!"', "ThemeLocalizer.translate('dawn_prompt', 'අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය බඩු ටික වර්ග කරලා එකතු කරමු!')")
      .replace('"සුපිරි! ඔයා කිරි උතුරවන්න අවශ්‍ය හැමදේම එකතු කළා!"', "ThemeLocalizer.translate('dawn_completed', 'සුපිරි! ඔයා කිරි උතුරවන්න අවශ්‍ය හැමදේම එකතු කළා!')")
      .replace("'කිරි උතුරවන්න අවශ්‍ය දේ'", "ThemeLocalizer.translate('dawn_target', 'කිරි උතුරවන්න අවශ්‍ය දේ')");
    modified = true;
  }

  if (file === 'avurudu_temple_game.dart') {
    content = content
      .replace("'🙏 සාධු! සාධු! ලස්සනයි! 🙏'", "ThemeLocalizer.translate('temple_completed', '🙏 සාධු! සාධු! ලස්සනයි! 🙏')")
      .replace("'🪔 මේසය උඩ පහන් කීයක් තියෙනවද කියලා ගණන් කරලා, නිවැරදි අංකය තෝරන්න!'", "ThemeLocalizer.translate('temple_count_lamps', '🪔 මේසය උඩ පහන් කීයක් තියෙනවද කියලා ගණන් කරලා, නිවැරදි අංකය තෝරන්න!')")
      .replace("'🪔 නියමයි! පහන් තුනයි! දැන් ඉටිපන්දමෙන් පහන් පත්තු කරමු!'", "ThemeLocalizer.translate('temple_light_lamps', '🪔 නියමයි! පහන් තුනයි! දැන් ඉටිපන්දමෙන් පහන් පත්තු කරමු!')")
      .replace("'❌ අයියෝ වැරදියි! පහන් කීයක් තියෙනවද කියලා ආයෙත් බලමු!'", "ThemeLocalizer.translate('temple_error', '❌ අයියෝ වැරදියි! පහන් කීයක් තියෙනවද කියලා ආයෙත් බලමු!')");
    modified = true;
  }

  if (file === 'avurudu_work_game.dart') {
    content = content
      .replace("'🎉 පුදුමයි! ඔක්කොම හරි! වැඩ ඇල්ලීම, ගනුදෙනු කිරීම සහ ආහාර ගැනීම චාරිත්‍ර ඔයා ගැලපුවා!'", "ThemeLocalizer.translate('work_completed', '🎉 පුදුමයි! ඔක්කොම හරි! වැඩ ඇල්ලීම, ගනුදෙනු කිරීම සහ ආහාර ගැනීම චාරිත්‍ර ඔයා ගැලපුවා!')")
      .replace("'❌ අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!'", "ThemeLocalizer.translate('work_wrong', '❌ අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!')")
      .replace("'🔗 වම් පැත්තේ තියෙන චාරිත්‍ර අයිතම දකුණු පැත්තේ ගැලපෙන රූපයට ඇදලා දාන්නකෝ (යා කරන්න)!'", "ThemeLocalizer.translate('work_rem3', '🔗 වම් පැත්තේ තියෙන චාරිත්‍ර අයිතම දකුණු පැත්තේ ගැලපෙන රූපයට ඇදලා දාන්නකෝ (යා කරන්න)!')")
      .replace("'✨ විශිෂ්ටයි! තව රූප දෙකක් ගලපන්න තියෙනවා!'", "ThemeLocalizer.translate('work_rem2', '✨ විශිෂ්ටයි! තව රූප දෙකක් ගලපන්න තියෙනවා!')")
      .replace("'⭐ නියමයි! අන්තිම රූපයත් ගලපලා බලමු!'", "ThemeLocalizer.translate('work_rem1', '⭐ නියමයි! අන්තිම රූපයත් ගලපලා බලමු!')")
      .replace("' ගැලපුණා! 🎉'", "ThemeLocalizer.translate('work_link', ' ගැලපුණා! 🎉')");
    modified = true;
  }

  if (file === 'avurudu_sweets_game.dart') {
    content = content
      .replace("'නියමයි! ඔයා අවුරුදු රසකැවිලි ඔක්කොම තේරුවා!'", "ThemeLocalizer.translate('sweets_completed', 'නියමයි! ඔයා අවුරුදු රසකැවිලි ඔක්කොම තේරුවා!')");
    modified = true;
  }

  if (file === 'avurudu_elders_game.dart') {
    content = content
      .replace("'සුපිරි! ඔයා වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගත්තා!'", "ThemeLocalizer.translate('elders_completed', 'සුපිරි! ඔයා වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගත්තා!')");
    modified = true;
  }

  if (file === 'avurudu_plant_game.dart') {
    content = content
      .replace("'නියමයි! ඔයා අලුත් පැළයක් සාර්ථකව සිටුවුවා!'", "ThemeLocalizer.translate('plant_completed', 'නියමයි! ඔයා අලුත් පැළයක් සාර්ථකව සිටුවුවා!')");
    modified = true;
  }

  if (file === 'vesak_sorting_game.dart') {
    content = content
      .replace("'හරිම හොඳයි! ඔයා වෙසක් සිරි සම්පූර්ණ කළා.'", "ThemeLocalizer.translate('vesak_sorting_completed', 'හරිම හොඳයි! ඔයා වෙසක් සිරි සම්පූර්ණ කළා.')")
      .replace("'වෙසක් දේවල් හරි තැනට අදිමු.'", "ThemeLocalizer.translate('vesak_sorting_speech', 'වෙසක් දේවල් හරි තැනට අදිමු.')")
      .replace("'කූඩු වැල': []", "ThemeLocalizer.translate('vesak_sorting_target1', 'කූඩු වැල'): []")
      .replace("'මල් වට්ටිය': []", "ThemeLocalizer.translate('vesak_sorting_target2', 'මල් වට්ටිය'): []")
      .replace("'කොඩි වැල': []", "ThemeLocalizer.translate('vesak_sorting_target3', 'කොඩි වැල'): []")
      .replace("'පන්සල් තණතලය': []", "ThemeLocalizer.translate('vesak_sorting_target4', 'පන්සල් තණතලය'): []")
      .replace("placedItems.keys.map", "placedItems.keys.map") // no-op but safe
      .replace("'කූඩු වැල'", "ThemeLocalizer.translate('vesak_sorting_target1', 'කූඩු වැල')")
      .replace("'මල් වට්ටිය'", "ThemeLocalizer.translate('vesak_sorting_target2', 'මල් වට්ටිය')")
      .replace("'කොඩි වැල'", "ThemeLocalizer.translate('vesak_sorting_target3', 'කොඩි වැල')")
      .replace("'පන්සල් තණතලය'", "ThemeLocalizer.translate('vesak_sorting_target4', 'පන්සල් තණතලය')");
    modified = true;
  }

  if (file === 'vesak_size_game.dart') {
    content = content
      .replace("'හරිම ලස්සනයි! ඔයා නෙළුම් මල් පිළිවෙළට හැදුවා.'", "ThemeLocalizer.translate('vesak_size_completed', 'හරිම ලස්සනයි! ඔයා නෙළුම් මල් පිළිවෙළට හැදුවා.')");
    modified = true;
  }

  if (file === 'vesak_grand_finale_screen.dart') {
    content = content
      .replace("'පහන්'", "ThemeLocalizer.translate('badge_lamps', 'පහන්')")
      .replace("'මල්'", "ThemeLocalizer.translate('badge_flowers', 'මල්')")
      .replace("'ගීත'", "ThemeLocalizer.translate('badge_songs', 'ගීත')")
      .replace("'සෙවීම'", "ThemeLocalizer.translate('badge_finding', 'සෙවීම')")
      .replace("'චිත්‍රය'", "ThemeLocalizer.translate('badge_drawing', 'චිත්‍රය')")
      .replace("'රටාව'", "ThemeLocalizer.translate('badge_pattern', 'රටාව')")
      .replace("'සෙවණැල්ල'", "ThemeLocalizer.translate('badge_shadow', 'සෙවණැල්ල')")
      .replace("'මතකය'", "ThemeLocalizer.translate('badge_memory', 'මතකය')")
      .replace("'ප්‍රමාණය'", "ThemeLocalizer.translate('badge_size', 'ප්‍රමාණය')")
      .replace("'දන්සැල'", "ThemeLocalizer.translate('badge_sharing', 'දන්සැල')")
      .replace("'පුංචි නත්තල් මිතුරා'", "ThemeLocalizer.translate('vesak_finale_title', 'පුංචි වෙසක් මිතුරා')")
      .replace("'ඔයා වෙසක් තරු ගමන\\nසම්පූර්ණ කළා!'", "ThemeLocalizer.translate('vesak_finale_congrats', 'ඔයා වෙසක් තරු ගමන\\nසම්පූර්ණ කළා!')")
      .replace("'තවත් සෙල්ලම් කරමු'", "ThemeLocalizer.translate('play_more', 'තවත් සෙල්ලම් කරමු')")
      .replace("'🎊 සුපිරි! 🎊'", "ThemeLocalizer.translate('super', '🎊 සුපිරි! 🎊')");
    modified = true;
  }

  if (modified) {
    fs.writeFileSync(filePath, content, 'utf8');
    console.log(`Successfully updated: ${file}`);
  }
}

console.log("Custom games localizer patching complete!");
