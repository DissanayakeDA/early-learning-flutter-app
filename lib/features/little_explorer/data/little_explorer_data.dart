import '../models/explorer_activity.dart';
import '../models/explorer_zone.dart';

final List<ExplorerZone> littleExplorerZones = [
  ExplorerZone(
    id: 'nature_detective',
    title: 'ස්වභාවික ගවේෂකයා',
    englishTitle: 'Nature Detective',
    icon: '🍃',
    color: 0xFF2E7D32,
    description: 'පැළ, සතුන්, කොළ සහ වටපිටාව නිරීක්ෂණය කරමු.',
    activities: [
      ExplorerActivity(
        id: 'leaf_living_sort',
        title: 'ජීවී / අජීවී වර්ග කරමු',
        description: 'ගස, බල්ලා, ගල්, පුටුව වැනි දේ නිවැරදි කණ්ඩායමට දමමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'මේ දේ ජීවීද? අජීවීද? හොඳින් බලලා වර්ග කරමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['observation', 'classification'],
        requiresAdult: false,
        videoPath: 'assets/videos/leaf_scene.mp4',
        data: {
          'videoQuestions': [
            {
              'question': 'කොළය ජීවී දෙයක්ද?',
              'options': [
                {'label': 'ජීවී', 'emoji': '🌱', 'correct': true},
                {'label': 'අජීවී', 'emoji': '🪨', 'correct': false},
              ],
            },
            {
              'question': 'ගල් ජීවී දෙයක්ද?',
              'options': [
                {'label': 'අජීවී', 'emoji': '🪨', 'correct': true},
                {'label': 'ජීවී', 'emoji': '🌱', 'correct': false},
              ],
            },
          ],
          'instruction': 'දේවල් නිවැරදි පැත්තට ඇද දමන්න.',
          'categories': [
            {'id': 'living', 'name': 'ජීවී දේ', 'icon': '🌱'},
            {'id': 'non_living', 'name': 'අජීවී දේ', 'icon': '🪨'},
          ],
          'items': [
            {'name': 'ගස', 'emoji': '🌳', 'category': 'living'},
            {'name': 'බල්ලා', 'emoji': '🐕', 'category': 'living'},
            {'name': 'සමනලයා', 'emoji': '🦋', 'category': 'living'},
            {'name': 'ගල්', 'emoji': '🪨', 'category': 'non_living'},
            {'name': 'පුටුව', 'emoji': '🪑', 'category': 'non_living'},
            {'name': 'වතුර', 'emoji': '💧', 'category': 'non_living'},
          ],
        },
      ),
      ExplorerActivity(
        id: 'plant_needs',
        title: 'පැළයට ඕනෑ මොනවාද?',
        description: 'පැළ වර්ධනයට අවශ්‍ය දේ තෝරමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'පැළයට වතුර, හිරු එළිය සහ පස් ඕනේ. හරි දේ තෝරමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['observation', 'concept_check'],
        requiresAdult: false,
        videoPath: 'assets/videos/flower_scene.mp4',
        data: {
          'videoQuestions': [
            {
              'question': 'පැළයට ජීවිතය දෙන්නේ...',
              'options': [
                {'label': 'වතුර', 'emoji': '💧', 'correct': true},
                {'label': 'ගිනි', 'emoji': '🔥', 'correct': false},
              ],
            },
            {
              'question': 'හිරු පැළයට...',
              'options': [
                {'label': 'හොඳයි', 'emoji': '☀️', 'correct': true},
                {'label': 'ඕනෑ නෑ', 'emoji': '🚫', 'correct': false},
              ],
            },
          ],
          'instruction': 'පැළයට උදව් කරන දේවල් කොළ පැත්තට දමන්න.',
          'categories': [
            {'id': 'needs', 'name': 'පැළයට උදව් කරයි', 'icon': '🌿'},
            {'id': 'not_needs', 'name': 'ඕනෑ නැහැ', 'icon': '🚫'},
          ],
          'items': [
            {'name': 'වතුර', 'emoji': '💧', 'category': 'needs'},
            {'name': 'හිරු එළිය', 'emoji': '☀️', 'category': 'needs'},
            {'name': 'පස්', 'emoji': '🟫', 'category': 'needs'},
            {'name': 'ප්ලාස්ටික්', 'emoji': '🥤', 'category': 'not_needs'},
            {'name': 'දුම්', 'emoji': '💨', 'category': 'not_needs'},
          ],
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'weather_watcher',
    title: 'අද කාලගුණය',
    englishTitle: 'Weather Watcher',
    icon: '🌦️',
    color: 0xFF0277BD,
    description: 'අහස බලලා වැසි, හිරු, වලාකුළු සහ සුළඟ හඳුනා ගනිමු.',
    activities: [
      ExplorerActivity(
        id: 'today_weather',
        title: 'අද අහස කොහොමද?',
        description: 'අද කාලගුණ ස්ටිකරය තෝරා කුඩා විස්තරයක් කියමු.',
        type: ExplorerActivityType.observationJournal,
        prompt: 'අපි ජනේලයෙන් හෝ මිදුලෙන් අහස බලමු. අද අහස කොහොමද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['weather_sticker', 'voice_description', 'teacher_note'],
        requiresAdult: true,
        data: {
          'question': 'අද කාලගුණය තෝරන්න.',
          'options': [
            {'label': 'හිරුයි', 'emoji': '☀️'},
            {'label': 'වලාකුළුයි', 'emoji': '☁️'},
            {'label': 'වැස්සයි', 'emoji': '🌧️'},
            {'label': 'සුළඟයි', 'emoji': '🍃'},
          ],
          'reflection': 'මම අද අහස නිරීක්ෂණය කළා.',
        },
      ),
      ExplorerActivity(
        id: 'rainy_day_effects',
        title: 'වැසි දවසේ වෙන දේ',
        description: 'වැසි වැටෙන විට සිදුවන දේ තෝරමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'වැස්ස වැටුණාම පරිසරයේ වෙනස්කම් මොනවාද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['observation', 'cause_effect'],
        requiresAdult: false,
        videoPath: 'assets/videos/rain_scene.mp4',
        data: {
          'videoQuestions': [
            {
              'question': 'වැස්සෙන් පිටිය...',
              'options': [
                {'label': 'තෙත් වෙයි', 'emoji': '💦', 'correct': true},
                {'label': 'වියළෙයි', 'emoji': '🏖️', 'correct': false},
              ],
            },
            {
              'question': 'වැස්ස පැළට...',
              'options': [
                {'label': 'හොඳයි', 'emoji': '🌱', 'correct': true},
                {'label': 'ඕනෑ නෑ', 'emoji': '🚫', 'correct': false},
              ],
            },
          ],
          'instruction': 'වැස්සට සම්බන්ධ දේ වැසි පැත්තට දමන්න.',
          'categories': [
            {'id': 'rain', 'name': 'වැස්සෙන් වෙන දේ', 'icon': '🌧️'},
            {'id': 'other', 'name': 'වෙනත් දේ', 'icon': '⭐'},
          ],
          'items': [
            {'name': 'කුඩු වැව්', 'emoji': '💦', 'category': 'rain'},
            {'name': 'තෙත් ඇඳුම්', 'emoji': '👕', 'category': 'rain'},
            {'name': 'පැළට වතුර', 'emoji': '🌱', 'category': 'rain'},
            {'name': 'වියළි වැලි', 'emoji': '🏖️', 'category': 'other'},
          ],
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'plant_lab',
    title: 'පැළ පරීක්ෂණාගාරය',
    englishTitle: 'Plant Growth Lab',
    icon: '🌱',
    color: 0xFF558B2F,
    description: 'බීජයක් සිටුවලා වෙනස්කම් නිරීක්ෂණය කරමු.',
    activities: [
      ExplorerActivity(
        id: 'seed_diary',
        title: 'මගේ බීජ දිනපොත',
        description: 'බීජයක් වැඩෙයිද කියලා අනුමාන කර නිරීක්ෂණ සටහන් කරමු.',
        type: ExplorerActivityType.observationJournal,
        prompt: 'බීජයට වතුර දුන්නොත් මොකද වෙයි කියලා හිතනවාද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: [
          'prediction',
          'photo_diary',
          'leaf_count',
          'parent_note'
        ],
        requiresAdult: true,
        data: {
          'question': 'අද පැළයේ වෙනස කුමක්ද?',
          'options': [
            {'label': 'උස වුණා', 'emoji': '📏'},
            {'label': 'කොළ වැඩි වුණා', 'emoji': '🍃'},
            {'label': 'වෙනසක් නැහැ', 'emoji': '⭕'},
          ],
          'reflection': 'මගේ පැළය ගැන මම නැවත බලනවා.',
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'water_explorer',
    title: 'වතුර ගවේෂකයා',
    englishTitle: 'Water Explorer',
    icon: '💧',
    color: 0xFF00838F,
    description: 'පාවෙන දේ, ගිලෙන දේ සහ වතුරේ වෙනස්කම් පරීක්ෂා කරමු.',
    activities: [
      ExplorerActivity(
        id: 'float_or_sink',
        title: 'පාවෙයිද? ගිලෙයිද?',
        description: 'කොළ, ගල්, කඩදාසි බෝට්ටුව වතුරේ පරීක්ෂා කරමු.',
        type: ExplorerActivityType.predictionExperiment,
        prompt:
            'මේ දේ වතුරේ පාවෙයිද? ගිලෙයිද? මුලින්ම හිතමු, පසුව පරීක්ෂා කරමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['prediction', 'experiment_result', 'voice_description'],
        requiresAdult: true,
        videoPath: 'assets/videos/paper_boat_scene.mp4',
        data: {
          'videoQuestions': [
            {
              'question': 'කඩදාසි බෝට්ටුව වතුරේ...',
              'options': [
                {'label': 'පාවෙයි', 'emoji': '🛟', 'correct': true},
                {'label': 'ගිලෙයි', 'emoji': '⬇️', 'correct': false},
              ],
            },
            {
              'question': 'ගල් වතුරේ දැම්මොත්...',
              'options': [
                {'label': 'ගිලෙයි', 'emoji': '⬇️', 'correct': true},
                {'label': 'පාවෙයි', 'emoji': '🛟', 'correct': false},
              ],
            },
          ],
          'objects': [
            {'name': 'කොළය', 'emoji': '🍃', 'result': 'float'},
            {'name': 'ගල්', 'emoji': '🪨', 'result': 'sink'},
            {'name': 'කඩදාසි බෝට්ටුව', 'emoji': '⛵', 'result': 'float'},
            {'name': 'කාසිය', 'emoji': '🪙', 'result': 'sink'},
          ],
          'predictionQuestion': 'මෙය පාවෙයිද? ගිලෙයිද?',
          'resultQuestion': 'පරීක්ෂා කළාම මොකද වුණේ?',
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'shadow_light',
    title: 'ආලෝකය සහ සෙවන',
    englishTitle: 'Shadow and Light Lab',
    icon: '🔦',
    color: 0xFFF9A825,
    description: 'හිරු, සඳ, තරු, ආලෝකය සහ සෙවන ගැන බලමු.',
    activities: [
      ExplorerActivity(
        id: 'day_night_sort',
        title: 'දවල්ද? රෑද?',
        description: 'දවල් සහ රෑ සිදුවන දේ වර්ග කරමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'හිරු දවල්ට. සඳ සහ තරු රෑට. අපි හරි තැනට දමමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['classification', 'observation'],
        requiresAdult: false,
        data: {
          'instruction': 'දේවල් දවල්/රෑ පැත්තට ඇද දමන්න.',
          'categories': [
            {'id': 'day', 'name': 'දවල්', 'icon': '☀️'},
            {'id': 'night', 'name': 'රෑ', 'icon': '🌙'},
          ],
          'items': [
            {'name': 'හිරු', 'emoji': '☀️', 'category': 'day'},
            {'name': 'සෙල්ලම්', 'emoji': '🛝', 'category': 'day'},
            {'name': 'සඳ', 'emoji': '🌙', 'category': 'night'},
            {'name': 'තරු', 'emoji': '⭐', 'category': 'night'},
            {'name': 'නිදාගැනීම', 'emoji': '🛏️', 'category': 'night'},
          ],
        },
      ),
      ExplorerActivity(
        id: 'shadow_puppet',
        title: 'සෙවන රූකඩය',
        description: 'වැඩිහිටියෙකු සමඟ අත් සෙවනක් හදා බලමු.',
        type: ExplorerActivityType.steamChallenge,
        prompt: 'අපි ආලෝකයක් ඉදිරියේ අත තබලා සෙවනක් හැදෙන්නේ කොහොමද බලමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: [
          'photo_evidence',
          'teacher_note',
          'creative_expression'
        ],
        requiresAdult: true,
        data: {
          'materials': ['ටෝච් එකක්', 'බිත්තියක්', 'වැඩිහිටි සහාය'],
          'steps': [
            'බිත්තියකට ආලෝකය දමන්න.',
            'අත ආලෝකය ඉදිරියට ගෙන යන්න.',
            'සෙවන ලොකු/පොඩි වෙන හැටි බලන්න.',
            'ඔයාගේ සෙවන රූකඩයට නමක් දෙන්න.',
          ],
          'share': 'මගේ සෙවන රූකඩය ගැන මම කියනවා.',
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'made_world',
    title: 'මිනිසා හැදූ ලෝකය',
    englishTitle: 'Man-Made World',
    icon: '🏠',
    color: 0xFF6D4C41,
    description: 'වාහන, ගෙවල්, මෙවලම් සහ ස්වභාවික දේ වෙනස හඳුනා ගනිමු.',
    activities: [
      ExplorerActivity(
        id: 'natural_or_made',
        title: 'ස්වභාවිකද? මිනිසා හැදූද?',
        description: 'ගස, ගඟ, කාර්, නිවස වැනි දේ වර්ග කරමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'මෙය ස්වභාවිකව තියෙන දෙයක්ද? මිනිසා හැදූ දෙයක්ද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Man-Made Things in the World',
        evidenceTypes: ['classification', 'language'],
        requiresAdult: false,
        data: {
          'instruction': 'නිවැරදි කණ්ඩායම තෝරන්න.',
          'categories': [
            {'id': 'natural', 'name': 'ස්වභාවික', 'icon': '🌿'},
            {'id': 'made', 'name': 'මිනිසා හැදූ', 'icon': '🧱'},
          ],
          'items': [
            {'name': 'ගස', 'emoji': '🌳', 'category': 'natural'},
            {'name': 'ගඟ', 'emoji': '🏞️', 'category': 'natural'},
            {'name': 'ගල්', 'emoji': '🪨', 'category': 'natural'},
            {'name': 'කාර්', 'emoji': '🚗', 'category': 'made'},
            {'name': 'නිවස', 'emoji': '🏠', 'category': 'made'},
            {'name': 'බස් රථය', 'emoji': '🚌', 'category': 'made'},
          ],
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'community_helpers',
    title: 'අපේ ගමේ උදව්කරුවන්',
    englishTitle: 'Community Helpers',
    icon: '🗺️',
    color: 0xFFAD1457,
    description: 'වෛද්‍යවරයා, ගුරුවරයා, ගොවියා සහ තවත් අයගේ වැඩ හඳුනා ගනිමු.',
    activities: [
      ExplorerActivity(
        id: 'helper_match',
        title: 'කවුද අපට උදව් කරන්නේ?',
        description: 'ප්‍රජා සහායකයා නිවැරදි ස්ථානයට හෝ මෙවලමට ගලපමු.',
        type: ExplorerActivityType.communityMatch,
        prompt: 'අපේ ගමේ අපට උදව් කරන අය කවුද? ඔවුන් කරන වැඩ මොනවාද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Community Awareness and Eco-Friendly Practices',
        evidenceTypes: ['matching', 'oral_language'],
        requiresAdult: false,
        data: {
          'pairs': [
            {
              'helper': 'වෛද්‍යවරයා',
              'emoji': '👩‍⚕️',
              'place': 'රෝහල',
              'placeEmoji': '🏥'
            },
            {
              'helper': 'ගුරුවරයා',
              'emoji': '👩‍🏫',
              'place': 'පාසල',
              'placeEmoji': '🏫'
            },
            {
              'helper': 'ගොවියා',
              'emoji': '🧑‍🌾',
              'place': 'කුඹුර',
              'placeEmoji': '🌾'
            },
            {
              'helper': 'බස් රියදුරු',
              'emoji': '🧑‍✈️',
              'place': 'බස් නැවතුම',
              'placeEmoji': '🚌'
            },
          ],
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'eco_hero',
    title: 'පරිසර වීරයා',
    englishTitle: 'Eco Hero Missions',
    icon: '♻️',
    color: 0xFF00796B,
    description: 'පිරිසිදු පරිසරයක්, වතුර ඉතිරි කිරීම සහ මදුරු වළක්වා ගැනීම.',
    activities: [
      ExplorerActivity(
        id: 'mosquito_detective',
        title: 'මදුරු රහස් පරීක්ෂක',
        description: 'නැවතී තිබෙන වතුර ඇති තැන් හඳුනා ගනිමු.',
        type: ExplorerActivityType.ecoMission,
        prompt:
            'මදුරුවන් බෝවෙන්න වතුර නැවතී තිබෙන තැන් ඉවත් කරමු. වැඩිහිටියෙකු සමඟ බලමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Community Awareness and Eco-Friendly Practices',
        evidenceTypes: ['eco_action', 'parent_confirmation', 'teacher_note'],
        requiresAdult: true,
        data: {
          'mission': 'වතුර නැවතී තිබෙන තැන් තෝරන්න.',
          'choices': [
            {'label': 'පොල් කටුව', 'emoji': '🥥', 'safe': false},
            {'label': 'ආවරණය කළ බාල්දිය', 'emoji': '🪣', 'safe': true},
            {'label': 'මල් ටැංකියේ වතුර', 'emoji': '🪴', 'safe': false},
            {'label': 'පිරිසිදු කුණු බක්කිය', 'emoji': '🗑️', 'safe': true},
          ],
          'promise': 'මම පරිසරය පිරිසිදුව තබාගන්නම්.',
        },
      ),
    ],
  ),
  ExplorerZone(
    id: 'steam_lab',
    title: 'STEAM අභියෝග',
    englishTitle: 'STEAM Challenge Lab',
    icon: '🧪',
    color: 0xFF5E35B1,
    description: 'අසමු, හිතමු, හදමු, පරීක්ෂා කරමු, නැවත හොඳ කරමු.',
    activities: [
      ExplorerActivity(
        id: 'build_bridge',
        title: 'පාලමක් හදමු',
        description: 'කූරු හෝ බ්ලොක් වලින් ශක්තිමත් පාලමක් හදමු.',
        type: ExplorerActivityType.steamChallenge,
        prompt: 'අපි කුඩා පාලමක් හදලා එය ශක්තිමත්ද බලමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['photo_evidence', 'measurement', 'teacher_observation'],
        requiresAdult: true,
        data: {
          'materials': [
            'බ්ලොක්',
            'අයිස්ක්‍රීම් කූරු',
            'කඩදාසි',
            'කුඩා සෙල්ලම් වස්තුවක්'
          ],
          'steps': [
            'පාලමක් කොහොමද හදන්නේ කියලා හිතන්න.',
            'බ්ලොක් හෝ කූරු භාවිතයෙන් හදන්න.',
            'කුඩා සෙල්ලම් වස්තුවක් මත තබා බලන්න.',
            'වැටුණොත් තවත් ශක්තිමත් කරලා නැවත බලන්න.',
          ],
          'share': 'මගේ පාලම හදන්න භාවිත කළ කෑලි ගණන් කරමි.',
        },
      ),
    ],
  ),
];
