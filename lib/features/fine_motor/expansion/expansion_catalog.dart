import 'package:flutter/material.dart';

import '../domain/entities/enums.dart';
import 'expansion_activity.dart';

class ExpansionCatalog {
  ExpansionCatalog._();

  static const Set<AgeBand> _allAges = {
    AgeBand.nursery,
    AgeBand.schoolReadiness,
  };

  /// All new activities stay separate from the original activity catalog.
  /// The screen adapts task size/count for the selected age band where needed.
  static const List<ExpansionActivity> activities = [
    ExpansionActivity(
      id: 'FM_EXP_FEED_FISH_001',
      kind: ExpansionActivityKind.feedFish,
      icon: Icons.set_meal_rounded,
      skill: FineMotorSkill.eyeHandCoordination,
      ageBands: _allAges,
      titleSi: 'මාළුට කවමු',
      titleTa: 'மீனுக்கு உணவு கொடுப்போம்',
      titleEn: 'Feed the Fish',
      promptSi: 'කෑම එකින් එක මාළුගේ කටට හෙමින් ඇදගෙන යමු.',
      promptTa: 'உணவை ஒன்றன்பின் ஒன்றாக மீனின் வாய்க்கு மெதுவாக இழுப்போம்.',
      promptEn: 'Drag each food item gently to the fish.',
      homeTaskSi: 'හැන්දකින් විශාල බෝංචි ඇට භාජනයකට මාරු කරන්න.',
      homeTaskTa: 'கரண்டியால் பெரிய பயறு விதைகளை ஒரு பாத்திரத்திற்கு மாற்றவும்.',
      homeTaskEn: 'Move large beans between bowls with a spoon.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_PICK_SEEDS_002',
      kind: ExpansionActivityKind.pickSeeds,
      icon: Icons.grass_rounded,
      skill: FineMotorSkill.fingerControl,
      ageBands: _allAges,
      titleSi: 'බීජ අහුලමු',
      titleTa: 'விதைகளை எடுப்போம்',
      titleEn: 'Pick the Seeds',
      promptSi: 'කුඩා බීජ එකින් එක අල්ලා කූඩයට දමමු.',
      promptTa: 'சிறிய விதைகளை ஒன்றன்பின் ஒன்றாக எடுத்து கூடையில் போடுவோம்.',
      promptEn: 'Pick the little seeds one at a time.',
      homeTaskSi: 'වැඩිහිටියෙකු සමඟ විශාල බෝතල් වැසුම් අහුලන්න.',
      homeTaskTa: 'பெரியவருடன் பெரிய பாட்டில் மூடிகளை எடுக்கவும்.',
      homeTaskEn: 'Pick up large bottle caps with an adult.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_PINCH_GROW_003',
      kind: ExpansionActivityKind.pinchGrow,
      icon: Icons.local_florist_rounded,
      skill: FineMotorSkill.fingerControl,
      ageBands: _allAges,
      titleSi: 'පැළය වවමු',
      titleTa: 'செடியை வளர்ப்போம்',
      titleEn: 'Pinch and Grow',
      promptSi: 'ඇඟිලි දෙකෙන් විහිදලා පැළය ලොකු කරමු.',
      promptTa: 'இரண்டு விரல்களால் விரித்து செடியை வளர்ப்போம்.',
      promptEn: 'Spread two fingers to help the plant grow.',
      homeTaskSi: 'මැටි හෝ පිටි ගුලියක් ඇඟිලි දෙකෙන් හෙමින් පීඩනය කරන්න.',
      homeTaskTa: 'மாவு உருண்டையை இரண்டு விரல்களால் மெதுவாக அழுத்தவும்.',
      homeTaskEn: 'Gently pinch a ball of dough with two fingers.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_RHYTHM_004',
      kind: ExpansionActivityKind.tapRhythm,
      icon: Icons.music_note_rounded,
      skill: FineMotorSkill.fingerControl,
      ageBands: _allAges,
      titleSi: 'තාලයට තට්ටු කරමු',
      titleTa: 'தாளத்திற்கு தட்டுவோம்',
      titleEn: 'Tap the Rhythm',
      promptSi: 'පෙන්වන තාලයට හෙමින් තට්ටු කරමු.',
      promptTa: 'காட்டும் தாளத்திற்கு மெதுவாக தட்டுவோம்.',
      promptEn: 'Tap gently with the rhythm.',
      homeTaskSi: 'මේසයට හෙමින් තට්ටු කර සරල තාලයක් අනුගමනය කරන්න.',
      homeTaskTa: 'மேசையில் மெதுவாக தட்டி எளிய தாளத்தை பின்பற்றவும்.',
      homeTaskEn: 'Tap a simple rhythm gently on a table.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_DOUGH_005',
      kind: ExpansionActivityKind.digitalDough,
      icon: Icons.circle,
      skill: FineMotorSkill.fingerControl,
      ageBands: _allAges,
      titleSi: 'ඩෝ ගුලිය හදමු',
      titleTa: 'மாவை வடிவமைப்போம்',
      titleEn: 'Digital Dough Studio',
      promptSi: 'තට්ටු කරලා, ඇදලා, තද කරලා ගුලිය හැඩ කරමු.',
      promptTa: 'தட்டி, இழுத்து, அழுத்தி மாவை வடிவமைப்போம்.',
      promptEn: 'Tap, roll and press the dough into shape.',
      homeTaskSi: 'සැබෑ පිටි ගුලියක් රෝල් කර කුඩා බෝල සාදන්න.',
      homeTaskTa: 'உண்மையான மாவை உருட்டி சிறிய உருண்டைகள் செய்யவும்.',
      homeTaskEn: 'Roll real dough and make small balls.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_BEADS_006',
      kind: ExpansionActivityKind.threadBeads,
      icon: Icons.linear_scale_rounded,
      skill: FineMotorSkill.patternReproduction,
      ageBands: _allAges,
      titleSi: 'පබළු අමුණමු',
      titleTa: 'மணிகளை கோர்ப்போம்',
      titleEn: 'Thread the Beads',
      promptSi: 'පාටට ගැලපෙන පබළු නූලේ තැනට ඇදගෙන යමු.',
      promptTa: 'நிறத்துக்கு பொருந்தும் மணிகளை நூலில் சரியான இடத்திற்கு இழுப்போம்.',
      promptEn: 'Drag each bead to its matching place on the string.',
      homeTaskSi: 'වැඩිහිටි අධීක්ෂණයෙන් විශාල පබළු හෝ පැස්ටා අමුණන්න.',
      homeTaskTa: 'பெரியவர் கண்காணிப்பில் பெரிய மணிகள் அல்லது பாஸ்தாவை கோர்க்கவும்.',
      homeTaskEn: 'Thread large beads or pasta with adult supervision.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_POUR_007',
      kind: ExpansionActivityKind.pourToLine,
      icon: Icons.local_drink_rounded,
      skill: FineMotorSkill.eyeHandCoordination,
      ageBands: _allAges,
      titleSi: 'රේඛාවට පුරවමු',
      titleTa: 'கோடு வரை நிரப்புவோம்',
      titleEn: 'Pour to the Line',
      promptSi: 'කෝප්පය හෙමින් ඇල කර රේඛාව දක්වා පුරවමු.',
      promptTa: 'கோப்பையை மெதுவாக சாய்த்து கோடு வரை நிரப்புவோம்.',
      promptEn: 'Tilt the cup gently and fill to the line.',
      homeTaskSi: 'වැඩිහිටියෙකු සමඟ කෝප්ප දෙකක් අතර වතුර මාරු කරන්න.',
      homeTaskTa: 'பெரியவருடன் இரண்டு கோப்பைகளுக்கிடையே தண்ணீர் ஊற்றவும்.',
      homeTaskEn: 'Pour water between two cups with an adult.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_SPOON_008',
      kind: ExpansionActivityKind.spoonTransfer,
      icon: Icons.soup_kitchen_rounded,
      skill: FineMotorSkill.eyeHandCoordination,
      ageBands: _allAges,
      titleSi: 'හැන්දෙන් මාරු කරමු',
      titleTa: 'கரண்டியால் மாற்றுவோம்',
      titleEn: 'Spoon Transfer',
      promptSi: 'කෑම කැබලි හැන්දෙන් එක භාජනයකින් අනෙකට මාරු කරමු.',
      promptTa:
          'உணவுத் துண்டுகளை கரண்டியால் ஒரு கிண்ணத்திலிருந்து மற்றொன்றுக்கு மாற்றுவோம்.',
      promptEn: 'Move each item from one bowl to the other with the spoon.',
      homeTaskSi:
          'වැඩිහිටියෙකු සමඟ විශාල පැස්ටා කැබලි හැන්දෙන් මාරු කරන්න.',
      homeTaskTa:
          'பெரியவருடன் பெரிய பாஸ்தா துண்டுகளை கரண்டியால் மாற்றவும்.',
      homeTaskEn:
          'Transfer large pasta pieces with a spoon and adult support.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_CUT_009',
      kind: ExpansionActivityKind.cutPath,
      icon: Icons.content_cut_rounded,
      skill: FineMotorSkill.cuttingReadiness,
      ageBands: _allAges,
      titleSi: 'කතුරේ මාවත',
      titleTa: 'கத்தரிப் பாதை',
      titleEn: 'Cut the Path',
      promptSi: 'කතුර මාවත දිගේ හෙමින් ගෙනියමු.',
      promptTa: 'கத்தரியை பாதையின் வழியாக மெதுவாக நகர்த்துவோம்.',
      promptEn: 'Move the scissors slowly along the path.',
      homeTaskSi:
          'වැඩිහිටි අධීක්ෂණයෙන් ළමා-ආරක්ෂිත කතුරක් පමණක් භාවිතා කරන්න.',
      homeTaskTa:
          'பெரியவர் கண்காணிப்பில் குழந்தை பாதுகாப்பு கத்தரியை மட்டும் பயன்படுத்தவும்.',
      homeTaskEn:
          'Use child-safe scissors only with adult supervision.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_GLUE_010',
      kind: ExpansionActivityKind.gluePaste,
      icon: Icons.auto_fix_high_rounded,
      skill: FineMotorSkill.shapeCopying,
      ageBands: _allAges,
      titleSi: 'අලවා පින්තූරය හදමු',
      titleTa: 'ஒட்டி படத்தை செய்வோம்',
      titleEn: 'Glue and Paste Picture',
      promptSi:
          'හැඩයට ගැලපෙන තැනට කැබලි ඇදගෙන ගිහින් පින්තූරය සම්පූර්ණ කරමු.',
      promptTa:
          'வடிவத்துக்கு பொருந்தும் இடத்திற்கு துண்டுகளை இழுத்து படத்தை முடிப்போம்.',
      promptEn:
          'Drag each piece to the matching place to finish the picture.',
      homeTaskSi:
          'වැඩිහිටියෙකු සමඟ කඩදාසි හැඩ අලවා සරල පින්තූරයක් සාදන්න.',
      homeTaskTa:
          'பெரியவருடன் காகித வடிவங்களை ஒட்டி எளிய படம் செய்யவும்.',
      homeTaskEn:
          'Paste paper shapes to make a simple picture with an adult.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_MEMORY_011',
      kind: ExpansionActivityKind.memoryCopy,
      icon: Icons.grid_view_rounded,
      skill: FineMotorSkill.shapeCopying,
      ageBands: _allAges,
      titleSi: 'බලා මතක තබමු',
      titleTa: 'பார்த்து நினைவில் கொள்வோம்',
      titleEn: 'Copy from Memory',
      promptSi:
          'හැඩ තිබෙන තැන් බලා මතක තබා නැවත තෝරමු.',
      promptTa:
          'வடிவங்கள் உள்ள இடங்களை பார்த்து நினைவில் வைத்து மீண்டும் தேர்வோம்.',
      promptEn:
          'Remember where the shapes are, then tap them.',
      homeTaskSi:
          'හැඩ තුනක් පෙන්වා වසා, දරුවාට මතකයෙන් කියන්න දෙන්න.',
      homeTaskTa:
          'மூன்று வடிவங்களை காட்டி மறைத்து, நினைவில் இருந்து சொல்லச் செய்யவும்.',
      homeTaskEn:
          'Show three shapes, cover them, and recall them together.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_SHADOW_012',
      kind: ExpansionActivityKind.shadowMatch,
      icon: Icons.filter_b_and_w_rounded,
      skill: FineMotorSkill.eyeHandCoordination,
      ageBands: _allAges,
      titleSi: 'සෙවණැල්ලට ගලපමු',
      titleTa: 'நிழலுடன் பொருத்துவோம்',
      titleEn: 'Shadow Match',
      promptSi:
          'වස්තුව එයට ගැලපෙන සෙවණැල්ලට ඇදගෙන යමු.',
      promptTa:
          'பொருளை அதற்கு பொருந்தும் நிழலுக்கு இழுப்போம்.',
      promptEn:
          'Drag each object to its matching shadow.',
      homeTaskSi:
          'ගෙදර වස්තු තුනක් සහ ඒවායේ සෙවණැලි එකට බලන්න.',
      homeTaskTa:
          'வீட்டுப் பொருட்கள் மூன்றையும் அவற்றின் நிழல்களையும் சேர்த்து பாருங்கள்.',
      homeTaskEn:
          'Look at three household objects and their shadows together.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_CLEAN_013',
      kind: ExpansionActivityKind.cleanPath,
      icon: Icons.cleaning_services_rounded,
      skill: FineMotorSkill.pencilCrayonControl,
      ageBands: _allAges,
      titleSi: 'මාවත පිරිසිදු කරමු',
      titleTa: 'பாதையை சுத்தம் செய்வோம்',
      titleEn: 'Clean the Path',
      promptSi:
          'ස්පොන්ජ් එක මාවත දිගේ හෙමින් ගෙන ගොස් සියල්ල පිරිසිදු කරමු.',
      promptTa:
          'ஸ்பாஞ்சை பாதையின் வழியாக மெதுவாக நகர்த்து அனைத்தையும் சுத்தம் செய்வோம்.',
      promptEn:
          'Move the sponge slowly along the path and clean it.',
      homeTaskSi:
          'තෙත් රෙදි කැබැල්ලකින් මේසයේ කුඩා රේඛාවක් පිරිසිදු කරන්න.',
      homeTaskTa:
          'ஈரத்துணியால் மேசையில் ஒரு சிறிய கோட்டை சுத்தம் செய்யவும்.',
      homeTaskEn:
          'Wipe a small line on a table with a damp cloth.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_CONTAINER_014',
      kind: ExpansionActivityKind.openCloseContainers,
      icon: Icons.inventory_2_rounded,
      skill: FineMotorSkill.fingerControl,
      ageBands: _allAges,
      titleSi: 'පියන අරිමු වහමු',
      titleTa: 'மூடியை திறந்து மூடுவோம்',
      titleEn: 'Open and Close Containers',
      promptSi:
          'පියන හෙමින් ඇදලා හෝ කරකවලා භාජනය අරිමු, පසුව වහමු.',
      promptTa:
          'மூடியை மெதுவாக இழுத்தோ திருப்பியோ திறந்து, பிறகு மூடுவோம்.',
      promptEn:
          'Slide or turn each lid to open it, then close it.',
      homeTaskSi:
          'වැඩිහිටියෙකු සමඟ පහසු lunch box හෝ බෝතල් පියනක් අරින්න වහන්න.',
      homeTaskTa:
          'பெரியவருடன் எளிய மதிய உணவுப் பெட்டி அல்லது பாட்டில் மூடியை திறந்து மூடவும்.',
      homeTaskEn:
          'Open and close an easy lunchbox or bottle lid with an adult.',
    ),
    ExpansionActivity(
      id: 'FM_EXP_DRAW_TELL_015',
      kind: ExpansionActivityKind.drawAndTell,
      icon: Icons.draw_rounded,
      skill: FineMotorSkill.visualExpression,
      ageBands: _allAges,
      titleSi: 'අඳිලා කියමු',
      titleTa: 'வரைந்து சொல்லுவோம்',
      titleEn: 'Draw and Tell',
      promptSi:
          'ඔයා කැමති පින්තූරයක් අඳිලා, ඒ ගැන කෙටි හඬක් පටිගත කරමු.',
      promptTa:
          'உனக்கு பிடித்த படத்தை வரைந்து, அதைப் பற்றி ஒரு சிறிய குரல் பதிவை செய்வோம்.',
      promptEn:
          'Draw a picture you like and record a short voice story about it.',
      homeTaskSi:
          'කඩදාසියක පින්තූරයක් අඳිලා ඒ ගැන පවුලේ කෙනෙකුට කියන්න.',
      homeTaskTa:
          'காகிதத்தில் ஒரு படம் வரைந்து அதைப் பற்றி குடும்பத்தவரிடம் சொல்லவும்.',
      homeTaskEn:
          'Draw on paper and tell a family member about the picture.',
    ),
  ];

  static List<ExpansionActivity> forAge(AgeBand ageBand) => activities
    .where(
      (activity) =>
          activity.ageBands.contains(ageBand) &&

          // Previously hidden cards
          activity.id != 'FM_EXP_RHYTHM_004' &&
          activity.id != 'FM_EXP_DOUGH_005' &&
          activity.id != 'FM_EXP_DRAW_TELL_015' &&

          // Newly hidden cards
          activity.id != 'FM_EXP_CUT_009' &&
          activity.id != 'FM_EXP_GLUE_010',
    )
    .toList(growable: false);
}
