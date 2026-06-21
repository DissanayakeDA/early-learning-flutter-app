import '../models/theme_module.dart';
import '../models/theme_activity.dart';

final List<ThemeModule> themesData = [
  ThemeModule(
    id: 'avurudu',
    title: 'Sinhala-Tamil New Year',
    sinhalaTitle: 'අලුත් අවුරුද්ද',
<<<<<<< Updated upstream
    icon: 'assets/images/avurudu_table.jpg',
    background: 'assets/images/avurudu_map_bg.jpg',
=======
    icon: 'assets/images/THEME/avurudu_table.jpg',
    background: 'assets/images/THEME/avurudu_map_bg.jpg',
>>>>>>> Stashed changes
    description: 'සිංහල සහ දෙමළ අලුත් අවුරුදු චාරිත්‍ර ඉගෙන ගනිමු.',
    activities: [
      ThemeActivity(
        id: 'avurudu_koha',
        title: 'කොහා සහ මල් සෙවීම',
        description: 'කොහා සහ මල් සෙවීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'ගස් අතු අතර හැංගිලා ඉන්න කොහා කුරුල්ලාවයි, එරබදු මල් 2යි හොයාගමු!',
        gameData: {
          'english': {
            'title': 'Find the Koha Bird & Flowers',
            'description': 'Find the Koha bird and Erabadu flowers in the garden',
            'voicePrompt': 'Let\'s find the Koha bird hiding in the tree branches and 2 Erabadu flowers!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_prep',
        title: 'ගෙදර පිරිසිදු කරමු',
        description: 'ගෙදර සහ වත්ත පිරිසිදු කර මල් පෝච්චි පාට කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අවුරුද්දට ගෙදර පිරිසිදු කරලා, මිදුලේ තියෙන මල් පෝච්චිත් ලස්සනට පාට කරමු!',
        gameData: {
          'english': {
            'title': 'Clean the House',
            'description': 'Sweep the yard and color the flower pots',
            'voicePrompt': 'Let\'s clean the house for the New Year and paint the flower pots beautifully!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_moon',
        title: 'අලුත් හඳ බලමු',
        description: 'නව සඳ බැලීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න!',
        gameData: {
          'english': {
            'title': 'Look at the New Moon',
            'description': 'Finding the new moon in the sky',
            'voicePrompt': 'Find the new moon, stars, and clouds in the sky!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_dawn',
        title: 'අවුරුදු උදාව',
        description: 'අවුරුදු උදාව',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය බඩු ටික වර්ග කරලා එකතු කරමු!',
        gameData: {
          'english': {
            'title': 'New Year Dawn',
            'description': 'Boiling milk at the New Year dawn',
            'voicePrompt': 'Let\'s sort and collect the items needed to boil milk at the dawn of the New Year!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_temple',
        title: 'පන්සල් යමු',
        description: 'මල් වට්ටියක් සූදානම් කර පහන් පත්තු කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'පන්සල් යන්න ලස්සන මල් වට්ටියක් ලෑස්ති කරලා, පහන් පත්තු කරමු!',
        gameData: {
          'english': {
            'title': 'Let\'s Go to the Temple',
            'description': 'Prepare a flower tray and light clay lamps',
            'voicePrompt': 'Let\'s prepare a beautiful flower tray and light clay lamps for the temple!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_hearth',
        title: 'ළිප ගිනි මෙළවීම',
        description: 'ළිප ගිනි මෙළවීම සහ ආහාර පිසීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු!',
        gameData: {
          'english': {
            'title': 'Lighting the Hearth',
            'description': 'Light the hearth and boil the milk',
            'voicePrompt': 'Let\'s light the hearth and boil the milk at the auspicious time!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_table',
        title: 'වැඩ ඇල්ලීම සහ කෑම කෑම',
        description: 'වැඩ ඇල්ලීම සහ කෑම කෑම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අවුරුද්දේ වැඩ අල්ලලා, එකට එකතු වෙලා කෑම කමු!',
        gameData: {
          'english': {
            'title': 'Starting Work & Eating',
            'description': 'Starting New Year work and eating together',
            'voicePrompt': 'Let\'s start our New Year work and eat together!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_sweets',
        title: 'අවුරුදු රස කැවිලි',
        description: 'කැවුම් කොකිස් රස බලමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අවුරුදු කෑම මේසයේ තියෙන රස කැවිලි තෝරමු!',
        gameData: {
          'english': {
            'title': 'New Year Sweets',
            'description': 'Choose sweets from the table',
            'voicePrompt': 'Let\'s choose the sweets on the New Year food table!',
          },
        },
      ),
      ThemeActivity(
        id: 'avurudu_elders',
        title: 'වැඩිහිටියන්ට බුලත් දීම',
        description: 'බුලත් දීලා ආශිර්වාද ගමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගමු!',
        gameData: {
          'english': {
            'title': 'Offering Betel to Elders',
            'description': 'Offer betel and get blessings',
            'voicePrompt': 'Let\'s offer betel leaves to the elders and get their blessings!',
          },
        },
      ),

      ThemeActivity(
        id: 'avurudu_plant',
        title: 'පැළයක් සිටුවීම',
        description: 'අලුත් පැළයක් සිටුවමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අපේ වත්ත ලස්සන කරන්න අලුත් පැළයක් හිටවමු!',
        gameData: {
          'english': {
            'title': 'Planting a Sapling',
            'description': 'Plant a new sapling in the garden',
            'voicePrompt': 'Let\'s plant a new sapling to make our garden beautiful!',
          },
          'explanation':
              'පැළයක් සිටුවීම – පරිසරය ලස්සන කිරීමට හා රැක ගැනීමට.',
          'target': {'name': 'පෝච්චිය 🪴'},
          'items': [
            {
              'id': 'plant',
              'name': '🌱 පැළය',
              'isCorrect': true,
              'isDropped': false
            },
            {
              'id': 'stone',
              'name': '🪨 ගලක්',
              'isCorrect': false,
              'isDropped': false
            },
            {
              'id': 'pencil',
              'name': '✏️ පැන්සල',
              'isCorrect': false,
              'isDropped': false
            },
          ]
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'eid',
    title: 'Ramadan & Eid al-Fitr',
    sinhalaTitle: 'රාමසාන් උත්සවය',
    icon: 'assets/images/background/ramadan_cover.png',
    background: 'assets/images/background/ramadan_background.png',
    description: 'රාමසාන් උත්සවයේ අගය සහ සිරිත් විරිත් ඉගෙන ගනිමු.',
    englishDescription: "Let's learn about Ramadan and Eid al-Fitr traditions.",
    activities: [
      ThemeActivity(
        id: 'eid_drawing',
        title: 'ලන්තෑරුම පාට කරමු',
        description: 'ඔයා කැමති පාටකින් ලන්තෑරුම ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයාගේ ලන්තෑරුම ලස්සනට පාට කරමු.',
        gameData: {
          'english': {
            'title': 'Color the Lantern',
            'description': 'Color the lantern with your favorite colors',
            'voicePrompt': 'Let\'s color your lantern beautifully.',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_moon',
        title: 'අඩ සඳ සොයමු',
        description: 'රාමසාන් මාසය ආරම්භ කරන අඩ සඳ සොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රාමසාන් මාසය ආරම්භ වෙන්නේ අඩ හඳ දැකීමෙන්. අහසේ තියෙන අඩ හඳ හොයාගමු!',
        gameData: {
          'english': {
            'title': 'Find the Crescent Moon',
            'description': 'Finding the Ramadan crescent moon',
            'voicePrompt': 'Ramadan starts with sighting the crescent moon. Let\'s find the crescent moon in the sky!',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_mosque',
        title: 'පල්ලිය සරසමු',
        description: 'පල්ලියට තරු සහ සඳ ඇදලා දාමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අපි පල්ලිය ලස්සනට සරසමු! තරු සහ සඳ පල්ලිය උඩට ඇදලා දාන්න!',
        gameData: {
          'english': {
            'title': 'Decorate the Mosque',
            'description': 'Drag stars and moon to decorate the mosque',
            'voicePrompt': 'Let\'s decorate the mosque beautifully! Drag the stars and moon onto the mosque!',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_charity',
        title: 'සදකා දීම (Charity)',
        description: 'දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු! කාසි ටික පෙට්ටියට දාන්න.',
        gameData: {
          'english': {
            'title': 'Giving Charity (Sadakah)',
            'description': 'Give charity to help the poor',
            'voicePrompt': 'Let\'s give charity to help the poor! Drag the coins into the box.',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_deeds',
        title: 'යහපත් ක්‍රියා කරමු',
        description: 'රාමසාන් මාසයේ යහපත් ක්‍රියා හඳුනා ගනිමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රාමසාන් මාසයේදී අපි කරන්න ඕනේ යහපත් ක්‍රියා තෝරමු!',
        gameData: {
          'english': {
            'title': 'Do Good Deeds',
            'description': 'Choose good deeds for Ramadan',
            'voicePrompt': 'Let\'s choose the good deeds we should do during Ramadan!',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_iftar',
        title: 'ඉෆ්තාර් ආහාර මේසය',
        description: 'කෑම මේසයට රටඉඳි, වතුර, පළතුරු එකතු කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ පළතුරු එකතු කරමු!',
        gameData: {
          'english': {
            'title': 'Iftar Food Table',
            'description': 'Collect dates, water, and fruits for Iftar',
            'voicePrompt': 'Let\'s add dates, water, and fruits to the Iftar table to break the fast!',
          },
        },
      ),

      ThemeActivity(
        id: 'eid_shadow',
        title: 'සෙවණැල්ල ගැළපෙමු',
        description: 'රාමසාන් දේවල සෙවනැලි ගැළපෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Match the Ramadan items to their shadows',
            'voicePrompt': 'Choose the matching shadow for the image.',
          },
        },
      ),
      ThemeActivity(
        id: 'eid_memory',
        title: 'මතක ක්‍රීඩාව',
        description: 'එක වගේ රාමසාන් පින්තූර යුගල සොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'එක වගේ කාඩ් දෙක හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Game',
            'description': 'Find matching pairs of Ramadan cards',
            'voicePrompt': 'Let\'s find the pair of identical cards.',
          },
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_VESAK',
    title: 'Vesak Festival',
    sinhalaTitle: 'වෙසක් සිරි',
    icon: 'assets/images/background/vesak_cover.png',
    background: 'assets/images/background/vesak_background.png',
    description: 'වෙසක් උත්සවයේ සුන්දරත්වය අත්විඳිමු.',
    englishDescription: "Let's experience the beauty of Vesak Festival.",
    activities: [
      ThemeActivity(
        id: 'vesak_counting',
        title: 'වෙසක් කූඩු ගණන් කරමු',
        description: 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු.',
        gameData: {
          'english': {
            'title': 'Count Vesak Lanterns',
            'description': 'Press and count Vesak lanterns one by one',
            'voicePrompt': 'Let\'s press and count the Vesak lanterns one by one.',
          },
        },
      ),

      ThemeActivity(
        id: 'vesak_listening',
        title: 'වෙසක් ශබ්ද පෙට්ටිය',
        description: 'වෙසක් ශබ්දය අහලා හරි පින්තූරය තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් ශබ්දය අහලා හරි පින්තූරය තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Vesak Sound Box',
            'description': 'Listen to the sound and choose the correct image',
            'voicePrompt': 'Listen to the Vesak sound and choose the correct image.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_finding',
        title: 'හැංගිලා තියෙන දේවල්',
        description: 'වෙසක් රාත්රියේ හැංගිලා තියෙන දේවල් හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් රාත්රියේ හැංගිලා තියෙන දේවල් හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Hidden Objects',
            'description': 'Find flowers, lamps, rosary, and Pirith book',
            'voicePrompt': 'Let\'s find the hidden objects in the Vesak night. Find the flowers, lamp, rosary, and Pirith book!',
          },
        },
      ),

      ThemeActivity(
        id: 'vesak_pattern',
        title: 'තොරණේ රටා',
        description: 'වෙසක් තොරණේ රටා සම්පූර්ණ කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් තොරණේ රටා සම්පූර්ණ කරමු.',
        gameData: {
          'english': {
            'title': 'Pandol Patterns',
            'description': 'Complete the patterns of the Vesak pandol',
            'voicePrompt': 'Let\'s complete the patterns of the Vesak pandol.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_shadow',
        title: 'සෙවනැලි ගැලපීම',
        description: 'වෙසක් දේවල සෙවනැලි හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'වෙසක් දේවල සෙවනැලි හොයමු.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Look at the shadow and choose the matching image',
            'voicePrompt': 'Look at the shadow and choose the matching image.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_memory',
        title: 'මතක ක්‍රීඩාව',
        description: 'සමාන වෙසක් පින්තූර යුගල හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'සමාන වෙසක් පින්තූර යුගල හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Game',
            'description': 'Match identical Vesak cards',
            'voicePrompt': 'Let\'s match the identical Vesak cards.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_size',
        title: 'ප්‍රමාණය අනුව පෙළගස්වමු',
        description: 'කුඩාම එකේ සිට විශාලම එක දක්වා පෙළගස්වමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'කුඩාම එකේ සිට විශාලම එක දක්වා පෙළගස්වමු.',
        gameData: {
          'english': {
            'title': 'Arrange by Size',
            'description': 'Arrange Vesak lanterns from smallest to largest',
            'voicePrompt': 'Arrange the Vesak lanterns from smallest to largest.',
          },
        },
      ),
      ThemeActivity(
        id: 'vesak_sharing',
        title: 'දන්සල',
        description: 'දන්සලට එන අයට ඉල්ලන දේ දෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'දන්සලට එන අයට ඉල්ලන දේ දෙමු.',
        gameData: {
          'english': {
            'title': 'Dansala (Alms-giving)',
            'description': 'Serve alms to friends',
            'voicePrompt': 'Let\'s serve alms! Give rice, drinks, and ice cream to the friends.',
          },
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_CHRISTMAS',
    title: 'Christmas',
    sinhalaTitle: 'නත්තල් තරු ගමන',
    icon: 'assets/images/background/christmas_cover.png',
    background: 'assets/images/christmas_map_bg.png',
    description: 'සෙල්ලම් කරමින් නත්තල් සතුට ඉගෙන ගනිමු',
    englishDescription: "Let's play and learn the joy of Christmas.",
    activities: [
      ThemeActivity(
        id: 'christmas_counting',
        title: 'තෑගි ගණන් කරමු',
        description: 'තෑගි එකින් එක ඔබලා ගණන් කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'තෑගි එකින් එක ඔබලා ගණන් කරමු.',
        gameData: {
          'english': {
            'title': 'Count the Gifts',
            'description': 'Press and count the gifts one by one',
            'voicePrompt': 'Let\'s press and count the gifts one by one.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_sorting',
        title: 'නත්තල් ගස සැරසමු',
        description: 'නත්තල් සැරසිලි හරි තැනට අදින්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'නත්තල් සැරසිලි හරි තැනට අදින්න.',
        gameData: {
          'english': {
            'title': 'Decorate the Christmas Tree',
            'description': 'Drag the Christmas decorations to the correct place',
            'voicePrompt': 'Drag the Christmas decorations to the correct place.',
          },
        },
      ),

      ThemeActivity(
        id: 'christmas_finding',
        title: 'හැංගිලා තියෙන තෑගි හොයමු',
        description: 'නත්තල් කාමරයේ හැංගිලා තියෙන දේවල් හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'නත්තල් කාමරයේ හැංගිලා තියෙන දේවල් හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Find Hidden Gifts',
            'description': 'Find hidden gifts in the Christmas room',
            'voicePrompt': 'Find the hidden objects in the Christmas room.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_drawing',
        title: 'මගේ නත්තල් ගස පාට කරමු',
        description: 'ඔයා කැමති පාටෙන් නත්තල් ගස ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයා කැමති පාටෙන් නත්තල් ගස ලස්සන කරමු.',
        gameData: {
          'english': {
            'title': 'Color My Christmas Tree',
            'description': 'Color the Christmas tree beautifully',
            'voicePrompt': 'Let\'s color the Christmas tree beautifully with your favorite colors.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_pattern',
        title: 'රටාව සම්පූර්ණ කරමු',
        description: 'රටාව බලලා හිස් තැන පුරවන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රටාව බලලා හිස් තැන පුරවන්න.',
        gameData: {
          'english': {
            'title': 'Complete the Pattern',
            'description': 'Look at the pattern and fill in the blank space',
            'voicePrompt': 'Look at the pattern and fill in the blank space.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_shadow',
        title: 'සෙවණැල්ල ගැළපෙමු',
        description: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Choose the matching shadow for the image',
            'voicePrompt': 'Choose the matching shadow for the image.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_memory',
        title: 'මතක කාඩ් සෙල්ලම',
        description: 'එක වගේ කාඩ් දෙක හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'එක වගේ කාඩ් දෙක හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Card Game',
            'description': 'Find matching pairs of Christmas cards',
            'voicePrompt': 'Let\'s find the pair of identical cards.',
          },
        },
      ),
      ThemeActivity(
        id: 'christmas_size',
        title: 'කුඩා සිට ලොකු දක්වා',
        description: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු.',
        gameData: {
          'english': {
            'title': 'Small to Large',
            'description': 'Arrange them in order from smallest to largest',
            'voicePrompt': 'Let\'s arrange them in order from smallest to largest.',
          },
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_DEEPAWALI',
    title: 'Deepawali',
    sinhalaTitle: 'දීපාවලි',
    icon: 'assets/images/background/deepavali_cover.png',
    background: 'assets/images/deepawali_map_bg.png',
    description: 'දීපාවලි සතුටින් ඉගෙන ගනිමු.',
    activities: [
      ThemeActivity(
        id: 'deepawali_counting_diya',
        title: 'පහන් ගණන් කරමු',
        description: 'පහන් එකින් එක ඔබලා ගණන් කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පහන් එකින් එක ඔබලා ගණන් කරමු.',
        gameData: {
          'english': {
            'title': 'Count the Diya Lamps',
            'description': 'Press and count the lamps one by one',
            'voicePrompt': 'Let\'s press and count the lamps one by one.',
          },
        },
      ),


      ThemeActivity(
        id: 'deepawali_rangoli_color',
        title: 'රංගෝලි පාට ගැළපෙමු',
        description: 'ගැළපෙන පාට තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ගැළපෙන පාට තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match Rangoli Colors',
            'description': 'Choose the matching color',
            'voicePrompt': 'Choose the matching color.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_sweet_tray',
        title: 'රසකැවිලි තැටිය සකස් කරමු',
        description: 'රසකැවිලි තැටියට අදින්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රසකැවිලි තැටියට අදින්න.',
        gameData: {
          'english': {
            'title': 'Prepare the Sweet Tray',
            'description': 'Drag the sweets to the tray',
            'voicePrompt': 'Drag the sweets to the tray.',
          },
        },
      ),

      ThemeActivity(
        id: 'deepawali_finding_diya',
        title: 'හැංගිලා තියෙන පහන් හොයමු',
        description: 'හැංගිලා තියෙන දේවල් හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'හැංගිලා තියෙන දේවල් හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Find Hidden Lamps',
            'description': 'Find the hidden objects',
            'voicePrompt': 'Find the hidden objects.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_finding_star',
        title: 'හැංගිලා තියෙන තරු හොයමු',
        description: 'හැංගිලා තියෙන තරු හොයාගන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'හැංගිලා තියෙන තරු හොයාගන්න.',
        gameData: {
          'english': {
            'title': 'Find Hidden Stars',
            'description': 'Find the hidden stars',
            'voicePrompt': 'Find the hidden stars.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_pattern',
        title: 'රටාව සම්පූර්ණ කරමු',
        description: 'රටාව බලලා හිස් තැන පුරවන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'රටාව බලලා හිස් තැන පුරවන්න.',
        gameData: {
          'english': {
            'title': 'Complete the Pattern',
            'description': 'Look at the pattern and fill in the blank space',
            'voicePrompt': 'Look at the pattern and fill in the blank space.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_shadow',
        title: 'සෙවණැල්ල ගැළපෙමු',
        description: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න',
        gameType: ThemeGameType.custom,
        voicePrompt: 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.',
        gameData: {
          'english': {
            'title': 'Match the Shadow',
            'description': 'Choose the matching shadow for the image',
            'voicePrompt': 'Choose the matching shadow for the image.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_memory',
        title: 'මතක කාඩ් සෙල්ලම',
        description: 'එක වගේ කාඩ් දෙක හොයමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'එක වගේ කාඩ් දෙක හොයමු.',
        gameData: {
          'english': {
            'title': 'Memory Card Game',
            'description': 'Find matching pairs of Deepawali cards',
            'voicePrompt': 'Let\'s find the pair of identical cards.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_size',
        title: 'කුඩා සිට ලොකු දක්වා',
        description: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'කුඩා එකෙන් ලොකු එකට පිළිවෙළට දාමු.',
        gameData: {
          'english': {
            'title': 'Small to Large',
            'description': 'Arrange them in order from smallest to largest',
            'voicePrompt': 'Let\'s arrange them in order from smallest to largest.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_drawing_rangoli',
        title: 'මගේ රංගෝලිය පාට කරමු',
        description: 'ඔයා කැමති පාටෙන් රංගෝලිය ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයා කැමති පාටෙන් රංගෝලිය ලස්සන කරමු.',
        gameData: {
          'english': {
            'title': 'Color My Rangoli',
            'description': 'Color the Rangoli beautifully',
            'voicePrompt': 'Let\'s color the Rangoli beautifully with your favorite colors.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_decorate_diya',
        title: 'මගේ පහන සැරසමු',
        description: 'ඔයා කැමති විදිහට පහන ලස්සන කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ඔයා කැමති විදිහට පහන ලස්සන කරමු.',
        gameData: {
          'english': {
            'title': 'Decorate My Diya Lamp',
            'description': 'Decorate the lamp the way you like',
            'voicePrompt': 'Let\'s decorate the lamp the way you like.',
          },
        },
      ),
      ThemeActivity(
        id: 'deepawali_sharing',
        title: 'සතුට බෙදා දෙමු',
        description: 'සතුටින් තෑගි බෙදා දෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'සතුටින් තෑගි බෙදා දෙමු.',
        gameData: {
          'english': {
            'title': 'Share Happiness',
            'description': 'Share gifts with joy',
            'voicePrompt': 'Let\'s share gifts with joy.',
          },
        },
      ),
    ],
  ),
];
