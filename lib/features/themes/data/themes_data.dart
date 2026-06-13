import '../models/theme_module.dart';
import '../models/theme_activity.dart';

final List<ThemeModule> themesData = [
  ThemeModule(
    id: 'avurudu',
    title: 'Sinhala-Tamil New Year',
    sinhalaTitle: 'අලුත් අවුරුද්ද',
    icon: 'assets/images/avurudu_table.jpg',
    description: 'සිංහල සහ දෙමළ අලුත් අවුරුදු චාරිත්‍ර ඉගෙන ගනිමු.',
    activities: [
      ThemeActivity(
        id: 'avurudu_koha',
        title: 'කොහා සහ මල් සෙවීම',
        description: 'කොහා සහ මල් සෙවීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'ගස් අතු අතර හැංගිලා ඉන්න කොහා කුරුල්ලාවයි, එරබදු මල් 2යි හොයාගමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_prep',
        title: 'ගෙදර පිරිසිදු කරමු',
        description: 'ගෙදර සහ වත්ත පිරිසිදු කර මල් පෝච්චි පාට කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අවුරුද්දට ගෙදර පිරිසිදු කරලා, මිදුලේ තියෙන මල් පෝච්චිත් ලස්සනට පාට කරමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_moon',
        title: 'අලුත් හඳ බලමු',
        description: 'නව සඳ බැලීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_dawn',
        title: 'අවුරුදු උදාව',
        description: 'අවුරුදු උදාව',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය බඩු ටික වර්ග කරලා එකතු කරමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_temple',
        title: 'පන්සල් යමු',
        description: 'මල් වට්ටියක් සූදානම් කර පහන් පත්තු කරමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'පන්සල් යන්න ලස්සන මල් වට්ටියක් ලෑස්ති කරලා, පහන් පත්තු කරමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_hearth',
        title: 'ළිප ගිනි මෙළවීම',
        description: 'ළිප ගිනි මෙළවීම සහ ආහාර පිසීම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_table',
        title: 'වැඩ ඇල්ලීම සහ කෑම කෑම',
        description: 'වැඩ ඇල්ලීම සහ කෑම කෑම',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'අවුරුද්දේ වැඩ අල්ලලා, එකට එකතු වෙලා කෑම කමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_sweets',
        title: 'අවුරුදු රස කැවිලි',
        description: 'කැවුම් කොකිස් රස බලමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අවුරුදු කෑම මේසයේ තියෙන රස කැවිලි තෝරමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_elders',
        title: 'වැඩිහිටියන්ට බුලත් දීම',
        description: 'බුලත් දීලා ආශිර්වාද ගමු',
        gameType: ThemeGameType.custom,
        voicePrompt:
            'වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_work',
        title: 'වැඩට පිටත්වීම',
        description: 'රැකියාවට යන්න ලෑස්ති වෙමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'ලස්සනට ඇඳලා වැඩට යන්න ලෑස්ති වෙමු!',
        gameData: {},
      ),
      ThemeActivity(
        id: 'avurudu_plant',
        title: 'පැළයක් සිටුවීම',
        description: 'අලුත් පැළයක් සිටුවමු',
        gameType: ThemeGameType.custom,
        voicePrompt: 'අපේ වත්ත ලස්සන කරන්න අලුත් පැළයක් හිටවමු!',
        gameData: {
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
    title: 'Eid al-Fitr',
    sinhalaTitle: 'රාමසාන් උත්සවය',
    icon: 'assets/images/eid_moon.jpg', // Placeholder, will be replaced
    description: 'රාමසාන් උත්සවයේ අගය ඉගෙන ගනිමු.',
    activities: [
      ThemeActivity(
        id: 'eid_moon',
        title: 'නව සඳ බැලීම',
        description: 'රාමසාන් උත්සවය ආරම්භය',
        gameType: ThemeGameType.storybook,
        voicePrompt:
            'රාමසාන් මාසය අවසානයේ අහසේ පායන අලුත් හඳ දැකීමෙන් තමයි උත්සවය පටන් ගන්නේ.',
        gameData: {
          'pages': [
            {
              'text':
                  'රාමසාන් මාසය අවසානයේ අහසේ පායන අලුත් හඳ දැකීමෙන් තමයි උත්සවය පටන් ගන්නේ.',
              'imagePath': 'assets/images/eid_moon.jpg', // Placeholder
            }
          ]
        },
      ),
    ],
  ),
  ThemeModule(
    id: 'THEME_VESAK',
    title: 'Vesak Festival',
    sinhalaTitle: 'වෙසක් සිරි',
    icon: 'assets/images/vesak_counting_bg.png',
    description: 'වෙසක් උත්සවයේ සුන්දරත්වය අත්විඳිමු.',
    activities: [],
  ),
  ThemeModule(
    id: 'THEME_CHRISTMAS',
    title: 'Christmas',
    sinhalaTitle: 'නත්තල්',
    icon: 'assets/images/christmas_counting_bg_no_gifts.png',
    description: 'නත්තල් අසිරිය සමඟ ඉගෙන ගනිමු.',
    activities: [],
  ),
  ThemeModule(
    id: 'THEME_DEEPAWALI',
    title: 'Deepawali',
    sinhalaTitle: 'දීපාවලි',
    icon: 'assets/images/deepawali_counting_bg_new.png',
    description: 'දීපාවලි ආලෝකයත් එක්ක විනෝද වෙමු.',
    activities: [],
  ),
];
