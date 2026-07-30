import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/services/learning_progress_service.dart';
import '../../auth/data/services/auth_service.dart';
import '../models/explorer_activity.dart';
import '../models/explorer_zone.dart';

// Shorthand for concise data definitions.
LocalizedText _t(String si, {String? ta, String? en}) =>
    LocalizedText(si, ta: ta, en: en);

String _siAudio(String file) => 'assets/audio/little_explorer/sinhala/$file';
String _taAudio(String num) => 'assets/audio/little_explorer/tamil/$num.wav';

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
    imageAsset: 'assets/images/little_explorer/nature.png',
    description: _t(
      'පැළ, සතුන්, කොළ සහ වටපිටාව නිරීක්ෂණය කරමු.',
      ta: 'செடிகள், விலங்குகள், இலைகள் மற்றும் சுற்றுப்புறத்தை கவனிப்போம்.',
      en: 'Let\'s observe plants, animals, leaves and our surroundings.',
    ),
    siIntroAudioPaths: [
      'assets/audio/little_explorer/sinhala/nature_detective/nature_detective.mp3',
      'assets/audio/little_explorer/sinhala/nature_detective/nature_detective_des.mp3',
    ],
    taIntroAudioPaths: [_taAudio('17'), _taAudio('18')],
    activities: [
      // ── 1.1 Leaf / Living sort ──────────────────────────────────────────
      ExplorerActivity(
        id: 'leaf_living_sort',
        title: _t('අපිම හදපු දේවල් හඳුනාගමු',
            ta: 'நாமே செய்தவற்றை அறிவோம்', en: 'Natural vs Man-made'),
        tileLabel: _t('දේවල්', ta: 'பொருட்கள்', en: 'Things'),
        description: _t(
          'වටපිටාවේ දේවල් පොළොවෙන් ලැබෙනවාද අපි හදනවාද බලමු.',
          ta: 'சுற்றுப்புறத்தில் உள்ளவை இயற்கையானவையா நாம் செய்தவையா பார்ப்போம்.',
          en: 'Let\'s see if things around us come from nature or are made by us.',
        ),
        iconAsset:
            'assets/images/little_explorer/nature_detective/nature_detector.jpg',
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
          'assets/videos/explorer/leaf_living_sort/activity_01_questioning.mp4',
        ],
        voiceOverPaths: {
          'si': [
            _siAudio(
                'nature_detective/natural_vs_manmade/natural_vs_manmade_title1.mp3'),
            _siAudio(
                'nature_detective/natural_vs_manmade/natural_vs_manmade_ins.mp3'),
            _siAudio(
                'nature_detective/natural_vs_manmade/natural_vs_manmade_options.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'வணக்கம் குட்டி ஆராய்ச்சியாளர்களே! இன்று நாம் வளரும் பொருட்களையும் வளராத பொருட்களையும் தேடிப் பார்ப்போம்.',
            'மரம் வளரும். நாய் வளரும். வண்ணத்துப்பூச்சியும் ஒரு உயிருள்ள விலங்கு. கல் வளராது. நாற்காலி வளராது.',
            'இப்போது சரியான பக்கத்தில் போடுவோம். வளரும் பொருட்களை பச்சை பக்கத்தில் போடுவோம். வளராத பொருட்களை கல் பக்கத்தில் போடுவோம்.',
          ],
          'en': [
            'Hello little explorers! Today we will find things that grow and things that do not grow.',
            'A tree grows. A dog grows. A butterfly is also a living animal. A stone does not grow. A chair does not grow.',
            'Now let\'s put them on the correct side. Put things that grow on the green side. Put things that do not grow on the stone side.',
          ],
        },
        siIntroAudio: [
          _siAudio(
              'nature_detective/natural_vs_manmade/natural_vs_manmade_title1.mp3'),
        ],
        taIntroAudio: [_taAudio('19'), _taAudio('20')],
        data: {
          'titleSiAudio': _siAudio(
              'nature_detective/natural_vs_manmade/natural_vs_manmade_title1.mp3'),
          'titleTaAudio': _taAudio('19'),
          'videoQuestionAudioPaths': [
            [
              _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_q1.mp3'),
              _siAudio('from_nature.wav'),
              _siAudio('we_make_it.wav'),
            ],
            [
              _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_q2.mp3'),
              _siAudio('we_make_it.wav'),
              _siAudio('from_nature.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('කොළය කොහෙන් ලැබෙයිද?',
                  ta: 'இலை எங்கிருந்து கிடைக்கும்?',
                  en: 'Where does a leaf come from?'),
              'questionImageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_leaf.png',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_q1.mp3'),
              'taAudioPath': _taAudio('22'),
              'options': [
                {
                  'label':
                      _t('පොළොවෙන්', ta: 'இயற்கையிலிருந்து', en: 'From nature'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/detector/ac_1_basket_leaf.png',
                  'correct': true,
                  'siAudioPath': _siAudio('from_nature.wav'),
                  'taAudioPath': _taAudio('23'),
                },
                {
                  'label':
                      _t('අපි හදනවා', ta: 'நாம் செய்கிறோம்', en: 'We make it'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/detector/ac_1_basket_hammer.png',
                  'correct': false,
                  'siAudioPath': _siAudio('we_make_it.wav'),
                  'taAudioPath': _taAudio('24'),
                },
              ],
            },
            {
              'question': _t('පුටුව කොහොම ලැබෙයිද?',
                  ta: 'நாற்காலி எப்படி கிடைக்கும்?',
                  en: 'How do we get a chair?'),
              'questionImageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_chair.png',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_q2.mp3'),
              'taAudioPath': _taAudio('25'),
              'options': [
                {
                  'label':
                      _t('අපි හදනවා', ta: 'நாம் செய்கிறோம்', en: 'We make it'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/detector/ac_1_basket_hammer.png',
                  'correct': true,
                  'siAudioPath': _siAudio('we_make_it.wav'),
                  'taAudioPath': _taAudio('26'),
                },
                {
                  'label':
                      _t('පොළොවෙන්', ta: 'இயற்கையிலிருந்து', en: 'From nature'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/detector/ac_1_basket_leaf.png',
                  'correct': false,
                  'siAudioPath': _siAudio('from_nature.wav'),
                  'taAudioPath': _taAudio('27'),
                },
              ],
            },
          ],
          'instruction': _t('දේවල් හරි කූඩයට ඇදලා දමන්න.',
              ta: 'பொருட்களை சரியான கூடையில் இழுத்து போடுங்கள்.',
              en: 'Drag things into the right basket.'),
          'instructionSiAudio': _siAudio(
              'nature_detective/natural_vs_manmade/natural_vs_manmade_ins.mp3'),
          'instructionTaAudio': _taAudio('21'),
          'categories': [
            {
              'id': 'natural',
              'name': _t('පොළොවෙන් ලැබෙන දේවල්',
                  ta: 'இயற்கையிலிருந்து கிடைப்பவை', en: 'From nature'),
              'iconAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_basket_leaf.png',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_category.mp3'),
              'taAudioPath': _taAudio('28'),
            },
            {
              'id': 'made',
              'name': _t('අපිම හදපු දේවල්', ta: 'நாமே செய்தவை', en: 'Man-made'),
              'iconAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_basket_hammer.png',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_category2.mp3'),
              'taAudioPath': _taAudio('29'),
            },
          ],
          'items': [
            {
              'name': _t('ගස', ta: 'மரம்', en: 'Tree'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_tree.png',
              'category': 'natural',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_tree.mp3'),
              'taAudioPath': _taAudio('30'),
            },
            {
              'name': _t('මල්', ta: 'பூக்கள்', en: 'Flowers'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_flower.png',
              'category': 'natural',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_flower.mp3'),
              'taAudioPath': _taAudio('31'),
            },
            {
              'name': _t('වතුර', ta: 'தண்ணீர்', en: 'Water'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_water.png',
              'category': 'natural',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_water.mp3'),
              'taAudioPath': _taAudio('33'),
            },
            {
              'name': _t('පුටුව', ta: 'நாற்காலி', en: 'Chair'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_chair.png',
              'category': 'made',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_chair.mp3'),
              'taAudioPath': _taAudio('34'),
            },
            {
              'name': _t('බස් රථය', ta: 'பேருந்து', en: 'Bus'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/detector/ac_1_bus.png',
              'category': 'made',
              'siAudioPath': _siAudio(
                  'nature_detective/natural_vs_manmade/natural_vs_manmade_bus.mp3'),
              'taAudioPath': _taAudio('35'),
            },
          ],
        },
      ),

      // ── 1.2 Plant needs ─────────────────────────────────────────────────
      ExplorerActivity(
        id: 'plant_needs',
        title: _t('පැළයට ඕනෑ මොනවාද?',
            ta: 'செடிக்கு என்ன தேவை?', en: 'What does a plant need?'),
        tileLabel: _t('පැළ', ta: 'செடி', en: 'Plant'),
        description: _t('පැළ වර්ධනයට අවශ්‍ය දේ තෝරමු.',
            ta: 'செடி வளர்ச்சிக்கு தேவையானவற்றைத் தேர்வோம்.',
            en: 'Let\'s pick what a plant needs to grow.'),
        iconAsset: 'assets/images/little_explorer/nature_detective/plants.jpg',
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
        voiceOverPaths: {
          'si': [
            _siAudio('nature_detective/plant_needs/plant_needs_prompt.mp3'),
            _siAudio(
                'nature_detective/plant_needs/plant_needs_instruction.mp3'),
            _siAudio('nature_detective/plant_needs/plant_needs_options.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'இன்று நாம் ஒரு குட்டி விதை நடுவோம். இந்த விதை ஒரு குட்டி செடியாகுமா என்று பார்ப்போம்.',
            'விதைக்கு மண் வேண்டும். விதைக்கு தண்ணீர் வேண்டும். விதைக்கு சூரிய ஒளியும் வேண்டும். நாம் அன்பாக கவனிப்போம்.',
            'பாருங்கள்! ஒரு குட்டி செடி வந்துவிட்டது. நாம் தண்ணீர் கொடுத்தால் செடி வளரும்.',
          ],
          'en': [
            'Today we will plant a little seed. Let\'s see if this seed becomes a little plant.',
            'The seed needs soil. The seed needs water. The seed also needs sunlight. Let\'s care for it with love.',
            'Look! A little plant has come. When we give water, the plant grows.',
          ],
        },
        siIntroAudio: [
          _siAudio('nature_detective/plant_needs/plant_needs_title2.mp3'),
          _siAudio('nature_detective/plant_needs/plant_needs_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('36'), _taAudio('37')],
        data: {
          'titleSiAudio':
              _siAudio('nature_detective/plant_needs/plant_needs_title2.mp3'),
          'titleTaAudio': _taAudio('36'),
          'videoQuestionAudioPaths': [
            [
              _siAudio('nature_detective/plant_needs/plant_needs_q1.mp3'),
              _siAudio('water.wav'),
              _siAudio('fire.wav'),
            ],
            [
              _siAudio('nature_detective/plant_needs/plant_needs_q2.mp3'),
              _siAudio('want.wav'),
              _siAudio('not_need.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('පැළයට ජීවිතය දෙන්නේ...',
                  ta: 'செடிக்கு உயிர் கொடுப்பது...',
                  en: 'What gives life to a plant...'),
              'questionImageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_plant.jpg',
              'siAudioPath':
                  _siAudio('nature_detective/plant_needs/plant_needs_q1.mp3'),
              'taAudioPath': _taAudio('39'),
              'options': [
                {
                  'label': _t('වතුර', ta: 'தண்ணீர்', en: 'Water'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/plant_needs/ac_2_water.png',
                  'correct': true,
                  'siAudioPath': _siAudio('water.wav'),
                  'taAudioPath': _taAudio('40'),
                },
                {
                  'label': _t('ගිනි', ta: 'நெருப்பு', en: 'Fire'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/plant_needs/ac_2_fire.png',
                  'correct': false,
                  'siAudioPath': _siAudio('fire.wav'),
                  'taAudioPath': _taAudio('41'),
                },
              ],
            },
            {
              'question': _t('හිරු පැළයට...',
                  ta: 'சூரியன் செடிக்கு...', en: 'Sunlight for a plant is...'),
              'questionImageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_sun.png',
              'siAudioPath':
                  _siAudio('nature_detective/plant_needs/plant_needs_q2.mp3'),
              'taAudioPath': _taAudio('42'),
              'options': [
                {
                  'label': _t('හොඳයි', ta: 'நல்லது', en: 'Good'),
                  'imageAsset': 'assets/images/little_explorer/steam/right.png',
                  'correct': true,
                  'siAudioPath': _siAudio('want.wav'),
                  'taAudioPath': _taAudio('43'),
                },
                {
                  'label': _t('ඕනෑ නෑ', ta: 'தேவையில்லை', en: 'Not needed'),
                  'imageAsset': 'assets/images/little_explorer/steam/wrong.png',
                  'correct': false,
                  'siAudioPath': _siAudio('not_need.wav'),
                  'taAudioPath': _taAudio('44'),
                },
              ],
            },
          ],
          'instruction': _t('පැළයට උදව් කරන දේවල් කොළ පැත්තට දමන්න.',
              ta: 'செடிக்கு உதவுபவற்றை பச்சை பக்கம் போடுங்கள்.',
              en: 'Put things that help a plant on the green side.'),
          'instructionSiAudio': _siAudio(
              'nature_detective/plant_needs/plant_needs_instruction.mp3'),
          'instructionTaAudio': _taAudio('38'),
          'categories': [
            {
              'id': 'needs',
              'name': _t('පැළයට උදව් කරයි',
                  ta: 'செடிக்கு உதவும்', en: 'Helps the plant'),
              'iconAsset': 'assets/images/little_explorer/steam/right.png',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category1.mp3'),
              'taAudioPath': _taAudio('45'),
            },
            {
              'id': 'not_needs',
              'name': _t('ඕනෑ නැහැ', ta: 'தேவையில்லை', en: 'Not needed'),
              'iconAsset': 'assets/images/little_explorer/steam/wrong.png',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category2.mp3'),
              'taAudioPath': _taAudio('46'),
            },
          ],
          'items': [
            {
              'name': _t('වතුර', ta: 'தண்ணீர்', en: 'Water'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_water.png',
              'category': 'needs',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category2_water.mp3'),
              'taAudioPath': _taAudio('47'),
            },
            {
              'name': _t('හිරු එළිය', ta: 'சூரிய ஒளி', en: 'Sunlight'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_sun.png',
              'category': 'needs',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category2_sun.mp3'),
              'taAudioPath': _taAudio('48'),
            },
            {
              'name': _t('පස්', ta: 'மண்', en: 'Soil'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_soil.png',
              'category': 'needs',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category2_soil.mp3'),
              'taAudioPath': _taAudio('49'),
            },
            {
              'name': _t('ප්ලාස්ටික්', ta: 'பிளாஸ்டிக்', en: 'Plastic'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_plastic.png',
              'category': 'not_needs',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category2_plastic.mp3'),
              'taAudioPath': _taAudio('50'),
            },
            {
              'name': _t('දුම්', ta: 'புகை', en: 'Smoke'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/plant_needs/ac_2_air.png',
              'category': 'not_needs',
              'siAudioPath': _siAudio(
                  'nature_detective/plant_needs/plant_needs_category2_smoke.mp3'),
              'taAudioPath': _taAudio('51'),
            },
          ],
        },
      ),

      // ── 1.3 Wild or domestic ────────────────────────────────────────────
      ExplorerActivity(
        id: 'wild_or_domestic',
        title: _t('කැලෑ සතෙක්ද? සුරතල් සතෙක්ද?',
            ta: 'காட்டு விலங்கா? வீட்டு விலங்கா?',
            en: 'Wild or domestic animal?'),
        tileLabel: _t('සතුන්', ta: 'விலங்கு', en: 'Animals'),
        description: _t(
          'වීඩියෝවේ දකින සතුන් කැලෑ සතුන්ද සුරතල් සතුන්ද කියා වර්ග කරමු.',
          ta: 'வீடியோவில் காணும் விலங்குகளை காட்டு அல்லது வீட்டு விலங்கு என வகைப்படுத்துவோம்.',
          en: 'Let\'s sort the animals we see in the video as wild or domestic.',
        ),
        iconAsset:
            'assets/images/little_explorer/nature_detective/domestic_animal.jpg',
        type: ExplorerActivityType.sorting,
        prompt: _t('සතුන් බලමු. ඒවා කැලෑ සතුන්ද? සුරතල් සතුන්ද?',
            ta: 'விலங்குகளைப் பார்ப்போம். அவை காட்டு விலங்குகளா? வீட்டு விலங்குகளா?',
            en: 'Let\'s look at the animals. Are they wild or domestic?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['observation', 'classification'],
        requiresAdult: false,
        videoPaths: ['assets/videos/animal_scene.mp4'],
        voiceOverPaths: {
          'si': [
            _siAudio(
                'nature_detective/wild_or_domestic/wild_or_domestic_title.mp3'),
          ],
        },
        // No dedicated per-video script for this activity — narrate with the
        // title + prompt as a generic fallback (same text spoken as this
        // activity's own intro narration).
        videoNarrationScripts: {
          'ta': [
            'விலங்குகளைப் பார்ப்போம். அவை காட்டு விலங்குகளா? வீட்டு விலங்குகளா?',
          ],
          'en': [
            'Let\'s look at the animals. Are they wild or domestic?',
          ],
        },
        siIntroAudio: [
          _siAudio(
              'nature_detective/wild_or_domestic/wild_or_domestic_title.mp3'),
          _siAudio(
              'nature_detective/wild_or_domestic/wild_or_domestic_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('52'), _taAudio('53')],
        data: {
          'titleSiAudio': _siAudio(
              'nature_detective/wild_or_domestic/wild_or_domestic_title.mp3'),
          'titleTaAudio': _taAudio('52'),
          'videoQuestionAudioPaths': [
            [
              _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_q1.mp3'),
              _siAudio('in_the_wild.wav'),
              _siAudio('in_a_shop.wav'),
            ],
            [
              _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_q2.mp3'),
              _siAudio('the_forest.wav'),
              _siAudio('home.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('වීඩියෝවේ සතුන් ඉන්නේ...',
                  ta: 'வீடியோவில் விலங்குகள் இருப்பது...',
                  en: 'The animals in the video live in...'),
              'questionImageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_video_ques_01.jpg',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_q1.mp3'),
              'taAudioPath': _taAudio('55'),
              'options': [
                {
                  'label': _t('ස්වභාවික පරිසරයේ',
                      ta: 'இயற்கையான சூழலில்', en: 'In the wild'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_environment.webp',
                  'correct': true,
                  'siAudioPath': _siAudio('in_the_wild.wav'),
                  'taAudioPath': _taAudio('56'),
                },
                {
                  'label': _t('කඩයක', ta: 'கடையில்', en: 'In a shop'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_shop.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('in_a_shop.wav'),
                  'taAudioPath': _taAudio('57'),
                },
              ],
            },
            {
              'question': _t('සිංහයා වාසය කරන්නේ...',
                  ta: 'சிங்கம் வாழ்வது...', en: 'The lion lives in...'),
              'questionImageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_lion.png',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_q2.mp3'),
              'taAudioPath': _taAudio('58'),
              'options': [
                {
                  'label': _t('වනාන්තරයේ', ta: 'காட்டில்', en: 'The forest'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_jungle.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('the_forest.wav'),
                  'taAudioPath': _taAudio('59'),
                },
                {
                  'label': _t('ගෙදර', ta: 'வீட்டில்', en: 'At home'),
                  'imageAsset':
                      'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_home.png',
                  'correct': false,
                  'siAudioPath': _siAudio('home.wav'),
                  'taAudioPath': _taAudio('60'),
                },
              ],
            },
          ],
          'instruction': _t('සතුන් නිවැරදි පැත්තට ඇද දමන්න.',
              ta: 'விலங்குகளை சரியான பக்கம் இழுத்து போடுங்கள்.',
              en: 'Drag the animals to the correct side.'),
          'instructionSiAudio': _siAudio(
              'nature_detective/wild_or_domestic/wild_or_domestic_instruction.mp3'),
          'instructionTaAudio': _taAudio('54'),
          'categories': [
            {
              'id': 'wild',
              'name':
                  _t('කැලෑ සතුන්', ta: 'காட்டு விலங்குகள்', en: 'Wild animals'),
              'iconAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_jungle.jpg',
              'siAudioPath': _siAudio('wild_animals.wav'),
              'taAudioPath': _taAudio('61'),
            },
            {
              'id': 'domestic',
              'name': _t('සුරතල් සතුන්',
                  ta: 'வீட்டு விலங்குகள்', en: 'Domestic animals'),
              'iconAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_home.png',
              'siAudioPath': _siAudio('domestic_animals.wav'),
              'taAudioPath': _taAudio('62'),
            },
          ],
          'items': [
            {
              'name': _t('සිංහයා', ta: 'சிங்கம்', en: 'Lion'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_lion.png',
              'category': 'wild',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_lion.mp3'),
              'taAudioPath': _taAudio('63'),
            },
            {
              'name': _t('වඳුරා', ta: 'குரங்கு', en: 'Monkey'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_monkey.png',
              'category': 'wild',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_monkey.mp3'),
              'taAudioPath': _taAudio('64'),
            },
            {
              'name': _t('අලියා', ta: 'யானை', en: 'Elephant'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_elephant.png',
              'category': 'wild',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_elephant.mp3'),
              'taAudioPath': _taAudio('65'),
            },
            {
              'name': _t('බල්ලා', ta: 'நாய்', en: 'Dog'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_dog.png',
              'category': 'domestic',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_dog.mp3'),
              'taAudioPath': _taAudio('66'),
            },
            {
              'name': _t('පූසා', ta: 'பூனை', en: 'Cat'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_cat.png',
              'category': 'domestic',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_cat.mp3'),
              'taAudioPath': _taAudio('67'),
            },
            {
              'name': _t('කුකුළා', ta: 'சேவல்', en: 'Rooster'),
              'imageAsset':
                  'assets/images/little_explorer/nature_detective/wild_or_domestic/ac_3_cock.png',
              'category': 'domestic',
              'siAudioPath': _siAudio(
                  'nature_detective/wild_or_domestic/wild_or_domestic_cock.mp3'),
              'taAudioPath': _taAudio('68'),
            },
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
    imageAsset: 'assets/images/little_explorer/bee.png',
    description: _t(
      'සතුන්ගේ ශරීර කොටස් හඳුනාගෙන ඒවා ගැන ඉගෙන ගනිමු.',
      ta: 'விலங்குகளின் உடல் பாகங்களை அறிந்து அவற்றைப் பற்றி கற்போம்.',
      en: 'Let\'s learn about animal body parts and what they do.',
    ),
    siIntroAudioPaths: [
      _siAudio('learn_about_animals.wav'),
      _siAudio('learn_about_animals_description.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('69'), _taAudio('70')],
    activities: [
      ExplorerActivity(
        id: 'bee_body_parts',
        title: _t('මී මැස්සා', ta: 'தேனீ', en: 'Bee'),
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
        siIntroAudio: [],
        taIntroAudio: [],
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
        title: _t('මීයා', ta: 'எலி', en: 'Rat'),
        description: _t(
          'මීයාගේ ශරීර කොටස් ගැන ඉගෙන ගනිමු.',
          ta: 'எலியின் உடல் பாகங்களைப் பற்றி கற்போம்.',
          en: 'Let\'s learn about the rat\'s body parts.',
        ),
        type: ExplorerActivityType.animalExploration,
        prompt: _t(
          'මීයාගේ ශරීර කොටස් මත ඔබන්න.',
          ta: 'எலியின் உடல் பாகங்களை தொடுங்கள்.',
          en: 'Tap on the rat\'s body parts.',
        ),
        learningArea: 'Environmental Exploration',
        subArea: 'Animal Body Parts',
        evidenceTypes: ['observation'],
        requiresAdult: false,
        videoPaths: [],
        siIntroAudio: [],
        taIntroAudio: [],
        data: {
          'animalId': 'rat',
          'videoPath': 'assets/images/hurt-animals/rat-gif.mp4',
          'instructionAudioPath': _siAudio('click_bodyparts_of_mouse.mp3'),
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
              'audioPathTa':
                  'assets/images/hurt-animals/tamil/rat-waligaya.mp4',
              'audioPathEn':
                  'assets/images/hurt-animals/english/rat-waligaya.mp4',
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
          'completionAudioPathTa':
              'assets/images/hurt-animals/tamil/rat-warn.mp4',
          'completionAudioPathEn':
              'assets/images/hurt-animals/english/rat-warn.mp4',
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. Weather Watcher
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'weather_watcher',
    title: _t('අද කාලගුණය', ta: 'இன்றைய வானிலை', en: 'Weather Watcher'),
    englishTitle: 'Weather Watcher',
    icon: '🌦️',
    color: 0xFF0277BD,
    imageAsset: 'assets/images/little_explorer/climate.png',
    description: _t(
      'අහස බලලා වැසි, හිරු, වලාකුළු සහ සුළඟ හඳුනා ගනිමු.',
      ta: 'வானத்தைப் பார்த்து மழை, சூரியன், மேகம், காற்று ஆகியவற்றை அறிவோம்.',
      en: 'Let\'s look at the sky and learn about rain, sun, clouds and wind.',
    ),
    siIntroAudioPaths: [
      _siAudio('today_weather_selection.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('82'), _taAudio('83')],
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
        iconAsset: 'assets/images/little_explorer/climate/sky.jpg',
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
        ],
        voiceOverPaths: {
          'si': [
            _siAudio('weather_watcher_description.mp3'),
            _siAudio('today_weather_ques.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'நாம் ஜன்னல் வழியாக வானத்தைப் பார்ப்போம். இன்று வானம் எப்படி?',
          ],
          'en': [
            'Let\'s look at the sky through the window. How is the sky today?',
          ],
        },
        siIntroAudio: [
          _siAudio('weather_watcher_description.mp3'),
          _siAudio('today_weather_ques.mp3'),
        ],
        taIntroAudio: [_taAudio('84'), _taAudio('85')],
        data: {
          'question': _t('අද කාලගුණය තෝරන්න.',
              ta: 'இன்றைய வானிலையைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick today\'s weather.'),
          'questionSiAudio': _siAudio('today_weather_ques.mp3'),
          'questionTaAudio': _taAudio('86'),
          'options': [
            {
              'key': 'sunny',
              'label': _t('හිරුයි', ta: 'வெயில்', en: 'Sunny'),
              'imageAsset':
                  'assets/images/little_explorer/climate/weather_watcher/weather_watcher_sunny.jpg',
              'siAudioPath': _siAudio('today_weather_option_sunny.mp3'),
              'taAudioPath': _taAudio('87'),
            },
            {
              'key': 'cloudy',
              'label': _t('වලාකුළුයි', ta: 'மேகமூட்டம்', en: 'Cloudy'),
              'imageAsset':
                  'assets/images/little_explorer/climate/weather_watcher/weather_watcher_cloudy.webp',
              'siAudioPath': _siAudio('today_weather_option_cloudy.mp3'),
              'taAudioPath': _taAudio('88'),
            },
            {
              'key': 'rainy',
              'label': _t('වැස්සයි', ta: 'மழை', en: 'Rainy'),
              'imageAsset':
                  'assets/images/little_explorer/climate/weather_watcher/weather_watcher_rainy.jpg',
              'siAudioPath': _siAudio('today_weather_option_rain.mp3'),
              'taAudioPath': _taAudio('89'),
            },
            {
              'key': 'windy',
              'label': _t('සුළඟයි', ta: 'காற்று', en: 'Windy'),
              'imageAsset':
                  'assets/images/little_explorer/climate/weather_watcher/weather_watcher_windy.webp',
              'siAudioPath': _siAudio('today_weather_option_windy.mp3'),
              'taAudioPath': _taAudio('90'),
            },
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
        iconAsset: 'assets/images/little_explorer/climate/rain.jpg',
        type: ExplorerActivityType.sorting,
        prompt: _t('වැස්ස වැටුණාම පරිසරයේ වෙනස්කම් මොනවාද?',
            ta: 'மழை பெய்தால் சுற்றுப்புறத்தில் என்ன மாற்றங்கள்?',
            en: 'What changes in the environment when it rains?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['observation', 'cause_effect'],
        requiresAdult: false,
        videoPaths: ['assets/videos/rain_scene.mp4'],
        voiceOverPaths: {
          'si': [
            _siAudio('rainy_day_effects_.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'மழை பெய்தால் சுற்றுப்புறத்தில் என்ன மாற்றங்கள்?',
          ],
          'en': [
            'What changes in the environment when it rains?',
          ],
        },
        siIntroAudio: [
          _siAudio('rainy_day_effects_.mp3'),
          _siAudio('rainy_day_effects_quiz_prompt.mp3'),
        ],
        taIntroAudio: [_taAudio('92'), _taAudio('93')],
        data: {
          'titleSiAudio': _siAudio('rainy_day_effects_.mp3'),
          'titleTaAudio': _taAudio('92'),
          'categorySiAudio': _siAudio('rainy_day_effects_category_2.mp3'),
          'videoQuestionAudioPaths': [
            [
              _siAudio('rainy_day_effects_quiz_v_q1.mp3'),
              _siAudio('wet.wav'),
              _siAudio('dry.wav'),
            ],
            [
              _siAudio('rainy_day_effects_quiz_v_q2.mp3'),
              _siAudio('want.wav'),
              _siAudio('not_need.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('වැස්සෙන් පිටිය...',
                  ta: 'மழையால் முற்றம்...', en: 'The yard gets...'),
              'questionImageAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/yard.jpg',
              'siAudioPath': _siAudio('rainy_day_effects_quiz_v_q1.mp3'),
              'taAudioPath': _taAudio('95'),
              'options': [
                {
                  'label': _t('තෙත් වෙයි', ta: 'நனையும்', en: 'Wet'),
                  'imageAsset':
                      'assets/images/little_explorer/climate/rainy_day_effects/wet_yard.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('wet.wav'),
                  'taAudioPath': _taAudio('96'),
                },
                {
                  'label': _t('වියළෙයි', ta: 'உலரும்', en: 'Dry'),
                  'imageAsset':
                      'assets/images/little_explorer/climate/rainy_day_effects/dry_yard.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('dry.wav'),
                  'taAudioPath': _taAudio('97'),
                },
              ],
            },
            {
              'question': _t('වැස්ස පැළට...',
                  ta: 'மழை செடிக்கு...', en: 'Rain for a plant is...'),
              'questionImageAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/rain_for_plant.jpg',
              'siAudioPath': _siAudio('rainy_day_effects_quiz_v_q2.mp3'),
              'taAudioPath': _taAudio('98'),
              'options': [
                {
                  'label': _t('හොඳයි', ta: 'நல்லது', en: 'Good'),
                  'imageAsset':
                      'assets/images/little_explorer/climate/rainy_day_effects/good.png',
                  'correct': true,
                  'siAudioPath': _siAudio('want.wav'),
                  'taAudioPath': _taAudio('99'),
                },
                {
                  'label': _t('ඕනෑ නෑ', ta: 'தேவையில்லை', en: 'Not needed'),
                  'imageAsset':
                      'assets/images/little_explorer/climate/rainy_day_effects/bad.png',
                  'correct': false,
                  'siAudioPath': _siAudio('not_need.wav'),
                  'taAudioPath': _taAudio('100'),
                },
              ],
            },
          ],
          'instruction': _t('වැස්සට සම්බන්ධ දේ වැසි පැත්තට දමන්න.',
              ta: 'மழையுடன் தொடர்புடையவற்றை மழைப் பக்கம் போடுங்கள்.',
              en: 'Put rain-related things on the rain side.'),
          'instructionSiAudio': _siAudio('rainy_day_effects_quiz_prompt.mp3'),
          'instructionTaAudio': _taAudio('94'),
          'categories': [
            {
              'id': 'rain',
              'name': _t('වැස්සෙන් වෙන දේ',
                  ta: 'மழையால் நடப்பவை', en: 'Happens in rain'),
              'iconAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/rain.webp',
              'siAudioPath': _siAudio('rainy_day_effects_category_happens.mp3'),
              'taAudioPath': _taAudio('101'),
            },
            {
              'id': 'other',
              'name': _t('වෙනත් දේ', ta: 'பிற விஷயங்கள்', en: 'Other things'),
              'iconAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/other_things.webp',
              'siAudioPath': _siAudio('rainy_day_effects_category_other.mp3'),
              'taAudioPath': _taAudio('102'),
            },
          ],
          'items': [
            {
              'name': _t('තෙත් ඇඳුම්', ta: 'நனைந்த உடை', en: 'Wet clothes'),
              'imageAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/wet_clothes.jpg',
              'category': 'rain',
              'siAudioPath': _siAudio('rainy_day_effects_item_wet_clothes.mp3'),
              'taAudioPath': _taAudio('104'),
            },
            {
              'name': _t('පැළට වතුර',
                  ta: 'செடிக்கு தண்ணீர்', en: 'Water for plants'),
              'imageAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/rain_for_plant.jpg',
              'category': 'rain',
              'siAudioPath':
                  _siAudio('rainy_day_effects_item_water_for_plants.mp3'),
              'taAudioPath': _taAudio('105'),
            },
            {
              'name': _t('වියළි වැලි', ta: 'உலர்ந்த மண்', en: 'Dry soil'),
              'imageAsset':
                  'assets/images/little_explorer/climate/rainy_day_effects/dry_soil.webp',
              'category': 'other',
              'siAudioPath': _siAudio('rainy_day_effects_item_dry_soil.mp3'),
              'taAudioPath': _taAudio('106'),
            },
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
    imageAsset: 'assets/images/little_explorer/plants.png',
    description: _t('බීජයක් සිටුවලා වෙනස්කම් නිරීක්ෂණය කරමු.',
        ta: 'ஒரு விதையை நட்டு மாற்றங்களைக் கவனிப்போம்.',
        en: 'Let\'s plant a seed and observe the changes.'),
    siIntroAudioPaths: [
      _siAudio('seed_diary_main.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('107'), _taAudio('108')],
    activities: [
      ExplorerActivity(
        id: 'seed_diary',
        title: _t('මගේ බීජ දිනපොත',
            ta: 'என் விதை நாட்குறிப்பு', en: 'My Seed Diary'),
        description: _t(
          'බීජයක් සිටුවලා වෙනස්කම් නිරීක්ෂණය කරමු.',
          ta: 'ஒரு விதையை நட்டு மாற்றங்களைக் கவனிப்போம்.',
          en: 'Let\'s plant a seed and observe the changes.',
        ),
        iconAsset: 'assets/images/little_explorer/plant/seed.jpg',
        type: ExplorerActivityType.observationJournal,
        prompt: _t('බීජයට වතුර දුන්නොත් මොකද වෙයි කියලා හිතනවාද?',
            ta: 'விதைக்கு தண்ணீர் ஊற்றினால் என்ன நடக்கும் என்று நினைக்கிறீர்களா?',
            en: 'What do you think will happen if we give water to the seed?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: [
          'prediction',
          'photo_diary',
          'leaf_count',
          'parent_note'
        ],
        requiresAdult: true,
        siIntroAudio: [
          _siAudio('seed_diary.mp3'),
          _siAudio('seed_diary_plant_transition.mp3')
        ],
        taIntroAudio: [_taAudio('109'), _taAudio('110')],
        data: {
          'question': _t('අද පැළයේ වෙනස කුමක්ද?',
              ta: 'இன்று செடியில் என்ன மாற்றம்?',
              en: 'What changed in the plant today?'),
          'questionImageAsset':
              'assets/images/little_explorer/plant/plant_lab/plant_lab_seed_diary.jpg',
          'options': [
            {
              'key': 'grew_taller',
              'label': _t('උස වුණා', ta: 'உயரமானது', en: 'Grew taller'),
              'imageAsset':
                  'assets/images/little_explorer/plant/plant_lab/plant_lab_grew_taller.jpg',
              'siAudioPath': _siAudio('tall.wav'),
              'taAudioPath': _taAudio('112'),
            },
            {
              'key': 'more_leaves',
              'label': _t('කොළ වැඩි වුණා',
                  ta: 'இலைகள் அதிகமாயின', en: 'More leaves'),
              'imageAsset':
                  'assets/images/little_explorer/plant/plant_lab/plant_lab_more_leaves.webp',
              'siAudioPath': _siAudio('leaf_count.wav'),
              'taAudioPath': _taAudio('113'),
            },
            {
              'key': 'no_change',
              'label': _t('වෙනසක් නැහැ', ta: 'மாற்றம் இல்லை', en: 'No change'),
              'imageAsset':
                  'assets/images/little_explorer/plant/plant_lab/plant_lab_no_change.jpg',
              'siAudioPath': _siAudio('today_change.wav'),
              'taAudioPath': _taAudio('114'),
            },
          ],
          'seedPlantedImageAsset':
              'assets/images/little_explorer/plant/plant_lab/add_seeds.jpg',
          'reflection': _t('මගේ පැළය ගැන මම නැවත බලනවා.',
              ta: 'என் செடியை மீண்டும் பார்ப்பேன்.',
              en: 'I will check my plant again.'),
          'reflectionImageAsset':
              'assets/images/little_explorer/plant/plant_lab/plant_lab_check.jpg',
          'reflectionSiAudio': _siAudio('see_plant_again.wav'),
          'reflectionTaAudio': _taAudio('115'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. Water Explorer
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'water_explorer',
    title: _t('වතුර ගවේෂකයා', ta: 'நீர் ஆய்வாளர்', en: 'Water Explorer'),
    englishTitle: 'Water Explorer',
    icon: '💧',
    color: 0xFF00838F,
    imageAsset: 'assets/images/little_explorer/water.png',
    description: _t(
      'පාවෙන දේ, ගිලෙන දේ සහ වතුරේ වෙනස්කම් පරීක්ෂා කරමු.',
      ta: 'மிதப்பவை, மூழ்குபவை மற்றும் நீரின் மாற்றங்களை ஆராய்வோம்.',
      en: 'Let\'s test what floats, what sinks and how water changes.',
    ),
    siIntroAudioPaths: [
      _siAudio('float_or_sink_detector_title.mp3'),
      _siAudio('float_or_sink.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('116'), _taAudio('117')],
    activities: [
      ExplorerActivity(
        id: 'float_or_sink',
        title: _t('පාවෙයිද? ගිලෙයිද?',
            ta: 'மிதக்குமா? மூழ்குமா?', en: 'Float or sink?'),
        tileLabel: _t('පාවීම', ta: 'மிதவை', en: 'Float'),
        description: _t(
          'කොළ, ගල්, කඩදාසි බෝට්ටුව වතුරේ පරීක්ෂා කරමු.',
          ta: 'இலை, கற்கள், காகித படகு ஆகியவற்றை நீரில் பரிசோதிப்போம்.',
          en: 'Let\'s test a leaf, rocks and a paper boat in water.',
        ),
        iconAsset:
            'assets/images/little_explorer/floating_sinking/paper_boat.png',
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
        voiceOverPaths: {
          'si': [
            _siAudio('float_or_sink.mp3'),
            _siAudio('float_or_sink_what_is_the_output.mp3'),
            _siAudio('float_or_sink_q1_ac01.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'இன்று நாம் நீர் ஆராய்ச்சியாளர்கள் ஆகுவோம். இந்த பொருட்கள் மிதக்குமா? மூழ்குமா?',
            'முதலில் யோசிப்போம். இலை தண்ணீரில் மிதக்குமா? மூழ்குமா?',
            'இலை மிதந்தது. கல் மூழ்கியது. காகிதப் படகு மிதந்தது. வாவ்! நாம் பரிசோதித்தோம்.',
          ],
          'en': [
            'Today we will be water explorers. Will these things float? Will they sink?',
            'First, let\'s think. Will the leaf float in water? Will it sink?',
            'The leaf floated. The stone sank. The paper boat floated. Wow! We tested it.',
          ],
        },
        siIntroAudio: [
          _siAudio('float_or_sink.mp3'),
          _siAudio('float_or_sink_test.mp3')
        ],
        taIntroAudio: [_taAudio('118'), _taAudio('119')],
        data: {
          'videoQuestionAudioPaths': [
            [
              _siAudio('float_or_sink_quiz_q1.mp3'),
              _siAudio('floats.wav'),
              _siAudio('sinks.wav'),
            ],
            [
              _siAudio('float_or_sink_quiz_q2.mp3'),
              _siAudio('sinks.wav'),
              _siAudio('floats.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('කඩදාසි බෝට්ටුව වතුරේ...',
                  ta: 'காகித படகு நீரில்...', en: 'The paper boat in water...'),
              'questionImageAsset':
                  'assets/images/little_explorer/floating_sinking/paper_boat.png',
              'siAudioPath': _siAudio('float_or_sink_quiz_q1.mp3'),
              'taAudioPath': _taAudio('120'),
              'options': [
                {
                  'label': _t('පාවෙයි', ta: 'மிதக்கும்', en: 'Floats'),
                  'imageAsset':
                      'assets/images/little_explorer/floating_sinking/floating.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('floats.wav'),
                  'taAudioPath': _taAudio('121'),
                },
                {
                  'label': _t('ගිලෙයි', ta: 'மூழ்கும்', en: 'Sinks'),
                  'imageAsset':
                      'assets/images/little_explorer/floating_sinking/sinking.webp',
                  'correct': false,
                  'siAudioPath': _siAudio('sinks.wav'),
                  'taAudioPath': _taAudio('122'),
                },
              ],
            },
            {
              'question': _t('ගල් වතුරේ දැම්මොත්...',
                  ta: 'கற்களை நீரில் போட்டால்...',
                  en: 'If we put rocks in water...'),
              'questionImageAsset':
                  'assets/images/little_explorer/floating_sinking/rocks.png',
              'siAudioPath': _siAudio('float_or_sink_quiz_q2.mp3'),
              'taAudioPath': _taAudio('123'),
              'options': [
                {
                  'label': _t('ගිලෙයි', ta: 'மூழ்கும்', en: 'Sinks'),
                  'imageAsset':
                      'assets/images/little_explorer/floating_sinking/sinking.webp',
                  'correct': true,
                  'siAudioPath': _siAudio('sinks.wav'),
                  'taAudioPath': _taAudio('124'),
                },
                {
                  'label': _t('පාවෙයි', ta: 'மிதக்கும்', en: 'Floats'),
                  'imageAsset':
                      'assets/images/little_explorer/floating_sinking/floating.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('floats.wav'),
                  'taAudioPath': _taAudio('125'),
                },
              ],
            },
          ],
          'objects': [
            {
              'name': _t('කොළය', ta: 'இலை', en: 'Leaf'),
              'imageAsset':
                  'assets/images/little_explorer/floating_sinking/leaf.png',
              'emoji': '🍃',
              'result': 'float',
              'siAudioPath': _siAudio('float_or_sink_item_leaf.mp3'),
              'taAudioPath': _taAudio('128'),
            },
            {
              'name': _t('ගල්', ta: 'கற்கள்', en: 'Rocks'),
              'imageAsset':
                  'assets/images/little_explorer/floating_sinking/rocks.png',
              'emoji': '🪨',
              'result': 'sink',
              'siAudioPath': _siAudio('float_or_sink_item_rocks.mp3'),
              'taAudioPath': _taAudio('129'),
            },
            {
              'name': _t('කඩදාසි බෝට්ටුව', ta: 'காகித படகு', en: 'Paper boat'),
              'imageAsset':
                  'assets/images/little_explorer/floating_sinking/paper_boat.png',
              'emoji': '⛵',
              'result': 'float',
              'siAudioPath': _siAudio('float_or_sink_item_paper_boat.mp3'),
              'taAudioPath': _taAudio('130'),
            },
            {
              'name': _t('කාසිය', ta: 'நாணயம்', en: 'Coin'),
              'imageAsset':
                  'assets/images/little_explorer/floating_sinking/coin.png',
              'emoji': '🪙',
              'result': 'sink',
              'siAudioPath': _siAudio('float_or_sink_item_coin.mp3'),
              'taAudioPath': _taAudio('131'),
            },
          ],
          'floatImageAsset':
              'assets/images/little_explorer/floating_sinking/floating.jpg',
          'sinkImageAsset':
              'assets/images/little_explorer/floating_sinking/sinking.webp',
          'floatSiAudio': _siAudio('floats.wav'),
          'sinkSiAudio': _siAudio('sinks.wav'),
          'resultQuestion': _t('පරීක්ෂා කළාම මොකද වුණේ?',
              ta: 'பரிசோதித்தபோது என்ன நடந்தது?',
              en: 'What happened when we tested?'),
          'resultQuestionSiAudio': _siAudio('float_or_sink_q1_ac01.mp3'),
          'resultQuestionTaAudio': _taAudio('127'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. Shadow and Light Lab
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'shadow_light',
    title:
        _t('ආලෝකය සහ සෙවන', ta: 'ஒளியும் நிழலும்', en: 'Shadow and Light Lab'),
    englishTitle: 'Shadow and Light Lab',
    icon: '🔦',
    color: 0xFFF9A825,
    imageAsset: 'assets/images/little_explorer/shadow.png',
    description: _t(
      'හිරු, සඳ, තරු, ආලෝකය සහ සෙවන ගැන බලමු.',
      ta: 'சூரியன், நிலா, நட்சத்திரங்கள், ஒளி மற்றும் நிழல் பற்றி பார்ப்போம்.',
      en: 'Let\'s learn about the sun, moon, stars, light and shadows.',
    ),
    siIntroAudioPaths: [
      _siAudio('light_and_shadow.mp3'),
      _siAudio('day_night_sort_ins.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('132'), _taAudio('133')],
    activities: [
      // ── 5.1 Day or Night ────────────────────────────────────────────────
      ExplorerActivity(
        id: 'day_night_sort',
        title: _t('දවල්ද? රෑද?', ta: 'பகலா? இரவா?', en: 'Day or night?'),
        description: _t('දවල් සහ රෑ සිදුවන දේ වර්ග කරමු.',
            ta: 'பகல் மற்றும் இரவு நடப்பவற்றை வகைப்படுத்துவோம்.',
            en: 'Let\'s sort things that happen during day and night.'),
        iconAsset: 'assets/images/little_explorer/light_shadow/sun.jpg',
        type: ExplorerActivityType.sorting,
        prompt: _t('හිරු දවල්ට. සඳ සහ තරු රෑට. අපි හරි තැනට දමමු.',
            ta: 'சூரியன் பகலில். நிலாவும் நட்சத்திரங்களும் இரவில். சரியான இடத்தில் வைப்போம்.',
            en: 'Sun during the day. Moon and stars at night. Let\'s sort them right!'),
        learningArea: 'Environmental Exploration',
        subArea: 'Exploration of Natural Environment',
        evidenceTypes: ['classification', 'observation'],
        requiresAdult: false,
        videoPaths: ['assets/videos/day_night.mp4'],
        voiceOverPaths: {
          'si': [
            _siAudio('day_night_sort_day_or_night.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'சூரியன் பகலில். நிலாவும் நட்சத்திரங்களும் இரவில். சரியான இடத்தில் வைப்போம்.',
          ],
          'en': [
            'Sun during the day. Moon and stars at night. Let\'s sort them right!',
          ],
        },
        siIntroAudio: [
          _siAudio('day_night_sort_day_or_night.mp3'),
        ],
        taIntroAudio: [_taAudio('134'), _taAudio('135')],
        data: {
          'titleSiAudio': _siAudio('day_night_sort_day_or_night.mp3'),
          'titleTaAudio': _taAudio('134'),
          'videoQuestionAudioPaths': [
            [
              _siAudio('day_night_sort_quiz_q1.mp3'),
              _siAudio('day.wav'),
              _siAudio('night.wav'),
            ],
            [
              _siAudio('day_night_sort_quiz_q2.mp3'),
              _siAudio('night.wav'),
              _siAudio('day.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('හිරු පායලා තියෙන්නේ...',
                  ta: 'சூரியன் உதிப்பது...', en: 'The sun shines during...'),
              'questionImageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/sun.png',
              'siAudioPath': _siAudio('day_night_sort_quiz_q1.mp3'),
              'taAudioPath': _taAudio('137'),
              'options': [
                {
                  'label': _t('දවල්ට', ta: 'பகலில்', en: 'Daytime'),
                  'imageAsset':
                      'assets/images/little_explorer/light_shadow/day_night/day.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('day.wav'),
                  'taAudioPath': _taAudio('138'),
                },
                {
                  'label': _t('රෑට', ta: 'இரவில்', en: 'Night'),
                  'imageAsset':
                      'assets/images/little_explorer/light_shadow/day_night/night.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('night.wav'),
                  'taAudioPath': _taAudio('139'),
                },
              ],
            },
            {
              'question': _t('අපි නිදාගන්නේ...',
                  ta: 'நாம் தூங்குவது...', en: 'We sleep during...'),
              'questionImageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/sleep.jpg',
              'siAudioPath': _siAudio('day_night_sort_quiz_q2.mp3'),
              'taAudioPath': _taAudio('140'),
              'options': [
                {
                  'label': _t('රෑට', ta: 'இரவில்', en: 'Night'),
                  'imageAsset':
                      'assets/images/little_explorer/light_shadow/day_night/night.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('night.wav'),
                  'taAudioPath': _taAudio('141'),
                },
                {
                  'label': _t('දවල්ට', ta: 'பகலில்', en: 'Daytime'),
                  'imageAsset':
                      'assets/images/little_explorer/light_shadow/day_night/day.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('day.wav'),
                  'taAudioPath': _taAudio('142'),
                },
              ],
            },
          ],
          'instruction': _t('දේවල් දවල්/රෑ පැත්තට ඇද දමන්න.',
              ta: 'பொருட்களை பகல்/இரவு பக்கம் இழுத்து போடுங்கள்.',
              en: 'Drag things to the day or night side.'),
          'instructionTaAudio': _taAudio('136'),
          'categories': [
            {
              'id': 'day',
              'name': _t('දවල්', ta: 'பகல்', en: 'Day'),
              'iconAsset':
                  'assets/images/little_explorer/light_shadow/day_night/day.jpg',
              'siAudioPath': _siAudio('day.wav'),
              'taAudioPath': _taAudio('143'),
            },
            {
              'id': 'night',
              'name': _t('රෑ', ta: 'இரவு', en: 'Night'),
              'iconAsset':
                  'assets/images/little_explorer/light_shadow/day_night/night.jpg',
              'siAudioPath': _siAudio('night.wav'),
              'taAudioPath': _taAudio('144'),
            },
          ],
          'items': [
            {
              'name': _t('හිරු', ta: 'சூரியன்', en: 'Sun'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/sun.png',
              'category': 'day',
              'siAudioPath': _siAudio('day_night_sort_item_sun.mp3'),
              'taAudioPath': _taAudio('145'),
            },
            {
              'name': _t('සෙල්ලම්', ta: 'விளையாட்டு', en: 'Play'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/games.jpg',
              'category': 'day',
              'siAudioPath': _siAudio('day_night_sort_item_play.mp3'),
              'taAudioPath': _taAudio('146'),
            },
            {
              'name': _t('සඳ', ta: 'நிலா', en: 'Moon'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/moon.png',
              'category': 'night',
              'siAudioPath': _siAudio('day_night_sort_item_moon.mp3'),
              'taAudioPath': _taAudio('147'),
            },
            {
              'name': _t('තරු', ta: 'நட்சத்திரங்கள்', en: 'Stars'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/star.png',
              'category': 'night',
              'siAudioPath': _siAudio('day_night_sort_item_stars.mp3'),
              'taAudioPath': _taAudio('148'),
            },
            {
              'name': _t('නිදාගැනීම', ta: 'தூக்கம்', en: 'Sleep'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/day_night/sleep.jpg',
              'category': 'night',
              'siAudioPath': _siAudio('day_night_sort_item_sleep.mp3'),
              'taAudioPath': _taAudio('149'),
            },
          ],
        },
      ),

      // ── 5.2 Shadow puppet ───────────────────────────────────────────────
      ExplorerActivity(
        id: 'shadow_puppet',
        title: _t('සෙවන රූකඩය', ta: 'நிழல் பொம்மை', en: 'Shadow Puppet'),
        description: _t('වැඩිහිටියෙකු සමඟ අත් සෙවනක් හදා බලමු.',
            ta: 'பெரியவரோடு கை நிழல் செய்து பார்ப்போம்.',
            en: 'Let\'s make hand shadows with an adult.'),
        iconAsset:
            'assets/images/little_explorer/light_shadow/shadow_puppet.jpg',
        type: ExplorerActivityType.steamChallenge,
        prompt: _t(
          'අපි ආලෝකයක් ඉදිරියේ අත තබලා සෙවනක් හැදෙන්නේ කොහොමද බලමු.',
          ta: 'ஒளியின் முன் கையை வைத்து நிழல் எப்படி உருவாகும் என்று பார்ப்போம்.',
          en: 'Let\'s place our hand in front of a light and see how a shadow forms.',
        ),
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
        voiceOverPaths: {
          'si': [
            _siAudio('shadow_puppet_title.mp3'),
            _siAudio('shadow_puppet_step_1.mp3'),
            _siAudio('shadow_puppet_step_3.mp3'),
          ],
        },
        videoNarrationScripts: {
          'ta': [
            'இன்று நாம் ஒளியும் நிழலும் பார்ப்போம். ஒளியின் முன் கையை வைப்போம்.',
            'டார்ச் ஒளியை சுவரில் போடுவோம். இப்போது கையை ஒளியின் முன் கொண்டு செல்வோம். பாருங்கள்! நிழல் உருவானது.',
            'நாம் ஒரு நிழல் பொம்மை செய்தோம். இது ஒரு குட்டி முயல் போல இருக்கிறது!',
          ],
          'en': [
            'Today we will look at light and shadow. Let\'s put our hand in front of the light.',
            'Let\'s shine the torch on the wall. Now let\'s move our hand in front of the light. Look! A shadow is made.',
            'We made a shadow puppet. It looks like a little rabbit!',
          ],
        },
        siIntroAudio: [
          _siAudio('shadow_puppet_title.mp3'),
          _siAudio('shadow_puppet_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('150'), _taAudio('151')],
        data: {
          'instructionSiAudio': _siAudio('shadow_puppet_material_ins.mp3'),
          'completionSiAudio': _siAudio('ui_strings/challenge_complete.mp3'),
          'materials': [
            {
              'text': _t('ටෝච් එකක්', ta: 'ஒரு டார்ச் லைட்', en: 'A torch'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/torch.png',
              'siAudioPath': _siAudio('shadow_puppet_material_torch.mp3'),
              'taAudioPath': _taAudio('152'),
            },
            {
              'text': _t('බිත්තියක්', ta: 'ஒரு சுவர்', en: 'A wall'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/wall.webp',
              'siAudioPath': _siAudio('shadow_puppet_material_wall.mp3'),
              'taAudioPath': _taAudio('153'),
            },
            {
              'text':
                  _t('වැඩිහිටි සහාය', ta: 'பெரியவர் உதவி', en: 'Adult help'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/parent_guide.jpg',
              'siAudioPath': _siAudio('shadow_puppet_material_adult_help.mp3'),
              'taAudioPath': _taAudio('154'),
            },
          ],
          'steps': [
            {
              'text': _t('බිත්තියකට ආලෝකය දමන්න.',
                  ta: 'சுவரில் ஒளி பாய்ச்சுங்கள்.',
                  en: 'Shine the light on a wall.'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/lighting_wall.jpg',
              'siAudioPath': _siAudio('shadow_puppet_step_1.mp3'),
              'taAudioPath': _taAudio('155'),
            },
            {
              'text': _t('අත ආලෝකය ඉදිරියට ගෙන යන්න.',
                  ta: 'கையை ஒளிக்கு முன் கொண்டு செல்லுங்கள்.',
                  en: 'Move your hand in front of the light.'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/hand_shadow.jpg',
              'siAudioPath': _siAudio('shadow_puppet_step_2.mp3'),
              'taAudioPath': _taAudio('156'),
            },
            {
              'text': _t('සෙවන ලොකු/පොඩි වෙන හැටි බලන්න.',
                  ta: 'நிழல் பெரியதாக/சிறியதாக மாறுவதைப் பாருங்கள்.',
                  en: 'Watch how the shadow gets bigger and smaller.'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/hand_shadow.jpg',
              'siAudioPath': _siAudio('shadow_puppet_step_3.mp3'),
              'taAudioPath': _taAudio('157'),
            },
            {
              'text': _t('ඔයාගේ සෙවන රූකඩයට නමක් දෙන්න.',
                  ta: 'உங்கள் நிழல் பொம்மைக்கு பெயர் வையுங்கள்.',
                  en: 'Give your shadow puppet a name.'),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/hand_shadow.jpg',
              'siAudioPath': _siAudio('shadow_puppet_step_4.mp3'),
              'taAudioPath': _taAudio('158'),
            },
          ],
          // Hand-shadow gallery: each card shows the hands and the shadow they
          // make, so a child can copy the hand shape with an adult. Sinhala
          // clips aren't recorded yet, so `si` shows the text silently while
          // ta/en are narrated by TTS; drop a `siAudioPath` in when recorded.
          'puppets': [
            {
              'name': _t('බල්ලා', ta: 'நாய்', en: 'Dog'),
              'animalAsset': 'assets/images/little_explorer/steam/dog.png',
              'tip': _t(
                'අත් දෙක එකට තියන්න. මාපටැඟිලි දෙක උඩට - ඒවා බල්ලාගේ කන්!',
                ta: 'இரண்டு கைகளையும் சேர்த்து வையுங்கள். கட்டைவிரல்களை மேலே தூக்குங்கள் — அவைதான் நாயின் காதுகள்!',
                en: 'Put both hands together. Lift your two thumbs up — those are the dog\'s ears!',
              ),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/puppets/dog_puppet.jpg',
            },
            {
              'name': _t('කුරුල්ලා', ta: 'பறவை', en: 'Bird'),
              'animalAsset': 'assets/images/little_explorer/steam/bird.png',
              'tip': _t(
                'මැණික්කටු දෙක හරස් කරන්න. දැන් අත් දෙක පියාපත් වගේ සෙමින් සලන්න!',
                ta: 'மணிக்கட்டுகளை குறுக்காக வையுங்கள். இப்போது இரண்டு கைகளையும் இறக்கைகள் போல மெதுவாக அசையுங்கள்!',
                en: 'Cross your wrists. Now wave both hands slowly like wings!',
              ),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/puppets/bird_puppet.jpg',
            },
            {
              'name': _t('ජිරාෆ්', ta: 'ஒட்டகச்சிவிங்கி', en: 'Giraffe'),
              'animalAsset': 'assets/images/little_explorer/steam/giraffe.png',
              'tip': _t(
                'අත උඩට දිගු කරන්න. ඇඟිලි එකට තිබ්බාම දිග බෙල්ලක්, මාපටැඟිල්ල උඩට කනක්!',
                ta: 'கையை மேலே நீட்டுங்கள். விரல்களை சேர்த்து வைத்தால் நீளமான கழுத்து, கட்டைவிரல் மேலே ஒரு காது!',
                en: 'Stretch your arm up. Keep your fingers together for a long neck and your thumb up for an ear!',
              ),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/puppets/giraff_puppet.jpg',
            },
            {
              'name': _t('අලියා', ta: 'யானை', en: 'Elephant'),
              'animalAsset': 'assets/images/little_explorer/steam/elephant.png',
              'tip': _t(
                'අත ඉදිරියට දිගු කරන්න. ඇඟිලි දෙක පහළට එල්ලෙන්න තිබ්බාම දිග හොඬක්!',
                ta: 'கையை முன்னே நீட்டுங்கள். இரண்டு விரல்களை கீழே தொங்கவிட்டால் நீளமான தும்பிக்கை!',
                en: 'Stretch your arm out in front. Let two fingers hang down for a long trunk!',
              ),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/puppets/elephant_puppet.jpg',
            },
            {
              'name': _t('ගොළුබෙල්ලා', ta: 'நத்தை', en: 'Snail'),
              'animalAsset': 'assets/images/little_explorer/steam/snail.png',
              'tip': _t(
                'එක අතක් මිට මොළවලා කටුව හදන්න. අනෙක් අතේ ඇඟිලි දෙක උඩට - ඒවා අං!',
                ta: 'ஒரு கையை முஷ்டியாக மூடுங்கள் — அதுதான் ஓடு. மற்ற கையின் இரண்டு விரல்களை மேலே காட்டுங்கள் — அவைதான் கொம்புகள்!',
                en: 'Make a fist for the shell. Hold up two fingers on your other hand — those are the horns!',
              ),
              'imageAsset':
                  'assets/images/little_explorer/light_shadow/shadow_puppet/puppets/snail_puppet.jpg',
            },
          ],
          'share': {
            'text': _t('මගේ සෙවන රූකඩය ගැන මම කියනවා.',
                ta: 'என் நிழல் பொம்மை பற்றி நான் சொல்கிறேன்.',
                en: 'I\'ll tell about my shadow puppet.'),
            'imageAsset':
                'assets/images/little_explorer/light_shadow/shadow_puppet/share.jpg',
            'siAudioPath': _siAudio('shadow_puppet_share.mp3'),
            'taAudioPath': _taAudio('159'),
          },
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
    imageAsset: 'assets/images/little_explorer/manmade.png',
    description: _t(
      'වාහන, ගෙවල්, මෙවලම් සහ ස්වභාවික දේ වෙනස හඳුනා ගනිමු.',
      ta: 'வாகனங்கள், வீடுகள், கருவிகள் மற்றும் இயற்கை பொருட்களின் வேறுபாடு அறிவோம்.',
      en: 'Let\'s learn the difference between vehicles, houses, tools and natural things.',
    ),
    siIntroAudioPaths: [
      _siAudio('natural_or_made_title.mp3'),
      _siAudio('natural_or_made_description.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('160'), _taAudio('161')],
    activities: [
      ExplorerActivity(
        id: 'natural_or_made',
        title: _t('ස්වභාවිකද? මිනිසා හැදූද?',
            ta: 'இயற்கையானதா? மனிதன் செய்ததா?', en: 'Natural or man-made?'),
        description: _t('ගස, ගඟ, කාර්, නිවස වැනි දේ වර්ග කරමු.',
            ta: 'மரம், ஆறு, கார், வீடு போன்றவற்றை வகைப்படுத்துவோம்.',
            en: 'Let\'s sort trees, rivers, cars and houses.'),
        iconAsset: 'assets/images/little_explorer/man_made/car.jpg',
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
        ],
        videoNarrationScripts: {
          'ta': [
            'நாம் பார்ப்போம். இந்த பொருட்கள் இயற்கையிலிருந்து கிடைக்கும் பொருட்களா? அல்லது நாம் செய்த பொருட்களா?',
            'மரம் இயற்கையிலிருந்து கிடைக்கும் ஒன்று.',
            'ஆறு இயற்கையிலிருந்து கிடைக்கும் ஒன்று.',
            'வீடு நாம் செய்த ஒன்று.',
            'கார் நாம் செய்த ஒன்று.',
          ],
          'en': [
            'Let\'s look. Are these things from nature? Or are they things we make?',
            'A tree is from nature.',
            'A river is from nature.',
            'A house is something we make.',
            'A car is something we make.',
          ],
        },
        siIntroAudio: [
          _siAudio('natural_or_made_title.mp3'),
          _siAudio('natural_or_made_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('162'), _taAudio('163')],
        data: {
          'instruction': _t('නිවැරදි කණ්ඩායම තෝරන්න.',
              ta: 'சரியான குழுவைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick the correct group.'),
          'instructionSiAudio': _siAudio('natural_or_made_instruction.mp3'),
          'instructionTaAudio': _taAudio('164'),
          'categories': [
            {
              'id': 'natural',
              'name': _t('ස්වභාවික', ta: 'இயற்கை', en: 'Natural'),
              'iconAsset':
                  'assets/images/little_explorer/man_made/natural.webp',
              'siAudioPath': _siAudio('natural_or_made_natural.mp3'),
              'taAudioPath': _taAudio('165'),
            },
            {
              'id': 'made',
              'name': _t('මිනිසා හැදූ', ta: 'மனிதன் செய்தது', en: 'Man-made'),
              'iconAsset':
                  'assets/images/little_explorer/man_made/manmade.webp',
              'siAudioPath': _siAudio('natural_or_made_man_made.mp3'),
              'taAudioPath': _taAudio('166'),
            },
          ],
          'items': [
            {
              'name': _t('ගස', ta: 'மரம்', en: 'Tree'),
              'imageAsset': 'assets/images/little_explorer/man_made/tree.png',
              'category': 'natural',
              'siAudioPath': _siAudio('natural_or_made_item_tree.mp3'),
              'taAudioPath': _taAudio('167'),
            },
            {
              'name': _t('ගඟ', ta: 'ஆறு', en: 'River'),
              'imageAsset': 'assets/images/little_explorer/man_made/river.webp',
              'category': 'natural',
              'siAudioPath': _siAudio('natural_or_made_item_river.mp3'),
              'taAudioPath': _taAudio('168'),
            },
            {
              'name': _t('ගල්', ta: 'கற்கள்', en: 'Rocks'),
              'imageAsset': 'assets/images/little_explorer/man_made/rocks.png',
              'category': 'natural',
              'siAudioPath': _siAudio('natural_or_made_item_rocks.mp3'),
              'taAudioPath': _taAudio('169'),
            },
            {
              'name': _t('කාර්', ta: 'கார்', en: 'Car'),
              'imageAsset': 'assets/images/little_explorer/man_made/car.jpg',
              'category': 'made',
              'siAudioPath': _siAudio('natural_or_made_item_car.mp3'),
              'taAudioPath': _taAudio('170'),
            },
            {
              'name': _t('නිවස', ta: 'வீடு', en: 'House'),
              'imageAsset': 'assets/images/little_explorer/man_made/home.png',
              'category': 'made',
              'siAudioPath': _siAudio('natural_or_made_item_home.mp3'),
              'taAudioPath': _taAudio('171'),
            },
            {
              'name': _t('බස් රථය', ta: 'பேருந்து', en: 'Bus'),
              'imageAsset': 'assets/images/little_explorer/man_made/bus.png',
              'category': 'made',
              'siAudioPath': _siAudio('natural_or_made_item_bus.mp3'),
              'taAudioPath': _taAudio('172'),
            },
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
    imageAsset: 'assets/images/little_explorer/helpers.png',
    description: _t(
      'වෛද්‍යවරයා, ගුරුවරයා, ගොවියා සහ තවත් අයගේ වැඩ හඳුනා ගනිමු.',
      ta: 'மருத்துவர், ஆசிரியர், விவசாயி மற்றும் பிறரின் வேலையை அறிவோம்.',
      en: 'Let\'s learn about the work of doctors, teachers, farmers and more.',
    ),
    siIntroAudioPaths: [
      _siAudio('helper_activities_title.mp3'),
      _siAudio('helper_description.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('173'), _taAudio('174')],
    activities: [
      ExplorerActivity(
        id: 'helper_match',
        title: _t('කවුද අපට උදව් කරන්නේ?',
            ta: 'யார் நமக்கு உதவுவார்கள்?', en: 'Who helps us?'),
        description: _t(
          'ප්‍රජා සහායකයා නිවැරදි ස්ථානයට හෝ මෙවලමට ගලපමු.',
          ta: 'சமூக உதவியாளரை சரியான இடம் அல்லது கருவியுடன் பொருத்துவோம்.',
          en: 'Let\'s match the community helper to their place or tool.',
        ),
        iconAsset:
            'assets/images/little_explorer/community_helpers/community_helper.jpg',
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
        videoNarrationScripts: {
          'ta': [
            'எங்கள் ஊரில் நமக்கு உதவும் மக்கள் யார்? இன்று நாம் அவர்களை அறிந்துகொள்வோம்.',
            'நாம் நோய்வாய்ப்பட்டால் மருத்துவர் உதவுவார்.',
            'ஆசிரியர் நமக்கு கற்றுத் தருவார்.',
            'விவசாயி உணவு வளர்ப்பார்.',
            'பேருந்து ஓட்டுநர் நம்மை பயணம் செய்ய உதவுவார்.',
            'டெடி நோய்வாய்ப்பட்டான். டெடிக்கு உதவி பெற யாரிடம் போக வேண்டும்? மருத்துவரிடம்!',
          ],
          'en': [
            'Who are the people in our village who help us? Today we will learn about them.',
            'The doctor helps us when we are sick.',
            'The teacher teaches us.',
            'The farmer grows food.',
            'The bus driver helps us travel.',
            'Teddy is sick. Who should Teddy go to for help? To the doctor!',
          ],
        },
        siIntroAudio: [
          _siAudio('helper_match_title.mp3'),
          _siAudio('helper_match_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('175'), _taAudio('176')],
        data: {
          'videoQuestionAudioPaths': [
            [
              _siAudio('helper_quiz_q1.mp3'),
              _siAudio('helper_hospital.mp3'),
              _siAudio('the_field.wav'),
            ],
            [
              _siAudio('helper_quiz_q2.mp3'),
              _siAudio('the_doctor.wav'),
              _siAudio('bus_halt.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('වෛද්‍යවරයා වැඩ කරන්නේ...',
                  ta: 'மருத்துவர் பணிபுரிவது...', en: 'The doctor works at...'),
              'questionImageAsset':
                  'assets/images/little_explorer/community_helpers/doctor.jpg',
              'siAudioPath': _siAudio('helper_quiz_q1.mp3'),
              'taAudioPath': _taAudio('177'),
              'options': [
                {
                  'label':
                      _t('රෝහලේ', ta: 'மருத்துவமனையில்', en: 'The hospital'),
                  'imageAsset':
                      'assets/images/little_explorer/community_helpers/hospital.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('helper_hospital.mp3'),
                  'taAudioPath': _taAudio('178'),
                },
                {
                  'label': _t('කුඹුරේ', ta: 'வயலில்', en: 'The field'),
                  'imageAsset':
                      'assets/images/little_explorer/community_helpers/paddy_field.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('the_field.wav'),
                  'taAudioPath': _taAudio('179'),
                },
              ],
            },
            {
              'question': _t('අසනීප වුණාම අපි යන්නේ...',
                  ta: 'நோய்வாய்ப்பட்டால் நாம் செல்வது...',
                  en: 'When we are sick we go to...'),
              'questionImageAsset':
                  'assets/images/little_explorer/community_helpers/sick.jpg',
              'siAudioPath': _siAudio('helper_quiz_q2.mp3'),
              'taAudioPath': _taAudio('180'),
              'options': [
                {
                  'label': _t('වෛද්‍යවරයා ළඟට',
                      ta: 'மருத்துவரிடம்', en: 'The doctor'),
                  'imageAsset':
                      'assets/images/little_explorer/community_helpers/the_doctor.jpg',
                  'correct': true,
                  'siAudioPath': _siAudio('the_doctor.wav'),
                  'taAudioPath': _taAudio('181'),
                },
                {
                  'label': _t('බස් නැවතුමට',
                      ta: 'பேருந்து நிலையத்திற்கு', en: 'The bus stop'),
                  'imageAsset':
                      'assets/images/little_explorer/community_helpers/bus_stop.jpg',
                  'correct': false,
                  'siAudioPath': _siAudio('bus_halt.wav'),
                  'taAudioPath': _taAudio('182'),
                },
              ],
            },
          ],
          'pairs': [
            {
              'helper': _t('වෛද්‍යවරයා', ta: 'மருத்துவர்', en: 'Doctor'),
              'imageAsset':
                  'assets/images/little_explorer/community_helpers/the_doctor.jpg',
              'place': _t('රෝහල', ta: 'மருத்துவமனை', en: 'Hospital'),
              'placeImageAsset':
                  'assets/images/little_explorer/community_helpers/hospital.jpg',
              'helperSiAudio': _siAudio('helper_doctor.mp3'),
              'placeSiAudio': _siAudio('helper_hospital.mp3'),
              'helperTaAudio': _taAudio('183'),
              'placeTaAudio': _taAudio('184'),
            },
            {
              'helper': _t('ගුරුවරයා', ta: 'ஆசிரியர்', en: 'Teacher'),
              'imageAsset':
                  'assets/images/little_explorer/community_helpers/teacher.jpg',
              'place': _t('පාසල', ta: 'பள்ளிக்கூடம்', en: 'School'),
              'placeEmoji': '🏫',
              'helperSiAudio': _siAudio('helper_teacher.mp3'),
              'placeSiAudio': _siAudio('helper_school.mp3'),
              'helperTaAudio': _taAudio('185'),
              'placeTaAudio': _taAudio('186'),
            },
            {
              'helper': _t('ගොවියා', ta: 'விவசாயி', en: 'Farmer'),
              'imageAsset':
                  'assets/images/little_explorer/community_helpers/farmer.jpg',
              'place': _t('කුඹුර', ta: 'வயல்', en: 'Paddy field'),
              'placeImageAsset':
                  'assets/images/little_explorer/community_helpers/paddy_field.jpg',
              'helperSiAudio': _siAudio('helper_farmer.mp3'),
              'placeSiAudio': _siAudio('helper_paddy_field.mp3'),
              'helperTaAudio': _taAudio('187'),
              'placeTaAudio': _taAudio('188'),
            },
            {
              'helper':
                  _t('බස් රියදුරු', ta: 'பேருந்து ஓட்டுநர்', en: 'Bus driver'),
              'imageAsset':
                  'assets/images/little_explorer/community_helpers/bus_driver.jpg',
              'place': _t('බස් නැවතුම', ta: 'பேருந்து நிலையம்', en: 'Bus stop'),
              'placeImageAsset':
                  'assets/images/little_explorer/community_helpers/bus_stop.jpg',
              'helperSiAudio': _siAudio('helper_bus_driver.mp3'),
              'placeSiAudio': _siAudio('helper_bus_stand.mp3'),
              'helperTaAudio': _taAudio('189'),
              'placeTaAudio': _taAudio('190'),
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
    title: _t('පරිසර වීරයා', ta: 'சுற்றுச்சூழல் வீரர்', en: 'Eco Hero'),
    englishTitle: 'Eco Hero Missions',
    icon: '♻️',
    color: 0xFF00796B,
    imageAsset: 'assets/images/little_explorer/eco_hero.png',
    description: _t(
      'පිරිසිදු පරිසරයක් සහ මදුරු වළක්වා ගැනීම.',
      ta: 'சுத்தமான சூழல், நீர் சேமிப்பு மற்றும் கொசு தடுப்பு.',
      en: 'Clean environment, saving water and preventing mosquitoes.',
    ),
    siIntroAudioPaths: [
      _siAudio('eco_hero_title.mp3'),
      _siAudio('eco_hero_description.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('191'), _taAudio('192')],
    activities: [
      // ── 8.1 Mosquito detective ──────────────────────────────────────────
      ExplorerActivity(
        id: 'mosquito_detective',
        title: _t('මදුරු රහස් පරීක්ෂක',
            ta: 'கொசு துப்பறிவாளர்', en: 'Mosquito Detective'),
        description: _t('නැවතී තිබෙන වතුර ඇති තැන් හඳුනා ගනිමු.',
            ta: 'தேங்கி நிற்கும் நீர் உள்ள இடங்களை அடையாளம் காண்போம்.',
            en: 'Let\'s find places where water is stagnant.'),
        iconAsset: 'assets/images/little_explorer/eco_hero/mosquito.jpg',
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
        videoNarrationScripts: {
          'ta': [
            'இன்று நாம் சுற்றுச்சூழல் வீரர்கள் ஆகுவோம். கொசுக்கள் வளரும் இடங்களைத் தேடுவோம்.',
            'நின்று இருக்கும் தண்ணீரில் கொசுக்கள் வளரலாம். ஒரு பெரியவருடன் சேர்ந்து அந்த தண்ணீரை அகற்றுவோம்.',
            'தேங்காய் ஓட்டில் தண்ணீர் இருக்கிறதா? மலர் தொட்டியில் தண்ணீர் நின்றிருக்கிறதா? தேடி சுத்தம் செய்வோம்.',
          ],
          'en': [
            'Today we will be eco heroes. Let\'s find places where mosquitoes can grow.',
            'Mosquitoes can grow in water that stays still. With an adult, let\'s remove that water.',
            'Is there water in the coconut shell? Is water staying in the flower pot? Let\'s find it and clean it.',
          ],
        },
        siIntroAudio: [
          _siAudio('mosquito_detective_title.mp3'),
          _siAudio('mosquito_detective_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('193'), _taAudio('194')],
        data: {
          'videoQuestionAudioPaths': [
            [
              _siAudio('mosquito_detective_quiz_q1.mp3'),
              _siAudio('stagnant_water.wav'),
              _siAudio('dry_soil.wav'),
            ],
            [
              _siAudio('mosquito_detective_quiz_q2.mp3'),
              _siAudio('remove_water.wav'),
              _siAudio('keep_water.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('මදුරුවන් බෝ වෙන්නේ...',
                  ta: 'கொசுக்கள் உற்பத்தியாவது...',
                  en: 'Mosquitoes breed in...'),
              'questionImageAsset':
                  'assets/images/little_explorer/eco_hero/mosquito/mosquito.png',
              'siAudioPath': _siAudio('mosquito_detective_quiz_q1.mp3'),
              'taAudioPath': _taAudio('196'),
              'options': [
                {
                  'label': _t('නැවතුණු වතුරේ',
                      ta: 'தேங்கிய நீரில்', en: 'Stagnant water'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/mosquito/stagnant_water.png',
                  'correct': true,
                  'siAudioPath': _siAudio('stagnant_water.wav'),
                  'taAudioPath': _taAudio('197'),
                },
                {
                  'label':
                      _t('වියළි පස්වල', ta: 'உலர்ந்த மண்ணில்', en: 'Dry soil'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/mosquito/dry_soil.png',
                  'correct': false,
                  'siAudioPath': _siAudio('dry_soil.wav'),
                  'taAudioPath': _taAudio('198'),
                },
              ],
            },
            {
              'question': _t('මදුරුවන්ගෙන් බේරෙන්න අපි...',
                  ta: 'கொசுக்களிலிருந்து காக்க நாம்...',
                  en: 'To prevent mosquitoes we...'),
              'questionImageAsset':
                  'assets/images/little_explorer/eco_hero/mosquito/prevent_mosquitos.png',
              'siAudioPath': _siAudio('mosquito_detective_quiz_q2.mp3'),
              'taAudioPath': _taAudio('199'),
              'options': [
                {
                  'label': _t('වතුර ඉවත් කරමු',
                      ta: 'நீரை அகற்றுவோம்', en: 'Remove water'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/mosquito/remove_water.png',
                  'correct': true,
                  'siAudioPath': _siAudio('remove_water.wav'),
                  'taAudioPath': _taAudio('200'),
                },
                {
                  'label': _t('වතුර තියාගමු',
                      ta: 'நீரை வைத்திருப்போம்', en: 'Keep water'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/mosquito/keep_water.png',
                  'correct': false,
                  'siAudioPath': _siAudio('keep_water.wav'),
                  'taAudioPath': _taAudio('201'),
                },
              ],
            },
          ],
          'mission': _t('වතුර නැවතී තිබෙන තැන් තෝරන්න.',
              ta: 'தேங்கிய நீர் உள்ள இடங்களைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick the places where water is stagnant.'),
          'missionSiAudio': _siAudio('mosquito_detective_mission.mp3'),
          'missionTaAudio': _taAudio('195'),
          'choices': [
            {
              'label': _t('පොල් කටුව', ta: 'தேங்காய் ஓடு', en: 'Coconut shell'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/mosquito/coconut_shell.png',
              'safe': false,
              'siAudioPath': _siAudio('mosquito_detective_coconut_shell.mp3'),
              'taAudioPath': _taAudio('202'),
            },
            {
              'label': _t('ආවරණය කළ බාල්දිය',
                  ta: 'மூடிய வாளி', en: 'Covered bucket'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/mosquito/covered_bucket.png',
              'safe': true,
              'siAudioPath': _siAudio('mosquito_detective_covered_bucket.mp3'),
              'taAudioPath': _taAudio('203'),
            },
            {
              'label': _t('මල් පෝච්චියේ වතුර',
                  ta: 'பூந்தொட்டி நீர்', en: 'Flower vase water'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/mosquito/flower_vase_water.png',
              'safe': false,
              'siAudioPath': _siAudio('mosquito_detective_flower_vase.mp3'),
              'taAudioPath': _taAudio('204'),
            },
            {
              'label': _t('පිරිසිදු කුණු බක්කිය',
                  ta: 'சுத்தமான குப்பைத்தொட்டி', en: 'Clean bin'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/mosquito/clean_bin.png',
              'safe': true,
              'siAudioPath': _siAudio('mosquito_detective_clean_bin.mp3'),
              'taAudioPath': _taAudio('205'),
            },
          ],
          'promise': _t('මම පරිසරය පිරිසිදුව තබාගන්නම්.',
              ta: 'நான் சுற்றுச்சூழலை சுத்தமாக வைப்பேன்.',
              en: 'I will keep the environment clean.'),
          'promiseImageAsset':
              'assets/images/little_explorer/eco_hero/mosquito/keep_environment_clean.webp',
          'promiseSiAudio': _siAudio('mosquito_detective_promise.mp3'),
          'promiseTaAudio': _taAudio('206'),
        },
      ),

      // ── 8.2 Clean habits ────────────────────────────────────────────────
      ExplorerActivity(
        id: 'clean_habits',
        title: _t('පිරිසිදු පුරුදු',
            ta: 'சுத்தமான பழக்கங்கள்', en: 'Clean Habits'),
        description: _t('වීඩියෝව බලලා, විෂබීජ පැතිරෙන පුරුදු තෝරමු.',
            ta: 'வீடியோவைப் பார்த்து, கிருமி பரவும் பழக்கங்களைத் தேர்வோம்.',
            en: 'Watch the video and pick habits that spread germs.'),
        iconAsset: 'assets/images/little_explorer/eco_hero/clean.jpg',
        type: ExplorerActivityType.ecoMission,
        prompt: _t('හොඳ පිරිසිදුකම් පුරුදු මොනවාද? නරක පුරුදු මොනවාද?',
            ta: 'நல்ல சுத்தப் பழக்கங்கள் என்ன? கெட்ட பழக்கங்கள் என்ன?',
            en: 'What are good hygiene habits? What are bad habits?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Community Awareness and Eco-Friendly Practices',
        evidenceTypes: ['eco_action', 'parent_confirmation', 'observation'],
        requiresAdult: true,
        videoPaths: ['assets/videos/cleaning_scene.mp4'],
        videoNarrationScripts: {
          'ta': [
            'நல்ல சுத்தப் பழக்கங்கள் என்ன? கெட்ட பழக்கங்கள் என்ன?',
          ],
          'en': [
            'What are good hygiene habits? What are bad habits?',
          ],
        },
        siIntroAudio: [
          _siAudio('clean_habits_title.mp3'),
          _siAudio('clean_habits_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('207'), _taAudio('208')],
        data: {
          'videoQuestionAudioPaths': [
            [
              _siAudio('clean_habits_quiz_q1.mp3'),
              _siAudio('good_habit.wav'),
              _siAudio('not_need.wav'),
            ],
            [
              _siAudio('clean_habits_quiz_q2.mp3'),
              _siAudio('bad_habit.wav'),
              _siAudio('good_habit.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('කෑමට කලින් අත් සෝදන එක...',
                  ta: 'சாப்பிடும் முன் கை கழுவுவது...',
                  en: 'Washing hands before eating is...'),
              'questionImageAsset':
                  'assets/images/little_explorer/eco_hero/clean_habits/wash_hands.png',
              'siAudioPath': _siAudio('clean_habits_quiz_q1.mp3'),
              'taAudioPath': _taAudio('210'),
              'options': [
                {
                  'label': _t('හොඳ පුරුද්දක්',
                      ta: 'நல்ல பழக்கம்', en: 'A good habit'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/clean_habits/good.png',
                  'correct': true,
                  'siAudioPath': _siAudio('good_habit.wav'),
                  'taAudioPath': _taAudio('211'),
                },
                {
                  'label':
                      _t('වැදගත් නෑ', ta: 'முக்கியமில்லை', en: 'Not important'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/clean_habits/bad.png',
                  'correct': false,
                  'siAudioPath': _siAudio('not_need.wav'),
                  'taAudioPath': _taAudio('212'),
                },
              ],
            },
            {
              'question': _t('කුණු එහෙට මෙහෙට දැමීම...',
                  ta: 'குப்பையை அங்கும் இங்கும் போடுவது...',
                  en: 'Throwing rubbish everywhere is...'),
              'questionImageAsset':
                  'assets/images/little_explorer/eco_hero/clean_habits/throw_rubbish_everywhere.jpg',
              'siAudioPath': _siAudio('clean_habits_quiz_q2.mp3'),
              'taAudioPath': _taAudio('213'),
              'options': [
                {
                  'label': _t('නරක පුරුද්දක්',
                      ta: 'கெட்ட பழக்கம்', en: 'A bad habit'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/clean_habits/bad.png',
                  'correct': true,
                  'siAudioPath': _siAudio('bad_habit.wav'),
                  'taAudioPath': _taAudio('214'),
                },
                {
                  'label': _t('හොඳයි', ta: 'நல்லது', en: 'Good'),
                  'imageAsset':
                      'assets/images/little_explorer/eco_hero/clean_habits/good.png',
                  'correct': false,
                  'siAudioPath': _siAudio('good_habit.wav'),
                  'taAudioPath': _taAudio('215'),
                },
              ],
            },
          ],
          'mission': _t('විෂබීජ පැතිරෙන නරක පුරුදු තෝරන්න.',
              ta: 'விஷம் பரவும் கெட்ட பழக்கங்களைத் தேர்ந்தெடுங்கள்.',
              en: 'Pick the bad habits that spread germs.'),
          'missionSiAudio': _siAudio('clean_habits_prompt.mp3'),
          'missionTaAudio': _taAudio('209'),
          'choices': [
            {
              'label': _t('අත් සේදීම', ta: 'கை கழுவுதல்', en: 'Washing hands'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/clean_habits/wash_hands.png',
              'safe': true,
              'siAudioPath': _siAudio('clean_habits_choice_washing_hands.mp3'),
              'taAudioPath': _taAudio('216'),
            },
            {
              'label': _t('අත් නොසෝදා කෑම',
                  ta: 'கை கழுவாமல் சாப்பிடுதல்', en: 'Eating without washing'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/clean_habits/don\'t_wash_hands.jpg',
              'safe': false,
              'siAudioPath':
                  _siAudio('clean_habits_choice_don\'t_wash_hands.mp3'),
              'taAudioPath': _taAudio('217'),
            },
            {
              'label': _t('කුණු බක්කියට දැමීම',
                  ta: 'குப்பையை தொட்டியில் போடுதல்',
                  en: 'Putting rubbish in bin'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/clean_habits/throw_in_bin.png',
              'safe': true,
              'siAudioPath':
                  _siAudio('clean_habits_choice_putting_rubbish_in_bin.mp3'),
              'taAudioPath': _taAudio('218'),
            },
            {
              'label': _t('කුණු එහෙට මෙහෙට දැමීම',
                  ta: 'குப்பையை எங்கும் போடுதல்', en: 'Littering'),
              'imageAsset':
                  'assets/images/little_explorer/eco_hero/clean_habits/throw_rubbish_everywhere.jpg',
              'safe': false,
              'siAudioPath':
                  _siAudio('clean_habits_choice_rubbish_everywhere.mp3'),
              'taAudioPath': _taAudio('219'),
            },
          ],
          'promise': _t('මම සෑම විටම අත් සෝදා පිරිසිදුව ඉන්නම්.',
              ta: 'நான் எப்போதும் கை கழுவி சுத்தமாக இருப்பேன்.',
              en: 'I will always wash my hands and stay clean.'),
          'promiseImageAsset':
              'assets/images/little_explorer/eco_hero/clean_habits/promise.jpg',
          'promiseSiAudio': _siAudio('clean_habits_promise.mp3'),
          'promiseTaAudio': _taAudio('220'),
        },
      ),
    ],
  ),

  // ═══════════════════════════════════════════════════════════════════════════
  // 9. STEAM Challenge Lab
  // ═══════════════════════════════════════════════════════════════════════════
  ExplorerZone(
    id: 'steam_lab',
    title: _t('STEAM අභියෝග', ta: 'STEAM சவால்கள்', en: 'STEAM Challenges'),
    englishTitle: 'STEAM Challenge Lab',
    icon: '🧪',
    color: 0xFF5E35B1,
    imageAsset: 'assets/images/little_explorer/steam.png',
    description: _t(
      'අසමු, හිතමු, හදමු, පරීක්ෂා කරමු, නැවත හොඳ කරමු.',
      ta: 'கேட்போம், யோசிப்போம், செய்வோம், சோதிப்போம், மேம்படுத்துவோம்.',
      en: 'Ask, imagine, create, test and improve.',
    ),
    siIntroAudioPaths: [
      _siAudio('steam_lab_title.mp3'),
    ],
    taIntroAudioPaths: [_taAudio('221'), _taAudio('222')],
    activities: [
      ExplorerActivity(
        id: 'build_bridge',
        title:
            _t('පාලමක් හදමු', ta: 'ஒரு பாலம் கட்டுவோம்', en: 'Build a Bridge'),
        description: _t('කූරු සහ බ්ලොක් වලින් ශක්තිමත් පාලමක් හදමු.',
            ta: 'குச்சிகள் அல்லது பிளாக்கில் வலிமையான பாலம் கட்டுவோம்.',
            en: 'Let\'s build a strong bridge using sticks and blocks.'),
        iconAsset: 'assets/images/little_explorer/steam/bridge.jpg',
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
        videoNarrationScripts: {
          'ta': [
            'அய்யோ! டெடி ஆற்றைக் கடக்க முடியவில்லை. நாம் டெடிக்கு ஒரு பாலம் கட்டலாமா?',
            'நமக்கு பிளாக்குகள் வேண்டும். ஐஸ்கிரீம் குச்சிகள் வேண்டும். ஒரு குட்டி பொம்மை வேண்டும்.',
            'முதலில் பாலத்தின் இரு பக்கங்களையும் செய்வோம். இரண்டு பிளாக்குகளை நன்றாக வைப்போம்.',
            'இப்போது ஐஸ்கிரீம் குச்சிகளை மேலே வைப்போம். மெதுவாக வைப்போம். நன்றாக வைப்போம். சமமாக வைப்போம்.',
          ],
          'en': [
            'Oh no! Teddy cannot cross the river. Shall we build a bridge for Teddy?',
            'We need blocks. We need ice-cream sticks. We need a small toy.',
            'First, let\'s make the two sides of the bridge. Let\'s place two blocks nicely.',
            'Now let\'s put the ice-cream sticks on top. Put them slowly. Put them nicely. Put them evenly.',
          ],
        },
        siIntroAudio: [
          _siAudio('build_bridge_title.mp3'),
          _siAudio('build_bridge_prompt.mp3')
        ],
        taIntroAudio: [_taAudio('223'), _taAudio('224')],
        data: {
          'titleSiAudio': _siAudio('build_bridge_title.mp3'),
          'promptSiAudio': _siAudio('build_bridge_prompt.mp3'),
          'completionSiAudio': _siAudio('ui_strings/challenge_complete.mp3'),
          'videoQuestionAudioPaths': [
            [
              _siAudio('build_bridge_quiz_q1.mp3'),
              _siAudio('built_well.wav'),
              _siAudio('built_quickly.wav'),
            ],
            [
              _siAudio('build_bridge_quiz_q2_.mp3'),
              _siAudio('build_again.wav'),
              _siAudio('give_up.wav'),
            ],
          ],
          'videoQuestions': [
            {
              'question': _t('පාලමක් ශක්තිමත් වෙන්නේ...',
                  ta: 'பாலம் வலிமையாவது...',
                  en: 'A bridge becomes strong when...'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/bridge_becomes_strong.png',
              'siAudioPath': _siAudio('build_bridge_quiz_q1.mp3'),
              'taAudioPath': _taAudio('225'),
              'options': [
                {
                  'label': _t('හොඳට හදුවොත්',
                      ta: 'நன்றாக கட்டினால்', en: 'Built well'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/built_well.png',
                  'correct': true,
                  'siAudioPath': _siAudio('built_well.wav'),
                  'taAudioPath': _taAudio('226'),
                },
                {
                  'label': _t('ඉක්මනින් හැදුවොත්',
                      ta: 'வேகமாக கட்டினால்', en: 'Built quickly'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/built_quickly.png',
                  'correct': false,
                  'siAudioPath': _siAudio('built_quickly.wav'),
                  'taAudioPath': _taAudio('227'),
                },
              ],
            },
            {
              'question': _t('පාලම වැටුණොත් අපි...',
                  ta: 'பாலம் விழுந்தால் நாம்...',
                  en: 'If the bridge falls we...'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/bridge_falls.png',
              'siAudioPath': _siAudio('build_bridge_quiz_q2_.mp3'),
              'taAudioPath': _taAudio('228'),
              'options': [
                {
                  'label': _t('නැවත හදමු',
                      ta: 'மீண்டும் கட்டுவோம்', en: 'Build again'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/build_again.png',
                  'correct': true,
                  'siAudioPath': _siAudio('build_again.wav'),
                  'taAudioPath': _taAudio('229'),
                },
                {
                  'label': _t('නවත්වමු', ta: 'நிறுத்துவோம்', en: 'Give up'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/give_up.png',
                  'correct': false,
                  'siAudioPath': _siAudio('give_up.wav'),
                  'taAudioPath': _taAudio('230'),
                },
              ],
            },
          ],
          'materials': [
            {
              'text': _t('බ්ලොක්', ta: 'பிளாக்குகள்', en: 'Blocks'),
              'imageAsset': 'assets/images/little_explorer/steam/blocks.png',
              'siAudioPath': _siAudio('build_bridge_material_block.mp3'),
              'taAudioPath': _taAudio('231'),
            },
            {
              'text': _t('අයිස්ක්‍රීම් කූරු',
                  ta: 'ஐஸ்கிரீம் குச்சிகள்', en: 'Ice-cream sticks'),
              'imageAsset': 'assets/images/little_explorer/steam/sticks.png',
              'siAudioPath':
                  _siAudio('build_bridge_material_icecream_sticks.mp3'),
              'taAudioPath': _taAudio('232'),
            },
            {
              'text': _t('කඩදාසි', ta: 'காகிதம்', en: 'Paper'),
              'imageAsset': 'assets/images/little_explorer/steam/paper.webp',
              'taAudioPath': _taAudio('233'),
            },
            {
              'text': _t('කුඩා සෙල්ලම් වස්තුවක්',
                  ta: 'சிறிய பொம்மை', en: 'A small toy'),
              'imageAsset': 'assets/images/little_explorer/steam/toy.png',
              'siAudioPath': _siAudio('build_bridge_material_small_toy.mp3'),
              'taAudioPath': _taAudio('234'),
            },
          ],
          'steps': [
            {
              'text': _t('පාලමක් කොහොමද හදන්නේ කියලා හිතන්න.',
                  ta: 'பாலத்தை எப்படி கட்டுவது என்று யோசியுங்கள்.',
                  en: 'Think about how to build the bridge.'),
              'imageAsset': 'assets/images/little_explorer/steam/step_01.png',
              'siAudioPath': _siAudio('build_bridge_step_1.mp3'),
              'taAudioPath': _taAudio('235'),
            },
            {
              'text': _t('බ්ලොක් සහ කූරු භාවිතයෙන් හදන්න.',
                  ta: 'பிளாக்குகள் அல்லது குச்சிகளைப் பயன்படுத்தி கட்டுங்கள்.',
                  en: 'Build using blocks and sticks.'),
              'imageAsset': 'assets/images/little_explorer/steam/step_02.png',
              'siAudioPath': _siAudio('build_bridge_step_2.mp3'),
              'taAudioPath': _taAudio('236'),
            },
            {
              'text': _t('කුඩා සෙල්ලම් වස්තුවක් මත තබා බලන්න.',
                  ta: 'ஒரு சிறிய பொம்மையை மேல் வைத்து பாருங்கள்.',
                  en: 'Place a small toy on top to test.'),
              'imageAsset': 'assets/images/little_explorer/steam/step_03.png',
              'siAudioPath': _siAudio('build_bridge_step_3.mp3'),
            },
            {
              'text': _t('වැටුණොත් තවත් ශක්තිමත් කරලා නැවත බලන්න.',
                  ta: 'விழுந்தால் மேலும் வலுவாக்கி மீண்டும் பாருங்கள்.',
                  en: 'If it falls, make it stronger and try again.'),
              'imageAsset': 'assets/images/little_explorer/steam/step_04.png',
              'siAudioPath': _siAudio('build_bridge_step_4.mp3'),
            },
          ],
          'share': {
            'text': _t('මගේ පාලම හදන්න භාවිත කළ කෑලි ගණන් කරමි.',
                ta: 'என் பாலத்தை கட்ட பயன்படுத்திய துண்டுகளை எண்ணுவேன்.',
                en: 'I\'ll count the pieces I used to build my bridge.'),
            'siAudioPath': _siAudio('build_bridge_share.mp3'),
            'imageAsset': 'assets/images/little_explorer/steam/share.png',
          },
        },
      ),

      // ── 9.2 Build the tallest tower ─────────────────────────────────────
      // Video-led challenges: the 10-second clip shows the whole activity, and
      // the pages after it are picture-first (photo per step, emoji per
      // material, emoji answer options) with only a very short line of text —
      // 3-6 year olds follow the pictures and the narration, not the words.
      // Sinhala voice-over clips are not recorded yet, so no `siAudioPath`
      // keys here; see LITTLE_EXPLORER_DUBBING_SCRIPT.md for the lines to
      // record and the filenames to drop in.
      ExplorerActivity(
        id: 'tallest_tower',
        title: _t('උසම කුළුණ හදමු',
            ta: 'உயரமான கோபுரம் கட்டுவோம்', en: 'Build the Tallest Tower'),
        tileLabel: _t('කුළුණ', ta: 'கோபுரம்', en: 'Tower'),
        description: _t('බ්ලොක් වලින් උස කුළුණක් හදමු.',
            ta: 'பிளாக்குகளால் உயரமான கோபுரம் கட்டுவோம்.',
            en: 'Let\'s build a tall tower with blocks.'),
        iconAsset: 'assets/images/little_explorer/steam/tower_icon.jpg',
        type: ExplorerActivityType.steamChallenge,
        prompt: _t('කොච්චර උසට හදන්න පුළුවන්ද බලමු!',
            ta: 'எவ்வளவு உயரமாக கட்ட முடியும் என்று பார்ப்போம்!',
            en: 'Let\'s see how tall we can build!'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['photo_evidence', 'measurement', 'teacher_observation'],
        requiresAdult: false,
        videoPaths: ['assets/videos/steam/build_the_tallest_tower.mp4'],
        videoNarrationScripts: {
          'ta': [
            'பிளாக்குகள், குழாய்கள், கோப்பைகள்! எவ்வளவு உயரமான கோபுரம் கட்ட முடியும்? பெரியவை கீழே, சிறியவை மேலே. ஆடுகிறது... ஆனால் விழவில்லை! பலே!',
          ],
          'en': [
            'Blocks, tubes and cups! How tall can we build? Big ones at the bottom, small ones on top. It wobbles… but it stays up! Hooray!',
          ],
        },
        data: {
          'completionSiAudio': _siAudio('ui_strings/challenge_complete.mp3'),
          'videoQuestions': [
            {
              'question': _t('ලොකු බ්ලොක් තියන්නේ කොහෙද?',
                  ta: 'பெரிய பிளாக்குகளை எங்கே வைப்பது?',
                  en: 'Where do the big blocks go?'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/tower_step_2.jpg',
              'options': [
                {
                  'label': _t('යටින්', ta: 'கீழே', en: 'At the bottom'),
                  'imageAsset': 'assets/images/little_explorer/steam/below.png',
                  'correct': true,
                },
                {
                  'label': _t('උඩින්', ta: 'மேலே', en: 'On top'),
                  'imageAsset': 'assets/images/little_explorer/steam/up.png',
                  'correct': false,
                },
              ],
            },
            {
              'question': _t('කුළුණ වැටුණොත් අපි...',
                  ta: 'கோபுரம் விழுந்தால் நாம்...',
                  en: 'If the tower falls, we...'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/failed_block.png',
              'options': [
                {
                  'label': _t('නැවත හදමු',
                      ta: 'மீண்டும் கட்டுவோம்', en: 'Build again'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/rebuild.jpg',
                  'correct': true,
                },
                {
                  'label': _t('නවත්වමු', ta: 'நிறுத்துவோம்', en: 'Give up'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/stop_build.jpg',
                  'correct': false,
                },
              ],
            },
          ],
          'materials': [
            {
              'text': _t('බ්ලොක්', ta: 'பிளாக்குகள்', en: 'Blocks'),
              'imageAsset': 'assets/images/little_explorer/steam/blocks.png',
            },
            {
              'text':
                  _t('කඩදාසි රෝල්', ta: 'காகிதக் குழாய்கள்', en: 'Paper tubes'),
              'imageAsset': 'assets/images/little_explorer/steam/tubes.jpg',
            },
            {
              'text': _t('කෝප්ප', ta: 'கோப்பைகள்', en: 'Cups'),
              'imageAsset': 'assets/images/little_explorer/steam/cups.jpg',
            },
          ],
          'steps': [
            {
              'text': _t('හදන දේවල් එකතු කරන්න.',
                  ta: 'பொருட்களை சேகரியுங்கள்.',
                  en: 'Gather your building things.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/tower_step_1.jpg',
            },
            {
              'text': _t('ලොකු බ්ලොක් යටින් තියන්න.',
                  ta: 'பெரிய பிளாக்குகளை கீழே வையுங்கள்.',
                  en: 'Put the big blocks at the bottom.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/tower_step_2.jpg',
            },
            {
              'text': _t('එකක් උඩ එකක් තියන්න.',
                  ta: 'ஒன்றின் மேல் ஒன்றாக வையுங்கள்.',
                  en: 'Stack one on top of another.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/tower_step_3.jpg',
            },
            {
              'text': _t('වැටුණොත් නැවත හදන්න!',
                  ta: 'விழுந்தால் மீண்டும் கட்டுங்கள்!',
                  en: 'If it falls, build it again!'),
              'imageAsset':
                  'assets/images/little_explorer/steam/tower_step_4.jpg',
            },
          ],
          'share': {
            'text': _t('මගේ කුළුණේ කෑලි ගණන් කරමි.',
                ta: 'என் கோபுரத்தின் துண்டுகளை எண்ணுவேன்.',
                en: 'I\'ll count the pieces in my tower.'),
            'imageAsset': 'assets/images/little_explorer/steam/tower_share.jpg',
          },
        },
      ),

      // ── 9.3 Colour mixing lab ───────────────────────────────────────────
      ExplorerActivity(
        id: 'colour_mixing',
        title: _t('පාට මිශ්‍ර කරමු',
            ta: 'வண்ணங்களை கலப்போம்', en: 'Colour Mixing Lab'),
        tileLabel: _t('පාට', ta: 'வண்ணம்', en: 'Colours'),
        description: _t('පාට දෙකක් මිශ්‍ර කරලා අලුත් පාටක් හදමු.',
            ta: 'இரண்டு வண்ணங்களை கலந்து புதிய வண்ணம் செய்வோம்.',
            en: 'Let\'s mix two colours and make a new one.'),
        iconAsset: 'assets/images/little_explorer/steam/colour_icon.jpg',
        type: ExplorerActivityType.steamChallenge,
        prompt: _t('කහ සහ නිල් මිශ්‍ර කළොත් මොකද වෙන්නේ?',
            ta: 'மஞ்சளும் நீலமும் கலந்தால் என்ன ஆகும்?',
            en: 'What happens if we mix yellow and blue?'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: [
          'photo_evidence',
          'creative_expression',
          'teacher_observation'
        ],
        requiresAdult: true,
        videoPaths: ['assets/videos/steam/colour_mixing_lab.mp4'],
        videoNarrationScripts: {
          'ta': [
            'புதிய வண்ணம் ஒன்று செய்ய முடியுமா? முதலில் கொஞ்சம் மஞ்சள். பிறகு கொஞ்சம் நீலம். இப்போது நன்றாக கலப்போம். பாருங்கள்! பச்சை!',
          ],
          'en': [
            'Can we make a new colour? First a little yellow. Then a little blue. Now let\'s mix and mix. Look! Green!',
          ],
        },
        data: {
          'completionSiAudio': _siAudio('ui_strings/challenge_complete.mp3'),
          'videoQuestions': [
            {
              'question': _t('කහ සහ නිල් මිශ්‍ර කළොත්?',
                  ta: 'மஞ்சளும் நீலமும் கலந்தால்?',
                  en: 'Yellow mixed with blue makes?'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/colour_step_2.jpg',
              'options': [
                {
                  'label': _t('කොළ', ta: 'பச்சை', en: 'Green'),
                  'imageAsset': 'assets/images/little_explorer/steam/green.png',
                  'correct': true,
                },
                {
                  'label': _t('රතු', ta: 'சிவப்பு', en: 'Red'),
                  'imageAsset': 'assets/images/little_explorer/steam/red.png',
                  'correct': false,
                },
              ],
            },
            {
              'question': _t('පාට කලවම් කරන්නේ මොකෙන්ද?',
                  ta: 'வண்ணங்களை எதனால் கலப்பது?',
                  en: 'What do we mix the paint with?'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/colour_step_3.jpg',
              'options': [
                {
                  'label': _t('බුරුසුවෙන්', ta: 'தூரிகையால்', en: 'A brush'),
                  'imageAsset': 'assets/images/little_explorer/steam/brush.png',
                  'correct': true,
                },
                {
                  'label': _t('අතින්', ta: 'கையால்', en: 'Our hands'),
                  'imageAsset': 'assets/images/little_explorer/steam/hand.png',
                  'correct': false,
                },
              ],
            },
          ],
          'materials': [
            {
              'text': _t('කහ පාට', ta: 'மஞ்சள் வண்ணம்', en: 'Yellow paint'),
              'imageAsset': 'assets/images/little_explorer/steam/yellow.png',
            },
            {
              'text': _t('නිල් පාට', ta: 'நீல வண்ணம்', en: 'Blue paint'),
              'imageAsset': 'assets/images/little_explorer/steam/blue.png',
            },
            {
              'text': _t('බුරුසුව', ta: 'தூரிகை', en: 'A brush'),
              'imageAsset': 'assets/images/little_explorer/steam/brush.png',
            },
            {
              'text': _t('තැටියක්', ta: 'ஒரு தட்டு', en: 'A plate'),
              'imageAsset': 'assets/images/little_explorer/steam/plate.png',
            },
          ],
          'steps': [
            {
              'text': _t('කහ පාට ටිකක් දාන්න.',
                  ta: 'கொஞ்சம் மஞ்சள் வையுங்கள்.',
                  en: 'Put a little yellow paint.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/colour_step_1.jpg',
            },
            {
              'text': _t('නිල් පාට ටිකක් දාන්න.',
                  ta: 'கொஞ்சம் நீலம் வையுங்கள்.',
                  en: 'Put a little blue paint.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/colour_step_2.jpg',
            },
            {
              'text': _t('බුරුසුවෙන් කලවම් කරන්න.',
                  ta: 'தூரிகையால் கலக்குங்கள்.', en: 'Mix it with the brush.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/colour_step_3.jpg',
            },
            {
              'text': _t('බලන්න! අලුත් පාටක්!',
                  ta: 'பாருங்கள்! புதிய வண்ணம்!', en: 'Look! A new colour!'),
              'imageAsset':
                  'assets/images/little_explorer/steam/colour_step_4.jpg',
            },
          ],
          'share': {
            'text': _t('මම හැදූ අලුත් පාට කියන්නම්.',
                ta: 'நான் செய்த புதிய வண்ணத்தை சொல்வேன்.',
                en: 'I\'ll tell the new colour I made.'),
            'imageAsset':
                'assets/images/little_explorer/steam/colour_share.jpg',
          },
        },
      ),

      // ── 9.4 Ramp race ───────────────────────────────────────────────────
      ExplorerActivity(
        id: 'ramp_race',
        title: _t('බෑවුම් රේස් එක', ta: 'சரிவு பந்தயம்', en: 'Ramp Race'),
        tileLabel: _t('රේස්', ta: 'பந்தயம்', en: 'Race'),
        description: _t('පොත් සහ කාඩ්බෝඩ් වලින් බෑවුමක් හදලා කාර් යවමු.',
            ta: 'புத்தகங்களும் அட்டையும் கொண்டு சரிவு செய்து கார் விடுவோம்.',
            en: 'Let\'s make a ramp with books and cardboard and race cars.'),
        iconAsset: 'assets/images/little_explorer/steam/ramp_icon.jpg',
        type: ExplorerActivityType.steamChallenge,
        prompt: _t('කාර් එක බෑවුමෙන් පහළට යවමු!',
            ta: 'காரை சரிவில் கீழே விடுவோம்!',
            en: 'Let\'s send the car down the ramp!'),
        learningArea: 'Environmental Exploration',
        subArea: 'Inquiring Mind',
        evidenceTypes: ['photo_evidence', 'measurement', 'teacher_observation'],
        requiresAdult: false,
        videoPaths: ['assets/videos/steam/ramp_race.mp4'],
        videoNarrationScripts: {
          'ta': [
            'புத்தகங்களின் மேல் அட்டையை சாய்த்து வைப்போம் — ஒரு சரிவு! இப்போது காரை மேலே இருந்து விடுவோம். ஓடுகிறது! சரிவு உயரமானால் கார் வேகமாக ஓடும்!',
          ],
          'en': [
            'Let\'s lean the cardboard on some books — a ramp! Now let the car go from the top. It rolls! The higher the ramp, the faster the car!',
          ],
        },
        data: {
          'completionSiAudio': _siAudio('ui_strings/challenge_complete.mp3'),
          'videoQuestions': [
            {
              'question': _t('කාර් එක යන්නේ කොහාටද?',
                  ta: 'கார் எங்கே செல்கிறது?',
                  en: 'Which way does the car go?'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/ramp_step_3.jpg',
              'options': [
                {
                  'label': _t('පහළට', ta: 'கீழே', en: 'Down'),
                  'imageAsset': 'assets/images/little_explorer/steam/below.png',
                  'correct': true,
                },
                {
                  'label': _t('උඩට', ta: 'மேலே', en: 'Up'),
                  'imageAsset': 'assets/images/little_explorer/steam/up.png',
                  'correct': false,
                },
              ],
            },
            {
              'question': _t('බෑවුම උස වැඩි වුණොත් කාර් එක...',
                  ta: 'சரிவு உயரமானால் கார்...',
                  en: 'If the ramp is higher, the car...'),
              'questionImageAsset':
                  'assets/images/little_explorer/steam/ramp_step_4.jpg',
              'options': [
                {
                  'label':
                      _t('වේගෙන් යයි', ta: 'வேகமாக ஓடும்', en: 'Goes faster'),
                  'imageAsset':
                      'assets/images/little_explorer/steam/faster.png',
                  'correct': true,
                },
                {
                  'label': _t('නවතී', ta: 'நின்றுவிடும்', en: 'Stops'),
                  'imageAsset': 'assets/images/little_explorer/steam/stop.png',
                  'correct': false,
                },
              ],
            },
          ],
          'materials': [
            {
              'text': _t('පොත්', ta: 'புத்தகங்கள்', en: 'Books'),
              'imageAsset': 'assets/images/little_explorer/steam/books.png',
            },
            {
              'text': _t('කාඩ්බෝඩ්', ta: 'அட்டை', en: 'Cardboard'),
              'imageAsset': 'assets/images/little_explorer/steam/cardboard.png',
            },
            {
              'text':
                  _t('සෙල්ලම් කාර්', ta: 'விளையாட்டு கார்கள்', en: 'Toy cars'),
              'imageAsset': 'assets/images/little_explorer/steam/toy.png',
            },
          ],
          'steps': [
            {
              'text': _t('පොත් ටිකක් ගොඩ ගසන්න.',
                  ta: 'சில புத்தகங்களை அடுக்குங்கள்.',
                  en: 'Stack up some books.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/ramp_step_1.jpg',
            },
            {
              'text': _t('කාඩ්බෝඩ් එක හේත්තු කරන්න.',
                  ta: 'அட்டையை சாய்த்து வையுங்கள்.',
                  en: 'Lean the cardboard on them.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/ramp_step_2.jpg',
            },
            {
              'text': _t('කාර් එක උඩින් අත් අරින්න.',
                  ta: 'காரை மேலிருந்து விடுங்கள்.',
                  en: 'Let the car go from the top.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/ramp_step_3.jpg',
            },
            {
              'text': _t('උස වැඩි කරලා නැවත බලන්න.',
                  ta: 'இன்னும் உயரமாக்கி மீண்டும் பாருங்கள்.',
                  en: 'Make it higher and try again.'),
              'imageAsset':
                  'assets/images/little_explorer/steam/ramp_step_4.jpg',
            },
          ],
          'share': {
            'text': _t('වේගෙන් ගියේ මොන කාර් එකද කියන්නම්.',
                ta: 'எந்த கார் வேகமாக ஓடியது என்று சொல்வேன்.',
                en: 'I\'ll tell which car went faster.'),
            'imageAsset': 'assets/images/little_explorer/steam/ramp_share.jpg',
          },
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

const _explorerPrefsKeyPrefix = 'explorer_completed_activities';

/// The source tag used when posting Little Explorer completions to the
/// generic `/activities` backend (see `recordLearningCompletion`) — also
/// used here to filter that same child's progress back out on load.
const _explorerSource = 'little_explorer';

/// Local cache key is scoped per child so one device with multiple kid
/// profiles never shows one child's stars/checkmarks to another.
String _explorerPrefsKeyFor(String? childId) => childId == null
    ? _explorerPrefsKeyPrefix
    : '${_explorerPrefsKeyPrefix}_$childId';

Future<void> saveExplorerProgress() async {
  final childId = await AuthService().activeChildId();
  final prefs = await SharedPreferences.getInstance();
  final completed = <String>[];
  for (final zone in littleExplorerZones) {
    for (final activity in zone.activities) {
      if (activity.isCompleted) completed.add(activity.id);
    }
  }
  await prefs.setStringList(_explorerPrefsKeyFor(childId), completed);
}

/// Restores which activities the *active child* has completed. Tries the
/// backend first (the source of truth, and what keeps status correct across
/// devices/re-installs), falling back to the last-synced local cache for
/// that same child when offline. Always resets in-memory state first so a
/// previously active child's progress never leaks onto a freshly switched
/// child.
Future<void> loadExplorerProgress() async {
  for (final zone in littleExplorerZones) {
    for (final activity in zone.activities) {
      activity.isCompleted = false;
    }
  }

  final authService = AuthService();
  final childId = await authService.activeChildId();
  if (childId == null) return;

  final prefs = await SharedPreferences.getInstance();
  Set<String> ids;
  try {
    final progress = await LearningProgressService(authService: authService)
        .fetchProgress(childId);
    ids = progress
        .where((p) => p.source == _explorerSource && p.completed)
        .map((p) => p.activityId)
        .toSet();
    await prefs.setStringList(_explorerPrefsKeyFor(childId), ids.toList());
  } catch (_) {
    ids = (prefs.getStringList(_explorerPrefsKeyFor(childId)) ?? const [])
        .toSet();
  }

  for (final zone in littleExplorerZones) {
    for (final activity in zone.activities) {
      if (ids.contains(activity.id)) activity.isCompleted = true;
    }
  }
}
