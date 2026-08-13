import '../../../core/localization/localized_text.dart';
import '../models/explorer_activity.dart';
import '../models/explorer_zone.dart';

// Shorthand for concise data definitions.
LocalizedText _t(String si, {String? ta, String? en}) =>
    LocalizedText(si, ta: ta, en: en);

final List<ExplorerZone> littleExplorerZones = [
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. Nature Detective
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'nature_detective',
    title: _t('ස්වභාවික ගවේෂකයා',
        ta: 'இயற்கை துப்பறிவாளர்', en: 'Nature Detective'),
    englishTitle: 'Nature Detective',
    icon: '🍃',
    color: 0xFF2E7D32,
    description: _t(
      'පැළ, සතුන්, කොළ සහ වටපිටාව නිරීක්ෂණය කරමු.',
      ta: 'செடிகள், விலங்குகள், இலைகள் மற்றும் சுற்றுப்புறத்தை கவனிப்போம்.',
      en: 'Let\'s observe plants, animals, leaves and our surroundings.',
    ),
    activities: [
      // ── 1.1 Leaf / Living sort ──────────────────────────────────────────
      ExplorerActivity(
        id: 'leaf_living_sort',
        title: _t('අපිම හදපු දේවල් හඳුනාගමු',
            ta: 'நாமே செய்தவற்றை அறிவோம்',
            en: 'Natural vs Man-made'),
        description: _t(
          'වටපිටාවේ දේවල් පොළොවෙන් ලැබෙනවාද අපි හදනවාද බලමු.',
          ta: 'சுற்றுப்புறத்தில் உள்ளவை இயற்கையானவையா நாம் செய்தவையா பார்ப்போம்.',
          en: 'Let\'s see if things around us come from nature or are made by us.',
        ),
        type: ExplorerActivityType.sorting,
        prompt: _t(
          'මේ දේ පොළොවෙන් ලැබෙන දෙයක්ද? අපිම හදපු දෙයක්ද? බලලා දමමු.',
          ta: 'இது இயற்கையிலிருந்து கிடைப்பதா? நாம் செய்ததா? பார்த்து வைப்போம்.',
          en: 'Is this from nature or made by us? Let\'s sort them!',
        ),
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
              'question': _t('කොළය කොහෙන් ලැබෙයිද?',
                  ta: 'இலை எங்கிருந்து கிடைக்கும்?',
                  en: 'Where does a leaf come from?'),
              'options': [
                {
                  'label': _t('පොළොවෙන්', ta: 'இயற்கையிலிருந்து', en: 'From nature'),
                  'emoji': '🌱',
                  'correct': true,
                },
                {
                  'label': _t('අපි හදනවා', ta: 'நாம் செய்கிறோம்', en: 'We make it'),
                  'emoji': '🧱',
                  'correct': false,
                },
              ],
            },
            {
              'question': _t('පුටුව කොහොම ලැබෙයිද?',
                  ta: 'நாற்காலி எப்படி கிடைக்கும்?',
                  en: 'How do we get a chair?'),
              'options': [
                {
                  'label': _t('අපි හදනවා', ta: 'நாம் செய்கிறோம்', en: 'We make it'),
                  'emoji': '🪑',
                  'correct': true,
                },
                {
                  'label': _t('පොළොවෙන්', ta: 'இயற்கையிலிருந்து', en: 'From nature'),
                  'emoji': '🌿',
                  'correct': false,
                },
              ],
            },
          ],
          'instruction': _t('දේවල් හරි කූඩයට ඇදලා දමන්න.',
              ta: 'பொருட்களை சரியான கூடையில் இழுத்து போடுங்கள்.',
              en: 'Drag things into the right basket.'),
          'categories': [
            {
              'id': 'natural',
              'name': _t('පොළොවෙන් ලැබෙන දේවල්',
                  ta: 'இயற்கையிலிருந்து கிடைப்பவை',
                  en: 'From nature'),
              'icon': '🌿',
            },
            {
              'id': 'made',
              'name': _t('අපිම හදපු දේවල්',
                  ta: 'நாமே செய்தவை', en: 'Man-made'),
              'icon': '🧱',
            },
          ],
          'items': [
            {'name': _t('ගස', ta: 'மரம்', en: 'Tree'), 'emoji': '🌳', 'category': 'natural'},
            {'name': _t('මල්', ta: 'பூக்கள்', en: 'Flowers'), 'emoji': '🌸', 'category': 'natural'},
            {'name': _t('ගල්', ta: 'கற்கள்', en: 'Rocks'), 'emoji': '🪨', 'category': 'natural'},
            {'name': _t('වතුර', ta: 'தண்ணீர்', en: 'Water'), 'emoji': '💧', 'category': 'natural'},
            {'name': _t('පුටුව', ta: 'நாற்காலி', en: 'Chair'), 'emoji': '🪑', 'category': 'made'},
            {'name': _t('බස් රථය', ta: 'பேருந்து', en: 'Bus'), 'emoji': '🚌', 'category': 'made'},
          ],
        },
      ),

      // ── 1.2 Plant needs ─────────────────────────────────────────────────
      ExplorerActivity(
        id: 'plant_needs',
        title: _t('පැළයට ඕනෑ මොනවාද?',
            ta: 'செடிக்கு என்ன தேவை?', en: 'What does a plant need?'),
        description: _t('පැළ වර්ධනයට අවශ්‍ය දේ තෝරමු.',
            ta: 'செடி வளர்ச்சிக்கு தேவையானவற்றைத் தேர்வோம்.',
            en: 'Let\'s pick what a plant needs to grow.'),
        type: ExplorerActivityType.sorting,
        prompt: _t(
          'පැළයට වතුර, හිරු එළිය සහ පස් ඕනේ. හරි දේ තෝරමු.',
          ta: 'செடிக்கு தண்ணீர், சூரிய ஒளி, மண் தேவை. சரியானவற்றைத் தேர்வோம்.',
          en: 'Plants need water, sunlight and soil. Let\'s pick the right ones.',
        ),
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
              'question': _t('පැළයට ජීවිතය දෙන්නේ...',
                  ta: 'செடிக்கு உயிர் கொடுப்பது...',
                  en: 'What gives life to a plant...'),
              'options': [
                {'label': _t('වතුර', ta: 'தண்ணீர்', en: 'Water'), 'emoji': '💧', 'correct': true},
                {'label': _t('ගිනි', ta: 'நெருப்பு', en: 'Fire'), 'emoji': '🔥', 'correct': false},
              ],
            },
            {
              'question': _t('හිරු පැළයට...',
                  ta: 'சூரியன் செடிக்கு...',
                  en: 'Sunlight for a plant is...'),
              'options': [
                {'label': _t('හොඳයි', ta: 'நல்லது', en: 'Good'), 'emoji': '☀️', 'correct': true},
                {'label': _t('ඕනෑ නෑ', ta: 'தேவையில்லை', en: 'Not needed'), 'emoji': '🚫', 'correct': false},
              ],
            },
          ],
          'instruction': _t('පැළයට උදව් කරන දේවල් කොළ පැත්තට දමන්න.',
              ta: 'செடிக்கு உதவுபவற்றை பச்சை பக்கம் போடுங்கள்.',
              en: 'Put things that help a plant on the green side.'),
          'categories': [
            {
              'id': 'needs',
              'name': _t('පැළයට උදව් කරයි',
                  ta: 'செடிக்கு உதவும்', en: 'Helps the plant'),
              'icon': '🌿',
            },
            {
              'id': 'not_needs',
              'name': _t('ඕනෑ නැහැ', ta: 'தேவையில்லை', en: 'Not needed'),
              'icon': '🚫',
            },
          ],
          'items': [
            {'name': _t('වතුර', ta: 'தண்ணீர்', en: 'Water'), 'emoji': '💧', 'category': 'needs'},
            {'name': _t('හිරු එළිය', ta: 'சூரிய ஒளி', en: 'Sunlight'), 'emoji': '☀️', 'category': 'needs'},
            {'name': _t('පස්', ta: 'மண்', en: 'Soil'), 'emoji': '🟫', 'category': 'needs'},
            {'name': _t('ප්ලාස්ටික්', ta: 'பிளாஸ்டிக்', en: 'Plastic'), 'emoji': '🥤', 'category': 'not_needs'},
            {'name': _t('දුම්', ta: 'புகை', en: 'Smoke'), 'emoji': '💨', 'category': 'not_needs'},
          ],
        },
      ),

      // ── 1.3 Wild or domestic ────────────────────────────────────────────
      ExplorerActivity(
        id: 'wild_or_domestic',
        title: _t('කැලෑ සතෙක්ද? සුරතල් සතෙක්ද?',
            ta: 'காட்டு விலங்கா? வீட்டு விலங்கா?',
            en: 'Wild or domestic animal?'),
        description: _t(
          'වීඩියෝවේ දකින සතුන් කැලෑ සතුන්ද සුරතල් සතුන්ද කියා වර්ග කරමු.',
          ta: 'வீடியோவில் காணும் விலங்குகளை காட்டு அல்லது வீட்டு விலங்கு என வகைப்படுத்துவோம்.',
          en: 'Let\'s sort the animals we see in the video as wild or domestic.',
        ),
        type: ExplorerActivityType.sorting,
        prompt: _t('සතුන් බලමු. ඒවා කැලෑ සතුන්ද? සුරතල් සතුන්ද?',
            ta: 'விலங்குகளைப் பார்ப்போம். அவை காட்டு விலங்குகளா? வீட்டு விலங்குகளா?',
            en: 'Let\'s look at the animals. Are they wild or domestic?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['observation', 'classification'],
        requiresAdult: false,
        videoPaths: ['assets/videos/animal_scene.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': _t('වීඩියෝවේ සතුන් ඉන්නේ...',
                  ta: 'வீடியோவில் விலங்குகள் இருப்பது...',
                  en: 'The animals in the video live in...'),
              'options': [
                {
                  'label': _t('ස්වභාවික පරිසරයේ',
                      ta: 'இயற்கையான சூழலில்', en: 'In the wild'),
                  'emoji': '🌳', 'correct': true,
                },
                {
                  'label': _t('කඩයක', ta: 'கடையில்', en: 'In a shop'),
                  'emoji': '🏪', 'correct': false,
                },
              ],
            },
            {
              'question': _t('සිංහයා වාසය කරන්නේ...',
                  ta: 'சிங்கம் வாழ்வது...',
                  en: 'The lion lives in...'),
              'options': [
                {
                  'label': _t('වනාන්තරයේ', ta: 'காட்டில்', en: 'The forest'),
                  'emoji': '🌲', 'correct': true,
                },
                {
                  'label': _t('ගෙදර', ta: 'வீட்டில்', en: 'At home'),
                  'emoji': '🏠', 'correct': false,
                },
              ],
            },
          ],
          'instruction': _t('සතුන් නිවැරදි පැත්තට ඇද දමන්න.',
              ta: 'விலங்குகளை சரியான பக்கம் இழுத்து போடுங்கள்.',
              en: 'Drag the animals to the correct side.'),
          'categories': [
            {
              'id': 'wild',
              'name': _t('කැලෑ සතුන්', ta: 'காட்டு விலங்குகள்', en: 'Wild animals'),
              'icon': '🦁',
            },
            {
              'id': 'domestic',
              'name': _t('සුරතල් සතුන්', ta: 'வீட்டு விலங்குகள்', en: 'Domestic animals'),
              'icon': '🐕',
            },
          ],
          'items': [
            {'name': _t('සිංහයා', ta: 'சிங்கம்', en: 'Lion'), 'emoji': '🦁', 'category': 'wild'},
            {'name': _t('වඳුරා', ta: 'குரங்கு', en: 'Monkey'), 'emoji': '🐒', 'category': 'wild'},
            {'name': _t('අලියා', ta: 'யானை', en: 'Elephant'), 'emoji': '🐘', 'category': 'wild'},
            {'name': _t('බල්ලා', ta: 'நாய்', en: 'Dog'), 'emoji': '🐕', 'category': 'domestic'},
            {'name': _t('පූසා', ta: 'பூனை', en: 'Cat'), 'emoji': '🐈', 'category': 'domestic'},
            {'name': _t('කුකුළා', ta: 'சேவல்', en: 'Rooster'), 'emoji': '🐓', 'category': 'domestic'},
          ],
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 1.5 Animal Body Parts — සතුන් හඳුනා ගැනීමු
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'animal_body_parts',
    title: _t('සතුන් හඳුනා ගැනීමු',
        ta: 'விலங்குகளை அறிவோம்', en: 'Learn About Animals'),
    englishTitle: 'Learn About Animals',
    icon: '🐝',
    color: 0xFFF9A825,
    description: _t(
      'සතුන්ගේ ශරීර කොටස් හඳුනාගෙන ඒවා ගැන ඉගෙන ගනිමු.',
      ta: 'விலங்குகளின் உடல் பாகங்களை அறிந்து அவற்றைப் பற்றி கற்போம்.',
      en: 'Let\'s learn about animal body parts and what they do.',
    ),
    activities: [
      ExplorerActivity(
        id: 'bee_body_parts',
        title: _t('මී මැස්සා',
            ta: 'தேனீ', en: 'Bee'),
        description: _t(
          'මී මැස්සාගේ ශරීර කොටස් ගැන ඉගෙන ගනිමු.',
          ta: 'தேனீயின் உடல் பாகங்களைப் பற்றி கற்போம்.',
          en: 'Let\'s learn about the bee\'s body parts.',
        ),
        type: ExplorerActivityType.animalExploration,
        prompt: _t(
          'මී මැස්සාගේ ශරීර කොටස් මත ඔබන්න.',
          ta: 'தேனீயின் உடல் பாகங்களை தொடுங்கள்.',
          en: 'Tap on the bee\'s body parts.',
        ),
        learningArea: 'Environmental Exploration',
        subArea: 'Animal Body Parts',
        evidenceTypes: ['observation'],
        requiresAdult: false,
        videoPaths: [],
        data: {
          'animalId': 'bee',
          'videoPath': 'assets/images/hurt-animals/bee-gif.mp4',
          'introAudioPath': 'assets/images/hurt-animals/bee.mp3',
          'hotspots': [
            {
              'id': 'wings',
              'label': _t('පියාපත්', ta: 'இறக்கைகள்', en: 'Wings'),
              'x': 0.62,
              'y': 0.15,
              'audioPath': 'assets/images/hurt-animals/wings.mp3',
            },
            {
              'id': 'antenna',
              'label': _t('ඇන්ටෙනා', ta: 'உணர்கொம்பு', en: 'Antenna'),
              'x': 0.42,
              'y': 0.08,
              'audioPath': 'assets/images/hurt-animals/antena-help.mp3',
            },
            {
              'id': 'stinger',
              'label': _t('කටුව', ta: 'கொடுக்கு', en: 'Stinger'),
              'x': 0.73,
              'y': 0.53,
              'audioPaths': [
                'assets/images/hurt-animals/kaduwa.mp3',
                'assets/images/hurt-animals/warn.mp3',
              ],
            },
          ],
        },
      ),
      ExplorerActivity(
        id: 'rat_body_parts',
        title: _t('මී යා',
            ta: 'எலி', en: 'Rat'),
        description: _t(
          'මී යාගේ ශරීර කොටස් ගැන ඉගෙන ගනිමු.',
          ta: 'எலியின் உடல் பாகங்களைப் பற்றி கற்போம்.',
          en: 'Let\'s learn about the rat\'s body parts.',
        ),
        type: ExplorerActivityType.animalExploration,
        prompt: _t(
          'මී යාගේ ශරීර කොටස් මත ඔබන්න.',
          ta: 'எலியின் உடல் பாகங்களை தொடுங்கள்.',
          en: 'Tap on the rat\'s body parts.',
        ),
        learningArea: 'Environmental Exploration',
        subArea: 'Animal Body Parts',
        evidenceTypes: ['observation'],
        requiresAdult: false,
        videoPaths: [],
        data: {
          'animalId': 'rat',
          'videoPath': 'assets/images/hurt-animals/rat-gif.mp4',
          'introAudioPath': 'assets/images/hurt-animals/rat.mp3',
          'introAudioPathTa': 'assets/images/hurt-animals/tamil/rat.mp4',
          'introAudioPathEn': 'assets/images/hurt-animals/english/rat.mp4',
          'hotspots': [
            {
              'id': 'nose',
              'label': _t('නාසය', ta: 'மூக்கு', en: 'Nose'),
              'x': 0.50,
              'y': 0.48,
              'audioPath': 'assets/images/hurt-animals/rat-nose.mp3',
              'audioPathTa': 'assets/images/hurt-animals/tamil/rat-nose.mp4',
              'audioPathEn': 'assets/images/hurt-animals/english/rat-nose.mp4',
              'trimEndMs': 500,
            },
            {
              'id': 'waligaya',
              'label': _t('වලිගය', ta: 'வால்', en: 'Tail'),
              'x': 0.18,
              'y': 0.72,
              'audioPath': 'assets/images/hurt-animals/rat-waligaya.mp3',
              'audioPathTa': 'assets/images/hurt-animals/tamil/rat-waligaya.mp4',
              'audioPathEn': 'assets/images/hurt-animals/english/rat-waligaya.mp4',
            },
            {
              'id': 'leg',
              'label': _t('පාද', ta: 'கால்', en: 'Leg'),
              'x': 0.60,
              'y': 0.82,
              'audioPath': 'assets/images/hurt-animals/rat-legs.mp3',
              'audioPathTa': 'assets/images/hurt-animals/tamil/rat-legs.mp4',
              'audioPathEn': 'assets/images/hurt-animals/english/rat-legs.mp4',
            },
            {
              'id': 'ear',
              'label': _t('කන', ta: 'காது', en: 'Ear'),
              'x': 0.62,
              'y': 0.18,
              'audioPath': 'assets/images/hurt-animals/rat-ear.mp3',
              'audioPathTa': 'assets/images/hurt-animals/tamil/rat-ear.mp4',
              'audioPathEn': 'assets/images/hurt-animals/english/rat-ear.mp4',
            },
          ],
          'completionAudioPath': 'assets/images/hurt-animals/rat-warn.mp3',
          'completionAudioPathTa': 'assets/images/hurt-animals/tamil/rat-warn.mp4',
          'completionAudioPathEn': 'assets/images/hurt-animals/english/rat-warn.mp4',
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. Weather Watcher
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'weather_watcher',
    title: _t('අද කාලගුණය',
        ta: 'இன்றைய வானிலை', en: 'Weather Watcher'),
    englishTitle: 'Weather Watcher',
    icon: '🌦️',
    color: 0xFF0277BD,
    description: _t(
      'අහස බලලා වැසි, හිරු, වලාකුළු සහ සුළඟ හඳුනා ගනිමු.',
      ta: 'வானத்தைப் பார்த்து மழை, சூரியன், மேகம், காற்று ஆகியவற்றை அறிவோம்.',
      en: 'Let\'s look at the sky and learn about rain, sun, clouds and wind.',
    ),
    activities: [
      // ── 2.1 Today's weather ─────────────────────────────────────────────
      ExplorerActivity(
        id: 'today_weather',
        title: _t('අද අහස කොහොමද?',
            ta: 'இன்று வானம் எப்படி?', en: 'How is the sky today?'),
        description: _t(
          'අද කාලගුණ ස්ටිකරය තෝරා කුඩා විස්තරයක් කියමු.',
          ta: 'இன்றைய வானிலை ஸ்டிக்கரைத் தேர்ந்து சிறு விவரம் சொல்வோம்.',
          en: 'Pick today\'s weather sticker and describe it.',
        ),
        type: ExplorerActivityType.observationJournal,
        prompt: _t(
          'අපි ජනේලයෙන් හෝ මිදුලෙන් අහස බලමු. අද අහස කොහොමද?',
          ta: 'ஜன்னல் அல்லது முற்றத்திலிருந்து வானத்தைப் பார்ப்போம். இன்று வானம் எப்படி?',
          en: 'Let\'s look at the sky from the window or yard. How is it today?',
        ),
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
          'question': _t('අද කාලගුණය තෝරන්න.',
              ta: 'இன்றைய வானிலையைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick today\'s weather.'),
          'options': [
            {'label': _t('හිරුයි', ta: 'வெயில்', en: 'Sunny'), 'emoji': '☀️'},
            {'label': _t('වලාකුළුයි', ta: 'மேகமூட்டம்', en: 'Cloudy'), 'emoji': '☁️'},
            {'label': _t('වැස්සයි', ta: 'மழை', en: 'Rainy'), 'emoji': '🌧️'},
            {'label': _t('සුළඟයි', ta: 'காற்று', en: 'Windy'), 'emoji': '🍃'},
          ],
          'reflection': _t('මම අද අහස නිරීක්ෂණය කළා.',
              ta: 'இன்று நான் வானத்தைக் கவனித்தேன்.',
              en: 'I observed the sky today.'),
        },
      ),

      // ── 2.2 Rainy day effects ───────────────────────────────────────────
      ExplorerActivity(
        id: 'rainy_day_effects',
        title: _t('වැසි දවසේ වෙන දේ',
            ta: 'மழை நாளில் நடப்பவை', en: 'What happens on a rainy day'),
        description: _t('වැසි වැටෙන විට සිදුවන දේ තෝරමු.',
            ta: 'மழை பெய்யும்போது நடப்பவற்றைத் தேர்வோம்.',
            en: 'Let\'s pick what happens when it rains.'),
        type: ExplorerActivityType.sorting,
        prompt: _t('වැස්ස වැටුණාම පරිසරයේ වෙනස්කම් මොනවාද?',
            ta: 'மழை பெய்தால் சுற்றுப்புறத்தில் என்ன மாற்றங்கள்?',
            en: 'What changes in the environment when it rains?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['observation', 'cause_effect'],
        requiresAdult: false,
        videoPaths: ['assets/videos/rain_scene.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': _t('වැස්සෙන් පිටිය...',
                  ta: 'மழையால் முற்றம்...', en: 'The yard gets...'),
              'options': [
                {'label': _t('තෙත් වෙයි', ta: 'நனையும்', en: 'Wet'), 'emoji': '💦', 'correct': true},
                {'label': _t('වියළෙයි', ta: 'உலரும்', en: 'Dry'), 'emoji': '🏖️', 'correct': false},
              ],
            },
            {
              'question': _t('වැස්ස පැළට...',
                  ta: 'மழை செடிக்கு...', en: 'Rain for a plant is...'),
              'options': [
                {'label': _t('හොඳයි', ta: 'நல்லது', en: 'Good'), 'emoji': '🌱', 'correct': true},
                {'label': _t('ඕනෑ නෑ', ta: 'தேவையில்லை', en: 'Not needed'), 'emoji': '🚫', 'correct': false},
              ],
            },
          ],
          'instruction': _t('වැස්සට සම්බන්ධ දේ වැසි පැත්තට දමන්න.',
              ta: 'மழையுடன் தொடர்புடையவற்றை மழைப் பக்கம் போடுங்கள்.',
              en: 'Put rain-related things on the rain side.'),
          'categories': [
            {
              'id': 'rain',
              'name': _t('වැස්සෙන් වෙන දේ',
                  ta: 'மழையால் நடப்பவை', en: 'Happens in rain'),
              'icon': '🌧️',
            },
            {
              'id': 'other',
              'name': _t('වෙනත් දේ', ta: 'பிற விஷயங்கள்', en: 'Other things'),
              'icon': '⭐',
            },
          ],
          'items': [
            {'name': _t('කුඩු වැව්', ta: 'குட்டை', en: 'Puddles'), 'emoji': '💦', 'category': 'rain'},
            {'name': _t('තෙත් ඇඳුම්', ta: 'நனைந்த உடை', en: 'Wet clothes'), 'emoji': '👕', 'category': 'rain'},
            {'name': _t('පැළට වතුර', ta: 'செடிக்கு தண்ணீர்', en: 'Water for plants'), 'emoji': '🌱', 'category': 'rain'},
            {'name': _t('වියළි වැලි', ta: 'உலர்ந்த மணல்', en: 'Dry sand'), 'emoji': '🏖️', 'category': 'other'},
          ],
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. Plant Growth Lab
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'plant_lab',
    title: _t('පැළ පරීක්ෂණාගාරය',
        ta: 'தாவர வளர்ச்சி ஆய்வகம்', en: 'Plant Growth Lab'),
    englishTitle: 'Plant Growth Lab',
    icon: '🌱',
    color: 0xFF558B2F,
    description: _t('බීජයක් සිටුවලා වෙනස්කම් නිරීක්ෂණය කරමු.',
        ta: 'ஒரு விதையை நட்டு மாற்றங்களைக் கவனிப்போம்.',
        en: 'Let\'s plant a seed and observe the changes.'),
    activities: [
      ExplorerActivity(
        id: 'seed_diary',
        title: _t('මගේ බීජ දිනපොත',
            ta: 'என் விதை நாட்குறிப்பு', en: 'My Seed Diary'),
        description: _t(
          'බීජයක් වැඩෙයිද කියලා අනුමාන කර නිරීක්ෂණ සටහන් කරමු.',
          ta: 'விதை வளருமா என்று ஊகித்து அவதானிப்புகளைப் பதிவோம்.',
          en: 'Let\'s predict if the seed will grow and record our observations.',
        ),
        type: ExplorerActivityType.observationJournal,
        prompt: _t('බීජයට වතුර දුන්නොත් මොකද වෙයි කියලා හිතනවාද?',
            ta: 'விதைக்கு தண்ணீர் ஊற்றினால் என்ன நடக்கும் என்று நினைக்கிறீர்களா?',
            en: 'What do you think will happen if we give water to the seed?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['prediction', 'photo_diary', 'leaf_count', 'parent_note'],
        requiresAdult: true,
        data: {
          'question': _t('අද පැළයේ වෙනස කුමක්ද?',
              ta: 'இன்று செடியில் என்ன மாற்றம்?',
              en: 'What changed in the plant today?'),
          'options': [
            {'label': _t('උස වුණා', ta: 'உயரமானது', en: 'Grew taller'), 'emoji': '📏'},
            {'label': _t('කොළ වැඩි වුණා', ta: 'இலைகள் அதிகமாயின', en: 'More leaves'), 'emoji': '🍃'},
            {'label': _t('වෙනසක් නැහැ', ta: 'மாற்றம் இல்லை', en: 'No change'), 'emoji': '⭕'},
          ],
          'reflection': _t('මගේ පැළය ගැන මම නැවත බලනවා.',
              ta: 'என் செடியை மீண்டும் பார்ப்பேன்.',
              en: 'I will check my plant again.'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. Water Explorer
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'water_explorer',
    title: _t('වතුර ගවේෂකයා',
        ta: 'நீர் ஆய்வாளர்', en: 'Water Explorer'),
    englishTitle: 'Water Explorer',
    icon: '💧',
    color: 0xFF00838F,
    description: _t(
      'පාවෙන දේ, ගිලෙන දේ සහ වතුරේ වෙනස්කම් පරීක්ෂා කරමු.',
      ta: 'மிதப்பவை, மூழ்குபவை மற்றும் நீரின் மாற்றங்களை ஆராய்வோம்.',
      en: 'Let\'s test what floats, what sinks and how water changes.',
    ),
    activities: [
      ExplorerActivity(
        id: 'float_or_sink',
        title: _t('පාවෙයිද? ගිලෙයිද?',
            ta: 'மிதக்குமா? மூழ்குமா?', en: 'Float or sink?'),
        description: _t(
          'කොළ, ගල්, කඩදාසි බෝට්ටුව වතුරේ පරීක්ෂා කරමු.',
          ta: 'இலை, கற்கள், காகித படகு ஆகியவற்றை நீரில் பரிசோதிப்போம்.',
          en: 'Let\'s test a leaf, rocks and a paper boat in water.',
        ),
        type: ExplorerActivityType.predictionExperiment,
        prompt: _t(
          'මේ දේ වතුරේ පාවෙයිද? ගිලෙයිද? මුලින්ම හිතමු, පසුව පරීක්ෂා කරමු.',
          ta: 'இது நீரில் மிதக்குமா? மூழ்குமா? முதலில் யோசிப்போம், பிறகு பரிசோதிப்போம்.',
          en: 'Will this float or sink? Let\'s predict first, then test!',
        ),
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
              'question': _t('කඩදාසි බෝට්ටුව වතුරේ...',
                  ta: 'காகித படகு நீரில்...',
                  en: 'The paper boat in water...'),
              'options': [
                {'label': _t('පාවෙයි', ta: 'மிதக்கும்', en: 'Floats'), 'emoji': '🛟', 'correct': true},
                {'label': _t('ගිලෙයි', ta: 'மூழ்கும்', en: 'Sinks'), 'emoji': '⬇️', 'correct': false},
              ],
            },
            {
              'question': _t('ගල් වතුරේ දැම්මොත්...',
                  ta: 'கற்களை நீரில் போட்டால்...',
                  en: 'If we put rocks in water...'),
              'options': [
                {'label': _t('ගිලෙයි', ta: 'மூழ்கும்', en: 'Sinks'), 'emoji': '⬇️', 'correct': true},
                {'label': _t('පාවෙයි', ta: 'மிதக்கும்', en: 'Floats'), 'emoji': '🛟', 'correct': false},
              ],
            },
          ],
          'objects': [
            {'name': _t('කොළය', ta: 'இலை', en: 'Leaf'), 'emoji': '🍃', 'result': 'float'},
            {'name': _t('ගල්', ta: 'கற்கள்', en: 'Rocks'), 'emoji': '🪨', 'result': 'sink'},
            {'name': _t('කඩදාසි බෝට්ටුව', ta: 'காகித படகு', en: 'Paper boat'), 'emoji': '⛵', 'result': 'float'},
            {'name': _t('කාසිය', ta: 'நாணயம்', en: 'Coin'), 'emoji': '🪙', 'result': 'sink'},
          ],
          'predictionQuestion': _t('මෙය පාවෙයිද? ගිලෙයිද?',
              ta: 'இது மிதக்குமா? மூழ்குமா?',
              en: 'Will this float or sink?'),
          'resultQuestion': _t('පරීක්ෂා කළාම මොකද වුණේ?',
              ta: 'பரிசோதித்தபோது என்ன நடந்தது?',
              en: 'What happened when we tested?'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. Shadow and Light Lab
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'shadow_light',
    title: _t('ආලෝකය සහ සෙවන',
        ta: 'ஒளியும் நிழலும்', en: 'Shadow and Light Lab'),
    englishTitle: 'Shadow and Light Lab',
    icon: '🔦',
    color: 0xFFF9A825,
    description: _t(
      'හිරු, සඳ, තරු, ආලෝකය සහ සෙවන ගැන බලමු.',
      ta: 'சூரியன், நிலா, நட்சத்திரங்கள், ஒளி மற்றும் நிழல் பற்றி பார்ப்போம்.',
      en: 'Let\'s learn about the sun, moon, stars, light and shadows.',
    ),
    activities: [
      // ── 5.1 Day or Night ────────────────────────────────────────────────
      ExplorerActivity(
        id: 'day_night_sort',
        title: _t('දවල්ද? රෑද?',
            ta: 'பகலா? இரவா?', en: 'Day or night?'),
        description: _t('දවල් සහ රෑ සිදුවන දේ වර්ග කරමු.',
            ta: 'பகல் மற்றும் இரவு நடப்பவற்றை வகைப்படுத்துவோம்.',
            en: 'Let\'s sort things that happen during day and night.'),
        type: ExplorerActivityType.sorting,
        prompt: _t('හිරු දවල්ට. සඳ සහ තරු රෑට. අපි හරි තැනට දමමු.',
            ta: 'சூரியன் பகலில். நிலாவும் நட்சத்திரங்களும் இரவில். சரியான இடத்தில் வைப்போம்.',
            en: 'Sun during the day. Moon and stars at night. Let\'s sort them right!'),
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['classification', 'observation'],
        requiresAdult: false,
        videoPaths: ['assets/videos/day_night.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': _t('හිරු පායලා තියෙන්නේ...',
                  ta: 'சூரியன் உதிப்பது...', en: 'The sun shines during...'),
              'options': [
                {'label': _t('දවල්ට', ta: 'பகலில்', en: 'Daytime'), 'emoji': '☀️', 'correct': true},
                {'label': _t('රෑට', ta: 'இரவில்', en: 'Night'), 'emoji': '🌙', 'correct': false},
              ],
            },
            {
              'question': _t('අපි නිදාගන්නේ...',
                  ta: 'நாம் தூங்குவது...', en: 'We sleep during...'),
              'options': [
                {'label': _t('රෑට', ta: 'இரவில்', en: 'Night'), 'emoji': '🌙', 'correct': true},
                {'label': _t('දවල්ට', ta: 'பகலில்', en: 'Daytime'), 'emoji': '☀️', 'correct': false},
              ],
            },
          ],
          'instruction': _t('දේවල් දවල්/රෑ පැත්තට ඇද දමන්න.',
              ta: 'பொருட்களை பகல்/இரவு பக்கம் இழுத்து போடுங்கள்.',
              en: 'Drag things to the day or night side.'),
          'categories': [
            {'id': 'day', 'name': _t('දවල්', ta: 'பகல்', en: 'Day'), 'icon': '☀️'},
            {'id': 'night', 'name': _t('රෑ', ta: 'இரவு', en: 'Night'), 'icon': '🌙'},
          ],
          'items': [
            {'name': _t('හිරු', ta: 'சூரியன்', en: 'Sun'), 'emoji': '☀️', 'category': 'day'},
            {'name': _t('සෙල්ලම්', ta: 'விளையாட்டு', en: 'Play'), 'emoji': '🛝', 'category': 'day'},
            {'name': _t('සඳ', ta: 'நிலா', en: 'Moon'), 'emoji': '🌙', 'category': 'night'},
            {'name': _t('තරු', ta: 'நட்சத்திரங்கள்', en: 'Stars'), 'emoji': '⭐', 'category': 'night'},
            {'name': _t('නිදාගැනීම', ta: 'தூக்கம்', en: 'Sleep'), 'emoji': '🛏️', 'category': 'night'},
          ],
        },
      ),

      // ── 5.2 Shadow puppet ───────────────────────────────────────────────
      ExplorerActivity(
        id: 'shadow_puppet',
        title: _t('සෙවන රූකඩය',
            ta: 'நிழல் பொம்மை', en: 'Shadow Puppet'),
        description: _t('වැඩිහිටියෙකු සමඟ අත් සෙවනක් හදා බලමු.',
            ta: 'பெரியவரோடு கை நிழல் செய்து பார்ப்போம்.',
            en: 'Let\'s make hand shadows with an adult.'),
        type: ExplorerActivityType.steamChallenge,
        prompt: _t(
          'අපි ආලෝකයක් ඉදිරියේ අත තබලා සෙවනක් හැදෙන්නේ කොහොමද බලමු.',
          ta: 'ஒளியின் முன் கையை வைத்து நிழல் எப்படி உருவாகும் என்று பார்ப்போம்.',
          en: 'Let\'s place our hand in front of a light and see how a shadow forms.',
        ),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['photo_evidence', 'teacher_note', 'creative_expression'],
        requiresAdult: true,
        videoPaths: [
          'assets/videos/explorer/shadow_light/shado_intro.mp4',
          'assets/videos/explorer/shadow_light/shado_get_hands.mp4',
          'assets/videos/explorer/shadow_light/making_rabbit.mp4',
        ],
        data: {
          'materials': [
            _t('ටෝච් එකක්', ta: 'ஒரு டார்ச் லைட்', en: 'A torch'),
            _t('බිත්තියක්', ta: 'ஒரு சுவர்', en: 'A wall'),
            _t('වැඩිහිටි සහාය', ta: 'பெரியவர் உதவி', en: 'Adult help'),
          ],
          'steps': [
            _t('බිත්තියකට ආලෝකය දමන්න.',
                ta: 'சுவரில் ஒளி பாய்ச்சுங்கள்.', en: 'Shine the light on a wall.'),
            _t('අත ආලෝකය ඉදිරියට ගෙන යන්න.',
                ta: 'கையை ஒளிக்கு முன் கொண்டு செல்லுங்கள்.',
                en: 'Move your hand in front of the light.'),
            _t('සෙවන ලොකු/පොඩි වෙන හැටි බලන්න.',
                ta: 'நிழல் பெரியதாக/சிறியதாக மாறுவதைப் பாருங்கள்.',
                en: 'Watch how the shadow gets bigger and smaller.'),
            _t('ඔයාගේ සෙවන රූකඩයට නමක් දෙන්න.',
                ta: 'உங்கள் நிழல் பொம்மைக்கு பெயர் வையுங்கள்.',
                en: 'Give your shadow puppet a name.'),
          ],
          'share': _t('මගේ සෙවන රූකඩය ගැන මම කියනවා.',
              ta: 'என் நிழல் பொம்மை பற்றி நான் சொல்கிறேன்.',
              en: 'I\'ll tell about my shadow puppet.'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 6. Man-Made World
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'made_world',
    title: _t('මිනිසා හැදූ ලෝකය',
        ta: 'மனிதன் உருவாக்கிய உலகம்', en: 'Man-Made World'),
    englishTitle: 'Man-Made World',
    icon: '🏠',
    color: 0xFF6D4C41,
    description: _t(
      'වාහන, ගෙවල්, මෙවලම් සහ ස්වභාවික දේ වෙනස හඳුනා ගනිමු.',
      ta: 'வாகனங்கள், வீடுகள், கருவிகள் மற்றும் இயற்கை பொருட்களின் வேறுபாடு அறிவோம்.',
      en: 'Let\'s learn the difference between vehicles, houses, tools and natural things.',
    ),
    activities: [
      ExplorerActivity(
        id: 'natural_or_made',
        title: _t('ස්වභාවිකද? මිනිසා හැදූද?',
            ta: 'இயற்கையானதா? மனிதன் செய்ததா?',
            en: 'Natural or man-made?'),
        description: _t('ගස, ගඟ, කාර්, නිවස වැනි දේ වර්ග කරමු.',
            ta: 'மரம், ஆறு, கார், வீடு போன்றவற்றை வகைப்படுத்துவோம்.',
            en: 'Let\'s sort trees, rivers, cars and houses.'),
        type: ExplorerActivityType.sorting,
        prompt: _t('මෙය ස්වභාවිකව තියෙන දෙයක්ද? මිනිසා හැදූ දෙයක්ද?',
            ta: 'இது இயற்கையானதா? மனிதன் செய்ததா?',
            en: 'Is this natural or made by humans?'),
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
          'instruction': _t('නිවැරදි කණ්ඩායම තෝරන්න.',
              ta: 'சரியான குழுவைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick the correct group.'),
          'categories': [
            {
              'id': 'natural',
              'name': _t('ස්වභාවික', ta: 'இயற்கை', en: 'Natural'),
              'icon': '🌿',
            },
            {
              'id': 'made',
              'name': _t('මිනිසා හැදූ', ta: 'மனிதன் செய்தது', en: 'Man-made'),
              'icon': '🧱',
            },
          ],
          'items': [
            {'name': _t('ගස', ta: 'மரம்', en: 'Tree'), 'emoji': '🌳', 'category': 'natural'},
            {'name': _t('ගඟ', ta: 'ஆறு', en: 'River'), 'emoji': '🏞️', 'category': 'natural'},
            {'name': _t('ගල්', ta: 'கற்கள்', en: 'Rocks'), 'emoji': '🪨', 'category': 'natural'},
            {'name': _t('කාර්', ta: 'கார்', en: 'Car'), 'emoji': '🚗', 'category': 'made'},
            {'name': _t('නිවස', ta: 'வீடு', en: 'House'), 'emoji': '🏠', 'category': 'made'},
            {'name': _t('බස් රථය', ta: 'பேருந்து', en: 'Bus'), 'emoji': '🚌', 'category': 'made'},
          ],
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 7. Community Helpers
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'community_helpers',
    title: _t('අපේ ගමේ උදව්කරුවන්',
        ta: 'எங்கள் ஊரின் உதவியாளர்கள்', en: 'Community Helpers'),
    englishTitle: 'Community Helpers',
    icon: '🗺️',
    color: 0xFFAD1457,
    description: _t(
      'වෛද්‍යවරයා, ගුරුවරයා, ගොවියා සහ තවත් අයගේ වැඩ හඳුනා ගනිමු.',
      ta: 'மருத்துவர், ஆசிரியர், விவசாயி மற்றும் பிறரின் வேலையை அறிவோம்.',
      en: 'Let\'s learn about the work of doctors, teachers, farmers and more.',
    ),
    activities: [
      ExplorerActivity(
        id: 'helper_match',
        title: _t('කවුද අපට උදව් කරන්නේ?',
            ta: 'யார் நமக்கு உதவுவார்கள்?',
            en: 'Who helps us?'),
        description: _t(
          'ප්‍රජා සහායකයා නිවැරදි ස්ථානයට හෝ මෙවලමට ගලපමු.',
          ta: 'சமூக உதவியாளரை சரியான இடம் அல்லது கருவியுடன் பொருத்துவோம்.',
          en: 'Let\'s match the community helper to their place or tool.',
        ),
        type: ExplorerActivityType.communityMatch,
        prompt: _t(
          'අපේ ගමේ අපට උදව් කරන අය කවුද? ඔවුන් කරන වැඩ මොනවාද?',
          ta: 'நம் ஊரில் நமக்கு உதவுபவர்கள் யார்? அவர்கள் என்ன செய்கிறார்கள்?',
          en: 'Who helps us in our village? What do they do?',
        ),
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
              'question': _t('වෛද්‍යවරයා වැඩ කරන්නේ...',
                  ta: 'மருத்துவர் பணிபுரிவது...',
                  en: 'The doctor works at...'),
              'options': [
                {
                  'label': _t('රෝහලේ', ta: 'மருத்துவமனையில்', en: 'The hospital'),
                  'emoji': '🏥', 'correct': true,
                },
                {
                  'label': _t('කුඹුරේ', ta: 'வயலில்', en: 'The field'),
                  'emoji': '🌾', 'correct': false,
                },
              ],
            },
            {
              'question': _t('අසනීප වුණාම අපි යන්නේ...',
                  ta: 'நோய்வாய்ப்பட்டால் நாம் செல்வது...',
                  en: 'When we are sick we go to...'),
              'options': [
                {
                  'label': _t('වෛද්‍යවරයා ළඟට',
                      ta: 'மருத்துவரிடம்', en: 'The doctor'),
                  'emoji': '👩‍⚕️', 'correct': true,
                },
                {
                  'label': _t('බස් නැවතුමට',
                      ta: 'பேருந்து நிலையத்திற்கு', en: 'The bus stop'),
                  'emoji': '🚌', 'correct': false,
                },
              ],
            },
          ],
          'pairs': [
            {
              'helper': _t('වෛද්‍යවරයා', ta: 'மருத்துவர்', en: 'Doctor'),
              'emoji': '👩‍⚕️',
              'place': _t('රෝහල', ta: 'மருத்துவமனை', en: 'Hospital'),
              'placeEmoji': '🏥',
            },
            {
              'helper': _t('ගුරුවරයා', ta: 'ஆசிரியர்', en: 'Teacher'),
              'emoji': '👩‍🏫',
              'place': _t('පාසල', ta: 'பள்ளிக்கூடம்', en: 'School'),
              'placeEmoji': '🏫',
            },
            {
              'helper': _t('ගොවියා', ta: 'விவசாயி', en: 'Farmer'),
              'emoji': '🧑‍🌾',
              'place': _t('කුඹුර', ta: 'வயல்', en: 'Paddy field'),
              'placeEmoji': '🌾',
            },
            {
              'helper': _t('බස් රියදුරු', ta: 'பேருந்து ஓட்டுநர்', en: 'Bus driver'),
              'emoji': '🧑‍✈️',
              'place': _t('බස් නැවතුම', ta: 'பேருந்து நிலையம்', en: 'Bus stop'),
              'placeEmoji': '🚌',
            },
          ],
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 8. Eco Hero Missions
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'eco_hero',
    title: _t('පරිසර වීරයා',
        ta: 'சுற்றுச்சூழல் வீரர்', en: 'Eco Hero'),
    englishTitle: 'Eco Hero Missions',
    icon: '♻️',
    color: 0xFF00796B,
    description: _t(
      'පිරිසිදු පරිසරයක්, වතුර ඉතිරි කිරීම සහ මදුරු වළක්වා ගැනීම.',
      ta: 'சுத்தமான சூழல், நீர் சேமிப்பு மற்றும் கொசு தடுப்பு.',
      en: 'Clean environment, saving water and preventing mosquitoes.',
    ),
    activities: [
      // ── 8.1 Mosquito detective ──────────────────────────────────────────
      ExplorerActivity(
        id: 'mosquito_detective',
        title: _t('මදුරු රහස් පරීක්ෂක',
            ta: 'கொசு துப்பறிவாளர்', en: 'Mosquito Detective'),
        description: _t('නැවතී තිබෙන වතුර ඇති තැන් හඳුනා ගනිමු.',
            ta: 'தேங்கி நிற்கும் நீர் உள்ள இடங்களை அடையாளம் காண்போம்.',
            en: 'Let\'s find places where water is stagnant.'),
        type: ExplorerActivityType.ecoMission,
        prompt: _t(
          'මදුරුවන් බෝවෙන්න වතුර නැවතී තිබෙන තැන් ඉවත් කරමු. වැඩිහිටියෙකු සමඟ බලමු.',
          ta: 'கொசு பரவ தேங்கிய நீரை அகற்றுவோம். பெரியவரோடு பார்ப்போம்.',
          en: 'Let\'s remove stagnant water where mosquitoes breed. Check with an adult.',
        ),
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
              'question': _t('මදුරුවන් බෝ වෙන්නේ...',
                  ta: 'கொசுக்கள் உற்பத்தியாவது...',
                  en: 'Mosquitoes breed in...'),
              'options': [
                {
                  'label': _t('නැවතුණු වතුරේ', ta: 'தேங்கிய நீரில்', en: 'Stagnant water'),
                  'emoji': '🪣', 'correct': true,
                },
                {
                  'label': _t('වියළි පස්වල', ta: 'உலர்ந்த மண்ணில்', en: 'Dry soil'),
                  'emoji': '🟫', 'correct': false,
                },
              ],
            },
            {
              'question': _t('මදුරුවන්ගෙන් බේරෙන්න අපි...',
                  ta: 'கொசுக்களிலிருந்து காக்க நாம்...',
                  en: 'To prevent mosquitoes we...'),
              'options': [
                {
                  'label': _t('වතුර ඉවත් කරමු', ta: 'நீரை அகற்றுவோம்', en: 'Remove water'),
                  'emoji': '🚮', 'correct': true,
                },
                {
                  'label': _t('වතුර තියාගමු', ta: 'நீரை வைத்திருப்போம்', en: 'Keep water'),
                  'emoji': '🪣', 'correct': false,
                },
              ],
            },
          ],
          'mission': _t('වතුර නැවතී තිබෙන තැන් තෝරන්න.',
              ta: 'தேங்கிய நீர் உள்ள இடங்களைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick the places where water is stagnant.'),
          'choices': [
            {'label': _t('පොල් කටුව', ta: 'தேங்காய் ஓடு', en: 'Coconut shell'), 'emoji': '🥥', 'safe': false},
            {'label': _t('ආවරණය කළ බාල්දිය', ta: 'மூடிய வாளி', en: 'Covered bucket'), 'emoji': '🪣', 'safe': true},
            {'label': _t('මල් ටැංකියේ වතුර', ta: 'பூந்தொட்டி நீர்', en: 'Flower pot water'), 'emoji': '🪴', 'safe': false},
            {'label': _t('පිරිසිදු කුණු බක්කිය', ta: 'சுத்தமான குப்பைத்தொட்டி', en: 'Clean bin'), 'emoji': '🗑️', 'safe': true},
          ],
          'promise': _t('මම පරිසරය පිරිසිදුව තබාගන්නම්.',
              ta: 'நான் சுற்றுச்சூழலை சுத்தமாக வைப்பேன்.',
              en: 'I will keep the environment clean.'),
        },
      ),

      // ── 8.2 Clean habits ────────────────────────────────────────────────
      ExplorerActivity(
        id: 'clean_habits',
        title: _t('පිරිසිදු පුරුදු',
            ta: 'சுத்தமான பழக்கங்கள்', en: 'Clean Habits'),
        description: _t('වීඩියෝව බලලා, ජර්ම් පැතිරෙන පුරුදු තෝරමු.',
            ta: 'வீடியோவைப் பார்த்து, கிருமி பரவும் பழக்கங்களைத் தேர்வோம்.',
            en: 'Watch the video and pick habits that spread germs.'),
        type: ExplorerActivityType.ecoMission,
        prompt: _t('හොඳ පිරිසිදුකම් පුරුදු මොනවාද? නරක පුරුදු මොනවාද?',
            ta: 'நல்ல சுத்தப் பழக்கங்கள் என்ன? கெட்ட பழக்கங்கள் என்ன?',
            en: 'What are good hygiene habits? What are bad habits?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Community Awareness and Eco-Friendly Practices',
        evidenceTypes: ['eco_action', 'parent_confirmation', 'observation'],
        requiresAdult: true,
        videoPaths: ['assets/videos/cleaning_scene.mp4'],
        data: {
          'videoQuestions': [
            {
              'question': _t('කෑමට කලින් අත් සෝදන එක...',
                  ta: 'சாப்பிடும் முன் கை கழுவுவது...',
                  en: 'Washing hands before eating is...'),
              'options': [
                {
                  'label': _t('හොඳ පුරුද්දක්', ta: 'நல்ல பழக்கம்', en: 'A good habit'),
                  'emoji': '🧼', 'correct': true,
                },
                {
                  'label': _t('වැදගත් නෑ', ta: 'முக்கியமில்லை', en: 'Not important'),
                  'emoji': '🚫', 'correct': false,
                },
              ],
            },
            {
              'question': _t('කුණු එහෙට මෙහෙට දැමීම...',
                  ta: 'குப்பையை அங்கும் இங்கும் போடுவது...',
                  en: 'Throwing rubbish everywhere is...'),
              'options': [
                {
                  'label': _t('නරක පුරුද්දක්', ta: 'கெட்ட பழக்கம்', en: 'A bad habit'),
                  'emoji': '🚮', 'correct': true,
                },
                {
                  'label': _t('හොඳයි', ta: 'நல்லது', en: 'Good'),
                  'emoji': '👍', 'correct': false,
                },
              ],
            },
          ],
          'mission': _t('ජර්ම් පැතිරෙන නරක පුරුදු තෝරන්න.',
              ta: 'கிருமி பரவும் கெட்ட பழக்கங்களைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick the bad habits that spread germs.'),
          'choices': [
            {'label': _t('අත් සෝදීම', ta: 'கை கழுவுதல்', en: 'Washing hands'), 'emoji': '🧼', 'safe': true},
            {'label': _t('අත් නොසෝදා කෑම', ta: 'கை கழுவாமல் சாப்பிடுதல்', en: 'Eating without washing'), 'emoji': '🍽️', 'safe': false},
            {'label': _t('කුණු බක්කියට දැමීම', ta: 'குப்பையை தொட்டியில் போடுதல்', en: 'Putting rubbish in bin'), 'emoji': '🗑️', 'safe': true},
            {'label': _t('කුණු එහෙට මෙහෙට දැමීම', ta: 'குப்பையை எங்கும் போடுதல்', en: 'Littering'), 'emoji': '🚮', 'safe': false},
          ],
          'promise': _t('මම සෑම විටම අත් සෝදා පිරිසිදුව ඉන්නම්.',
              ta: 'நான் எப்போதும் கை கழுவி சுத்தமாக இருப்பேன்.',
              en: 'I will always wash my hands and stay clean.'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 9. STEAM Challenge Lab
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'steam_lab',
    title: _t('STEAM අභියෝග',
        ta: 'STEAM சவால்கள்', en: 'STEAM Challenges'),
    englishTitle: 'STEAM Challenge Lab',
    icon: '🧪',
    color: 0xFF5E35B1,
    description: _t(
      'අසමු, හිතමු, හදමු, පරීක්ෂා කරමු, නැවත හොඳ කරමු.',
      ta: 'கேட்போம், யோசிப்போம், செய்வோம், சோதிப்போம், மேம்படுத்துவோம்.',
      en: 'Ask, imagine, create, test and improve.',
    ),
    activities: [
      ExplorerActivity(
        id: 'build_bridge',
        title: _t('පාලමක් හදමු',
            ta: 'ஒரு பாலம் கட்டுவோம்', en: 'Build a Bridge'),
        description: _t('කූරු හෝ බ්ලොක් වලින් ශක්තිමත් පාලමක් හදමු.',
            ta: 'குச்சிகள் அல்லது பிளாக்கில் வலிமையான பாலம் கட்டுவோம்.',
            en: 'Let\'s build a strong bridge using sticks or blocks.'),
        type: ExplorerActivityType.steamChallenge,
        prompt: _t('අපි කුඩා පාලමක් හදලා එය ශක්තිමත්ද බලමු.',
            ta: 'ஒரு சிறிய பாலம் கட்டி அது வலிமையானதா பார்ப்போம்.',
            en: 'Let\'s build a small bridge and see if it\'s strong.'),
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
              'question': _t('පාලමක් ශක්තිමත් වෙන්නේ...',
                  ta: 'பாலம் வலிமையாவது...',
                  en: 'A bridge becomes strong when...'),
              'options': [
                {
                  'label': _t('හොඳට හදුවොත්', ta: 'நன்றாக கட்டினால்', en: 'Built well'),
                  'emoji': '🛠️', 'correct': true,
                },
                {
                  'label': _t('ඉක්මනින් හැදුවොත්', ta: 'வேகமாக கட்டினால்', en: 'Built quickly'),
                  'emoji': '⏱️', 'correct': false,
                },
              ],
            },
            {
              'question': _t('පාලම වැටුණොත් අපි...',
                  ta: 'பாலம் விழுந்தால் நாம்...',
                  en: 'If the bridge falls we...'),
              'options': [
                {
                  'label': _t('නැවත හදමු', ta: 'மீண்டும் கட்டுவோம்', en: 'Build again'),
                  'emoji': '🔁', 'correct': true,
                },
                {
                  'label': _t('නවත්වමු', ta: 'நிறுத்துவோம்', en: 'Give up'),
                  'emoji': '🚫', 'correct': false,
                },
              ],
            },
          ],
          'materials': [
            _t('බ්ලොක්', ta: 'பிளாக்குகள்', en: 'Blocks'),
            _t('අයිස්ක්‍රීම් කූරු', ta: 'ஐஸ்கிரீம் குச்சிகள்', en: 'Ice-cream sticks'),
            _t('කඩදාසි', ta: 'காகிதம்', en: 'Paper'),
            _t('කුඩා සෙල්ලම් වස්තුවක්', ta: 'சிறிய பொம்மை', en: 'A small toy'),
          ],
          'steps': [
            _t('පාලමක් කොහොමද හදන්නේ කියලා හිතන්න.',
                ta: 'பாலத்தை எப்படி கட்டுவது என்று யோசியுங்கள்.',
                en: 'Think about how to build the bridge.'),
            _t('බ්ලොක් හෝ කූරු භාවිතයෙන් හදන්න.',
                ta: 'பிளாக்குகள் அல்லது குச்சிகளைப் பயன்படுத்தி கட்டுங்கள்.',
                en: 'Build using blocks or sticks.'),
            _t('කුඩා සෙල්ලම් වස්තුවක් මත තබා බලන්න.',
                ta: 'ஒரு சிறிய பொம்மையை மேல் வைத்து பாருங்கள்.',
                en: 'Place a small toy on top to test.'),
            _t('වැටුණොත් තවත් ශක්තිමත් කරලා නැවත බලන්න.',
                ta: 'விழுந்தால் மேலும் வலுவாக்கி மீண்டும் பாருங்கள்.',
                en: 'If it falls, make it stronger and try again.'),
          ],
          'share': _t('මගේ පාලම හදන්න භාවිත කළ කෑලි ගණන් කරමි.',
              ta: 'என் பாலத்தை கட்ட பயன்படுத்திய துண்டுகளை எண்ணுவேன்.',
              en: 'I\'ll count the pieces I used to build my bridge.'),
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
