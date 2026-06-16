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
        title: 'අපිම හදපු දේවල් හඳුනාගමු',
        description: 'වටපිටාවේ දේවල් පොළොවෙන් ලැබෙනවාද අපි හදනවාද බලමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'මේ දේ පොළොවෙන් ලැබෙන දෙයක්ද? අපිම හදපු දෙයක්ද? බලලා දමමු.',
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['observation', 'classification'],
        requiresAdult: false,
        videoPaths: [
          'assets/videos/explorer/leaf_living_sort/activity_01.mp4',
          'assets/videos/explorer/leaf_living_sort/activity_01_teaching.mp4',
          'assets/videos/explorer/leaf_living_sort/activity_01_sorting.mp4',
          'assets/videos/explorer/leaf_living_sort/activity_01_questioning.mp4',
        ],
        data: {
          'videoQuestions': [
            {
              'question': 'කොළය කොහෙන් ලැබෙයිද?',
              'options': [
                {'label': 'පොළොවෙන්', 'emoji': '🌱', 'correct': true},
                {'label': 'අපි හදනවා', 'emoji': '🧱', 'correct': false},
              ],
            },
            {
              'question': 'පුටුව කොහොම ලැබෙයිද?',
              'options': [
                {'label': 'අපි හදනවා', 'emoji': '🪑', 'correct': true},
                {'label': 'පොළොවෙන්', 'emoji': '🌿', 'correct': false},
              ],
            },
          ],
          'instruction': 'දේවල් හරි කූඩයට ඇදලා දමන්න.',
          'categories': [
            {'id': 'natural', 'name': 'පොළොවෙන් ලැබෙන දේවල්', 'icon': '🌿'},
            {'id': 'made', 'name': 'අපිම හදපු දේවල්', 'icon': '🧱'},
          ],
          'items': [
            {'name': 'ගස', 'emoji': '🌳', 'category': 'natural'},
            {'name': 'මල්', 'emoji': '🌸', 'category': 'natural'},
            {'name': 'ගල්', 'emoji': '🪨', 'category': 'natural'},
            {'name': 'වතුර', 'emoji': '💧', 'category': 'natural'},
            {'name': 'පුටුව', 'emoji': '🪑', 'category': 'made'},
            {'name': 'බස් රථය', 'emoji': '🚌', 'category': 'made'},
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
        videoPaths: [
          'assets/videos/explorer/plant_needs/plant_seed.mp4',
          'assets/videos/explorer/plant_needs/plant_growing.mp4',
          'assets/videos/explorer/plant_needs/plant.mp4',
        ],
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
      ExplorerActivity(
        id: 'wild_or_domestic',
        title: 'කැලෑ සතෙක්ද? සුරතල් සතෙක්ද?',
        description:
            'වීඩියෝවේ දකින සතුන් කැලෑ සතුන්ද සුරතල් සතුන්ද කියා වර්ග කරමු.',
        type: ExplorerActivityType.sorting,
        prompt: 'සතුන් බලමු. ඒවා කැලෑ සතුන්ද? සුරතල් සතුන්ද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['observation', 'classification'],
        requiresAdult: false,
        videoPaths: ['assets/videos/animal_scene.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': 'වීඩියෝවේ සතුන් ඉන්නේ...',
              'options': [
                {'label': 'ස්වභාවික පරිසරයේ', 'emoji': '🌳', 'correct': true},
                {'label': 'කඩයක', 'emoji': '🏪', 'correct': false},
              ],
            },
            {
              'question': 'සිංහයා වාසය කරන්නේ...',
              'options': [
                {'label': 'වනාන්තරයේ', 'emoji': '🌲', 'correct': true},
                {'label': 'ගෙදර', 'emoji': '🏠', 'correct': false},
              ],
            },
          ],
          'instruction': 'සතුන් නිවැරදි පැත්තට ඇද දමන්න.',
          'categories': [
            {'id': 'wild', 'name': 'කැලෑ සතුන්', 'icon': '🦁'},
            {'id': 'domestic', 'name': 'සුරතල් සතුන්', 'icon': '🐕'},
          ],
          'items': [
            {'name': 'සිංහයා', 'emoji': '🦁', 'category': 'wild'},
            {'name': 'වඳුරා', 'emoji': '🐒', 'category': 'wild'},
            {'name': 'අලියා', 'emoji': '🐘', 'category': 'wild'},
            {'name': 'බල්ලා', 'emoji': '🐕', 'category': 'domestic'},
            {'name': 'පූසා', 'emoji': '🐈', 'category': 'domestic'},
            {'name': 'කුකුළා', 'emoji': '🐓', 'category': 'domestic'},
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
        videoPaths: [
          'assets/videos/explorer/weather_watcher/climate_intro.mp4',
          'assets/videos/explorer/weather_watcher/climate_teaching.mp4',
          'assets/videos/explorer/weather_watcher/climate_questioning.mp4',
        ],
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
        videoPaths: ['assets/videos/rain_scene.mp4'],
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
        videoPaths: [
          'assets/videos/explorer/water_explorer/floating_intro.mp4',
          'assets/videos/explorer/water_explorer/floating_predection.mp4',
          'assets/videos/explorer/water_explorer/floating_test.mp4',
        ],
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
        videoPaths: ['assets/videos/day_night.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': 'හිරු පායලා තියෙන්නේ...',
              'options': [
                {'label': 'දවල්ට', 'emoji': '☀️', 'correct': true},
                {'label': 'රෑට', 'emoji': '🌙', 'correct': false},
              ],
            },
            {
              'question': 'අපි නිදාගන්නේ...',
              'options': [
                {'label': 'රෑට', 'emoji': '🌙', 'correct': true},
                {'label': 'දවල්ට', 'emoji': '☀️', 'correct': false},
              ],
            },
          ],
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
        videoPaths: [
          'assets/videos/explorer/shadow_light/shado_intro.mp4',
          'assets/videos/explorer/shadow_light/shado_get_hands.mp4',
          'assets/videos/explorer/shadow_light/making_rabbit.mp4',
        ],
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
        videoPaths: [
          'assets/videos/explorer/natural_or_made/makes_intro.mp4',
          'assets/videos/explorer/natural_or_made/tree.mp4',
          'assets/videos/explorer/natural_or_made/river.mp4',
          'assets/videos/explorer/natural_or_made/house.mp4',
          'assets/videos/explorer/natural_or_made/car.mp4',
          'assets/videos/explorer/natural_or_made/makes_sorting.mp4',
        ],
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
        videoPaths: [
          'assets/videos/explorer/community_helpers/helpers_intro.mp4',
          'assets/videos/explorer/community_helpers/doctor.mp4',
          'assets/videos/explorer/community_helpers/teacher.mp4',
          'assets/videos/explorer/community_helpers/farmer.mp4',
          'assets/videos/explorer/community_helpers/bus_driver.mp4',
          'assets/videos/explorer/community_helpers/helpers_question.mp4',
        ],
        data: {
          'videoQuestions': [
            {
              'question': 'වෛද්‍යවරයා වැඩ කරන්නේ...',
              'options': [
                {'label': 'රෝහලේ', 'emoji': '🏥', 'correct': true},
                {'label': 'කුඹුරේ', 'emoji': '🌾', 'correct': false},
              ],
            },
            {
              'question': 'අසනීප වුණාම අපි යන්නේ...',
              'options': [
                {'label': 'වෛද්‍යවරයා ළඟට', 'emoji': '👩‍⚕️', 'correct': true},
                {'label': 'බස් නැවතුමට', 'emoji': '🚌', 'correct': false},
              ],
            },
          ],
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
        videoPaths: [
          'assets/videos/explorer/mosquito_detective/mosquito_intro.mp4',
          'assets/videos/explorer/mosquito_detective/mosquito_teach.mp4',
          'assets/videos/explorer/mosquito_detective/mosquito_misson.mp4',
        ],
        data: {
          'videoQuestions': [
            {
              'question': 'මදුරුවන් බෝ වෙන්නේ...',
              'options': [
                {'label': 'නැවතුණු වතුරේ', 'emoji': '🪣', 'correct': true},
                {'label': 'වියළි පස්වල', 'emoji': '🟫', 'correct': false},
              ],
            },
            {
              'question': 'මදුරුවන්ගෙන් බේරෙන්න අපි...',
              'options': [
                {'label': 'වතුර ඉවත් කරමු', 'emoji': '🚮', 'correct': true},
                {'label': 'වතුර තියාගමු', 'emoji': '🪣', 'correct': false},
              ],
            },
          ],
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
      ExplorerActivity(
        id: 'clean_habits',
        title: 'පිරිසිදු පුරුදු',
        description: 'වීඩියෝව බලලා, ජර්ම් පැතිරෙන පුරුදු තෝරමු.',
        type: ExplorerActivityType.ecoMission,
        prompt: 'හොඳ පිරිසිදුකම් පුරුදු මොනවාද? නරක පුරුදු මොනවාද?',
        learningArea: 'Environmental Exploration',
        subArea: 'Community Awareness and Eco-Friendly Practices',
        evidenceTypes: ['eco_action', 'parent_confirmation', 'observation'],
        requiresAdult: true,
        videoPaths: ['assets/videos/cleaning_scene.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': 'කෑමට කලින් අත් සෝදන එක...',
              'options': [
                {'label': 'හොඳ පුරුද්දක්', 'emoji': '🧼', 'correct': true},
                {'label': 'වැදගත් නෑ', 'emoji': '🚫', 'correct': false},
              ],
            },
            {
              'question': 'කුණු එහෙට මෙහෙට දැමීම...',
              'options': [
                {'label': 'නරක පුරුද්දක්', 'emoji': '🚮', 'correct': true},
                {'label': 'හොඳයි', 'emoji': '👍', 'correct': false},
              ],
            },
          ],
          'mission': 'ජර්ම් පැතිරෙන නරක පුරුදු තෝරන්න.',
          'choices': [
            {'label': 'අත් සෝදීම', 'emoji': '🧼', 'safe': true},
            {'label': 'අත් නොසෝදා කෑම', 'emoji': '🍽️', 'safe': false},
            {'label': 'කුණු බක්කියට දැමීම', 'emoji': '🗑️', 'safe': true},
            {'label': 'කුණු එහෙට මෙහෙට දැමීම', 'emoji': '🚮', 'safe': false},
          ],
          'promise': 'මම සෑම විටම අත් සෝදා පිරිසිදුව ඉන්නම්.',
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
        videoPaths: [
          'assets/videos/explorer/build_bridge/bridge_intro.mp4',
          'assets/videos/explorer/build_bridge/bridge_ingredients.mp4',
          'assets/videos/explorer/build_bridge/bridge_blocks.mp4',
          'assets/videos/explorer/build_bridge/bridge_sticks.mp4',
        ],
        data: {
          'videoQuestions': [
            {
              'question': 'පාලමක් ශක්තිමත් වෙන්නේ...',
              'options': [
                {'label': 'හොඳට හදුවොත්', 'emoji': '🛠️', 'correct': true},
                {'label': 'ඉක්මනින් හැදුවොත්', 'emoji': '⏱️', 'correct': false},
              ],
            },
            {
              'question': 'පාලම වැටුණොත් අපි...',
              'options': [
                {'label': 'නැවත හදමු', 'emoji': '🔁', 'correct': true},
                {'label': 'නවත්වමු', 'emoji': '🚫', 'correct': false},
              ],
            },
          ],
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

/// Total stars earned across all Little Explorer zones — one star per
/// completed activity. Shown in the stars badge on Little Explorer screens.
int get totalExplorerStars => littleExplorerZones.fold<int>(
      0,
      (sum, zone) =>
          sum +
          zone.activities.where((activity) => activity.isCompleted).length,
    );
