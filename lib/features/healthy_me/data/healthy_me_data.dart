import '../models/health_activity.dart';
import '../models/health_module.dart';

final List<HealthModule> healthyMeModules = [
  // Module 1: Handwashing Hero
  HealthModule(
    id: 'handwashing_hero',
    title: 'Handwashing Hero',
    sinhalaTitle: 'අත් සෝදමු',
    icon: '🫧',
    description: 'නිවැරදිව අත් සෝදා පිරිසිදු වෙන ආකාරය ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'handwash_storybook',
        title: 'කතන්දරය: පිරිසිදු හාවා 🐰',
        description: 'මිදුලේ සෙල්ලම් කර ආ පසු අත් සේදීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අපි අද සෙල්ලම් කරන්න ගිහින් ආවම අත් හෝදන්න අමතක වුණ හාවා පැටියාගේ කතන්දරය කියවමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰🏡',
              'text':
                  'චූටි හාවා පැටියා යාළුවොත් එක්ක එකතු වෙලා හවස් වරුවේ මිදුලේ සෙල්ලම් කරලා ගෙදර ආවා.'
            },
            {
              'emoji': '🖐️🦠',
              'text':
                  'නමුත් සෙල්ලම් කරපු නිසා හාවා පැටියාගේ අත් දෙකේම මඩ ගෑවිලා, විෂබීජ පිරිලා තිබුණා.'
            },
            {
              'emoji': '🧼🚿',
              'text':
                  'අත් හෝදන්නේ නැතුව කෑම කන්න හදද්දී අම්මා කිව්වා, "මුලින්ම සබන් ගාලා අත් හෝදලා එන්න" කියලා.'
            },
            {
              'emoji': '💦✨',
              'text':
                  'හාවා පැටියා සබන් ගාලා හොඳින් අත් දෙක අතුල්ලා සෝදා ගත්තා. විෂබීජ හැමෝම වතුරෙන් සේදිලා ගියා!'
            },
            {
              'emoji': '❓',
              'text':
                  'හාවා පැටියා මිදුලේ සෙල්ලම් කරලා ආවම කෑම කන්න කලින් මුලින්ම කරන්න ඕනේ මොකක්ද?',
              'choices': [
                {
                  'text': 'ඉක්මනින්ම කෑම කනවා 🍌',
                  'imagePath': 'assets/images/bunny_eating_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, අපිරිසිදු අත්වලින් කෑවොත් බඩේ අමාරු හැදෙන්න පුළුවන්.'
                },
                {
                  'text': 'සබන් ගාලා අත් සෝදනවා 🧼',
                  'imagePath': 'assets/images/bunny_wash_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'හරිම ශෝක්! සබන් ගාලා අත් හෝදන එක තමයි නිවැරදිම ක්‍රමය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'handwash_dirty_hands_storybook',
        title: 'කතන්දරය: අපිරිසිදු අත් සහ බඩේ අමාරුව 🤢',
        description: 'අපිරිසිදු අත්වලින් කෑම කෑමේ ආදීන පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, සෙෙල්ලම් කරලා ඇවිත් අත් නොසෝදා කෑම කාපු බනී පැටියාට සිද්ධ වුණු දේ අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🧑‍🤝‍🧑⚽',
              'text':
                  'චූටි බනී පැටියා අක්කා එක්ක මිදුලේ පස් කඳු හාරමින් බෝල සෙල්ලම් කළා.'
            },
            {
              'emoji': '🖐️🤢',
              'text':
                  'බනී පැටියාගේ අත්වල පස් සහ අඳුරු විෂබීජ ගොඩක් ගෑවිලා තිබුණා.'
            },
            {
              'emoji': '🥪😋',
              'text':
                  'බනී පැටියා අත් හෝදන්නේ නැතුව සාලේ තිබුණු සැන්ඩ්විච් එකක් කන්න හැදුවා.'
            },
            {
              'emoji': '🧼💦',
              'text':
                  'අක්කා බනීගේ අතින් අල්ලගෙන සබන් සහ වතුර දාලා හොඳින් සෝදා හැරියා. දැන් අත් පිරිසිදුයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපිරිසිදු අත්වලින් කෑම කෑවොත් අපට මොන වගේ ලෙඩක් හැදෙන්න පුළුවන්ද?',
              'choices': [
                {
                  'text': 'තද බඩේ අමාරුවක් 🤢',
                  'imagePath': 'assets/images/bunny_stomachache_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! අපිරිසිදු අත්වල ඇති විෂබීජ බඩට ගොස් බඩේ අමාරු හැදෙන්න පුළුවන්.'
                },
                {
                  'text': 'කන් කැක්කුමක් 👂',
                  'imagePath': 'assets/images/bunny_earache_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, අපිරිසිදු අත්වලින් කෑවොත් හැදෙන්නේ බඩේ අමාරුවක්.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'handwash_steps_sequence',
        title: 'ක්‍රියාකාරකම: අත් සෝදන පියවර 🧼',
        description: 'නිවැරදිව අත් සෝදන පියවර පිළිවෙළට සකසන්න.',
        gameType: HealthGameType.sequence,
        voicePrompt: 'පැටියෝ, අපි අත් සෝදන නිවැරදි පියවර පිළිවෙළට සකසමුද?',
        gameData: {
          'steps': [
            {
              'id': 'step1',
              'text': 'අත් දෙක වතුරෙන් තෙත් කර සබන් ගාන්න. 🧼',
              'correctOrder': 0,
            },
            {
              'id': 'step2',
              'text': 'අත්ල සහ ඇඟිලි හොඳින් අතුල්ලන්න. 🖐️',
              'correctOrder': 1,
            },
            {
              'id': 'step3',
              'text': 'නියපොතු සහ අත්වල පිටුපස පිරිසිදු කරන්න. ✨',
              'correctOrder': 2,
            },
            {
              'id': 'step4',
              'text': 'පිරිසිදු ජලයෙන් අත් හොඳින් සෝදා හරින්න. 💦',
              'correctOrder': 3,
            },
            {
              'id': 'step5',
              'text': 'පිරිසිදු තුවායකින් අත් පිසදා වේලන්න. 🧣',
              'correctOrder': 4,
            },
          ]
        },
      ),
    ],
  ),

  // Module 2: Bright Smile
  HealthModule(
    id: 'bright_smile',
    title: 'Bright Smile',
    sinhalaTitle: 'දත් මදින්න',
    icon: '😁',
    description: 'දත් මදින නිවැරදි පිළිවෙළ ඉගෙන ගෙන ලස්සන සිනහවක් ලබා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'brush_teeth_storybook',
        title: 'කතන්දරය: කම්මැලි සිංහ පැටියා 🦁',
        description: 'දිනපතා දත් මැදීමේ වැදගත්කම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දත් මදින්න කම්මැලි වෙලා දතක් රිදුණු සිංහ පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦁🍬',
              'text':
                  'සිංහ පැටියා හැමදාම රෑට පැණිරස ටොෆි කාලා දත් මදින්නේ නැතුව නිදි යන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🦷😢',
              'text':
                  'දවසක් උදේ සිංහ පැටියා ඇහැරෙනකොට දතක් පණුවෝ කාලා තදින් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🪥🥛',
              'text':
                  'දොස්තර අලි මාමා කිව්වා, "උදේ සහ රෑට දත් මැද්දොත් දත් රිදෙන්නේ නැහැ" කියලා දත් මදින හැටි කියා දුන්නා.'
            },
            {
              'emoji': '✨😁',
              'text':
                  'එදා ඉඳන් සිංහ පැටියා උදේ සහ රෑට නොවරදවාම දත් මැද්දා. දැන් එයාට ලස්සන සුදු දත් තියෙනවා!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ දත් නීරෝගීව සහ ශක්තිමත්ව තියාගන්න දිනකට කී පාරක් දත් මදින්න ඕනෙද?',
              'choices': [
                {
                  'text': 'එක් වරක් පමණක් 🪥',
                  'imagePath': 'assets/images/lion_one_finger.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, දවසකට එක පාරක් විතරක් මදි. හොඳින් දත් ආරක්ෂා කරන්න තව පාරක් මදින්න ඕනේ.'
                },
                {
                  'text': 'දෙපාරක් (උදේ සහ රෑ) 🪥🪥',
                  'imagePath': 'assets/images/lion_two_fingers.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! හැමදාම උදේ අවදි වූ පසු සහ රෑ නින්දට පෙර දත් මැදිය යුතුමයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'brush_teeth_dentist_storybook',
        title: 'කතන්දරය: දන්ත වෛද්‍ය හාවා සහ කැරට් 🥕',
        description: 'නීරෝගී දත් සහ වෛද්‍ය හමුව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දත් මදින්න අදිමදි කරලා දතක් රිදුණු රෝසි හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰🥕',
              'text':
                  'රෝසි හාවා පැටියා හැමදාම කැරට් කන්න ආස වුණත් දත් මදින්න කම්මැලි කළා.'
            },
            {
              'emoji': '🦷😢',
              'text': 'දවසක් කැරට් හපද්දී රෝසිගේ දතක් තදින් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🏥👩‍⚕️',
              'text':
                  'අම්මා රෝසිව දන්ත වෛද්‍ය බකමූණා ළඟට එක්ක ගියා. වෛද්‍යතුමා දත පිරිසිදු කර බේත් දැම්මා.'
            },
            {
              'emoji': '🪥✨',
              'text':
                  'වෛද්‍යතුමා කිව්වා දිනපතා දෙවරක් දත් මැද්දොත් දත් ශක්තිමත් වෙනවා කියලා. රෝසි සතුටින් දත් මැද්දා.'
            },
            {
              'emoji': '❓',
              'text':
                  'නිතරම පැණිරස ටොෆි, චොක්ලට් කෑවොත් අපේ දත්වලට මොකද වෙන්නේ?',
              'choices': [
                {
                  'text': 'දත් සුදු වී ලස්සන වීම ✨',
                  'imagePath': 'assets/images/bunny_smiling_teeth.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, පැණිරස කෑමවලින් දත් සුදු වෙන්නේ නැහැ.'
                },
                {
                  'text': 'දත් පණුවෝ කාලා දිරා යාම 🦷',
                  'imagePath': 'assets/images/bunny_toothache.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! පැණිරස කෑමවලින් දත් දිරා යන නිසා දවසට දෙපාරක් දත් මදින්න ඕනේ.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'brush_teeth_steps_sequence',
        title: 'ක්‍රියාකාරකම: දත් මදින පියවර 🪥',
        description: 'නිවැරදිව දත් මදින පියවර පිළිවෙළට සකසන්න.',
        gameType: HealthGameType.sequence,
        voicePrompt: 'පැටියෝ, අපි දත් මදින නිවැරදි පියවර පිළිවෙළට සකසමුද?',
        gameData: {
          'steps': [
            {
              'id': 'step1',
              'text': 'දත් බුරුසුවට දන්තාලේප ස්වල්පයක් දමන්න. 🪥',
              'correctOrder': 0,
            },
            {
              'id': 'step2',
              'text': 'මුල් දත් සහ උඩ දත් රවුමට මදින්න. 😁',
              'correctOrder': 1,
            },
            {
              'id': 'step3',
              'text': 'ඇතුල් පැත්තේ දත් සහ හක්ක හොඳින් මදින්න. 🦷',
              'correctOrder': 2,
            },
            {
              'id': 'step4',
              'text': 'වතුරෙන් කට හොඳින් සෝදා හරින්න. 💦',
              'correctOrder': 3,
            },
            {
              'id': 'step5',
              'text': 'දත් බුරුසුව සෝදා පිරිසිදු කර තබන්න. ✨',
              'correctOrder': 4,
            },
          ]
        },
      ),
    ],
  ),

  // Module 3: Healthy Plate
  HealthModule(
    id: 'healthy_plate',
    title: 'Healthy Plate',
    sinhalaTitle: 'සෞඛ්‍ය ආහාර',
    icon: '🥗',
    description: 'ශරීරයට හිතකර ගුණදායක කෑම වර්ග තෝරන්න ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'healthy_food_storybook',
        title: 'කතන්දරය: බඩ පිපුනු මී පැටියා 🐭',
        description: 'ගුණදායක ආහාර ගැනීමේ වැදගත්කම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පැණිරස කෑම විතරක් කන්න ගිහින් බඩේ අමාරුවක් හැදුණු මී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🍩🥤',
              'text':
                  'චූටි මී පැටියා හැමදාම පැණිරස ඩෝනට්ස්, චොක්ලට් සහ පැණි බීම ජාති විතරක් කන්න ආස කලා.'
            },
            {
              'emoji': '🥗❌',
              'text':
                  'එයා අම්මා හදන එළවළු, පළතුරු සහ ගුණදායක බත් කන්න අකමැති වෙලා හැමවෙලේම මඟ හැරියා.'
            },
            {
              'emoji': '😢🏥',
              'text':
                  'එක් දවසක් රෑ වෙද්දී මී පැටියට දරුණු බඩේ අමාරුවක් හැදිලා බඩ පිපිලා අඬන්න ගත්තා.'
            },
            {
              'emoji': '🍎🥛',
              'text':
                  'දොස්තර මාමා කිව්වා ගුණදායක කෑම කන්න කියලා. එදා ඉඳන් මී පැටියා පළතුරු, කිරි සහ එළවළු කෑවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ඇඟ ශක්තිමත් වෙලා නීරෝගීව වැඩෙන්න අපි වැඩියෙන්ම කන්න ඕනේ මොන වගේ කෑමද?',
              'choices': [
                {
                  'text': 'ඩෝනට්ස්, ටොෆි සහ පැණි බීම 🍩🍬🥤',
                  'imagePath': 'assets/images/mouse_sweet_junk.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒවා නිතරම කෑවොත් දත් නරක් වෙනවා වගේම බඩේ අමාරු හැදෙනවා.'
                },
                {
                  'text': 'එළවළු, පළතුරු, බත් සහ කිරි 🥦🍎🍚🥛',
                  'imagePath': 'assets/images/mouse_healthy_food.png',
                  'isCorrect': true,
                  'feedback':
                      'හරිම ශෝක්! එළවළු, පළතුරු සහ කිරි අපේ ඇඟ ශක්තිමත් කරනවා.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'healthy_food_fruits_storybook',
        title: 'කතන්දරය: පලතුරු කූඩය සහ වඳුරු පැටියා 🍌',
        description: 'පලතුරු සහ එළවළු ආහාරයට ගැනීමේ ගුණය පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පැණිරස කෑම වෙනුවට ගුණදායක පලතුරු කූඩයක් කෑව මිකී වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐒🍌',
              'text':
                  'මිකී වඳුරු පැටියා හැමදාම අම්මා දෙන පලතුරු කන්න අකමැති වෙලා ටොෆි ඉල්ලුවා.'
            },
            {
              'emoji': '🍭😢',
              'text':
                  'ටොෆි සහ චොක්ලට් ගොඩක් කෑව නිසා මිකීගේ බඩ රිදෙන්න ගත්තා, ඇඟට පණ නැති වුණා.'
            },
            {
              'emoji': '🍎🧺',
              'text':
                  'අම්මා මිකීට රසවත් කෙසෙල්, ඇපල් සහ දොඩම් පිරුණු පලතුරු කූඩයක් දුන්නා.'
            },
            {
              'emoji': '🏃✨',
              'text':
                  'පලතුරු කෑවට පස්සේ මිකීට ගොඩක් ශක්තිය ලැබුණා. එයා සන්තෝසෙන් සෙල්ලම් කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'පලතුරු සහ එළවළු නිතර ආහාරයට ගැනීමෙන් අපට ලැබෙන වාසිය මොකක්ද?',
              'choices': [
                {
                  'text': 'නීරෝගී ශක්තියක් ලැබීම 🍎🥦',
                  'imagePath': 'assets/images/monkey_fit_gym.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! නැවුම් පළතුරු සහ එළවළු අපිට නීරෝගී ශක්තියක් ලබා දී ලෙඩ රෝගවලින් ආරක්ෂා කරයි.'
                },
                {
                  'text': 'ඇඟ කම්මැලි වී නිදිමත වීම 😴',
                  'imagePath': 'assets/images/monkey_lazy_sleep.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, පළතුරු සහ එළවළු කෑමෙන් අපට ලැබෙන්නේ නැවුම් ප්‍රබෝධයක්.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'healthy_food_sorting',
        title: 'ක්‍රියාකාරකම: ගුණදායක සහ අහිතකර ආහාර 🥦🍭',
        description: 'ආහාර වර්ග ගුණදායක සහ අහිතකර ලෙස වෙන් කර කූඩයට දමන්න.',
        gameType: HealthGameType.sorting,
        voicePrompt: 'පැටියෝ, අපි කෑම වර්ග ගුණදායක සහ අහිතකර ලෙස වෙන් කරමුද?',
        gameData: {
          'categories': [
            {
              'id': 'healthy',
              'name': 'ගුණදායක ආහාර 🥦',
            },
            {
              'id': 'unhealthy',
              'name': 'අහිතකර ආහාර 🍭',
            },
          ],
          'items': [
            {
              'name': 'ඇපල් 🍎',
              'emoji': '🍎',
              'category': 'healthy',
            },
            {
              'name': 'කැරට් 🥕',
              'emoji': '🥕',
              'category': 'healthy',
            },
            {
              'name': 'එළකිරි 🥛',
              'emoji': '🥛',
              'category': 'healthy',
            },
            {
              'name': 'මාළු 🐟',
              'emoji': '🐟',
              'category': 'healthy',
            },
            {
              'name': 'ලොලිපොප් 🍭',
              'emoji': '🍭',
              'category': 'unhealthy',
            },
            {
              'name': 'ඩෝනට් 🍩',
              'emoji': '🍩',
              'category': 'unhealthy',
            },
            {
              'name': 'පැණි බීම 🥤',
              'emoji': '🥤',
              'category': 'unhealthy',
            },
            {
              'name': 'රසකැවිලි 🍬',
              'emoji': '🍬',
              'category': 'unhealthy',
            },
          ]
        },
      ),
    ],
  ),

  // Module 4: Good Manners
  HealthModule(
    id: 'good_manners',
    title: 'Good Manners',
    sinhalaTitle: 'හොඳ හැසිරීම්',
    icon: '🍽️',
    description: 'කෑම කන වෙලාවට පිළිපැදිය යුතු හොඳ පුරුදු ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'good_manners_storybook',
        title: 'කතන්දරය: කෑගසන වඳුරු පැටියා 🐒',
        description: 'කෑම මේසයේ සිරිත් පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කෑම කනකොට කතා කරන්න ගිහින් උගුරේ කෑම හිරවුණු වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐒🍌',
              'text':
                  'වඳුරු පැටියා කෑම කනකොට හැමවෙලේම කටේ කෑම පුරවාගෙන කෑගසමින් කතා කරන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🗣️❌',
              'text':
                  'දවසක් කෑම කද්දී හයියෙන් කතා කරන්න ගිහින් වඳුරු පැටියාගේ උගුරේ කෑම හිරවෙලා හොඳටම කැස්සා.'
            },
            {
              'emoji': '🤫🍽️',
              'text':
                  'අම්මා වඳුරු පැටියාගේ පිටට තට්ටු කරලා බේරගෙන කිව්වා, "කෑම කනකොට ශබ්ද නොකර හිමින් හපන්න" කියලා.'
            },
            {
              'emoji': '🌟🐒',
              'text':
                  'එදා ඉඳන් වඳුරු පැටියා කෑම මේසයේදී නිශ්ශබ්දව, හොඳින් හපලා කෑම කන්න පුරුදු වුණා.'
            },
            {
              'emoji': '❓',
              'text': 'කෑම කන වෙලාවට අපි නිවැරදිව හැසිරෙන්න ඕනේ කොහොමද?',
              'choices': [
                {
                  'text': 'කටේ කෑම තියාගෙන කෑගසනවා 🗣️',
                  'imagePath': 'assets/images/monkey_mouth_full.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එහෙම කලොත් කෑම හුස්ම හිරවෙන්න පුළුවන්.'
                },
                {
                  'text': 'නිශ්ශබ්දව, හොඳින් හපලා කනවා 🤫',
                  'imagePath': 'assets/images/monkey_eating_quietly.png',
                  'isCorrect': true,
                  'feedback':
                      'ඉතාම නිවැරදියි! ශබ්ද නොකර, වාඩිවෙලා හිමින් හපලා කන්න ඕනේ.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_sharing_storybook',
        title: 'කතන්දරය: බෙදා හදා ගන්නා ලේන් පැටියා 🐿️',
        description: 'මිතුරන් සමඟ බෙදාගෙන ආහාර ගැනීමේ වැදගත්කම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන් ළඟ තිබුණු කෑම යාළුවා එක්ක බෙදාගෙන කාපු ලේන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐿️🍎',
              'text':
                  'චිප්පි ලේන් පැටියා ළඟ රසවත් ඇපල් ගෙඩියක් තිබුණා. එයා ඒක තනියම කන්න හැදුවා.'
            },
            {
              'emoji': '😢🐿️',
              'text':
                  'එතනට ආපු එයාගේ යාළුවා ටිප්පි බලාගෙන හිටියේ හරිම කණගාටුවෙන්.'
            },
            {
              'emoji': '🤝🐿️',
              'text':
                  'චිප්පිට යාළුවා ගැන දුක හිතිලා ඇපල් ගෙඩියෙන් බාගයක් ටිප්පිට ආදරයෙන් බෙදා දුන්නා.'
            },
            {
              'emoji': '🥳✨',
              'text':
                  'දෙන්නත් එක්ක සතුටින් ඇපල් කෑවා. බෙදාගෙන කනකොට සතුට දෙගුණ වෙනවා!'
            },
            {
              'emoji': '❓',
              'text':
                  'අප ළඟ කෑමක් හෝ සෙල්ලම් බඩුවක් ඇති විට යාළුවන් සමඟ කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'තනියම සඟවාගෙන කනවා හෝ සෙල්ලම් කරනවා 🤫',
                  'imagePath': 'assets/images/squirrel_greedy.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, තනියම හැමදේම තබා ගැනීම හොඳ පුරුද්දක් නොවේ.'
                },
                {
                  'text': 'යාළුවන් සමඟ ආදරයෙන් බෙදා හදා ගන්නවා 🤝',
                  'imagePath': 'assets/images/squirrels_sharing.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! බෙදා හදා ගැනීම ඉතාමත් උතුම් යහපත් පුරුද්දකි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_polite_words_scenario',
        title: 'ක්‍රියාකාරකම: සුහදශීලී සහ යහපත් වදන් 🤝',
        description: 'මිතුරන් සමඟ කතා කරන විට භාවිත කළ යුතු හොඳ වදන් ඉගෙන ගන්න.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, යාළුවෙක් ඔයාට ලස්සන තෑග්ගක් දුන්නොත් ඔයා කියන්න ඕනේ මොකක්ද?',
        gameData: {
          'emoji': '🤝🎁',
          'question': 'ඔබේ යාළුවෙක් ඔබට ලස්සන සෙල්ලම් බඩුවක් සෙල්ලම් කිරීමට දුන්නොත් ඔබ පැවසිය යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'rude',
              'text': 'කිසිවක් නොකියා සෙල්ලම් බඩුව උදුරා ගැනීම 🤫',
              'isCorrect': false,
              'feedback': 'නැහැ පැටියෝ, එය අයහපත් හැසිරීමකි. අපි සැමවිටම කාරුණික විය යුතුය.',
            },
            {
              'id': 'polite',
              'text': 'ආදරයෙන් "ස්තූතියි" (Thank you) පැවසීම ❤️',
              'isCorrect': true,
              'feedback': 'නියමයි! යමෙකු උදව්වක් හෝ තෑග්ගක් දුන් විට සැමවිටම කෘතඥපූර්වකව ස්තූති කළ යුතුය.',
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_turn_taking_scenario',
        title: 'ක්‍රියාකාරකම: සෙල්ලම් කරන විට වාරය එනතෙක් සිටීම 🎡',
        description: 'ක්‍රීඩා පිටියේදී අනෙක් මිතුරන්ට ගරු කරමින් සෙල්ලම් කිරීම.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, ඔන්චිල්ලාවේ සෙල්ලම් කරන්න තව යාළුවෝ ඉන්නකොට අපි මොකද කරන්න ඕනේ?',
        gameData: {
          'emoji': '🎡🚶',
          'question': 'මිදුලේ ඇති ඔන්චිල්ලාවේ සෙල්ලම් කිරීමට තවත් ළමයින් පෙළ ගැසී සිටින විට ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'push',
              'text': 'පෙළ ගැසී සිටින ළමයින් තල්ලු කර පෙරමුණට යාම 😡',
              'isCorrect': false,
              'feedback': 'අපොයි නැහැ! එය අනතුරුදායක මෙන්ම අශෝභන හැසිරීමකි. යාළුවෝ තරහ වෙන්න පුළුවන්.',
            },
            {
              'id': 'wait',
              'text': 'පෝලිමේ සිට ඔබේ වාරය පැමිණෙන තෙක් ඉවසයෙන් බලා සිටීම 🚶',
              'isCorrect': true,
              'feedback': 'හරියටම හරි! සැමවිටම සෙල්ලම් කරන විට වාරය එනතෙක් (Turn-taking) බලා සිටිය යුතුය.',
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_manners_respectful_meals_scenario',
        title: 'ක්‍රියාකාරකම: කෑම මේසයේ ගරුත්වය 🍽️',
        description: 'කෑම කන වෙලාවට පිළිපැදිය යුතු හොඳ සිරිත් විරිත්.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, කෑම කන ගමන් අපිට කතා කරන්න හිතුණොත් අපි කරන්න ඕනේ මොකක්ද?',
        gameData: {
          'emoji': '🍽️🤫',
          'question': 'කෑම මේසයේ වාඩි වී කෑම කන අතරතුර කතා කිරීමට අවශ්‍ය වුවහොත් ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'talk_full',
              'text': 'කට පුරා කෑම තබාගෙන ශබ්ද නගමින් කතා කිරීම 🗣️',
              'isCorrect': false,
              'feedback': 'භයානකයි! කටේ කෑම තිබියදී කතා කිරීමෙන් කෑම හුස්ම හිරවීමට හෝ අපිරිසිදු වීමට පුළුවන.',
            },
            {
              'id': 'swallow_first',
              'text': 'කටේ ඇති කෑම ගිල අවසන් වූ පසු සෙමින් කතා කිරීම 🤫',
              'isCorrect': true,
              'feedback': 'ඉතාමත් නිවැරදියි! සැමවිටම කෑම හපන අතරතුර කතා කිරීමෙන් වැළකී සිටිය යුතුය.',
            }
          ]
        },
      ),
    ],
  ),

  // Module 5: Safe Home
  HealthModule(
    id: 'safe_home',
    title: 'Safe Home',
    sinhalaTitle: 'ආරක්ෂිත ගෙදර',
    icon: '🏠',
    description: 'නිවසේදී අනතුරු වළක්වා ගනිමින් ආරක්ෂා වන ක්‍රම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'safe_home_storybook',
        title: 'කතන්දරය: දඟකාර ලේන් පැටියා 🐿️',
        description: 'නිවසේ ඇති අනතුරුදායක ද්‍රව්‍ය හඳුනා ගැනීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නිවසේදී අනතුරුදායක දේවල් අල්ලන්න ගිය ලේන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐿️🏠',
              'text': 'ලේන් පැටියා ගෙදර ඇතුලේ දුවලා සෙල්ලම් කරන්න හරිම ආසයි.'
            },
            {
              'emoji': '✂️🔥',
              'text':
                  'දවසක් එයා සාලේ තිබුණු මුවහත් කතුරක් සහ ගිනිපෙට්ටියක් අරන් සෙල්ලම් කරන්න හැදුවා.'
            },
            {
              'emoji': '⚠️🐿️',
              'text':
                  'අක්කා ඒක දැකලා දිව ඇවිත් කිව්වා, "ලේන් පැටියෝ, කතුරෙන් ඇඟ කැපෙන්න පුළුවන්, ගිනිකූරෙන් පිච්චෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🧸🐿️',
              'text':
                  'ලේන් පැටියා කතුර තියලා සෙල්ලම් වලහා අරන් සෙල්ලම් කළා. දැන් එයා අනතුරක් නැතිව සතුටින් ඉන්නවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපිට තනිවම අල්ලලා සෙල්ලම් කරන්න සුදුසු ආරක්ෂිත දේ මොකක්ද?',
              'choices': [
                {
                  'text': 'මුවහත් කතුර සහ ගිනිපෙට්ටි ✂️🔥',
                  'imagePath': 'assets/images/item_scissors_matches.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒවා අනතුරුදායකයි. ඇඟ කැපෙන්න හෝ ගිනි ගන්න පුළුවන්.'
                },
                {
                  'text': 'මෘදු සෙල්ලම් වලහා 🧸',
                  'imagePath': 'assets/images/item_teddy_bear.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සෙල්ලම් වලහා අපිට සෙල්ලම් කරන්න සම්පූර්ණයෙන්ම ආරක්ෂිතයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'safe_home_knife_storybook',
        title: 'කතන්දරය: තියුණු පිහිය සහ බළල් පැටියා 🐱',
        description: 'මුවහත් මුළුතැන්ගෙයි ආයුධවල අනතුරුදායක බව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, මේසය උඩ තිබුණු පිහියක් අල්ලන්න ගිය කිටී බළල් පැටියා බේරුණු හැටි අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐱🍎',
              'text':
                  'කිටී බළල් පැටියා කුස්සියට වෙලා අම්මා ඇපල් කපන දිහා බලාගෙන හිටියා.'
            },
            {
              'emoji': '🔪⚠️',
              'text':
                  'අම්මා එළියට ගිය වෙලාවේ මේසය උඩ තිබුණු මුවහත් පිහිය කිටී අතට ගන්න හැදුවා.'
            },
            {
              'emoji': '😿🚫',
              'text':
                  'අම්මා දුව ඇවිත් පිහිය උදුරාගෙන කිව්වා, "පිහිය හරිම මුවහත්, ඇඟ කැපෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🎨🐱',
              'text':
                  'කිටී පිහිය පැත්තකින් තියලා එයාගේ පාට පැන්සල් අරන් චිත්‍ර අඳින්න ගත්තා. දැන් එයා ආරක්ෂිතයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'කුස්සියේ ඇති මුවහත් පිහි සහ කතුරු වැනි දේවල් කුඩා දරුවන් වන අප විසින් කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text':
                      'අතින් නොඅල්ලා වැඩිහිටියන්ට පමණක් භාවිත කිරීමට ඉඩ දීම 🚫',
                  'imagePath': 'assets/images/cat_safe_knife.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! මුවහත් ආයුධ දරුවන්ට අනතුරුදායක බැවින් කිසිවිටක අත නොතැබිය යුතුය.'
                },
                {
                  'text': 'තනියම ගෙන සෙල්ලම් කිරීමට උත්සාහ කිරීම 🔪',
                  'imagePath': 'assets/images/cat_playing_knife.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි අනතුරක් විය හැක! තියුණු දේවලින් අත් කැපී තුවාල සිදුවිය හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'safe_home_objects_sorting',
        title: 'ක්‍රියාකාරකම: ආරක්ෂිත සහ අනතුරුදායක දේ 🧸🔪',
        description: 'නිවසේ ඇති ද්‍රව්‍ය ආරක්ෂිත සහ අනතුරුදායක ලෙස වෙන් කර කූඩයට දමන්න.',
        gameType: HealthGameType.sorting,
        voicePrompt: 'පැටියෝ, අපි සෙල්ලම් කරන්න ආරක්ෂිත සහ අනතුරුදායක දේවල් වෙන් කරමුද?',
        gameData: {
          'categories': [
            {
              'id': 'safe',
              'name': 'සෙල්ලම් කිරීමට ආරක්ෂිතයි 🧸',
            },
            {
              'id': 'danger',
              'name': 'අනතුරුදායකයි / අල්ලන්න එපා ⚠️',
            },
          ],
          'items': [
            {
              'name': 'සෙල්ලම් වලහා 🧸',
              'emoji': '🧸',
              'category': 'safe',
            },
            {
              'name': 'සෙල්ලම් ගඩොල් 🧱',
              'emoji': '🧱',
              'category': 'safe',
            },
            {
              'name': 'බෝලය ⚽',
              'emoji': '⚽',
              'category': 'safe',
            },
            {
              'name': 'පිහිය 🔪',
              'emoji': '🔪',
              'category': 'danger',
            },
            {
              'name': 'කතුර ✂️',
              'emoji': '✂️',
              'category': 'danger',
            },
            {
              'name': 'ගිනිපෙට්ටිය 🔥',
              'emoji': '🔥',
              'category': 'danger',
            },
          ]
        },
      ),
    ],
  ),

  // Module 6: Medicine Safety
  HealthModule(
    id: 'medicine_safety',
    title: 'Medicine Safety',
    sinhalaTitle: 'බෙහෙත් ආරක්ෂාව',
    icon: '💊',
    description: 'ඖෂධ නිවැරදිව භාවිත කරන ආකාරය සහ අනතුරු වළක්වා ගැනීම.',
    activities: [
      HealthActivity(
        id: 'medicine_safety_storybook',
        title: 'කතන්දරය: වර්ණවත් පෙති වර්ග 💊',
        description: 'වැඩිහිටියන්ගේ මගපෙන්වීම් යටතේ ඖෂධ ගැනීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාට පාට බේත් පෙති පැණිරස රසකැවිලි කියලා හිතලා බොන්න ගිය වලස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐻🍬',
              'text':
                  'වලස් පැටියා මේසය උඩ තිබුණු පාට පාට බේත් පෙති වගයක් දැකලා, ඒවා ටොෆි කියලා හිතුවා.'
            },
            {
              'emoji': '🐻🚫',
              'text':
                  'වලස් පැටියා ඒවා කන්න හදද්දීම අම්මා දුවගෙන ඇවිත් කිව්වා, "වලස් පැටියෝ, ඕවා ටොෆි නෙමෙයි, බෙහෙත් පෙති" කියලා.'
            },
            {
              'emoji': '👵❤️',
              'text':
                  'අම්මා කිව්වා, "අසනීප වුණාම අම්මා හෝ තාත්තා දෙන බෙහෙත් විතරයි අපි බොන්න ඕනේ" කියලා.'
            },
            {
              'emoji': '🐻🌟',
              'text':
                  'වලස් පැටියා එදා ඉඳන් අම්මාගෙන් අහන්නේ නැතුව කිසිම බෙහෙතක් අල්ලන්න ගියේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text': 'අපිට අසනීප වුණාම ඖෂධ ලබාගත යුත්තේ කාගෙන්ද?',
              'choices': [
                {
                  'text': 'තනියම සොයාගෙන බොනවා 💊',
                  'imagePath': 'assets/images/bear_taking_medicine.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, තනියම බෙහෙත් බීම ඉතා භයානකයි, ලෙඩේ වැඩි වෙන්න පුළුවන්.'
                },
                {
                  'text': 'අම්මා, තාත්තා හෝ වෛද්‍යවරයාගෙන් 👩‍⚕️',
                  'imagePath': 'assets/images/bear_parents_medicine.png',
                  'isCorrect': true,
                  'feedback':
                      'නිවැරදියි! වැඩිහිටියන් දෙන බෙහෙත් පමණක් නිවැරදි මාත්‍රාවෙන් ගත යුතුයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'medicine_safety_syrup_storybook',
        title: 'කතන්දරය: සිරප් බෝතලය සහ මුවන් පැටියා 🦌',
        description: 'තනිව ඖෂධ භාවිතයේ අනතුරුදායක බව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තනිවම කැස්ස සිරප් බෝතලයක් බොන්න ගිය බිම්බා මුවන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦌🤒',
              'text': 'බිම්බා මුවන් පැටියාට දවසක් තදින්ම කැස්ස හැදුණා.'
            },
            {
              'emoji': '🧴⚠️',
              'text':
                  'එයා මේසය උඩ තිබුණු පැණිරස කැස්ස සිරප් බෝතලයක් තනියම බොන්න හැදුවා.'
            },
            {
              'emoji': '🦌🚫',
              'text':
                  'තාත්තා දැකලා බෝතලය අරන් කිව්වා, "බේත් තනියම බොන්න එපා, මාත්‍රාව වැරදුනොත් ලෙඩ වෙනවා" කියලා.'
            },
            {
              'emoji': '🥄✨',
              'text':
                  'තාත්තා නිවැරදි ප්‍රමාණය හැන්දකට මැනලා බිම්බාට දුන්නා. බිම්බාගේ කැස්ස සුව වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'වැඩිහිටියන්ගේ අවසරයකින් තොරව තනිවම ඖෂධ හෝ පැණිරස සිරප් බීම සුදුසුද?',
              'choices': [
                {
                  'text': 'නැත, එය ඉතා අනතුරුදායක විය හැක 🚫',
                  'imagePath': 'assets/images/deer_safe_medicine.png',
                  'isCorrect': true,
                  'feedback':
                      'ඉතාමත් නිවැරදියි! වැරදි මාත්‍රාවක් ශරීරගත වීමෙන් අනතුරු විය හැකි බැවින් තනිවම බෙහෙත් නොබිය යුතුය.'
                },
                {
                  'text': 'ඔව්, පැණිරස නිසා තනිවම බීව යුතුය 🧴',
                  'imagePath': 'assets/images/deer_drinking_syrup.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! වැඩිහිටියන් නොමැතිව කිසිම බෙහෙතක් අල්ලන්නවත් හොඳ නැත.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 7: Electricity Safety
  HealthModule(
    id: 'electricity_safety',
    title: 'Electricity Safety',
    sinhalaTitle: 'විදුලි ආරක්ෂාව',
    icon: '⚡',
    description: 'විදුලි උපකරණ සහ ප්ලග් පොයින්ට් වලින් ආරක්ෂා වන ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'electricity_safety_storybook',
        title: 'කතන්දරය: දිලිසෙන ස්විච් බොත්තම ⚡',
        description: 'තෙත අතින් විදුලි ප්ලග් ස්පර්ශ නොකිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තෙත අත්වලින් විදුලි ස්විච් දාන්න ගිය කුතුහලයෙන් පිරුණු පූස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐱💦',
              'text':
                  'චූටි පූස් පැටියා නාලා ඇවිත් තෙත අත්පිටින්ම බිත්තියේ තිබුණ ලස්සන ස්විච් එකක් දාන්න හැදුවා.'
            },
            {
              'emoji': '🐱🚫',
              'text':
                  'තාත්තා දැකලා බෝතලය වගේම වේගයෙන් දුවලා ඇවිත් කිව්වා, "පූස් පැටියෝ! තෙත අත්වලින් විදුලි ප්ලග් අල්ලන්න එපා" කියලා.'
            },
            {
              'emoji': '🔌⚠️',
              'text':
                  'තෙත අතින් ඇල්ලුවොත් කරන්ට් එක වැදිලා ලොකු අනතුරක් වෙන්න පුළුවන් කියලා තාත්තා කියා දුන්නා.'
            },
            {
              'emoji': '🧣🐱',
              'text':
                  'පූස් පැටියා තුවායෙන් අත් හොඳින් පිහිදාගෙන වියලි අතින් සෙල්ලම් කළා. දැන් එයා ආරක්ෂිතයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ අත් තෙත වෙලාවට විදුලි උපකරණ හෝ ස්විච් ස්පර්ශ කිරීම සුදුසුද?',
              'choices': [
                {
                  'text': 'නැත, අත් හොඳින් වියලා ගත යුතුයි 🚫',
                  'imagePath': 'assets/images/cat_drying_hands.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! තෙත වතුරෙන් විදුලිය ගමන් කරන නිසා හැමවිටම අත් වියලිව තියෙන්න ඕනේ.'
                },
                {
                  'text': 'ඔව්, කමක් නැත 🔌',
                  'imagePath': 'assets/images/cat_touching_plug.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! තෙත අතින් ඇල්ලුවොත් කරන්ට් එක වැදී අනතුරක් විය හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'electricity_safety_wire_storybook',
        title: 'කතන්දරය: විදුලි කම්බි සහ කුරුළු කූඩුව 🦅',
        description: 'එළිමහනේ කැඩී වැටී ඇති විදුලි කම්බි පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කුණාටුවෙන් පසු බිම වැටුණු විදුලි කම්බියක් අල්ලන්න ගිය කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦅🌳',
              'text':
                  'ස්පාරි කුරුළු පැටියා වත්තේ ගහක් උඩ ලස්සන කූඩුවක් හදාගෙන හිටියා.'
            },
            {
              'emoji': '🔌⚡',
              'text':
                  'දවසක් කුණාටුවකට පස්සේ ගහ ළඟින් ගිය විදුලි කම්බියක් කැඩිලා බිමට වැටිලා දුම් දමමින් තිබුණා.'
            },
            {
              'emoji': '🦅🚫',
              'text':
                  'කුරුළු පැටියා ඒ දිලිසෙන කම්බිය අල්ලන්න යද්දී බකමූණු මාමා කෑගැසුවා, "අල්ලන්න එපා! ඕකේ විදුලිය තියෙනවා" කියලා.'
            },
            {
              'emoji': '🚨✨',
              'text':
                  'බකමූණු මාමා වහාම විදුලි බල මණ්ඩලයට දැනුම් දීලා කම්බිය හැදෙව්වා. කුරුළු පැටියා බේරුණා!'
            },
            {
              'emoji': '❓',
              'text':
                  'මඟ තොටේදී හෝ නිවසේදී කැඩී වැටී ඇති විදුලි කම්බි දුටුවහොත් අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ළඟට ගොස් අතින් ඇද බැලීම හෝ සෙල්ලම් කිරීම 🔌',
                  'imagePath': 'assets/images/bird_playing_wire.png',
                  'isCorrect': false,
                  'feedback':
                      'අතිශයින්ම අනතුරුදායකයි! දරුණු විදුලි සැර වැදීමක් (electric shock) සිදුවිය හැක.'
                },
                {
                  'text': 'කිසිවිටක ළඟට නොගොස් වහාම වැඩිහිටියෙකුට පැවසීම 🗣️',
                  'imagePath': 'assets/images/bird_reporting_danger.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! විදුලි කම්බි අසලට නොගොස් වහාම වැඩිහිටියන් දැනුවත් කළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'electricity_safety_scenario',
        title: 'ක්‍රියාකාරකම: විදුලි උපකරණ සහ ආරක්ෂාව ⚡',
        description: 'විදුලි උපකරණ ආරක්ෂිතව හැසිරවීම ඉගෙන ගන්න.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, තෙත අත්වලින් විදුලි ප්ලග් ස්විච් අල්ලන්න හොඳද?',
        gameData: {
          'emoji': '⚡🔌',
          'question': 'ඔබේ දෑත් තෙතමනය සහිතව තිබෙන විට විදුලි ස්විචයක් ක්‍රියාත්මක කිරීමට අවශ්‍ය වුවහොත් ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'wet',
              'text': 'එලෙසම තෙත අතින් ස්විචය ක්‍රියාත්මක කිරීම 🔌',
              'isCorrect': false,
              'feedback': 'භයානකයි! තෙත අතින් විදුලි උපකරණ ඇල්ලුවහොත් විදුලි සැර වැදීමට (Current) පුළුවන.',
            },
            {
              'id': 'dry',
              'text': 'තුවායෙන් අත් හොඳින් වියලා ගෙන ස්විචය ක්‍රියාත්මක කිරීම 🧣',
              'isCorrect': true,
              'feedback': 'හරියටම හරි! සැමවිටම වියලි දෑතින් පමණක් විදුලි ස්විච ක්‍රියාත්මක කළ යුතුය.',
            }
          ]
        },
      ),
    ],
  ),

  // Module 8: Trusted Adult
  HealthModule(
    id: 'trusted_adult',
    title: 'Trusted Adult',
    sinhalaTitle: 'විශ්වාසවන්තයින්',
    icon: '🤝',
    description: 'අතරමං වූ විට හෝ බියක් දැනුණු විට උදව් ලබාගත යුතු ආකාරය.',
    activities: [
      HealthActivity(
        id: 'trusted_adult_storybook',
        title: 'කතන්දරය: අතරමං වූ කුකුළු පැටියා 🐥',
        description:
            'විශ්වාස කළ හැකි වැඩිහිටියන්ගෙන් උපකාර ලැබීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, සෙනඟ පිරිච්ච පොළේදී අම්මාව නැතිවෙලා පසුව උදව් ලබාගත් කුකුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐥🛒',
              'text':
                  'චූටි කුකුළු පැටියා අම්මා එක්ක සෙනඟ ගොඩක් හිටපු පොළකට බඩු ගන්න ගියා.'
            },
            {
              'emoji': '😢🐥',
              'text':
                  'සෙල්ලම් බඩුවක් දෙස බලාගෙන සිටිද්දී එකපාරටම අම්මා නැතිවෙලා කුකුළු පැටියා හොඳටම බය වුණා.'
            },
            {
              'emoji': '👮🤝',
              'text':
                  'එතන හිටපු පොලිස් මාමා කෙනෙක් දැකලා ලඟට ඇවිත් අම්මාගේ දුරකථන අංකය ඇහුවා.'
            },
            {
              'emoji': '👩‍👦🐥',
              'text':
                  'දුරකථනයෙන් අමතලා අම්මාව ගෙන්නලා දුන්නා. කුකුළු පැටියා සතුටින් අම්මා ළඟට දිව ගියා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපිට මඟතොටදී දෙමාපියන් නැතිවුවහොත් උදව් ඉල්ලා සිටිය යුත්තේ කාගෙන්ද?',
              'choices': [
                {
                  'text': 'නාඳුනන ඕනෑම කෙනෙක් පිටුපස යනවා 🚶',
                  'imagePath': 'assets/images/chick_with_stranger.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, නාඳුනන අය පිටුපස යාම අනතුරුදායකයි, ලොකු කරදරයක් වෙන්න පුළුවන්.'
                },
                {
                  'text':
                      'පොලිස් නිලධාරියෙක් හෝ කාන්තාවක් වැනි විශ්වාසවන්තයෙකුගෙන් 👮‍♀️',
                  'imagePath': 'assets/images/chick_with_police.png',
                  'isCorrect': true,
                  'feedback':
                      'නිවැරදියි! පොලිස් නිලධාරියෙක් හෝ එතන සිටින විශ්වාසවන්තයෙකුට පැවසිය යුතුයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'trusted_adult_strangers_storybook',
        title: 'කතන්දරය: නාඳුනන අයගෙන් රසකැවිලි නොගැනීම 🍬',
        description: 'නාඳුනන පුද්ගලයන් මඟහැරීම සහ ආරක්ෂාවීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නාඳුනන කෙනෙක් දුන්න රසකැවිලි ප්‍රතික්ෂේප කරපු හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': ' foxes🍬',
              'text':
                  'නරියා මාමා පාසල ළඟදී චූටි හාවා පැටියාට රසවත් පැණිරස ටොෆි වගයක් දෙන්න හැදුවා.'
            },
            {
              'emoji': '🦊🚗',
              'text':
                  'නරියා මාමා කිව්වා, "මම ඔයාව කාර් එකෙන් ගෙදරට ඇරලවන්නම්, එන්න යන්න" කියලා.'
            },
            {
              'emoji': '🐰🚫',
              'text':
                  'හාවා පැටියා අම්මා දුන් උපදෙස් මතක් කරලා, "එපා, මම නාඳුනන අයගෙන් කිසිම දෙයක් ගන්නේ නැහැ" කියා ප්‍රතික්ෂේප කළා.'
            },
            {
              'emoji': '👩‍👦✨',
              'text':
                  'හාවා පැටියා වහාම ගුරුතුමිය ළඟට දිව ගියා. පසුව අම්මා ඇවිත් හාවා පැටියාව ආදරයෙන් වැළඳගත්තා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප නොදන්නා නාඳුනන කෙනෙකු අපට රසකැවිලි හෝ තෑගි දීමට හැදුවහොත් අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ඒවා සතුටින් ලබාගෙන ඔවුන් සමඟ යාම 🚗',
                  'imagePath': 'assets/images/rabbit_with_stranger.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! එය ඉතා අනතුරුදායකයි, නාඳුනන අය අපව පැහැර ගැනීමට ඉඩ ඇත.'
                },
                {
                  'text':
                      'ස්ථිරවම "එපා" කියා ප්‍රතික්ෂේප කර වහාම විශ්වාසවන්ත වැඩිහිටියෙකු ළඟට යාම 🚶',
                  'imagePath': 'assets/images/rabbit_refusing_stranger.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! නාඳුනන අයගෙන් කිසිවක් නොගෙන වහාම මව්පියන් හෝ ගුරුවරුන් දැනුවත් කළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'stranger_safety_scenario',
        title: 'ක්‍රියාකාරකම: නාඳුනන අයගෙන් ආරක්ෂා වෙමු 🚫',
        description: 'නාඳුනන පුද්ගලයින් මුණගැසුණු විට ආරක්ෂා විය යුතු ආකාරය ඉගෙන ගන්න.',
        gameType: HealthGameType.scenario,
        voicePrompt: 'පැටියෝ, පාරේ ඉන්න නාඳුනන කෙනෙක් කෑමක් දීලා එන්න කිව්වොත් යන්න හොඳද?',
        gameData: {
          'emoji': '🚫🍬',
          'question': 'පාරේ සිටින නාඳුනන කෙනෙක් ඔබට රසවත් චොක්ලට් එකක් දී ඔවුන් සමඟ එන්නැයි පැවසුවහොත් ඔබ කළ යුත්තේ කුමක්ද?',
          'choices': [
            {
              'id': 'accept',
              'text': 'සතුටින් චොක්ලට් එක ගෙන ඔවුන් සමඟ යාම 🍫',
              'isCorrect': false,
              'feedback': 'අපොයි නැහැ! කිසිවිටකත් නාඳුනන අයගෙන් කෑම වර්ග නොගත යුතු අතර ඔවුන් සමඟ නොයා යුතුය.',
            },
            {
              'id': 'refuse',
              'text': 'එපා යැයි පවසා වහාම අම්මා හෝ තාත්තා ළඟට දිව යාම 🏃‍♂️',
              'isCorrect': true,
              'feedback': 'නියමයි! නාඳුනන අයගෙන් ඈත් වී වහාම දෙමාපියන්ට හෝ ගුරුවරුන්ට පැවසිය යුතුය.',
            }
          ]
        },
      ),
    ],
  ),

  // Module 9: Body Safety
  HealthModule(
    id: 'body_safety',
    title: 'Body Safety',
    sinhalaTitle: 'ශරීර ආරක්ෂාව',
    icon: '🛡️',
    description: 'අකමැති ස්පර්ශ ප්‍රතික්ෂේප කිරීම සහ ශරීර අයිතිවාසිකම්.',
    activities: [
      HealthActivity(
        id: 'body_safety_storybook',
        title: 'කතන්දරය: මගේ ශරීරය මට අයිතියි 🛡️',
        description: 'සුරක්ෂිත ස්පර්ශ සහ නරක ස්පර්ශ හඳුනා ගැනීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අපේ ශරීරයේ අයිතිය සහ ආරක්ෂාව ගැන කතා කරන මේ වැදගත් පාඩම අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🛡️✨',
              'text':
                  'අපේ ශරීරයේ නාන ඇඳුමෙන් වැසෙන ප්‍රදේශ (පිහිනුම් ඇඳුම් අඳින කොටස්) අපේම රහස් ප්‍රදේශයි.'
            },
            {
              'emoji': '🤝❌',
              'text':
                  'අම්මා, තාත්තා හෝ වෛද්‍යවරයා හැර වෙනත් කිසිවෙකුට ඒ රහස් කොටස් ස්පර්ශ කිරීමට ඉඩ නොදිය යුතුය.'
            },
            {
              'emoji': '🗣️📢',
              'text':
                  'යම් කෙනෙක් අපහසුතාවයක් දැනෙන ලෙස ස්පර්ශ කළහොත් වහාම හයියෙන් "එපා" කියා එතනින් ඉවත් විය යුතුයි.'
            },
            {
              'emoji': '👩‍👦🛡️',
              'text':
                  'ඒ ගැන කිසිම රහසක් සඟවන්නේ නැතුව වහාම අම්මාට, තාත්තාට හෝ ගුරුතුමියට කිව යුතුමයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'කවුරුන් හෝ අපහසුතාවයක් දැනෙන ලෙස අපව ස්පර්ශ කිරීමට හැදුවොත් අපි කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'බය වෙලා කාටවත් නොකියා නිශ්ශබ්දව ඉන්නවා 🤐',
                  'imagePath': 'assets/images/cub_scared_silent.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! බිය නොවී වහාම ඒ ගැන අම්මාට, තාත්තාට හෝ ගුරුතුමියට කිව යුතුමයි.'
                },
                {
                  'text':
                      'හයියෙන් "එපා!" කියා වහාම ඈතට දුව ගොස් දෙමාපියන්ට පවසනවා 🗣️',
                  'imagePath': 'assets/images/cub_brave_shout.png',
                  'isCorrect': true,
                  'feedback':
                      'ඉතාම නිවැරදියි! ඔයාගේ ශරීරයේ අයිතිය තියෙන්නේ ඔයාටම විතරයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'body_safety_secrets_storybook',
        title: 'කතන්දරය: රහස් ස්පර්ශ සහ විශ්වාසවන්ත අම්මා 👩',
        description: 'වැරදි රහස් සඟවා නොගෙන දෙමාපියන්ට පැවසීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන්ට සිදුවූ නරක රහසක් අම්මාට පවසලා ආරක්ෂා වුණු බනී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰🛡️',
              'text':
                  'බනී පැටියා ඉගෙන ගත්තා තමන්ගේ ශරීරය තමන්ටම පමණක් අයිති රහස් කොටසක් කියලා.'
            },
            {
              'emoji': '🤫🚫',
              'text':
                  'කවුරුන් හෝ තමන් අකමැති විදිහට ස්පර්ශ කරලා "මේක කාටවත් කියන්න එපා රහසක්" කිව්වොත් බය වෙන්න එපා.'
            },
            {
              'emoji': '🗣️👩',
              'text':
                  'බනී පැටියා තමන්ට අකමැති ස්පර්ශයක් දැනුණු වහාම අම්මාට ඒ රහස පැවසුවා.'
            },
            {
              'emoji': '❤️✨',
              'text':
                  'අම්මා කිව්වා, "බනී ඔයා කළේ හරිම දේ, කිසිම නරක රහසක් හිතේ හංගන් ඉන්න එපා" කියලා බනීව ආරක්ෂා කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ සිරුරේ පිහිනුම් ඇඳුමෙන් වැසෙන රහස් කොටස් ස්පර්ශ කිරීමට අයිතිය ඇත්තේ කාටද?',
              'choices': [
                {
                  'text':
                      'අපිටම පමණක් වන අතර අවශ්‍යතාවයකදී මව්පියන්ට/වෛද්‍යවරයාට පමණි 🛡️',
                  'imagePath': 'assets/images/cub_safe_shield.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! අපේ ශරීරය අපිටම පමණක් අයිති රහස් ප්‍රදේශයකි.'
                },
                {
                  'text': 'අප හඳුනන ඕනෑම කෙනෙකුට 🤝',
                  'imagePath': 'assets/images/cub_shaking_hands.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! කිසිම කෙනෙකුට අපේ අවසරයකින් තොරව අපේ රහස් ප්‍රදේශ ස්පර්ශ කිරීමට අයිතියක් නැත.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 10: Mosquito Detective
  HealthModule(
    id: 'mosquito_detective',
    title: 'Mosquito Detective',
    sinhalaTitle: 'මදුරු මාරකයා',
    icon: '🦟',
    description:
        'මදුරුවන් බෝවන ස්ථාන හඳුනාගෙන ඒවා පිරිසිදු කරන හැටි ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'mosquito_detective_storybook',
        title: 'කතන්දරය: මදුරු දඩයම් කුරුල්ලා 🐦',
        description: 'වත්තේ මදුරුවන් බෝවන ස්ථාන පිරිසිදු කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, වත්තේ වතුර පිරෙන බඳුන් ඉවත් කර ඩෙංගු මදුරුවන් පලවා හැරීමට උදව් කළ කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐦🏡',
              'text':
                  'කුරුලු පැටියා වත්තේ ගස් උඩ පියාඹමින් සතුටින් සින්දු කිව්වා.'
            },
            {
              'emoji': '🦟⛈️',
              'text':
                  'වහින කාලේ නිසා වත්තේ තිබුණු හිස් බඳුන් සහ ටයර්වල වතුර පිරිලා මදුරුවන් බෝවෙන්න ගත්තා.'
            },
            {
              'emoji': '🧹🐦',
              'text':
                  'කුරුලු පැටියා යාළුවෝ එක්ක එකතු වෙලා වතුර පිරුණු පොල්කටු හලලා, වත්ත පිරිසිදු කළා.'
            },
            {
              'emoji': '🏡✨',
              'text':
                  'දැන් වත්තේ මදුරුවෝ බෝවෙන්නේ නැහැ. කුරුලු පැටියාට කිසිම ලෙඩක් හැදෙන්නේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'වත්තේ ඩෙංගු මදුරුවන් බෝවීම සම්පූර්ණයෙන්ම වළක්වන්න අපි කරන්න ඕනේ මොකක්ද?',
              'choices': [
                {
                  'text': 'වතුර පිරුණු පොල්කටු සහ ටයර් ඒ ආකාරයෙන්ම තබනවා 🦟',
                  'imagePath': 'assets/images/item_stagnant_water.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒ වතුරේ මදුරුවන් බිත්තර දමා ඩෙංගු වැනි රෝග බෝවිය හැකියි.'
                },
                {
                  'text':
                      'වතුර පිරෙන බඳුන් ඉවත් කර වත්ත නිතරම වියලිව පිරිසිදුව තබනවා 🧹',
                  'imagePath': 'assets/images/item_clean_garden.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! වතුර එකතු වන දේවල් ඉවත් කිරීමෙන් මදුරුවන් බෝවීම වැළැක්විය හැකියි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'mosquito_detective_flowerpot_storybook',
        title: 'කතන්දරය: මල් පෝච්චිවල වතුර සහ කූඹි පැටියා 🐜',
        description:
            'නිවස තුළ වතුර එකතු වන ස්ථාන පිරිසිදු කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, මල් පෝච්චි යට පිඟන්වල වතුර හලලා මදුරුවන් බෝවීම වැළැක්වූ කූඹි පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐜🏡',
              'text':
                  'චූටි කූඹි පැටියා සාලයේ තිබුණු ලස්සන මල් පෝච්චි දිගේ ඇවිද යමින් සෙල්ලම් කළා.'
            },
            {
              'emoji': '🪴💧',
              'text':
                  'මල් පෝච්චිය යට තියෙන පිඟානේ දින ගණනාවක් වතුර එකතු වෙලා තියෙනවා කූඹි පැටියා දැක්කා.'
            },
            {
              'emoji': '🦟⚠️',
              'text':
                  'ඒ එකතු වුණු වතුරේ ඩෙංගු මදුරුවන් බිත්තර දමා පණුවන් හැදෙන්න පටන් අරන් තිබුණා.'
            },
            {
              'emoji': '🧹✨',
              'text':
                  'කූඹි පැටියා අම්මාට පෙන්වලා ඒ පිඟානේ වතුර හලලා පිරිසිදු කළා. දැන් ගෙදර මදුරුවන්ගෙන් ආරක්ෂිතයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'නිවස ඇතුලත ඇති මල් පෝච්චිවල හෝ බඳුන්වල වතුර එකතු වී තිබෙනු දුටුවහොත් කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'වහාම ඒ වතුර ඉවත් කර වියලිව පිරිසිදුව තැබීම 🧹',
                  'imagePath': 'assets/images/item_clean_flowerpot.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! නිවස තුළ වතුර රැඳෙන ස්ථාන නිතර පිරිසිදු කිරීමෙන් මදුරුවන් බෝවීම සම්පූර්ණයෙන්ම වැළැක්විය හැක.'
                },
                {
                  'text': 'ඒවා එලෙසම තිබෙන්නට හැරීම 💧',
                  'imagePath': 'assets/images/item_dirty_flowerpot.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, නිවස තුළම මදුරුවන් බෝවී ඩෙංගු උණ වැළඳීමට ඉඩ ඇත.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 11: Road Safety
  HealthModule(
    id: 'road_safety',
    title: 'Road Safety',
    sinhalaTitle: 'පාරේ ආරක්ෂාව',
    icon: '🚦',
    description: 'පාරේ ආරක්ෂිතව ගමන් කරන සහ පාර මාරු වන ක්‍රම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'road_safety_zebra_storybook',
        title: 'කතන්දරය: කහ ඉරි පාර සහ පැන්ඩා පැටියා 🐼',
        description: 'කහ ඉරි උඩින් පමණක් පාර මාරු වීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අනතුරක් නැතිව කහ ඉරි උඩින් පාර පැනපු පැන්ඩා පැටියාගේ කතන්දරය අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐼🏙️',
              'text':
                  'චූටි පැන්ඩා පැටියා අම්මාත් එක්ක හවස් වරුවේ නගරයට ගියේ රසවත් බනිස් ගන්නයි.'
            },
            {
              'emoji': '🐼🚦',
              'text':
                  'පාරෙන් එහා පැත්තේ කඩේ තියෙනවා දැකලා පැන්ඩා පැටියා අම්මාගේ අත හැරලා පාර පනින්න හැදුවා.'
            },
            {
              'emoji': '🐼⛔',
              'text':
                  'අම්මා පැන්ඩාව අල්ලාගෙන කිව්වා, "පුතේ, වාහන වේගයෙන් යන පාරෙන් පනින්න ඕනේ කහ ඉරි උඩින් විතරයි" කියලා.'
            },
            {
              'emoji': '🐼🦓',
              'text':
                  'දෙන්නාම කහ ඉරි ගාවට ගිහින්, වාහන නතර වුණාට පස්සේ ආරක්ෂිතව පාර පැන්නා. දැන් පැන්ඩා පැටියා සතුටින් බනිස් කනවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපි පාරේ අනතුරක් නැතිව ආරක්ෂිතව පාර මාරු වෙන්න භාවිතා කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'වාහන එනකොට පාර මැදින් දුවනවා 🏃',
                  'imagePath': 'assets/images/panda_running_road.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, වාහන එනකොට පාර මැදින් දිවීම ඉතා භයානකයි.'
                },
                {
                  'text': 'කහ ඉරි උඩින් පමණක් පාර මාරු වෙනවා 🦓',
                  'imagePath': 'assets/images/panda_zebra_crossing.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! හැමවිටම කහ ඉරි උඩින් පමණක් පාර මාරු විය යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'road_safety_lights_storybook',
        title: 'කතන්දරය: රතු එළිය සහ හාවා පැටියා 🐰',
        description: 'මාර්ග සංඥා ආලෝක වර්ණ පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නගරයේ පාර පනින්න සංඥා එළි වැටෙනකන් ඉවසගෙන හිටපු හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰🚶',
              'text':
                  'චූටි හාවා පැටියා තාත්තාත් එක්ක නගරයේ පයින් ඇවිදගෙන යමින් හිටියා.'
            },
            {
              'emoji': '🚦🐰',
              'text':
                  'පාර හරහා පනින්න හදද්දී පාර අයිනේ තිබුණු ලොකු කණුවක රතු පාට එළියක් දැල්වුණා.'
            },
            {
              'emoji': '🚦🚫',
              'text':
                  'තාත්තා කිව්වා, "පුතේ, පයින් යන අයට රතු එළිය වැටුණාම අපි නතර වෙන්න ඕනේ, කොළ එළිය වැටුණාමයි යන්න ඕනේ" කියලා.'
            },
            {
              'emoji': '🚦🚶',
              'text':
                  'හාවා පැටියා කොළ එළිය වැටෙනකන් ඉවසගෙන ඉඳලා, තාත්තාගේ අතින් අල්ලගෙන ආරක්ෂිතව පාර පැන්නා.'
            },
            {
              'emoji': '❓',
              'text':
                  'මඟීන්ට පාර පැනීම සඳහා සංඥා කුළුණේ දැල්විය යුතු නිවැරදි වර්ණය කුමක්ද?',
              'choices': [
                {
                  'text': 'පයින් යන අයට කොළ පැහැති සංඥාව වැටීම 🟢',
                  'imagePath': 'assets/images/rabbit_green_light.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! කොළ එළිය වැටුණු පසු ආරක්ෂිතව දෙපස බලා පාර පැනිය යුතුය.'
                },
                {
                  'text': 'පයින් යන අයට රතු පැහැති සංඥාව වැටීම 🔴',
                  'imagePath': 'assets/images/rabbit_red_light.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, රතු එළිය වැටී ඇති විට කිසිවිටක පාර පැනීම නොකළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 12: Fire Safety
  HealthModule(
    id: 'fire_safety',
    title: 'Fire Safety',
    sinhalaTitle: 'ගින්නෙන් ආරක්ෂාව',
    icon: '🔥',
    description: 'ගින්දර සහ උණුසුම් දේවලින් සිදුවන අනතුරු වළක්වා ගන්නා ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'fire_safety_matches_storybook',
        title: 'කතන්දරය: ගිනිකූර සහ බළල් පැටියා 🐱',
        description:
            'ගිනිපෙට්ටි සහ ලයිටර් භාවිතයේ අනතුරුදායක බව පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, ගිනිකූරු එක්ක සෙල්ලම් කරන්න ගිහින් අනතුරක් කරගන්න හැදුව බළල් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐱📦',
              'text':
                  'චූටි බළල් පැටියා කුස්සියේ සෙල්ලම් කරමින් ඉන්නකොට මේසය උඩ තිබුණු ගිනිකූරු පෙට්ටියක් දැක්කා.'
            },
            {
              'emoji': '🐱🔥',
              'text':
                  '"මේකෙන් ලස්සනට ගින්දර දල්වන්න පුළුවන්" කියලා බළල් පැටියා ගිනිකූරක් අරන් ගසන්න හැදුවා.'
            },
            {
              'emoji': '🐱🚫',
              'text':
                  'අම්මා දුවගෙන ඇවිත් ගිනිකූර අතින් අරන් කිව්වා, "ළමයි ගිනිකූරු අල්ලන්න හොඳ නැහැ, මුළු ගෙදරම ගිනි ගන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐱⚽',
              'text':
                  'බළල් පැටියා ගින්දර භයානකයි කියලා තේරුම් අරන්, එයාගේ සෙල්ලම් බෝලය අරන් සාලෙට ගියා.'
            },
            {
              'emoji': '❓',
              'text':
                  'කුඩා දරුවන් වන අප විසින් ගිනිකූරු හෝ ලයිටර භාවිත කර සෙල්ලම් කිරීම සුදුසුද?',
              'choices': [
                {
                  'text': 'ඔව්, ගින්දර සමඟ සෙල්ලම් කිරීම විනෝදජනකයි 🔥',
                  'imagePath': 'assets/images/cat_playing_fire.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ! ගින්දර ඉතා අනතුරුදායකයි, සිරුර පිච්චී යා හැක.'
                },
                {
                  'text':
                      'නැත, ගින්දර අනතුරුදායක බැවින් කිසිවිටක අත නොතැබිය යුතුය 🚫',
                  'imagePath': 'assets/images/cat_safe_fire.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! ගිනිකූරු හෝ ලයිටර ළමයින් ස්පර්ශ නොකළ යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'fire_safety_hot_stove_storybook',
        title: 'කතන්දරය: රත් වූ ලිප සහ මී පැටියා 🐭',
        description: 'රත් වූ ලිප සහ උණුසුම් භාජන අසලින් ආරක්ෂා වීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කුස්සියේ රත් වුණු ලිප ළඟට ගිය චූටි මී පැටියා බේරුණු කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐭🍲',
              'text':
                  'චූටි මී පැටියා කුස්සියේ අම්මා රසවත් සුප් හදන සුවඳ දැනී එතැනට දිව ආවා.'
            },
            {
              'emoji': '🐭🔥',
              'text':
                  'ලිප උඩ රත් වෙමින් තිබුණු සුප් තාච්චිය අල්ලලා බලන්න මී පැටියා අත දිගු කළා.'
            },
            {
              'emoji': '🐭🚫',
              'text':
                  'අම්මා කෑගැසුවා, "මී පැටියෝ, රත් වූ ලිප හෝ තාච්චි අල්ලන්න එපා! අත තදින් පිච්චෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐭🍲',
              'text':
                  'මී පැටියා අත පස්සට ගත්තා. අම්මා මේසය උඩ නිවෙන්න තිබුණු සුප් කෝප්පය මී පැටියාට බොන්න දුන්නා.'
            },
            {
              'emoji': '❓',
              'text':
                  'මුළුතැන්ගෙයි ඇති රත් වූ ලිප, කේතලය හෝ තාච්චි වැනි දේ දුටු විට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ඒවා ස්පර්ශ නොකර ඈතින් සිටීම 🚫',
                  'imagePath': 'assets/images/mouse_safe_stove.png',
                  'isCorrect': true,
                  'feedback':
                      'නිවැරදියි! රත් වූ උපකරණ ස්පර්ශ කිරීමෙන් බරපතල තුවාල සිදුවිය හැක.'
                },
                {
                  'text':
                      'ඒවායේ රස්නය බැලීමට අතින් අල්ලා බැලීමට උත්සාහ කිරීම 🖐️',
                  'imagePath': 'assets/images/mouse_touching_stove.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි අනතුරක් විය හැක! තදින් පිළිස්සීමට ලක්විය හැක.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 13: Active Body
  HealthModule(
    id: 'active_body',
    title: 'Active Body',
    sinhalaTitle: 'ක්‍රියාශීලී දිවිය',
    icon: '🏃',
    description: 'ශාරීරික ක්‍රියාකාරකම් සහ සෙල්ලම් කිරීමේ වැදගත්කම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'active_body_screen_time_storybook',
        title: 'කතන්දරය: දවස පුරා ටැබ් එක බලපු බනී 🐰',
        description: 'ජංගම දුරකථන සහ ටැබ් භාවිතය සීමා කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දවස පුරාම ෆෝන් එක බලලා ඔලුව රිදුණු බනී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰📱',
              'text':
                  'චූටි බනී පැටියා උදේ ඉඳන් රෑ වෙනකන් ෆෝන් එකෙන් වීඩියෝ බලන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🐰😢',
              'text':
                  'සෙල්ලම් කරන්නේ නැතුව එක දිගටම ෆෝන් එක බලපු නිසා බනීගේ ඔලුව සහ ඇස් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🐰🌳',
              'text':
                  'තාත්තා ඇවිත් කිව්වා, "පුතේ, හැමතිස්සෙම ෆෝන් බලන්නේ නැතුව මිදුලට ගිහින් සෙල්ලම් කරන්න" කියලා.'
            },
            {
              'emoji': '🐰🏃',
              'text':
                  'බනී ෆෝන් එක තියලා මිදුලේ සෙල්ලම් කළා. දැන් එයාගේ ඇස් රිදෙන්නෙත් නැහැ, ඇඟටත් හරි සනීපයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'නීරෝගී දරුවෙකු වීමට නම් අප දිනපතා ජංගම දුරකථන හෝ ටැබ් භාවිතය කළ යුත්තේ කෙසේද?',
              'choices': [
                {
                  'text': 'දවස පුරාම එක දිගටම වීඩියෝ බලනවා 📱',
                  'imagePath': 'assets/images/rabbit_glued_screen.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එක දිගටම බැලීමෙන් ඇස් පෙනීම සහ මොළය වෙහෙසට පත්වේ.'
                },
                {
                  'text':
                      'ඉතා කෙටි වෙලාවක් පමණක් බලා ඉතිරි කාලයේ සෙල්ලම් කරනවා 🏃',
                  'imagePath': 'assets/images/rabbit_playing_ball.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සීමිත වෙලාවක් බලා එළිමහනේ ක්‍රීඩා කිරීම ඉතා ගුණදායකයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'active_body_outdoor_play_storybook',
        title: 'කතන්දරය: මිදුලේ සෙල්ලම් කළ සිංහ පැටියා 🦁',
        description: 'එළිමහන් ක්‍රීඩා මඟින් ශරීරය ශක්තිමත් වීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, එළිමහනේ දුව පැන සෙල්ලම් කරලා ශක්තිමත් වුණු සිංහ පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦁⚽',
              'text':
                  'චූටි සිංහ පැටියා හැමදාම හවස් වෙද්දී යාළුවෝ එක්ක වත්තට එකතු වෙලා සෙල්ලම් කරනවා.'
            },
            {
              'emoji': '🦁💪',
              'text':
                  'දුවලා, පැනලා, බෝල සෙල්ලම් කරපු නිසා සිංහ පැටියාගේ ඇඟ හරිම ශක්තිමත් වුණා.'
            },
            {
              'emoji': '🦁🐨',
              'text':
                  'හැමදාම ගෙට වෙලා ඉන්න කෝලා පැටියාට සෙල්ලම් කරන්න එන්න කියලා සිංහ පැටියා ආරාධනා කළා.'
            },
            {
              'emoji': '🦁🥳',
              'text':
                  'දෙන්නත් එක්ක සතුටින් දිව්වා. දැන් කෝලා පැටියාගේ කම්මැලිකම නැතිවෙලා හරිම සතුටින් ඉන්නවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'හැමදාම ගෙට වී ජංගම දුරකථනය බලමින් කම්මැලි වී සිටින යාළුවෙකුට අප පැවසිය යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text':
                      'සවස් වරුවේ එළිමහනට පැමිණ එකතු වී සෙල්ලම් කිරීමට පැවසීම 🦁🥳',
                  'imagePath': 'assets/images/lion_outdoor_play.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! යාළුවාගේ කම්මැලිකම නැති කර සනීපයෙන් තැබීමට එළිමහන් සෙල්ලම්වලට එක් කරගත යුතුය.'
                },
                {
                  'text': 'නිවස තුළම වී තව තවත් ගේම් සෙල්ලම් කිරීමට පැවසීම 📱',
                  'imagePath': 'assets/images/lion_lazy_couch.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, එය යාළුවා තවත් අසනීප හා කම්මැලි කිරීමට හේතු වේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 14: Good Sleep
  HealthModule(
    id: 'good_sleep',
    title: 'Good Sleep',
    sinhalaTitle: 'සුව නින්ද',
    icon: '💤',
    description: 'වේලාසනින් නිදාගැනීමේ සහ හොඳ නින්දක ඇති වැදගත්කම.',
    activities: [
      HealthActivity(
        id: 'good_sleep_early_storybook',
        title: 'කතන්දරය: රෑ වෙනකන් නිදි නැති බකමූණා 🦉',
        description: 'වේලාසනින් නින්දට යාමේ වැදගත්කම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, රෑ පරක්කු වෙලා නිදාගෙන පහුවදා පාසලේදී නිදිමත වුණු බකමූණු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦉📺',
              'text':
                  'චූටි බකමූණු පැටියා රෑ දොළහ වෙනකන් ටීවී බලමින් නිදි නැතිව ඉන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🦉😴',
              'text':
                  'පරක්කු වෙලා නිදාගත්ත නිසා පහුවදා උදේ පාසල් යන්න ඇහැරෙනකොට බකමූණාට තදින්ම කම්මැලිකමක් දැනුණා.'
            },
            {
              'emoji': '🦉🏫',
              'text':
                  'පාසලේදී නිදිමත නිසා ගුරුතුමිය කියපු කිසිම දෙයක් බකමූණු පැටියාට මතක හිටියේ නැහැ.'
            },
            {
              'emoji': '🦉💤',
              'text':
                  'අම්මා කිව්වා, "හැමදාම රෑට කලින් නිදාගත්තොත් උදේට සතුටින් ඇහැරෙන්න පුළුවන්" කියලා. බකමූණා කලින් නිදාගන්න පුරුදු වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ මොළය සහ ශරීරය නීරෝගීව තබාගැනීමට අප දිනපතා කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'රෑ බෝවන තෙක් අවදි වී සිට පරක්කු වී නිදාගැනීම 🦉',
                  'imagePath': 'assets/images/owl_tired_sleepy.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, නිදි වැරීම නිසා මතක ශක්තිය අඩුවී ඇඟ විඩාවට පත්වේ.'
                },
                {
                  'text':
                      'රාත්‍රී කාලයේ වේලාසනින් නින්දට ගොස් ප්‍රමාණවත් නින්දක් ලැබීම 💤',
                  'imagePath': 'assets/images/owl_sleeping_cozy.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! වේලාසනින් නිදාගැනීමෙන් පසුදින උදේ සතුටින් අවදි විය හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'good_sleep_screens_storybook',
        title: 'කතන්දරය: මිහිරි හීන දකින වලස් පැටියා 🐻',
        description: 'නින්දට පෙර දුරකථන/ටැබ් භාවිතය නතර කිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නින්දට කලින් ෆෝන් එක තියලා සුව නින්දක් ලබාගත්ත වලස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐻📱',
              'text':
                  'චූටි වලස් පැටියා හැමදාම රෑ නින්දට යන්න කලින් ඇඳ උඩ ඉඳන් ෆෝන් එකෙන් ගේම් ගැහුවා.'
            },
            {
              'emoji': '🐻👀',
              'text':
                  'ෆෝන් එකේ නිල් ආලෝකය නිසා වලස් පැටියාට රෑට ලෙහෙසියෙන් නින්ද ගියේ නැහැ.'
            },
            {
              'emoji': '🐻🚫',
              'text':
                  'තාත්තා කිව්වා, "නින්දට පැයකට කලින් ෆෝන් සහ ටැබ් පැත්තකින් තියන්න ඕනේ" කියලා ඒවා අරන් තැබුවා.'
            },
            {
              'emoji': '🐻💤',
              'text':
                  'වලස් පැටියා සන්සුන්ව ඇස් පියාගත්තා. එයාට ලස්සන හීන පෙනී සුව නින්දක් ලැබුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'සුව නින්දක් ලබාගැනීම සඳහා රාත්‍රී නින්දට පෙර අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'ජංගම දුරකථන සහ ටැබ් භාවිතය නතර කර නිදාගැනීම 💤',
                  'imagePath': 'assets/images/bear_sleeping_peacefully.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! නින්දට පෙර තිර (screens) භාවිතය නැවැත්වීමෙන් මොළයට විවේකයක් ලැබේ.'
                },
                {
                  'text': 'ඇඳ මත සිට සින්දු ඇසීම හෝ ක්‍රීඩා කිරීම 📱',
                  'imagePath': 'assets/images/bear_screen_bed.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, නින්දට පෙර තිර දෙස බැලීමෙන් නින්දට බාධා ඇතිවේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 15: Hydration Hero
  HealthModule(
    id: 'hydration_hero',
    title: 'Hydration Hero',
    sinhalaTitle: 'නීරෝගී පැන්',
    icon: '💧',
    description: 'කෘත්‍රිම බීම වෙනුවට පිරිසිදු වතුර බීමේ වැදගත්කම ඉගෙන ගනිමු.',
    activities: [
      HealthActivity(
        id: 'hydration_hero_sodas_storybook',
        title: 'කතන්දරය: කෝලා බීම බීපු මුව පැටියා 🦌',
        description: 'පැණි බීම සීමා කිරීම සහ පිරිසිදු ජලය පානය කිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තිබහට සෝඩා බීලා බඩ රිදුණු මුව පැටියා වතුර බොන්න පුරුදු වුණු හැටි අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦌🥤',
              'text':
                  'චූටි මුව පැටියා සෙල්ලම් කරලා ඇවිත් තිබහ වුණාම හැමවෙලේම පැණි බීම බෝතල් බොන්න ඉල්ලුවා.'
            },
            {
              'emoji': '🦌😢',
              'text':
                  'පැණි බීම ගොඩක් බීපු නිසා මුව පැටියාට නිතරම බඩ රිදෙන්න ගත්තා, ඇඟට මහන්සියක් දැනුණා.'
            },
            {
              'emoji': '🦌💧',
              'text':
                  'වෛද්‍ය අලි මාමා කිව්වා, "පැණි බීමවල අහිතකර සීනි තියෙනවා, තිබහට හොඳම දේ පිරිසිදු වතුර" කියලා.'
            },
            {
              'emoji': '🦌✨',
              'text':
                  'එදා ඉඳන් තිබහ හැදුණු හැමවෙලේම මුව පැටියා පිරිසිදු වතුර බීවා. දැන් එයා හරිම ක්‍රියාශීලීයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'සෙල්ලම් කරලා මහන්සි වී තිබහ දැනුණු විට අප පානය කළ යුතු හොඳම පානය කුමක්ද?',
              'choices': [
                {
                  'text': 'කෘත්‍රිම පැණි බීම සහ සෝඩා වර්ග 🥤',
                  'imagePath': 'assets/images/deer_unhealthy_drink.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඒවායේ අඩංගු අහිතකර රසායනික ද්‍රව්‍ය සිරුරට අහිතකරයි.'
                },
                {
                  'text': 'පිරිසිදු සහ නීරෝගී වතුර 🥛',
                  'imagePath': 'assets/images/deer_drinking_water.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! පිරිසිදු ජලය අපගේ ශරීරය නිරෝගීව හා ප්‍රබෝධමත්ව තබයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'hydration_hero_importance_storybook',
        title: 'කතන්දරය: කම්මැලි ඔටු පැටියා සහ වතුර වීදුරුව 🐪',
        description: 'දිනපතා සිරුරට අවශ්‍ය ප්‍රමාණයට ජලය පානය කිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, වතුර බොන්න අමතක කරලා ඇඟට පණ නැති වුණු ඔටු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐪☀️',
              'text':
                  'චූටි ඔටු පැටියා දවස පුරාම වතුර බොන්න අමතක කරලා සෙල්ලම් කරමින් හිටියා.'
            },
            {
              'emoji': '🐪😢',
              'text':
                  'වතුර නොබීපු නිසා ඔටු පැටියාගේ තොල් වියලිලා, ඇඟ තදින්ම රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🐪🥛',
              'text':
                  'අම්මා කිව්වා, "අපේ ඇඟ ඇතුලේ වතුර අඩුවුණාම අපිට මහන්සි වෙනවා, දවසට වතුර වීදුරු 6ක්වත් බොන්න ඕනේ" කියලා.'
            },
            {
              'emoji': '🐪✨',
              'text':
                  'ඔටු පැටියා වහාම වතුර වීදුරුවක් බීවා. දැන් එයාගේ තොල් වියලි නැහැ, ඇඟට පණ ආවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ශරීරය නීරෝගීව තබාගැනීමට දිනකට අවම වශයෙන් වතුර වීදුරු කීයක්වත් පානය කළ යුතුද?',
              'choices': [
                {
                  'text': 'වතුර වීදුරු 6ක් හෝ 8ක් පමණ 🥛',
                  'imagePath': 'assets/images/camel_drinking_water.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! සිරුර ප්‍රබෝධමත්ව තබා ගැනීමට ප්‍රමාණවත් වතුර ප්‍රමාණයක් පානය කිරීම අත්‍යවශ්‍ය වේ.'
                },
                {
                  'text': 'එක වතුර වීදුරුවක්වත් නොබී සිටීම 🚫',
                  'imagePath': 'assets/images/camel_dehydrated.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, වතුර නොබී සිටීමෙන් සිරුර වියලි වී ලෙඩ රෝග සාදයි.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 16: Animal Safety
  HealthModule(
    id: 'animal_safety',
    title: 'Animal Safety',
    sinhalaTitle: 'සත්ව ආරක්ෂාව',
    icon: '🐕',
    description: 'සුරතල් සතුන් සහ මඟතොට සතුන් සමඟ ආරක්ෂිතව කටයුතු කරන ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'animal_safety_dogs_storybook',
        title: 'කතන්දරය: බල්ලන් කුපිත නොකළ ලේන් පැටියා 🐿️',
        description: 'මඟතොට සිටින බල්ලන්ට ගල් නොගැසීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාරේ ඉන්න බල්ලෙක් කුපිත කරන්න ගිහින් බේරුණු ලේන් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐿️🐕',
              'text':
                  'චූටි ලේන් පැටියා පාරේ බැඳලා නැති නන්නාදුනන බල්ලෙක් ඉන්නවා දැකලා ගලක් අරන් ගහන්න හැදුවා.'
            },
            {
              'emoji': '🐕🐿️',
              'text':
                  'බල්ලා කේන්ති ගිහින් ලේන් පැටියා පසුපස හපා කන්න වේගයෙන් බුරමින් දුවගෙන ආවා.'
            },
            {
              'emoji': '🐿️🚫',
              'text':
                  'තාත්තා ලේන් පැටියාව වඩාගෙන බේරගෙන කිව්වා, "පුතේ, පාරේ ඉන්න සත්තුන්ට ගල් ගහලා කුපිත කරන්න හොඳ නැහැ" කියලා.'
            },
            {
              'emoji': '🐿️🐕',
              'text':
                  'ලේන් පැටියා සත්තුන්ට ආදරය කරන්න ඉගෙන ගත්තා. බල්ලා සන්සුන්ව එතැනින් යන්න ගියා.'
            },
            {
              'emoji': '❓',
              'text':
                  'මඟ තොටේදී පාරේ සිටින සුනඛයන් (බල්ලන්) දුටු විට අප නොකළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'උන්ට ගල් ගැසීම හෝ කූරු වලින් ඇන කුපිත කිරීම 🐕',
                  'imagePath': 'assets/images/squirrel_teasing_dog.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! බල්ලා කෝප වී සපා කෑමට ඉඩ ඇති අතර එය අනතුරුදායකයි.'
                },
                {
                  'text': 'උන්ට කරදර නොකර ඈතින් නිහඬව ගමන් කිරීම 🚶',
                  'imagePath': 'assets/images/squirrel_safe_dog.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සතුන් කුපිත නොකර අපගේ ගමන යාම ආරක්ෂිතම ක්‍රමයයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'animal_safety_cats_storybook',
        title: 'කතන්දරය: වල් බළලෙක් අල්ලන්න ගිය කිටී 🐱',
        description: 'නන්නාදුනන සතුන් ස්පර්ශ නොකිරීම පිළිබඳ කතාවක්.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාරේ ඉන්න වල් බළලෙක් වඩාගන්න ගිහින් නියපොතු පාර කන්න හැදුව කිටීගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐱🐈',
              'text':
                  'චූටි පූස් පැටියා (කිටී) පාර අයිනේ හිටපු අපිරිසිදු වල් බළලෙක් දැකලා වඩාගන්න හැදුවා.'
            },
            {
              'emoji': '🐈😿',
              'text':
                  'වල් බළලා බය වෙලා කිටීගේ අත සූරන්න නියපොතු digu කරලා ගොරවන්න ගත්තා.'
            },
            {
              'emoji': '🐱🚫',
              'text':
                  'අක්කා කිටීව පස්සට ඇදලා කිව්වා, "නන්නාදුනන සත්තු අපිට ලෙඩ බෝ කරන්න පුළුවන්, අනවශ්‍ය ලෙස අල්ලන්න එපා" කියලා.'
            },
            {
              'emoji': '🐱🐕',
              'text':
                  'කිටී අත හෝදගෙන ගෙදර සුරතල් බල්ලා එක්ක සෙල්ලම් කළා. දැන් එයා ආරක්ෂිතයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'නන්නාදුනන හෝ වල් සතුන් අපව සපා කෑමට හෝ සූරා දැමීමට උත්සාහ කරන්නේ ඇයි?',
              'choices': [
                {
                  'text':
                      'ඔවුන් අප දැක බිය වී තමන්ව ආරක්ෂා කර ගැනීමට උත්සාහ කරන නිසා 🚫',
                  'imagePath': 'assets/images/item_friendly_cat.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සතුන් බිය වූ විට ප්‍රහාර එල්ල කරන බැවින් ඔවුන්ට කරදර නොකර ඈතින් සිටිය යුතුය.'
                },
                {
                  'text': 'ඔවුන් අප සමඟ සෙල්ලම් කිරීමට ආදරයෙන් පැමිණෙන නිසා 🐈',
                  'imagePath': 'assets/images/item_angry_wild_cat.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, නන්නාදුනන සතුන් බිය වී අපට හානි කළ හැකි බැවින් ළඟට නොයා යුතුය.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 17: Eye Care
  HealthModule(
    id: 'eye_care',
    title: 'Eye Care',
    sinhalaTitle: 'නෙත් සුරකිමු',
    icon: '👁️',
    description: 'ඇස් පෙනීම සුරක්ෂිත කරගන්නා සහ ඇස් ආරක්ෂා කරන ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'eye_care_rubbing_storybook',
        title: 'කතන්දරය: අපිරිසිදු දෑතින් ඇස් පිස දැමූ වඳුරා 🐒',
        description: 'කුණු දෑත්වලින් ඇස් ඇතිල්ලීමෙන් වැළකීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, මඩ ගෑවුණු අත්වලින් ඇස් අතුල්ලා ලෙඩ වුණු වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐒🪵',
              'text':
                  'චූටි වඳුරු පැටියා වත්තේ පස් සෙල්ලම් කරලා අත් දෙකේම කුණු ගෑවිලා තිබුණා.'
            },
            {
              'emoji': '🐒😢',
              'text':
                  'එකපාරටම ඇහේ යමක් ගෑවුණා කියලා වඳුරු පැටියා අපිරිසිදු දෑතින් ඇස තදින් පිස දැම්මා.'
            },
            {
              'emoji': '🐒👀',
              'text':
                  'අපිරිසිදු අත්වල තිබුණු විෂබීජ නිසා වඳුරු පැටියාගේ ඇස රතු වෙලා තදින් රිදෙන්න ගත්තා.'
            },
            {
              'emoji': '🐒✨',
              'text':
                  'අම්මා වතුරෙන් ඇස සෝදලා බෙහෙත් දැම්මා. එදා ඉඳන් කුණු අත්වලින් ඇස් අල්ලන්නේ නැහැ කියලා වඳුරා පොරොන්දු වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ඇස්වලට කුණු හෝ දූවිලි ගිය විට අප කිසිවිටක නොකළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'අපිරිසිදු දෑත්වලින් ඇස් තදින් ඇතිල්ලීම 🚫',
                  'imagePath': 'assets/images/monkey_rubbing_eyes.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, ඇස් ඇතිල්ලීමෙන් විෂබීජ ඇතුළු වී පෙනීම හානි විය හැක.'
                },
                {
                  'text': 'පිරිසිදු සීතල වතුරෙන් ඇස සෝදා දෙමාපියන්ට පැවසීම 💦',
                  'imagePath': 'assets/images/monkey_washing_eyes.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! වතුරෙන් සෝදා වහාම දෙමාපියන්ගේ සහය ලබාගත යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'eye_care_light_storybook',
        title: 'කතන්දරය: අඳුරේ පොත් කියවූ පූස් පැටියා 🐱',
        description: 'ප්‍රමාණවත් ආලෝකයක් යටතේ පොත් කියවීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, අඳුරේ පොත් කියවන්න ගිහින් ඇස් රිදුණු පූස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐱📖',
              'text':
                  'චූටි පූස් පැටියා රෑ වෙලා කාමරයේ ලයිට් එක දාන්නේ නැතුව අඳුරේම පොතක් කියවන්න හැදුවා.'
            },
            {
              'emoji': '🐱😢',
              'text':
                  'අඳුරේ පොත බලන්න ඇස් වෙහෙසපු නිසා පූස් පැටියාගේ ඇස්වලින් කඳුළු වැක්කෙරෙන්න ගත්තා.'
            },
            {
              'emoji': '🐱💡',
              'text':
                  'තාත්තා ඇවිත් කාමරයේ ලයිට් එක දාලා කිව්වා, "අඳුරේ පොත් කියෙව්වොත් ඇස් පෙනීම දුර්වල වෙනවා" කියලා.'
            },
            {
              'emoji': '🐱📖',
              'text':
                  'පූස් පැටියා හොඳ එළියක් යට සන්තෝසෙන් පොත කියෙව්වා. දැන් එයාගේ ඇස් රිදෙන්නේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ ඇස් පෙනීම සුරක්ෂිත කරගැනීම සඳහා පොත් කියවිය යුත්තේ කෙසේද?',
              'choices': [
                {
                  'text': 'ප්‍රමාණවත් ආලෝකයක් ඇති ස්ථානයක පමණක් කියවීම 💡',
                  'imagePath': 'assets/images/cat_reading_lamp.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! හොඳ ආලෝකයක් ඇති තැනක කියවීමෙන් ඇස් ආරක්ෂා වේ.'
                },
                {
                  'text': 'රූපවාහිනිය ළඟටම වී හෝ අඳුරේ පොත් කියවීම 📺',
                  'imagePath': 'assets/images/cat_watching_tv.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එයින් ඇස්වලට දැඩි තෙරපුමක් සහ හානියක් සිදුවේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 18: Nail Care
  HealthModule(
    id: 'nail_care',
    title: 'Nail Care',
    sinhalaTitle: 'පිරිසිදු නියපොතු',
    icon: '💅',
    description: 'නියපොතු කපා පිරිසිදුව තබාගැනීම සහ හොඳ පුරුදු.',
    activities: [
      HealthActivity(
        id: 'nail_care_cutting_storybook',
        title: 'කතන්දරය: දිගු නියපොතු වල සඟවුණු විෂබීජ 🦠',
        description: 'සතිපතා නියපොතු කැපීමේ වැදගත්කම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, දිගු නියපොතු නිසා කෑම කද්දී විෂබීජ බඩට ගිය කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐦🌳',
              'text':
                  'චූටි කුරුළු පැටියාගේ නියපොතු සති ගණනාවකින් කපලා තිබුණේ නැහැ.'
            },
            {
              'emoji': '🐦🦠',
              'text':
                  'දිග නියපොතු අස්සේ මඩ සහ නොපෙනෙන කළු විෂබීජ ගොඩක් පිරිලා තිබුණා.'
            },
            {
              'emoji': '🐦✂️',
              'text':
                  'අම්මා නියපොතු කපනය අරන් කුරුළු පැටියාගේ නියපොතු ලස්සනට කපලා පිරිසිදු කළා.'
            },
            {
              'emoji': '🐦✨',
              'text':
                  'දැන් නියපොතු කොටයි, පිරිසිදුයි. කෑම කනකොට විෂබීජ බඩට යන්නේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ නියපොතු අතර විෂබීජ රැඳීම වැළැක්වීමට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'නියපොතු නොකපා දිගටම වර්ධනය වීමට හැරීම 💅',
                  'imagePath': 'assets/images/item_dirty_nails.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, දිගු නියපොතුවල රැඳෙන කුණු ආහාර සමඟ බඩට යා හැක.'
                },
                {
                  'text': 'සතිපතා නියපොතු කපා පිරිසිදුව තබාගැනීම ✂️',
                  'imagePath': 'assets/images/item_clean_nails.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! නියපොතු කොටට කපා පිරිසිදුව තැබීම සෞඛ්‍යාරක්ෂිතයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'nail_care_biting_storybook',
        title: 'කතන්දරය: නියපොතු හපපු කම්මැලි පැන්ඩා 🐼',
        description: 'කටින් නියපොතු හැපීමේ නරක පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, නියපොතු හපලා බඩේ අමාරුවක් හැදුණු පැන්ඩා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐼🎋',
              'text':
                  'චූටි පැන්ඩා පැටියා නිතරම කම්මැලි හිතුණාම නියපොතු හපන්න පුරුදු වෙලා හිටියා.'
            },
            {
              'emoji': '🐼🤢',
              'text':
                  'නියපොතු හපද්දී නියපොතුවල තිබුණු විෂබීජ පැන්ඩාගේ බඩ ඇතුලට ගියා.'
            },
            {
              'emoji': '🐼😢',
              'text': 'එදා රෑ පැන්ඩාට දරුණු බඩේ අමාරුවක් හැදිලා අඬන්න ගත්තා.'
            },
            {
              'emoji': '🐼✨',
              'text':
                  'අම්මා කිව්වා නියපොතු හැපීම ඉතා නරක පුරුද්දක් කියලා. එදා ඉඳන් පැන්ඩා නියපොතු හැපුවේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'නියපොතු හැපීම හෝ කටින් නියපොතු කඩා දැමීම සුදුසු ක්‍රියාවක්ද?',
              'choices': [
                {
                  'text': 'නැත, නියපොතුවල ඇති විෂබීජ බඩට ගොස් ලෙඩ විය හැක 🚫',
                  'imagePath': 'assets/images/panda_refusing_bite.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! නියපොතු හැපීමෙන් දත්වලට මෙන්ම බඩටද හානි සිදුවේ.'
                },
                {
                  'text': 'ඔව්, එය පහසු ක්‍රමයකි 🐼',
                  'imagePath': 'assets/images/panda_biting_nails.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, එය ඉතා අපිරිසිදු සහ සෞඛ්‍යයට අහිතකර පුරුද්දකි.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 19: Ear Care
  HealthModule(
    id: 'ear_care',
    title: 'Ear Care',
    sinhalaTitle: 'කන් සුරකිමු',
    icon: '👂',
    description: 'කන් ආරක්ෂා කරගන්නා සහ ශ්‍රවණ සෞඛ්‍යය පවත්වා ගන්නා ක්‍රම.',
    activities: [
      HealthActivity(
        id: 'ear_care_safe_storybook',
        title: 'කතන්දරය: කන ඇතුලට පැන්සල් දාපු මී පැටියා 🐭',
        description: 'තියුණු උපකරණ කන තුළට ඇතුළු නොකිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කන ඇතුලට කූරක් දාන්න ගිහින් බේරුණු මී පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐭🏡',
              'text':
                  'චූටි මී පැටියා සාලේ මේසය උඩ තිබුණු කොණ්ඩා කූරක් අරන් කන ඇතුලට දාන්න හැදුවා.'
            },
            {
              'emoji': '🐭🚫',
              'text':
                  'ඒක දැකලා අම්මා බය වෙලා දුවගෙන ඇවිත් මී පැටියාගේ අතින් කොණ්ඩා කූර ගත්තා.'
            },
            {
              'emoji': '🐭⚠️',
              'text':
                  'අම්මා කිව්වා, "කන ඇතුලට හෙයාපින්, පැන්සල් හෝ කූරු වගේ තියුණු දේවල් දැම්මොත් කන පැලෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐭✨',
              'text':
                  'අම්මා මෘදු රෙදි කැබැල්ලකින් කන පිටතින් පිසදා පිරිසිදු කළා. මී පැටියා බේරුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපගේ කන් කැසීමක් හෝ අපිරිසිදු බවක් දැනෙන විට කිසිවිටක නොකළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'කන ඇතුළට පැන්සල්, කූරු හෝ තියුණු දේවල් දැමීම 🚫',
                  'imagePath': 'assets/images/mouse_pencil_ear.png',
                  'isCorrect': false,
                  'feedback':
                      'අතිශයින්ම අනතුරුදායකයි! කන් බෙරයට හානි වී ඇසීම නැතිවිය හැක.'
                },
                {
                  'text':
                      'තියුණු දේවල් නොදමා දෙමාපියන්ට පවසා පිරිසිදු කරගැනීම 👂',
                  'imagePath': 'assets/images/mouse_safe_ear.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! හැමවිටම වැඩිහිටියෙකු ලවා මෘදු ලෙස පිරිසිදු කරගත යුතුය.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'ear_care_loud_sounds_storybook',
        title: 'කතන්දරය: සද්දෙට සින්දු ඇසූ වලහා 🐻',
        description: 'අධික ශබ්දවලින් කන් ආරක්ෂා කරගැනීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, හෙඩ්ෆෝන් එකෙන් සද්දෙට සින්දු අහලා කන් රිදුණු වලස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐻🎧',
              'text':
                  'චූටි වලස් පැටියා හෙඩ්ෆෝන් එකක් දාලා සින්දුවක් අහන්න පටන් ගත්තා.'
            },
            {
              'emoji': '🐻😢',
              'text':
                  'සින්දුව ලස්සන නිසා වලස් පැටියා සද්දේ උපරිමයටම වැඩි කළා. සද්දේ වැඩිකමට වලහගේ කන් රිදුණා.'
            },
            {
              'emoji': '🐻🚫',
              'text':
                  'තාත්තා හෙඩ්ෆෝන් එක ගලවලා කිව්වා, "සද්දෙට සින්දු ඇහුවොත් කන් ඇසීම නැතිවෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐻🎶',
              'text':
                  'වලස් පැටියා හෙඩ්ෆෝන් එක ගලවලා සාමාන්‍ය සද්දෙන් සින්දු ඇහුවා. දැන් වලස් පැටියා සතුටින්.'
            },
            {
              'emoji': '❓',
              'text':
                  'හෙඩ්ෆෝන් හෝ ස්පීකර් භාවිතයෙන් ඉතා අධික ශබ්දයකින් සංගීතය ඇසීමෙන් අපට සිදුවන හානිය කුමක්ද?',
              'choices': [
                {
                  'text':
                      'කන් ඇසීමේ ස්නායු දුර්වල වී ශ්‍රවණ ශක්තිය නැති වී යා හැක 🎧',
                  'imagePath': 'assets/images/bear_loud_headphones.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! අධික ශබ්දය අපගේ කන් බෙර සහ ඇසීමේ හැකියාව සදහටම අඩපණ කළ හැක.'
                },
                {
                  'text': 'කන් පිරිසිදු වී ශබ්ද වඩාත් හොඳින් ඇසීමට පටන් ගනී 🎶',
                  'imagePath': 'assets/images/bear_soft_music.png',
                  'isCorrect': false,
                  'feedback': 'අපොයි නැහැ, අධික ශබ්දය කන්වලට ඉතා හානිකර වේ.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 20: Clean Surroundings
  HealthModule(
    id: 'clean_surroundings',
    title: 'Clean Surroundings',
    sinhalaTitle: 'පිරිසිදු වටපිටාව',
    icon: '🧹',
    description:
        'නිවස සහ පරිසරය පිරිසිදුව තබාගෙන ලෙඩ රෝග සහ අනතුරු වළක්වා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'clean_surroundings_toys_storybook',
        title: 'කතන්දරය: සෙල්ලම් බඩු විසිරවූ කුරුළු පැටියා 🐦',
        description: 'සෙල්ලම් බඩු නැවත අස් කර තැබීමේ පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, සෙල්ලම් බඩු බිම දාලා තාත්තාව ඇදගෙන වැටෙන්න ගිය කුරුළු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐦🧸',
              'text':
                  'චූටි කුරුළු පැටියා සාලේ පුරාම සෙල්ලම් බඩු විසුරුවලා සෙල්ලම් කළා.'
            },
            {
              'emoji': '🐦🏃',
              'text':
                  'සෙල්ලම් කරලා ඉවර වෙලා සෙල්ලම් බඩු බිම තියලා කුරුළු පැටියා කුස්සියට දිව්වා.'
            },
            {
              'emoji': '🐦⚠️',
              'text':
                  'එකපාරටම ආපු තාත්තා බිම තිබුණු සෙල්ලම් බඩුවක පය පැටලී ලිස්සා වැටෙන්න ගියා.'
            },
            {
              'emoji': '🐦📦',
              'text':
                  'කුරුළු පැටියා බය වෙලා දුව ඇවිත් සෙල්ලම් බඩු පෙට්ටියට දැම්මා. දැන් සාලේ ලස්සනයි, පිරිසිදුයි.'
            },
            {
              'emoji': '❓',
              'text':
                  'සෙල්ලම් බඩු වලින් සෙල්ලම් කර අවසන් වූ පසු අප වහාම කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text':
                      'වෙනත් අය ලිස්සා වැටෙන ලෙස බිම විසිර තිබෙන්නට හැරීම 🧸',
                  'imagePath': 'assets/images/item_scattered_toys.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි එපා! බිම ඇති සෙල්ලම් බඩුවල පය පැටලී ඕනෑම අයෙක් වැටී තුවාල විය හැක.'
                },
                {
                  'text': 'සෙල්ලම් බඩු පෙට්ටියක දමා නියමිත ස්ථානයේ තැබීම 📦',
                  'imagePath': 'assets/images/item_clean_toybox.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සෙල්ලම් බඩු නිවැරදි තැන තැබීමෙන් අනතුරු වළක්වා ගත හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'clean_surroundings_garbage_storybook',
        title: 'කතන්දරය: ලෙලි බිම දැමූ දඟකාර වඳුරා 🐒',
        description: 'කුණු බක්කියට පමණක් කසළ බැහැර කිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පාරට විසි කරපු කෙසෙල් ලෙල්ලක් නිසා යාළුවෙක් ලිස්සලා වැටුණු වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐒🍌',
              'text':
                  'චූටි වඳුරු පැටියා කෙසෙල් ගෙඩියක් කාලා ලෙල්ල පාර මැදට විසි කළා.'
            },
            {
              'emoji': '🐿️😢',
              'text':
                  'ඒ පාරෙන්ම ආපු චූටි ලේන් පැටියා කෙසෙල් ලෙල්ලට ලිස්සලා බිම වැටුණා.'
            },
            {
              'emoji': '🐒🗑️',
              'text':
                  'වඳුරු පැටියා දිව ඇවිත් යාළුවාව නැගිට්ටවලා කෙසෙල් ලෙල්ල අරන් කුණු බක්කියට දැම්මා.'
            },
            {
              'emoji': '🐒🧹',
              'text':
                  'යාළුවන්ගෙන් සමාව ගත්තා. එදා ඉඳන් කුණු හැමවෙලේම කුණු බක්කියට විතරයි දාන්නේ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප ගන්නා ආහාරවල ඉතුරු කොටස් හෝ කෙසෙල් ලෙලි වැනි දේවල් දැමිය යුත්තේ කොහේටද?',
              'choices': [
                {
                  'text': 'කුණු කූඩයට (කුණු බක්කියට) පමණක් දැමීම 🗑️',
                  'imagePath': 'assets/images/monkey_trash_bin.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! කසළ නිවැරදිව බැහැර කිරීමෙන් පරිසරය මෙන්ම අපද නිරෝගී වේ.'
                },
                {
                  'text': 'පාර මැදට හෝ බිමට විසි කිරීම 🍌',
                  'imagePath': 'assets/images/monkey_littering.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එයින් පරිසරය අපිරිසිදු වන අතර අනෙකුත් අයට අනතුරු විය හැක.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
  // Module 21: Sneeze Safe
  HealthModule(
    id: 'sneeze_safe',
    title: 'Sneeze Safe',
    sinhalaTitle: 'කිවිසුම් සහ කැස්ස',
    icon: '🤧',
    description: 'කිවිසුම් යැවීමේදී සහ කහින විට නිවැරදි සෞඛ්‍ය පුරුදු අනුගමනය කරමු.',
    activities: [
      HealthActivity(
        id: 'sneeze_safe_storybook',
        title: 'කතන්දරය: කහින කොට කට වහන වලස් පැටියා 🐻',
        description: 'අන් අයට ලෙඩ රෝග බෝ නොකිරීමට කිවිසුම් යැවීමේ නිවැරදි පුරුදු.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කැස්සක් හැදුණාම අනිත් අයට ලෙඩේ බෝ නොකර ඉන්න වලස් පැටියා කරපු දේ අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐻🤧',
              'text':
                  'චූටි වලස් පැටියාට දවසක් හෙම්බිරිස්සාව හැදිලා තදින් කිවිසුම් යන්නයි, කහින්නයි පටන් ගත්තා.'
            },
            {
              'emoji': '🐻💦',
              'text':
                  'වලස් පැටියා කහිනකොට එයාගේ කටින් විෂබීජ හැමතැනම විසිවෙලා අනිත් අයටත් බෝවෙන්න ගියා.'
            },
            {
              'emoji': '🐻🧻',
              'text':
                  'අම්මා ඇවිත් වලස් පැටියාට ලේන්සුවක් දීලා කිව්වා, "කහිනකොටයි කිවිසුම් යවනකොටයි මේකෙන් කට වහගන්න" කියලා.'
            },
            {
              'emoji': '🐻💪',
              'text':
                  'ලේන්සුවක් නැති වුණොත් වලස් පැටියා තමන්ගේ වැලමිටෙන් කට ආවරණය කරගෙන කහින්න පුරුදු වුණා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපට කැස්සක් හෝ කිවිසුමක් යන විට අප අනිවාර්යයෙන්ම කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'කට සහ නාසය ආවරණය නොකර හයියෙන් කිවිසුම් යැවීම 🚫',
                  'imagePath': 'assets/images/bunny_earache_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එසේ කිරීමෙන් විෂබීජ වාතයට එකතු වී අන් අයද රෝගී වේ.'
                },
                {
                  'text': 'ලේන්සුවකින්, ටිෂූ එකකින් හෝ වැලමිටෙන් කට සහ නාසය ආවරණය කිරීම 🧻',
                  'imagePath': 'assets/images/bunny_wash_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! එසේ කිරීමෙන් විෂබීජ පැතිරීම වළක්වා අන් අයවද ආරක්ෂා කළ හැක.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'sneeze_safe_wash_hands_storybook',
        title: 'කතන්දරය: අත් සෝදන බලු පැටියා 🐶',
        description: 'කිවිසුම් යැවීමෙන් පසු අත් සේදීමේ වැදගත්කම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කිවිසුම් යවලා අත් සෝදන්නේ නැතුව යාළුවොත් එක්ක සෙල්ලම් කරන්න ගිය බලු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐶🤧',
              'text':
                  'චූටි බලු පැටියා සෙල්ලම් කරන ගමන් එයාගේ අත් දෙකටම කිවිසුම් යැව්වා.'
            },
            {
              'emoji': '🐶⚽',
              'text':
                  'අත් සෝදන්නේ නැතුව බලු පැටියා යාළුවොත් එක්ක බෝල ගහන්න ගියා.'
            },
            {
              'emoji': '🤒🐱',
              'text':
                  'පහුවදා බලු පැටියාගේ විෂබීජ නිසා යාළුවා වුණු පූස් පැටියාටත් ලෙඩ වුණා.'
            },
            {
              'emoji': '🐶🧼',
              'text':
                  'බලු පැටියාට ගොඩක් දුක හිතුණා. එදා ඉඳන් කිවිසුම් යැව්වට පස්සේ හැමවෙලේම සබන් දාලා අත් හේදුවා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අතට කිවිසුම් යැවීමෙන් හෝ කැස්සෙන් පසුව අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'අත් නොසෝදා අනෙක් අය සමඟ සෙල්ලම් කිරීම ⚽',
                  'imagePath': 'assets/images/bunny_eating_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එසේ කිරීමෙන් අපේ අතේ ඇති විෂබීජ අන් අයටද බෝ වේ.'
                },
                {
                  'text': 'සබන් දා අත් හොඳින් සෝදා පිරිසිදු කරගැනීම 🧼',
                  'imagePath': 'assets/images/bunny_washing_hands.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! අත් සේදීමෙන් විෂබීජ විනාශ වී අපත් අන් අයත් ආරක්ෂා වේ.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'spit_safety_germ_storybook',
        title: 'කතන්දරය: පුංචි කෙළ බිඳුවේ රහස 🦠',
        description: 'හැමතැනම කෙළ ගැසීමෙන් විෂබීජ පැතිරෙන ආකාරය සහ එය වැළැක්වීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, බිමට කෙළ ගහන්න ගිහින් ජර්ම් බබාගෙන් බේරුණු චූටි බනී පැටියාගේ කතන්දරය කියවමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰🏫',
              'text':
                  'චූටි බනී පැටියා එදා සන්තෝසෙන් පාසලට ගියා. නමුත් බනී පැටියාට පොඩි කැස්සක් තිබුණා.'
            },
            {
              'emoji': '🐰🦠',
              'text':
                  'බනී පැටියා කැස්ස අතරතුර බිමට කෙළ ගැහුවා. ඒ වෙලාවේ "ජර්ම් බබා" කියන පුංචි විෂබීජයා බිමට වැටිලා හයියෙන් හිනා වුණා.'
            },
            {
              'emoji': '🦠👣',
              'text':
                  'ජර්ම් බබා කිව්වා, "හහ් හහ්! දැන් මට මේ බිමෙන් වෙනත් යාළුවන්ගේ අත්වලටයි, සපත්තු සහ සෙල්ලම් බඩුවලටයි යන්න පුළුවන්!" කියලා.'
            },
            {
              'emoji': '🦉🧻',
              'text':
                  'ඒක දැක්ක සෞඛ්‍ය වීරයා වන බකමූණු මාමා බනී පැටියාට කිව්වා, "බනී, හැමතැනම කෙළ ගහන එක හොඳ නැහැ. ඒකෙන් විෂබීජ පැතිරෙනවා. කෙළ දාන්න ඕනේ නම් වැසිකිළියට (washroom) යන්න හෝ ටිෂූ එකක් පාවිච්චි කරන්න" කියලා.'
            },
            {
              'emoji': '🧼💦',
              'text':
                  'බනී පැටියා වහාම ටිෂූ එකක් අරන් කට පිසදමා කුණු කූඩයට දමා සබන් ගා අත් සෝදාගත්තා. දැන් ජර්ම් බබාට යන්න තැනක් නැති වුණා!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපට කැස්සක් ඇති විට හෝ කෙළ ගැසීමට අවශ්‍ය වූ විට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'හැමතැනම බිමට කෙළ ගැසීම 🚫',
                  'imagePath': 'assets/images/bunny_earache_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, බිමට කෙළ ගැසීමෙන් විෂබීජ පැතිරී අන් අය ලෙඩ විය හැක.'
                },
                {
                  'text': 'වැසිකිළියක් (washroom) හෝ ටිෂූ එකක් භාවිතා කර පසුව අත් සේදීම 🧻🧼',
                  'imagePath': 'assets/images/bunny_washing_hands.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! සෞඛ්‍යාරක්ෂිතව කෙළ බැහැර කර අත් සේදීමෙන් විෂබීජ පැතිරීම වළක්වයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'spit_safety_friend_storybook',
        title: 'කතන්දරය: පිරිසිදු මිතුරා සහ බැජ් එක 🥇',
        description: 'පන්තිය පිරිසිදුව තබා ගැනීමට කෙළ බිමට නොගසා සිටීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, පන්තිය පිරිසිදුව තියලා Healthy Me බැජ් එකක් ලැබුණු චූටි ලේන් පැටියාගේ කතන්දරය අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐿️🏫',
              'text':
                  'චූටි ලේන් පැටියා යාළුවොත් එක්ක පන්තියේ සෙල්ලම් කරමින් සිටියා. සෙල්ලම් කරන අතරතුර ලේන් පැටියා බිමට කෙළ ගසන්න හැදුවා.'
            },
            {
              'emoji': '🐰🚫',
              'text':
                  'ඒක දැක්ක එයාගේ හොඳම යාළුවා වුණ රෝසි හාවා පැටියා කිව්වා, "ලේන් පැටියෝ, එපා! බිමට කෙළ ගැහුවොත් ඒ තැන අපිරිසිදු වෙනවා. වෙන යාළුවෙක් ඒක අල්ලන්න හෝ සපත්තුවේ ගෑවෙන්න පුළුවන්" කියලා.'
            },
            {
              'emoji': '🐿️❓',
              'text':
                  'ලේන් පැටියා නැවතිලා ඇහුවා, "එහෙනම් මම මොකක්ද කරන්න ඕනේ යාළුවේ?" කියලා.'
            },
            {
              'emoji': '🧻🗑️',
              'text':
                  'රෝසි කිව්වා, "කෙළ දාන්න ඕනේ නම් වැසිකිළියට (washroom) යන්න. නැත්නම් ටිෂූ එකක් පාවිච්චි කරලා කුණු කූඩයට දාන්න. පස්සේ සබන් ගාලා අත් සෝදන්න" කියලා.'
            },
            {
              'emoji': '🥇🐿️',
              'text':
                  'ලේන් පැටියා ඒ විදිහටම කළා. එයාට පන්තිය පිරිසිදුව තැබූ නිසා ලස්සන "Healthy Me" පදක්කමක් (badge) ලැබුණා!'
            },
            {
              'emoji': '❓',
              'text':
                  'බිමට කෙළ ගැසීමෙන් පරිසරයට සහ අපේ යාළුවන්ට සිදුවන හානිය කුමක්ද?',
              'choices': [
                {
                  'text': 'පරිසරය ලස්සන වීම සහ යාළුවන් සතුටු වීම ✨',
                  'imagePath': 'assets/images/bunny_eating_sticker.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ පැටියෝ, කෙළ ගැසීමෙන් පරිසරය අපිරිසිදු වන අතර ලෙඩ රෝග පැතිරේ.'
                },
                {
                  'text': 'පරිසරය අපිරිසිදු වීම සහ විෂබීජ පැතිරීම 🦠',
                  'imagePath': 'assets/images/bunny_wash_sticker.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! හැමතැනම කෙළ නොගසා පිරිසිදුව තැබීමෙන් අප හැමෝම නිරෝගීව සිටී.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
  // Module 22: Clean Belongings
  HealthModule(
    id: 'clean_belongings',
    title: 'Clean Belongings',
    sinhalaTitle: 'බඩුමුට්ටු පරිස්සම් කරමු',
    icon: '🎒',
    description: 'අපේ සෙල්ලම් බඩු සහ පොත්පත් පිරිසිදුව හා ආරක්ෂිතව තබා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'clean_belongings_storybook',
        title: 'කතන්දරය: සෙල්ලම් බඩු කඩපු වඳුරු පැටියා 🐒',
        description: 'තමන්ගේ බඩුමුට්ටු ආරක්ෂා කරගැනීමේ පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන්ගේ ආසම සෙල්ලම් බඩුව බිම දාලා කඩාගත්ත වඳුරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐒🏎️',
              'text':
                  'චූටි වඳුරු පැටියා එයාගේ ආසම සෙල්ලම් කාර් එකෙන් සෙල්ලම් කරලා ඒක බිමම දාලා ගියා.'
            },
            {
              'emoji': '🐒💥',
              'text':
                  'පස්සේ දුවගෙන එනකොට වඳුරු පැටියාටම කාර් එක පෑගිලා ඒක කැඩිලා ගියා.'
            },
            {
              'emoji': '🐒😭',
              'text':
                  'වඳුරු පැටියා ගොඩක් දුක් වෙලා ඇඬුවා. තාත්තා ඇවිත් කාර් එක හදලා දුන්නා.'
            },
            {
              'emoji': '🐒📦',
              'text':
                  'එදා ඉඳන් වඳුරු පැටියා සෙල්ලම් කරලා ඉවර වුණාම සෙල්ලම් බඩු ඔක්කොම පෙට්ටියට දාලා පරිස්සම් කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ සෙල්ලම් බඩු සහ පොත්පත් කැඩීමෙන් හා අපිරිසිදු වීමෙන් බේරා ගැනීමට අප කළ යුත්තේ කුමක්ද?',
              'choices': [
                {
                  'text': 'සෙල්ලම් කර අවසන් වූ පසු ඒවා නිසි තැනක අසුරා තැබීම 📦',
                  'imagePath': 'assets/images/item_clean_toybox.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! අපේ දේවල් පිරිසිදුව හා ආරක්ෂිතව තබා ගැනීම ඉතා හොඳ පුරුද්දක්.'
                },
                {
                  'text': 'ඕනෑම තැනක විසි කර දැමීම 🏎️',
                  'imagePath': 'assets/images/item_scattered_toys.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, එසේ කිරීමෙන් ඒවා කැඩී යාමට හෝ නැතිවී යාමට ඉඩ ඇත.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'clean_belongings_books_storybook',
        title: 'කතන්දරය: පොත් ඉරාගත් පූස් පැටියා 🐱',
        description: 'පොත්පත් පරිස්සම් කිරීමේ පුරුද්ද.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, තමන්ගේ කතන්දර පොත බිම දාලා ඉරාගත්ත පූස් පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐱📖',
              'text':
                  'චූටි පූස් පැටියා කතන්දර පොතක් කියවලා ඒක බිමම දාලා නිදාගන්න ගියා.'
            },
            {
              'emoji': '🐱🐕',
              'text':
                  'එතනින් දුවගෙන ආපු බලු පැටියාට පෑගිලා පොතේ පිටු ඉරිලා ගියා.'
            },
            {
              'emoji': '🐱😭',
              'text':
                  'පූස් පැටියා උදේ නැගිටලා බලනකොට ආසම පොත ඉරිලා. එයාට ගොඩක් දුක හිතුණා.'
            },
            {
              'emoji': '🐱📚',
              'text':
                  'එදා ඉඳන් පූස් පැටියා පොත් කියවලා ඉවර වුණාම ලස්සනට රාක්කයෙන් තියලා පරිස්සම් කළා.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප පොත් කියවා අවසන් වූ පසු ඒවාට කුමක් කළ යුතුද?',
              'choices': [
                {
                  'text': 'පොත් රාක්කයක හෝ මේසයක් මත පිළිවෙලට තැබීම 📚',
                  'imagePath': 'assets/images/cat_reading_lamp.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! එසේ කිරීමෙන් පොත් ඉරීමෙන් හා අපිරිසිදු වීමෙන් බේරාගත හැක.'
                },
                {
                  'text': 'කියවූ තැනම බිම දමා යාම 📖',
                  'imagePath': 'assets/images/item_angry_wild_cat.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, බිම දැමීමෙන් පොත් පෑගී ඉරී යාමට හෝ කුණු වීමට පුළුවන්.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
  
  // Module 23: Clean Surroundings (Room)
  HealthModule(
    id: 'clean_room',
    title: 'Clean Room',
    sinhalaTitle: 'පිරිසිදු කාමරය',
    icon: '🧹',
    description: 'අපේ කාමරය සහ වටපිටාව පිරිසිදුව තබා ගනිමු.',
    activities: [
      HealthActivity(
        id: 'clean_room_storybook',
        title: 'කතන්දරය: අපිරිසිදු කාමරය සහ හාවා 🐰',
        description: 'තම කාමරය අස්පස් කර පිරිසිදුව තබා ගැනීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කාමරය අපිරිසිදු නිසා තමන්ගේ ආසම පොත හොයාගන්න බැරිවුණ හාවා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐰👗',
              'text':
                  'චූටි හාවා පැටියාගේ කාමරය පුරාම ඇඳුම් සහ පොත්පත් විසිරිලා තිබුණේ. කාමරය ගොඩක් අපිරිසිදුයි.'
            },
            {
              'emoji': '🐰📖',
              'text':
                  'දවසක් හාවාට එයාගේ ආසම කතන්දර පොත හොයාගන්න ඕනේ වුණා. ඒත් කාමරේ අවුල් නිසා හොයාගන්න බැරි වුණා.'
            },
            {
              'emoji': '🐰🧹',
              'text':
                  'හාවා පැටියා අම්මත් එක්ක එකතු වෙලා කාමරයේ ඇඳුම් නමලා තියලා, පොත් ටික රාක්කයට දැම්මා.'
            },
            {
              'emoji': '🐰✨',
              'text':
                  'කාමරය පිරිසිදු කළාට පස්සේ කතන්දර පොත ලේසියෙන්ම හොයාගත්තා. දැන් කාමරය ගොඩක් ලස්සනයි!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ කාමරය නිතරම අස්පස් කර පිරිසිදුව තබා ගැනීම වැදගත් වන්නේ ඇයි?',
              'choices': [
                {
                  'text': 'අපිරිසිදු කාමරයක ලෙඩ රෝග සහ කෘමීන් බෝ විය හැකි නිසා 🚫',
                  'imagePath': 'assets/images/cluttered_room_pink.png',
                  'isCorrect': false,
                  'feedback':
                      'ඒක ඇත්ත, ඒත් නිවැරදිම පිළිතුර තෝරන්න බලන්න.'
                },
                {
                  'text': 'පිරිසිදු කාමරයක් ලස්සන වන අතර අපට අවශ්‍ය දේවල් පහසුවෙන් සොයාගත හැකි නිසා ✨',
                  'imagePath': 'assets/images/living_room_bg_new.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! පිරිසිදු වටපිටාවක සිටීම සෞඛ්‍යයටත්, මනසටත් ඉතා හොඳයි.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'clean_room_bugs_storybook',
        title: 'කතන්දරය: කූඹි ආපු ඌරු පැටියාගේ කාමරය 🐷',
        description: 'කෑම කා කාමරය අපිරිසිදු නොකිරීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කාමරේ පුරාම කෑම කොළ දාලා කූඹි කාපු ඌරු පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐷🍬',
              'text':
                  'චූටි ඌරු පැටියා ඇඳ උඩ ඉඳගෙන ටොෆි කාලා කොළ ඔක්කොම ඇඳ උඩම දැම්මා.'
            },
            {
              'emoji': '🐜🛏️',
              'text':
                  'ටික වෙලාවකින් ටොෆි කොළ වලට කූඹි රංචුවක්ම ඇඳට ආවා.'
            },
            {
              'emoji': '🐷🐜',
              'text':
                  'නිදාගන්න ආපු ඌරු පැටියාව කූඹි කාලා එයාට ගොඩක් රිදුණා.'
            },
            {
              'emoji': '🐷🧹',
              'text':
                  'ඌරු පැටියා ඉක්මනට ඇඳයි කාමරෙයි පිරිසිදු කරලා කුණු ඔක්කොම අයින් කළා. දැන් කාමරේ කූඹි නැහැ!'
            },
            {
              'emoji': '❓',
              'text':
                  'අපේ කාමරයේ කෑම කා කොළ සහ කැබලි බිම දැමීමෙන් කුමක් සිදුවේද?',
              'choices': [
                {
                  'text': 'කාමරය ලස්සන වේ 🍬',
                  'imagePath': 'assets/images/cluttered_room_bg.png',
                  'isCorrect': false,
                  'feedback':
                      'නැහැ, කෑම කොළ බිම දැමීමෙන් කාමරය අපිරිසිදු වේ.'
                },
                {
                  'text': 'කූඹීන්, කැරපොත්තන් වැනි සතුන් පැමිණ අපට කරදර විය හැක 🐜',
                  'imagePath': 'assets/images/bear_screen_bed.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! ඒ නිසා කෑම කෑ පසු කාමරය පිරිසිදුව තබා ගැනීම ඉතා වැදගත්.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),

  // Module 24: Garbage Disposal
  HealthModule(
    id: 'garbage_disposal',
    title: 'Garbage Disposal',
    sinhalaTitle: 'කසළ බඳුනට දමමු',
    icon: '🗑️',
    description: 'කසළ නිසි පරිදි බැහැර කර පරිසරය රකිමු.',
    activities: [
      HealthActivity(
        id: 'garbage_disposal_storybook',
        title: 'කතන්දරය: කෙසෙල් ලෙල්ල සහ අලි පැටියා 🐘',
        description: 'කුණු කූඩයට පමණක් කසළ දැමීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, කෙසෙල් ලෙල්ලක් බිමට විසි කරලා යාළුවෙක්ට කරදරයක් කරපු අලි පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🐘🍌',
              'text':
                  'චූටි අලි පැටියා කෙසෙල් ගෙඩියක් කාලා ලෙල්ල පාර අයිනේ බිමට විසි කළා.'
            },
            {
              'emoji': '🐒💥',
              'text':
                  'ටික වෙලාවකින් දුවගෙන ආපු වඳුරු පැටියාගේ පය කෙසෙල් ලෙල්ලේ ලිස්සලා ගිහින් බිම වැටුණා.'
            },
            {
              'emoji': '🐘😢',
              'text':
                  'අලි පැටියාට ගොඩක් දුක හිතුණා. එයා වඳුරු පැටියාව නැගිට්ටවලා සමාව ගත්තා.'
            },
            {
              'emoji': '🐘🗑️',
              'text':
                  'අලි පැටියා කෙසෙල් ලෙල්ල අරගෙන ගිහින් කසළ බඳුනට දැම්මා. එදා ඉඳන් කවදාවත් කුණු බිම දැම්මේ නැහැ.'
            },
            {
              'emoji': '❓',
              'text':
                  'අප කෑම කා අවසන් වූ පසු ඉතුරු වන දේවල් සහ කොළ කැබලි දැමිය යුත්තේ කොතැනටද?',
              'choices': [
                {
                  'text': 'පාරට, මිදුලට හෝ බිමට විසි කිරීම 🍌',
                  'imagePath': 'assets/images/monkey_littering.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, එසේ කිරීමෙන් අන් අයට අනතුරු විය හැකි අතර පරිසරයද අපිරිසිදු වේ.'
                },
                {
                  'text': 'නිතරම නිසි කසළ බඳුනකට දැමීම 🗑️',
                  'imagePath': 'assets/images/monkey_trash_bin.png',
                  'isCorrect': true,
                  'feedback':
                      'නියමයි! කසළ නිවැරදිව බැහැර කිරීමෙන් අපේ පරිසරය ලස්සනට තියාගන්න පුළුවන්.'
                }
              ]
            }
          ]
        },
      ),
      HealthActivity(
        id: 'garbage_disposal_pond_storybook',
        title: 'කතන්දරය: විල අපිරිසිදු කළ තාරා පැටියා 🦆',
        description: 'ජලයට සහ පරිසරයට කසළ නොදැමීම.',
        gameType: HealthGameType.storybook,
        voicePrompt:
            'පැටියෝ, ලස්සන විලට ප්ලාස්ටික් බෝතල් විසි කරපු තාරා පැටියාගේ කතාව අහමුද?',
        gameData: {
          'pages': [
            {
              'emoji': '🦆🧃',
              'text':
                  'චූටි තාරා පැටියා බීම එකක් බීලා ප්ලාස්ටික් බෝතලේ විලට විසි කළා.'
            },
            {
              'emoji': '🐟🤒',
              'text':
                  'විලේ හිටපු මාළු යාළුවන්ට ඒ ප්ලාස්ටික් බෝතලේ නිසා ගොඩක් අමාරු වුණා.'
            },
            {
              'emoji': '🦆😢',
              'text':
                  'මාළු යාළුවෝ ලෙඩ වෙලා ඉන්නවා දැකලා තාරා පැටියාට ගොඩක් දුක හිතුණා.'
            },
            {
              'emoji': '🦆🗑️',
              'text':
                  'තාරා පැටියා ඉක්මනට විලේ තිබුණු බෝතල් ඔක්කොම අරන් කුණු කූඩයට දැම්මා.'
            },
            {
              'emoji': '❓',
              'text':
                  'ගංගා, ඇළ දොළ හෝ පරිසරයට ප්ලාස්ටික් වැනි කසළ දැමීම සුදුසුද?',
              'choices': [
                {
                  'text': 'ඔව්, එයින් ජලය ලස්සන වේ 🧃',
                  'imagePath': 'assets/images/item_dirty_flowerpot.png',
                  'isCorrect': false,
                  'feedback':
                      'අපොයි නැහැ, ජලයට කසළ දැමීමෙන් එහි සිටින සතුන්ට හානි සිදුවේ.'
                },
                {
                  'text': 'නැත, කසළ සෑමවිටම කසළ බඳුනකටම දැමිය යුතුය 🗑️',
                  'imagePath': 'assets/images/item_clean_flowerpot.png',
                  'isCorrect': true,
                  'feedback':
                      'හරියටම හරි! ජලය සහ පරිසරය ආරක්ෂා කිරීම අප සැමගේ යුතුකමක්.'
                }
              ]
            }
          ]
        },
      ),
    ],
  ),
];
