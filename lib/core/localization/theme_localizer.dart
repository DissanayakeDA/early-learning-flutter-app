import '../localization/localized_text.dart';

class ThemeLocalizer {
  ThemeLocalizer._();

  static final Map<String, Map<String, String>> _dict = {
    'en': {
      // General buttons and feedback
      'next_activity': 'Next Activity',
      'next': 'Next',
      'done': 'Done',
      'correct_voice': 'Excellent! That is correct.',
      'wrong_voice': 'Oh no! That is incorrect, try again.',
      'wrong_sky_voice': 'Oh no! That is not in the sky. Let\'s try again.',

      // Completes & Grand Finales
      'vesak_completed': 'Victory! You completed all the Vesak details! Counted lanterns, identified sounds, served alms - you did great! Sadhu! Sadhu! Sadhu!',
      'avurudu_completed': 'Excellent! You completed all the New Year rituals successfully!',
      'deepawali_completed': 'Happy Deepawali! You have completed all Deepawali activities!',
      'christmas_completed': 'Merry Christmas! You have completed all Christmas activities!',
      'eid_completed': 'Eid Mubarak! You have completed all Eid activities!',

      'vesak_finale_title': 'Vesak Friend',
      'vesak_finale_congrats': 'You completed the Vesak Star Journey!',
      'avurudu_finale_title': 'New Year Friend',
      'avurudu_finale_congrats': 'You completed the New Year Journey!',

      // Vesak Badges
      'badge_lamps': 'Lamps',
      'badge_flowers': 'Flowers',
      'badge_songs': 'Songs',
      'badge_finding': 'Finding',
      'badge_drawing': 'Drawing',
      'badge_pattern': 'Pattern',
      'badge_shadow': 'Shadow',
      'badge_memory': 'Memory',
      'badge_size': 'Size',
      'badge_sharing': 'Alms-giving',

      // 1. Koha Game
      'koha_prompt': 'Let\'s find the Koha bird hiding in the tree branches and 2 Erabadu flowers!',
      'koha_item_koha': 'Koha 🐦',
      'koha_item_flower': 'Erabadu Flowers 🌸',
      'koha_target': 'Garden Altar 🌸',
      'koha_completed': 'Excellent! You found the Koha bird and the flowers!',

      // 2. Prep Game
      'prep_prompt': 'Let\'s clean the house for the New Year and paint the flower pots beautifully!',
      'prep_step1': 'Let\'s sweep the dirt in the yard and put it in the dustbin!',
      'prep_step2': 'Now let\'s color the two pots with beautiful colors!',
      'prep_completed': 'So beautiful! Cleaning and pot painting are all done!',
      'prep_trash_bin': 'Dustbin 🗑️',
      'prep_dirt': 'Dirt 🍂',

      // 3. Moon Game
      'moon_prompt': 'Find the new moon, stars, and clouds in the sky!',
      'moon_completed': 'Super! You found the new moon, stars, and clouds!',

      // 4. Dawn/Hearth Game
      'dawn_prompt': 'Let\'s sort and collect the items needed to boil milk at the dawn of the New Year!',
      'dawn_completed': 'Super! You collected everything needed to boil milk!',
      'dawn_target': 'Boil Milk Items 🍶',

      // 5. Temple Game
      'temple_prompt': 'Let\'s prepare a beautiful flower tray and light clay lamps for the temple!',
      'temple_count_lamps': 'Count how many lamps are on the table and choose the correct number!',
      'temple_light_lamps': 'Great! Three lamps! Now let\'s light the lamps with the candle!',
      'temple_completed': 'Sadhu! Sadhu! Beautiful! 🙏',
      'temple_error': 'Oh no, incorrect! Let\'s count how many lamps there are again!',

      // 6. Hearth/Cooking Game
      'hearth_prompt': 'Let\'s light the hearth and boil the milk at the auspicious time!',
      'hearth_completed': 'Super! The milk boiled over! Happy New Year!',
      'hearth_item_hearth': 'Hearth 🔥',
      'hearth_item_wood': 'Firewood 🪵',
      'hearth_item_pot': 'Milk Pot 🍶',

      // 7. Work/Matching Game
      'work_prompt': 'Drag the ritual items on the left to the matching image on the right!',
      'work_hint': 'Let\'s match the ritual items to the correct place!',
      'work_wrong': 'Oh no! That is incorrect, try again.',
      'work_completed': 'Amazing! All correct! You matched the rituals of starting work, transactions, and eating!',
      'work_rem3': 'Drag the ritual items on the left to the matching image on the right!',
      'work_rem2': 'Excellent! Two more images to match!',
      'work_rem1': 'Great! Let\'s match the last image!',
      'work_link': 'Matched! 🎉',

      // 8. Sweets Game
      'sweets_prompt': 'Let\'s choose the sweets on the New Year food table!',
      'sweets_completed': 'Great! You chose all the New Year sweets!',

      // 9. Elders Game
      'elders_prompt': 'Let\'s offer betel leaves to the elders and get their blessings!',
      'elders_completed': 'Super! You offered betel leaves to the elders and got blessings!',

      // 10. Plant Game
      'plant_prompt': 'Let\'s plant a new sapling to make our garden beautiful!',
      'plant_completed': 'Great! You successfully planted a new sapling!',

      // Vesak Games
      // Vesak Sorting Game
      'vesak_sorting_prompt': 'Let\'s drag the Vesak items to the correct place! Lanterns to the string, flowers to the tray, flags to the string, and books/rosaries/rice to the temple ground!',
      'vesak_sorting_completed': 'Very good! You completed the Vesak details!',
      'vesak_sorting_correct': 'Excellent! Correct!',
      'vesak_sorting_wrong': 'Not there! Look again!',
      'vesak_sorting_target1': 'Lanterns String 🏮',
      'vesak_sorting_target2': 'Flower Tray 🌸',
      'vesak_sorting_target3': 'Flags String 🚩',
      'vesak_sorting_target4': 'Temple Ground 🍃',
      'vesak_sorting_speech': 'Let\'s drag Vesak items to the correct place.',

      // Vesak Counting Game
      'vesak_counting_prompt': 'Let\'s press and count the Vesak lanterns one by one.',
      'vesak_counting_completed': 'Super! You counted all 5 Vesak lanterns! 1, 2, 3, 4, 5 — very good!',

      // Vesak Listening Game
      'vesak_listening_prompt': 'Press the Vesak sound box and choose the image matching the sound.',
      'vesak_listening_correct': 'Great! That sound is correct!',
      'vesak_listening_wrong': 'Listen to the sound again and choose the correct image!',
      'vesak_listening_completed': 'Very good! You identified every sound! Sadhu, bell, and drum — all correct!',

      // Vesak Finding Game
      'vesak_finding_prompt': 'Let\'s find the hidden objects in the Vesak night. Find the flowers, lamp, rosary, and Pirith book!',
      'vesak_finding_completed': 'Super! You found them! That\'s a great thing on Vesak night!',

      // Vesak Pattern Game
      'vesak_pattern_prompt': 'Let\'s complete the patterns of the Vesak pandol.',

      // Vesak Shadow Game
      'vesak_shadow_prompt': 'Look at the shadow in the Vesak night and choose the matching image!',

      // Vesak Memory Game
      'vesak_memory_prompt': 'Let\'s find matching pairs of Vesak lanterns! Tap cards to find them!',

      // Vesak Size Game
      'vesak_size_prompt': 'Arrange the Vesak lanterns from smallest to largest.',
      'vesak_size_completed': 'So beautiful! You arranged the lotus flowers in order.',

      // Vesak Sharing Game
      'vesak_sharing_prompt': 'Let\'s serve alms on Vesak day! Drag rice, drinks, and ice cream to the friend!',

      // Vesak Drawing Game
      'vesak_drawing_prompt': 'Let\'s color your Vesak lantern beautifully. See the reference lantern above, and match its pattern on your lantern!',
      'vesak_drawing_completed': 'Very beautiful! You colored the Vesak lantern beautifully! You are a very talented child!',
    },
    'ta': {
      // Tamil translations
      'next_activity': 'அடுத்த செயல்பாடு',
      'next': 'அடுத்தது',
      'done': 'முடிந்தது',
      'correct_voice': 'மிகவும் நன்று! அது சரியானது.',
      'wrong_voice': 'ஐயோ! அது தவறானது, மீண்டும் முயற்சிக்கவும்.',
      'wrong_sky_voice': 'ஐயோ! அது வானத்தில் இல்லை. மீண்டும் முயற்சிப்போம்.',

      'vesak_completed': 'வெற்றி! நீங்கள் அனைத்து விசாக செயல்பாடுகளையும் வெற்றிகரமாக முடித்துவிட்டீர்கள்!',
      'avurudu_completed': 'அருமை! நீங்கள் அனைத்து புத்தாண்டு சடங்குகளையும் வெற்றிகரமாக முடித்துவிட்டீர்கள்!',
      'deepawali_completed': 'தீபாவளி நல்வாழ்த்துகள்! நீங்கள் அனைத்து தீபாவளி செயல்பாடுகளையும் முடித்துவிட்டீர்கள்!',
      'christmas_completed': 'கிறிஸ்துமஸ் வாழ்த்துகள்! நீங்கள் அனைத்து கிறிஸ்துமஸ் செயல்பாடுகளையும் முடித்துவிட்டீர்கள்!',
      'eid_completed': 'ஈத் முபாரக்! நீங்கள் அனைத்து ஈத் செயல்பாடுகளையும் முடித்துவிட்டீர்கள்!',

      'vesak_finale_title': 'விசாக நண்பன்',
      'vesak_finale_congrats': 'நீங்கள் விசாக நட்சத்திரப் பயணத்தை முடித்துவிட்டீர்கள்!',
      'avurudu_finale_title': 'புத்தாண்டு நண்பன்',
      'avurudu_finale_congrats': 'நீங்கள் புத்தாண்டு பயணத்தை முடித்துவிட்டீர்கள்!',

      // 1. Koha Game
      'koha_prompt': 'மரக்கிளைகளில் மறைந்திருக்கும் குயிலையும், 2 எரபது பூக்களையும் கண்டுபிடிப்போம்!',
      'koha_item_koha': 'குயில் 🐦',
      'koha_item_flower': 'எரபது பூக்கள் 🌸',
      'koha_target': 'தோட்ட பீடம் 🌸',
      'koha_completed': 'அருமை! நீங்கள் குயிலையும் பூக்களையும் கண்டுபிடித்தீர்கள்!',

      // 2. Prep Game
      'prep_prompt': 'புத்தாண்டுக்காக வீட்டைச் சுத்தம் செய்து, முற்றத்தில் உள்ள பூந்தொட்டிகளை அழகாக வர்ணம் தீட்டுவோம்!',
      'prep_step1': 'முற்றத்தில் உள்ள குப்பைகளை பெருக்கி குப்பைத் தொட்டியில் போடுவோம்!',
      'prep_step2': 'இப்போது இரண்டு தொட்டிகளுக்கும் அழகான வர்ணங்கள் தீட்டுவோம்!',
      'prep_completed': 'மிகவும் அழகு! சுத்தம் செய்தலும் வர்ணம் தீட்டுதலும் முடிந்தது!',
      'prep_trash_bin': 'குப்பைத் தொட்டி 🗑️',
      'prep_dirt': 'குப்பை 🍂',

      // 3. Moon Game
      'moon_prompt': 'வானத்தில் உள்ள புதிய நிலவு, நட்சத்திரங்கள் மற்றும் மேகங்களை கண்டுபிடிப்போம்!',
      'moon_completed': 'அருமை! புதிய நிலவு, நட்சத்திரங்கள் மற்றும் மேகங்களை கண்டுபிடித்துவிட்டீர்கள்!',

      // 4. Dawn/Hearth Game
      'dawn_prompt': 'புத்தாண்டு பிறக்கும் போது பால் காய்ச்சுவதற்கு தேவையான பொருட்களை வகைப்படுத்தி சேகரிப்போம்!',
      'dawn_completed': 'அருமை! பால் காய்ச்சுவதற்கு தேவையான அனைத்தையும் சேகரித்துவிட்டீர்கள்!',
      'dawn_target': 'பால் காய்ச்சும் பொருட்கள் 🍶',

      // 5. Temple Game
      'temple_prompt': 'வழிபடச் செல்ல அழகான பூக்குடையைத் தயார் செய்து, விளக்குகளை ஏற்றுவோம்!',
      'temple_count_lamps': 'மேசையில் எத்தனை விளக்குகள் உள்ளன என்று எண்ணி, சரியான எண்ணைத் தேர்ந்தெடுக்கவும்!',
      'temple_light_lamps': 'அருமை! மூன்று விளக்குகள்! இப்போது மெழுகுவர்த்தியால் விளக்குகளை ஏற்றுவோம்!',
      'temple_completed': 'சாது! சாது! அழகு! 🙏',
      'temple_error': 'ஐயோ தவறு! மீண்டும் விளக்குகளை எண்ணிப் பார்ப்போம்!',

      // 6. Hearth/Cooking Game
      'hearth_prompt': 'சுப வேளையில் அடுப்பை மூட்டி பால் காய்ச்சுவோம்!',
      'hearth_completed': 'அருமை! பால் பொங்கி வழிந்தது! இனிய புத்தாண்டு நல்வாழ்த்துகள்!',
      'hearth_item_hearth': 'அடுப்பு 🔥',
      'hearth_item_wood': 'விறகு 🪵',
      'hearth_item_pot': 'பால் பானை 🍶',

      // 7. Work/Matching Game
      'work_prompt': 'வண்ணப் படங்களுடன் சடங்குப் பொருட்களைப் பொருத்துங்கள்!',
      'work_hint': 'சடங்குப் பொருட்களைச் சரியான இடத்தில் பொருத்துவோம்!',
      'work_wrong': 'ஐயோ! அது தவறானது, மீண்டும் முயற்சிக்கவும்.',
      'work_completed': 'ஆச்சரியம்! அனைத்தும் சரி! வேலை தொடங்குதல், கொடுக்கல் வாங்கல், உணவு உண்ணுதல் ஆகிய சடங்குகளைப் பொருத்தவிட்டீர்கள்!',
      'work_rem3': 'வளது பக்கத்திலுள்ள படங்களுடன் சடங்குப் பொருட்களைப் பொருத்துங்கள்!',
      'work_rem2': 'அருமை! இன்னும் இரண்டு படங்களை பொருத்த வேண்டும்!',
      'work_rem1': 'நன்று! கடைசிப் படத்தையும் பொருத்துவோம்!',
      'work_link': 'பொருந்தியது! 🎉',

      // 8. Sweets Game
      'sweets_prompt': 'புத்தாண்டு உணவு மேசையில் உள்ள இனிப்புகளைத் தேர்ந்தெடுப்போம்!',
      'sweets_completed': 'அருமை! நீங்கள் புத்தாண்டு இனிப்புகள் அனைத்தையும் தேர்ந்தெடுத்துவிட்டீர்கள்!',

      // 9. Elders Game
      'elders_prompt': 'பெரியவர்களுக்கு வெற்றிலை கொடுத்து ஆசி பெறுவோம்!',
      'elders_completed': 'அருமை! பெரியவர்களுக்கு வெற்றிலை கொடுத்து ஆசி பெற்றுவிட்டீர்கள்!',

      // 10. Plant Game
      'plant_prompt': 'நமது தோட்டத்தை அழகாக்க ஒரு புதிய செடியை நடுவோம்!',
      'plant_completed': 'அருமை! புதிய செடியை வெற்றிகரமாக நட்டுவிட்டீர்கள்!',

      // Vesak Games
      'vesak_sorting_prompt': 'விசாகப் பொருட்களைச் சரியான இடத்தில் இழுத்துப் போடுவோம்!',
      'vesak_sorting_completed': 'மிகவும் நன்று! விசாகச் சடங்குகளை முடித்துவிட்டீர்கள்!',
      'vesak_sorting_correct': 'அருமை! சரியானது!',
      'vesak_sorting_wrong': 'அங்கே இல்லை! மீண்டும் பார்க்கவும்!',
      'vesak_sorting_target1': 'விளக்குக் கயிறு 🏮',
      'vesak_sorting_target2': 'பூக்குடை 🌸',
      'vesak_sorting_target3': 'கொடிக்கயிறு 🚩',
      'vesak_sorting_target4': 'கோவில் தரை 🍃',

      'vesak_counting_prompt': 'விளக்குகளை ஒவ்வொன்றாக அழுத்தி எண்ணுவோம்.',
      'vesak_counting_completed': 'அருமை! நீங்கள் 5 விளக்குகளையும் எண்ணிவிட்டீர்கள்! 1, 2, 3, 4, 5 — மிகவும் நன்று!',

      'vesak_listening_prompt': 'சத்தத்தைக் கேட்டு சரியான படத்தை தேர்ந்தெடுக்கவும்.',
      'vesak_listening_correct': 'அருமை! அந்த சத்தம் சரியானது!',
      'vesak_listening_wrong': 'மீண்டும் சத்தத்தைக் கேட்டு சரியான படத்தைத் தேர்ந்தெடுக்கவும்!',
      'vesak_listening_completed': 'மிகவும் நன்று! சாது, மணி, பறை என அனைத்து சத்தங்களையும் கண்டறிந்துவிட்டீர்கள்!',

      'vesak_finding_prompt': 'விசாக இரவில் மறைந்திருக்கும் பொருட்களைத் தேடுவோம். பூக்கள், விளக்கு, செபமாலை மற்றும் பිරිத் புத்தகத்தைக் கண்டறியவும்!',
      'vesak_finding_completed': 'அருமை! நீங்கள் கண்டுபிடித்துவிட்டீர்கள்!',

      'vesak_pattern_prompt': 'விசாகத் தோரணத்தின் வடிவமைப்புகளை நிறைவு செய்வோம்.',
      'vesak_shadow_prompt': 'நிழலைப் பார்த்து பொருத்தமான படத்தைத் தேர்ந்தெடுக்கவும்!',
      'vesak_memory_prompt': 'ஒரே மாதிரியான விசாக அட்டைகளைத் தேடுவோம்!',
      'vesak_size_prompt': 'விளக்குகளைச் சிறியதிலிருந்து பெரியது வரை வரிசைப்படுத்துவோம்.',
      'vesak_size_completed': 'மிகவும் அழகு! தாமரை மலர்களை வரிசைப்படுத்திவிட்டீர்கள்.',
      'vesak_sharing_prompt': 'விசாக நாளில் அன்னதானம் வழங்குவோம்! நண்பருக்கு சாதம், பானம், ஐஸ்கிரீம் வழங்குங்கள்!',
      'vesak_drawing_prompt': 'நமது விசாக விளக்குக்கு வர்ணம் தீட்டுவோம்!',
      'vesak_drawing_completed': 'மிகவும் அழகு! வர்ணம் தீட்டி முடித்துவிட்டீர்கள்!',
    }
  };

  static String translate(String key, String fallback) {
    final code = AppLanguageScope.code;
    if (_dict.containsKey(code)) {
      final translation = _dict[code]![key];
      if (translation != null) return translation;
    }
    return fallback;
  }

  static String? getSpeechTextForPath(String path) {
    final filename = path.split('/').last;
    switch (filename) {
      // General and fallbacks
      case 'vesak_sorting_correct.mp3':
      case 'deepawali_listening_correct.mp3':
      case 'eid_shadow_correct.mp3':
        return translate('correct_voice', 'නියමයි! හරිම!');
      case 'avurudu_work_wrong.mp3':
      case 'deepawali_listening_wrong.mp3':
        return translate('wrong_voice', 'අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!');
      case 'avurudu_moon_wrong.mp3':
      case 'eid_moon_wrong.mp3':
        return translate('wrong_sky_voice', 'අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු.');

      // Avurudu
      case 'avurudu_koha_prompt.mp3':
        return translate('koha_prompt', 'ගස් අතු අතර හැංගිලා ඉන්න කොහා කුරුල්ලාවයි, එරබදු මල් 2යි හොයාගමු!');
      case 'avurudu_koha_completed.mp3':
        return translate('koha_completed', 'නියමයි! ඔයා කොහා කුරුල්ලාවයි මල් ටිකයි හොයාගත්තා!');
      case 'avurudu_prep_prompt.mp3':
      case 'avurudu_prep_prompt.mp4':
        return translate('prep_prompt', 'අවුරුද්දට ගෙදර පිරිසිදු කරලා, මිදුලේ තියෙන මල් පෝච්චිත් ලස්සනට පාට කරමු!');
      case 'avurudu_prep_cleaning_done.mp3':
        return translate('prep_step2', 'දැන් පෝච්චි දෙක ලස්සන පාටවලින් පාට කරමු!');
      case 'avurudu_prep_completed.mp3':
        return translate('prep_completed', 'හරිම ලස්සනයි! පිරිසිදු කිරීම් සහ පෝච්චි පාට කිරීම් ඔක්කොම ඉවරයි!');
      case 'avurudu_moon_prompt.mp3':
        return translate('moon_prompt', 'අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න!');
      case 'avurudu_moon_completed.mp3':
        return translate('moon_completed', 'සුපිරි! ඔයා අලුත් හඳ, තරු සහ වලාකුළු හැමදේම හොයාගත්තා!');
      case 'avurudu_dawn_prompt.mp3':
        return translate('dawn_prompt', 'අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය බඩු ටික වර්ග කරලා එකතු කරමු!');
      case 'avurudu_dawn_completed.mp3':
        return translate('dawn_completed', 'සුපිරි! ඔයා කිරි උතුරවන්න අවශ්‍ය හැමදේම එකතු කළා!');
      case 'avurudu_temple_prompt.mp3':
        return translate('temple_prompt', 'පන්සල් යන්න ලස්සන මල් වට්ටියක් ලෑස්ති කරලා, පහන් පත්තු කරමු!');
      case 'avurudu_temple_stage3_prompt.mp3':
        return translate('temple_light_lamps', 'නියමයි! පහන් තුනයි! දැන් ඉටිපන්දමෙන් පහන් පත්තු කරමු!');
      case 'avurudu_temple_completed.mp3':
        return translate('temple_completed', 'සාධු! සාධු! ලස්සනයි! 🙏');
      case 'avurudu_temple_wrong.mp3':
        return translate('temple_error', '❌ අයියෝ වැරදියි! පහන් කීයක් තියෙනවද කියලා ආයෙත් බලමු!');
      case 'avurudu_hearth_prompt.mp3':
        return translate('hearth_prompt', 'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු!');
      case 'avurudu_hearth_completed.mp3':
        return translate('hearth_completed', 'සුපිරි! කිරි ඉතිරුණා! සතුටුදායක අවුරුද්දක්!');
      case 'avurudu_work_prompt.mp3':
        return translate('work_prompt', 'වම් පැත්තේ තියෙන චාරිත්‍ර අයිතම දකුණු පැත්තේ ගැලපෙන රූපයට ඇදලා දාන්නකෝ (යා කරන්න)!');
      case 'avurudu_work_completed.mp3':
        return translate('work_completed', 'පුදුමයි! ඔක්කොම හරි! වැඩ ඇල්ලීම, ගනුදෙනු කිරීම සහ ආහාර ගැනීම චාරිත්‍ර ඔයා ගැලපුවා!');
      case 'avurudu_sweets_prompt.mp3':
        return translate('sweets_prompt', 'අවුරුදු කෑම මේසයේ තියෙන රස කැවිලි තෝරමු!');
      case 'avurudu_sweets_completed.mp3':
        return translate('sweets_completed', 'නියමයි! ඔයා අවුරුදු රසකැවිලි ඔක්කොම තේරුවා!');
      case 'avurudu_elders_prompt.mp3':
        return translate('elders_prompt', 'වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගමු!');
      case 'avurudu_elders_completed.mp3':
        return translate('elders_completed', 'සුපිරි! ඔයා වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගත්තා!');
      case 'avurudu_plant_prompt.mp3':
        return translate('plant_prompt', 'අපේ වත්ත ලස්සන කරන්න අලුත් පැළයක් හිටවමු!');
      case 'avurudu_plant_completed.mp3':
        return translate('plant_completed', 'නියමයි! ඔයා අලුත් පැළයක් සාර්ථකව සිටුවුවා!');

      // Vesak
      case 'vesak_counting_prompt.mp3':
        return translate('vesak_counting_prompt', 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු.');
      case 'vesak_counting_complete.mp3':
        return translate('vesak_counting_completed', 'සුපිරි! ඔයා වෙසක් කූඩු 5ම ගණන් කළා! 1, 2, 3, 4, 5 — ගොඩක් හොඳයි!');
      case 'vesak_listening_prompt.mp3':
        return translate('vesak_listening_prompt', 'වෙසක් ශබ්ද පෙට්ටිය ඔබලා, ඇහෙන ශබ්දයට ගැළපෙන පින්තූරය තෝරන්න.');
      case 'vesak_listening_correct.mp3':
        return translate('vesak_listening_correct', 'නියමයි! ඒ ශබ්දය හරිම!');
      case 'vesak_listening_wrong.mp3':
        return translate('vesak_listening_wrong', 'ආයෙත් ශබ්දය අහලා, හරි පින්තූරය තෝරන්නකෝ!');
      case 'vesak_listening_complete.mp3':
        return translate('vesak_listening_completed', 'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා! සාදු, සීනුව, සහ බෙර — ඔක්කොම හරිය!');
      case 'vesak_finding_prompt.mp3':
        return translate('vesak_finding_prompt', 'වෙසක් රාත්‍රියේ හැංගිලා තියෙන දේවල් හොයමු. 🌸 මල්, 🕯️ පහන, 📿 නවගුණවැල, සහ 📖 පිරිත් පොත හොයාගන්නකෝ!');
      case 'vesak_finding_correct.mp3':
        return translate('vesak_finding_completed', 'සුපිරි! ඔයා හොයාගත්තා! ඒ වෙසක් රාත්‍රියේ ශ්‍රේෂ්ඨ දෙයක්!');
      case 'vesak_pattern_prompt.mp3':
        return translate('vesak_pattern_prompt', 'තොරණේ ලස්සන රටාව දිගටම ගෙනයමු! ඊළඟ රටාව ද?');
      case 'vesak_shadow_prompt.mp3':
        return translate('vesak_shadow_prompt', 'වෙසක් රාත්‍රියේ සෙවනැල්ල බලලා, ගැළපෙන පින්තූරය තෝරන්නකෝ!');
      case 'vesak_memory_prompt.mp3':
        return translate('vesak_memory_prompt', 'වෙසක් කූඩු ගැළපෙන යුගල හොයාගමු! කාඩ් ඔබලා ගැළපෙන ඒවා හොයන්නකෝ!');
      case 'vesak_size_prompt.mp3':
        return translate('vesak_size_prompt', 'වෙසක් කූඩු ප්‍රමාණය අනුව කුඩාම ඉඳලා ලොකුම දක්වා පෙළගස්වන්නකෝ!');
      case 'vesak_sharing_prompt.mp3':
        return translate('vesak_sharing_prompt', 'වෙසක් දිනේ දන්සල් දෙමු! යාළුවාට 🍚 බත්, 🥤 බීම, සහ 🍦 අයිස්ක්‍රීම් දාන්නකෝ!');
      case 'vesak_sorting_prompt.mp3':
        return translate('vesak_sorting_prompt', 'වෙසක් දේවල් හරි තැනට ඇදලා දාමු! 🏮 කූඩු වැලට, 🌸 මල් වට්ටියට, 🚩 කොඩි වැලට, 📖 📿 🍚 පන්සල් තණතලයට!');
      case 'vesak_sorting_complete.mp3':
        return translate('vesak_sorting_completed', 'හරිම හොඳයි! ඔයා වෙසක් සිරි සම්පූර්ණ කළා!');
      case 'vesak_drawing_prompt.mp3':
        return translate('vesak_drawing_prompt', 'ඔයාගේ වෙසක් කූඩුව ලස්සනට පාට කරමු. ඉහළ කූඩුවේ (👀) ඇති රෙෆරන්ස් කූඩුවේ සිරි දැකලා, ඒ ඒ රටාව ඔයාගේ කූඩුවෙත් දාන්නකෝ!');
      case 'vesak_drawing_complete.mp3':
        return translate('vesak_drawing_completed', 'ඉතාම ලස්සනයි! ඔයා වෙසක් කූඩුව ලස්සනට පාට කළා! ඔයා ශිල්පීය දක්ෂතාවයෙන් යුතු ළමයෙක්!');
      case 'vesak_completed.mp3':
        return translate('vesak_completed', 'ජය! ජය! ජය! ඔයා වෙසක් සිරි ඔක්කොම සම්පූර්ණ කළා! 🪔 කූඩු ගණන් කළා, ශබ්ද හඳුනා ගත්තා, දන්සල් දුන්නා — ඔයා ගොඩක් ගොඩ! සාදු! සාදු! සාදු!');

      // Christmas
      case 'christmas_counting_prompt.mp3':
        return translate('christmas_counting_prompt', 'තෑගි එකින් එක ඔබලා ගණන් කරමු.');
      case 'christmas_sorting_prompt.mp3':
        return translate('christmas_sorting_prompt', 'නත්තල් සැරසිලි හරි තැනට අදින්න.');
      case 'christmas_finding_prompt.mp3':
        return translate('christmas_finding_prompt', 'නත්තල් කාමරයේ හැංගිලා තියෙන දේවල් හොයාගන්න.');
      case 'christmas_drawing_prompt.mp3':
        return translate('christmas_drawing_prompt', 'ඔයා කැමති පාටෙන් නත්තල් ගස ලස්සන කරමු.');
      case 'christmas_pattern_prompt.mp3':
        return translate('christmas_pattern_prompt', 'රටාව බලලා හිස් තැන පුරවන්න.');
      case 'christmas_shadow_prompt.mp3':
        return translate('christmas_shadow_prompt', 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.');
      case 'christmas_memory_prompt.mp3':
        return translate('christmas_memory_prompt', 'එක වගේ කාඩ් දෙක හොයමු.');
      case 'christmas_size_prompt.mp3':
        return translate('christmas_size_prompt', 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු.');
      case 'christmas_completed.mp3':
        return translate('christmas_completed', 'Merry Christmas! You completed all Christmas activities!');

      // Deepawali
      case 'deepawali_counting_diya_prompt.mp3':
        return translate('deepawali_counting_diya_prompt', 'පහන් එකින් එක ඔබලා ගණන් කරමු.');
      case 'deepawali_counting_diya_completed.mp3':
        return translate('deepawali_counting_diya_completed', 'Very good! You counted the lamps!');
      case 'deepawali_rangoli_color_prompt.mp3':
        return translate('deepawali_rangoli_color_prompt', 'ගැළපෙන පාට තෝරන්න.');
      case 'deepawali_sweet_tray_prompt.mp3':
        return translate('deepawali_sweet_tray_prompt', 'රසකැවිලි තැටියට අදින්න.');
      case 'deepawali_finding_diya_prompt.mp3':
        return translate('deepawali_finding_diya_prompt', 'හැංගිලා තියෙන දේවල් හොයාගන්න.');
      case 'deepawali_finding_star_prompt.mp3':
        return translate('deepawali_finding_star_prompt', 'හැංගිලා තියෙන තරු හොයාගන්න.');
      case 'deepawali_pattern_prompt.mp3':
        return translate('deepawali_pattern_prompt', 'රටාව බලලා හිස් තැන පුරවන්න.');
      case 'deepawali_shadow_prompt.mp3':
        return translate('deepawali_shadow_prompt', 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.');
      case 'deepawali_memory_prompt.mp3':
        return translate('deepawali_memory_prompt', 'එක වගේ කාඩ් දෙක හොයමු.');
      case 'deepawali_size_prompt.mp3':
        return translate('deepawali_size_prompt', 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු.');
      case 'deepawali_drawing_rangoli_prompt.mp3':
        return translate('deepawali_drawing_rangoli_prompt', 'ඔයා කැමති පාටෙන් රංගෝලිය ලස්සන කරමු.');
      case 'deepawali_decorate_diya_prompt.mp3':
        return translate('deepawali_decorate_diya_prompt', 'ඔයා කැමති විදිහට පහන ලස්සන කරමු.');
      case 'deepawali_greeting_card_prompt.mp3':
        return translate('deepawali_greeting_card_prompt', 'සතුටින් තෑගි බෙදා දෙමු.');
      case 'deepawali_completed.mp3':
        return translate('deepawali_completed', 'Happy Deepawali! You completed all Deepawali activities!');

      // Eid
      case 'eid_drawing_prompt.mp3':
        return translate('eid_drawing_prompt', 'ඔයාගේ ලන්තෑරුම ලස්සනට පාට කරමු.');
      case 'eid_moon_prompt.mp3':
        return translate('eid_moon_prompt', 'රාමසාන් මාසය ආරම්භ වෙන්නේ අඩ හඳ දැකීමෙන්. අහසේ තියෙන අඩ හඳ හොයාගමු!');
      case 'eid_moon_completed.mp3':
        return translate('eid_moon_completed', 'Excellent! You found the crescent moon!');
      case 'eid_mosque_prompt.mp3':
        return translate('eid_mosque_prompt', 'අපි පල්ලිය ලස්සනට සරසමු! තරු සහ සඳ පල්ලිය උඩට ඇදලා දාන්න!');
      case 'eid_mosque_completed.mp3':
        return translate('eid_mosque_completed', 'Excellent! You decorated the mosque!');
      case 'eid_charity_prompt.mp3':
        return translate('eid_charity_prompt', 'දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු! කාසි ටික පෙට්ටියට දාන්න.');
      case 'eid_charity_completed.mp3':
        return translate('eid_charity_completed', 'Super! You gave charity!');
      case 'eid_deeds_prompt.mp3':
        return translate('eid_deeds_prompt', 'රාමසාන් මාසයේදී අපි කරන්න ඕනේ යහපත් ක්‍රියා තෝරමු!');
      case 'eid_deeds_completed.mp3':
        return translate('eid_deeds_completed', 'Great! You completed good deeds!');
      case 'eid_iftar_prompt.mp3':
        return translate('eid_iftar_prompt', 'උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ පළතුරු එකතු කරමු!');
      case 'eid_iftar_completed.mp3':
        return translate('eid_iftar_completed', 'Super! The Iftar table is ready!');
      case 'eid_shadow_prompt.mp3':
        return translate('eid_shadow_prompt', 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.');
      case 'eid_shadow_completed.mp3':
        return translate('eid_shadow_completed', 'Excellent! You matched the shadow!');
      case 'eid_memory_prompt.mp3':
        return translate('eid_memory_prompt', 'එක වගේ කාඩ් දෙක හොයමු.');
      case 'eid_memory_completed.mp3':
        return translate('eid_memory_completed', 'Excellent! You found the pairs!');
      case 'eid_completed.mp3':
        return translate('eid_completed', 'Eid Mubarak! You completed all Eid activities!');
    }
    return null;
  }
}
