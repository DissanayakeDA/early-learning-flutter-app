import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/good_habit_model.dart';

// ─── Reusable cute card gradients ──────────────────────────────────────────
const _blue = [Color(0xFF81D4FA), Color(0xFF0288D1)];
const _pink = [Color(0xFFFFB7C5), Color(0xFFF06292)];
const _green = [Color(0xFFA5D6A7), Color(0xFF43A047)];
const _orange = [Color(0xFFFFCC80), Color(0xFFFB8C00)];
const _purple = [Color(0xFFCE93D8), Color(0xFF8E24AA)];
const _yellow = [Color(0xFFFFF59D), Color(0xFFFBC02D)];

const List<GoodHabitModel> goodHabits = [
  GoodHabitModel(
    id: 'wash_hands_before_eat',
    title: LocalizedText(
      'කෑමට කලින් අත් සෝදමු',
      ta: 'சாப்பிடும் முன் கைகளைக் கழுவுவோம்',
      en: 'Wash hands before eating',
    ),
    emoji: '🧼',
    colors: _blue,
    videoPath: LocalizedText(
      'assets/videos/good_habits/wash_hands_before_eat.mp4',
      ta: 'assets/videos/good_habits/tamil/washing_hands_tamil.mp4',
      en: 'assets/videos/good_habits/english/eat_much.mp4',
    ),
    storyIdea: LocalizedText(
      'පුංචි නෙතුම් කෑම කන්න යනවා. අම්මා කියනවා "මුලින්ම අත් සෝදමු." '
      'නෙතුම් සබන් දාලා අත් සෝදලා පිරිසිදුව කෑම කනවා.',
      ta: 'குட்டி நெதும் சாப்பிட போகிறான். அம்மா "முதலில் கைகளைக் கழுவுவோம்" '
          'என்கிறாள். நெதும் சோப்பு போட்டு கைகளைக் கழுவி சுத்தமாக சாப்பிடுகிறான்.',
      en: 'Little Nethum is about to eat. Mum says, "First, let\'s wash our '
          'hands." Nethum uses soap, washes up, and eats with clean hands.',
    ),
    question: LocalizedText(
      'කෑමට කලින් මොකක් කරන්න ඕනේද?',
      ta: 'சாப்பிடும் முன் என்ன செய்ய வேண்டும்?',
      en: 'What should you do before eating?',
    ),
    options: [
      LocalizedText('අත් සෝදන්න', ta: 'கைகளைக் கழுவ வேண்டும்', en: 'Wash your hands'),
      LocalizedText('බිම සෙල්ලම් කරන්න',
          ta: 'தரையில் விளையாட வேண்டும்', en: 'Play on the floor'),
      LocalizedText('කෑම විසිකරන්න', ta: 'உணவை வீச வேண்டும்', en: 'Throw the food'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'brushing',
    title: LocalizedText(
      'දත් මදින්න පුරුදු වෙමු',
      ta: 'பல் துலக்கப் பழகுவோம்',
      en: 'Let\'s get used to brushing teeth',
    ),
    emoji: '🪥',
    colors: _purple,
    videoPath: LocalizedText(
      'assets/videos/good_habits/brushing.mp4',
      ta: 'assets/videos/good_habits/tamil/brushing_teeth_tamil.mp4',
      en: 'assets/videos/good_habits/english/brushing_teeth.mp4',
    ),
    storyIdea: LocalizedText(
      'පුංචි සෙනුලි රෑට නිදාගන්න යද්දී දත් මදිනවා. '
      'එයාගේ දත් සුදුයි, ලස්සනයි.',
      ta: 'குட்டி செனுலி இரவில் தூங்கப் போகும்போது பல் துலக்குகிறாள். '
          'அவளுடைய பற்கள் வெள்ளையாகவும் அழகாகவும் இருக்கின்றன.',
      en: 'Little Senuli brushes her teeth before sleeping at night. '
          'Her teeth are white and pretty.',
    ),
    question: LocalizedText(
      'රෑට නිදාගන්න කලින් මොකක් කරන්න ඕනේද?',
      ta: 'இரவில் தூங்குவதற்கு முன் என்ன செய்ய வேண்டும்?',
      en: 'What should you do before sleeping at night?',
    ),
    options: [
      LocalizedText('දත් මදින්න', ta: 'பல் துலக்க வேண்டும்', en: 'Brush your teeth'),
      LocalizedText('ටීවී බලන්න', ta: 'டிவி பார்க்க வேண்டும்', en: 'Watch TV'),
      LocalizedText('සෙල්ලම් කරන්න', ta: 'விளையாட வேண்டும்', en: 'Play'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'arrange_toys',
    title: LocalizedText(
      'සෙල්ලම් බඩු එකතු කරමු',
      ta: 'விளையாட்டுப் பொருட்களை சேர்த்து வைப்போம்',
      en: 'Let\'s tidy up our toys',
    ),
    emoji: '🧸',
    colors: _orange,
    videoPath: LocalizedText(
      'assets/videos/good_habits/arrange_toys.mp4',
      ta: 'assets/videos/good_habits/tamil/arrange_toys_tamil.mp4',
      en: 'assets/videos/good_habits/english/store_toys.mp4',
    ),
    storyIdea: LocalizedText(
      'කවිඳු සෙල්ලම් කරලා toys හැමතැනම දාලා යන්න හදනවා. '
      'එයාගේ teddy කියනවා "අපි toys box එකට දාමු."',
      ta: 'கவிந்து விளையாடிவிட்டு பொம்மைகளை எல்லா இடத்திலும் போட்டுவிட்டுப் போக '
          'நினைக்கிறான். அவனுடைய டெடி "பொம்மைகளை பெட்டியில் போடுவோம்" என்கிறது.',
      en: 'Kavindu finishes playing and is about to leave his toys everywhere. '
          'His teddy says, "Let\'s put the toys in the box."',
    ),
    question: LocalizedText(
      'සෙල්ලම් කරලා ඉවර උනාම toys මොකක් කරන්න ඕනේද?',
      ta: 'விளையாடி முடிந்ததும் பொம்மைகளை என்ன செய்ய வேண்டும்?',
      en: 'When playtime is over, what should you do with the toys?',
    ),
    options: [
      LocalizedText('box එකට දාන්න',
          ta: 'பெட்டியில் போட வேண்டும்', en: 'Put them in the box'),
      LocalizedText('බිම දාලා යන්න',
          ta: 'தரையில் போட்டுவிட்டுப் போக வேண்டும்', en: 'Leave them on the floor'),
      LocalizedText('විසි කරන්න', ta: 'வீச வேண்டும்', en: 'Throw them around'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'say_thankyou',
    title: LocalizedText(
      '"ස්තූතියි" කියන්න ඉගෙන ගමු',
      ta: '"நன்றி" சொல்லக் கற்றுக்கொள்வோம்',
      en: 'Let\'s learn to say "thank you"',
    ),
    emoji: '🙏',
    colors: _pink,
    videoPath: LocalizedText(
      'assets/videos/good_habits/say_thankyou.mp4',
      ta: 'assets/videos/good_habits/tamil/say_thankyou_tamil.mp4',
      en: 'assets/videos/good_habits/english/say_thankyou.mp4',
    ),
    storyIdea: LocalizedText(
      'මිතුරියක් සදීට pencil එකක් දෙනවා. '
      'සදී හිනාවෙලා "ස්තූතියි" කියනවා. දෙන්නම සතුටු වෙනවා.',
      ta: 'ஒரு தோழி சதிக்கு ஒரு பென்சில் கொடுக்கிறாள். '
          'சதி சிரித்துக்கொண்டு "நன்றி" என்கிறாள். இருவரும் மகிழ்ச்சியடைகிறார்கள்.',
      en: 'A friend gives Sadee a pencil. Sadee smiles and says "thank you." '
          'They are both happy.',
    ),
    question: LocalizedText(
      'කෙනෙක් උදව් කළාම මොකක් කියන්න ඕනේද?',
      ta: 'யாராவது உதவி செய்தால் என்ன சொல்ல வேண்டும்?',
      en: 'When someone helps you, what should you say?',
    ),
    options: [
      LocalizedText('ස්තූතියි', ta: 'நன்றி', en: 'Thank you'),
      LocalizedText('කිසිම දෙයක් නොකියන්න',
          ta: 'எதுவும் சொல்லாதிருக்க வேண்டும்', en: 'Say nothing'),
      LocalizedText('තරහ වෙන්න', ta: 'கோபப்பட வேண்டும்', en: 'Get angry'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'requesting_for_toy',
    title: LocalizedText(
      '"කරුණාකරලා" කියමු',
      ta: '"தயவுசெய்து" சொல்வோம்',
      en: 'Let\'s say "please"',
    ),
    emoji: '🤲',
    colors: _green,
    videoPath: LocalizedText(
      'assets/videos/good_habits/requesting_for_toy.mp4',
      ta: 'assets/videos/good_habits/tamil/requesting_tamil.mp4',
      en: 'assets/videos/good_habits/english/say_please.mp4',
    ),
    storyIdea: LocalizedText(
      'පුංචි මිනුල්ට ball එක ඕනේ. එයා "කරුණාකරලා ball එක දෙන්න" කියනවා. '
      'යාළුවා සතුටින් ball එක දෙනවා.',
      ta: 'குட்டி மினுலுக்கு பந்து வேண்டும். அவன் "தயவுசெய்து பந்தைக் கொடு" '
          'என்கிறான். நண்பன் மகிழ்ச்சியுடன் பந்தைக் கொடுக்கிறான்.',
      en: 'Little Minul wants the ball. He says, "Please give me the ball." '
          'His friend happily gives it to him.',
    ),
    question: LocalizedText(
      'අපි දෙයක් ඉල්ලද්දී හොඳ වචනය මොකක්ද?',
      ta: 'நாம் ஒன்றைக் கேட்கும்போது சொல்ல வேண்டிய நல்ல வார்த்தை எது?',
      en: 'What is the kind word to use when we ask for something?',
    ),
    options: [
      LocalizedText('කරුණාකරලා', ta: 'தயவுசெய்து', en: 'Please'),
      LocalizedText('ඉක්මනට දෙන්න', ta: 'சீக்கிரம் கொடு', en: 'Give it quickly'),
      LocalizedText('දීපන්', ta: 'கொடேன்', en: 'Give it now!'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'use_dustbin',
    title: LocalizedText(
      'කුණු dustbin එකට දාමු',
      ta: 'குப்பையை குப்பைத் தொட்டியில் போடுவோம்',
      en: 'Let\'s put rubbish in the bin',
    ),
    emoji: '🗑️',
    colors: _yellow,
    videoPath: LocalizedText(
      'assets/videos/good_habits/use_dustbin.mp4',
      ta: 'assets/videos/good_habits/tamil/use_dustbin_tamil.mp4',
      en: 'assets/videos/good_habits/english/put_trash_dustbin.mp4',
    ),
    storyIdea: LocalizedText(
      'සෙනුලි juice box එක බිමට දාන්න යනවා. '
      'එයාගේ අයියා කියනවා "කුණු බඳුනට දාමු."',
      ta: 'செனுலி ஜூஸ் பெட்டியை தரையில் போட நினைக்கிறாள். '
          'அவளுடைய அண்ணா "குப்பைத் தொட்டியில் போடுவோம்" என்கிறான்.',
      en: 'Senuli is about to drop her juice box on the floor. '
          'Her big brother says, "Let\'s put it in the bin."',
    ),
    question: LocalizedText(
      'කුණු දාන්න ඕනේ කොහෙද?',
      ta: 'குப்பையை எங்கே போட வேண்டும்?',
      en: 'Where should rubbish go?',
    ),
    options: [
      LocalizedText('කුණු බඳුනට', ta: 'குப்பைத் தொட்டியில்', en: 'In the bin'),
      LocalizedText('බිමට', ta: 'தரையில்', en: 'On the floor'),
      LocalizedText('මේසය උඩට', ta: 'மேசையின் மேல்', en: 'On the table'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'crossing_road',
    title: LocalizedText(
      'පාර මාරුවෙද්දී වැඩිහිටියෙක් එක්ක යමු',
      ta: 'சாலையைக் கடக்கும்போது பெரியவருடன் செல்வோம்',
      en: 'Let\'s cross the road with a grown-up',
    ),
    emoji: '🚸',
    colors: _blue,
    videoPath: LocalizedText(
      'assets/videos/good_habits/crossing_road.mp4',
      ta: 'assets/videos/good_habits/tamil/crossing_road_tamil.mp4',
      en: 'assets/videos/good_habits/english/crossing_road.mp4',
    ),
    storyIdea: LocalizedText(
      'පුංචි දිනු මාර්ගය මාරුවෙන්න හදනවා. '
      'අම්මාගේ අත අල්ලගෙන zebra crossing එකෙන් යනවා.',
      ta: 'குட்டி தினு சாலையைக் கடக்க நினைக்கிறான். '
          'அம்மாவின் கையைப் பிடித்துக்கொண்டு வரிக்குதிரைக் கடவையில் செல்கிறான்.',
      en: 'Little Dinu is about to cross the road. Holding Mum\'s hand, '
          'he crosses at the zebra crossing.',
    ),
    question: LocalizedText(
      'පාර මාරුවෙද්දී කාගේ අත අල්ලගන්න ඕනේද?',
      ta: 'சாலையைக் கடக்கும்போது யாருடைய கையைப் பிடிக்க வேண்டும்?',
      en: 'Whose hand should you hold when crossing the road?',
    ),
    options: [
      LocalizedText('වැඩිහිටියෙක්ගේ', ta: 'ஒரு பெரியவரின்', en: 'A grown-up\'s'),
      LocalizedText('තනියම', ta: 'தனியாக', en: 'Go alone'),
      LocalizedText('දුවගෙන', ta: 'ஓடிக்கொண்டு', en: 'Run across'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'playing_with_friends',
    title: LocalizedText(
      'බෙදාගෙන සෙල්ලම් කරමු',
      ta: 'பகிர்ந்து விளையாடுவோம்',
      en: 'Let\'s share and play',
    ),
    emoji: '🤝',
    colors: _pink,
    videoPath: LocalizedText(
      'assets/videos/good_habits/playing_with_friends.mp4',
      ta: 'assets/videos/good_habits/tamil/playing_tamil.mp4',
      en: 'assets/videos/good_habits/english/share.mp4',
    ),
    storyIdea: LocalizedText(
      'එක ball එකක් තියෙනවා. රිතු සහ කවිඳු එකට share කරලා සෙල්ලම් කරනවා.',
      ta: 'ஒரே ஒரு பந்து இருக்கிறது. ரிது மற்றும் கவிந்து அதைப் பகிர்ந்து '
          'ஒன்றாக விளையாடுகிறார்கள்.',
      en: 'There is one ball. Rithu and Kavindu share it and play together.',
    ),
    question: LocalizedText(
      'යාළුවන් එක්ක සෙල්ලම් කරද්දී මොකක් හොඳද?',
      ta: 'நண்பர்களுடன் விளையாடும்போது எது நல்லது?',
      en: 'What is good to do when playing with friends?',
    ),
    options: [
      LocalizedText('බෙදාගෙන සෙල්ලම් කරන්න',
          ta: 'பகிர்ந்து விளையாட வேண்டும்', en: 'Share and play'),
      LocalizedText('තනියම ගන්න',
          ta: 'தனியாக எடுத்துக்கொள்ள வேண்டும்', en: 'Keep it to yourself'),
      LocalizedText('තරහ වෙන්න', ta: 'கோபப்பட வேண்டும்', en: 'Get angry'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'telling_truth',
    title: LocalizedText(
      'බොරු නොකියා ඇත්ත කියමු',
      ta: 'பொய் சொல்லாமல் உண்மையைச் சொல்வோம்',
      en: 'Let\'s tell the truth, not lies',
    ),
    emoji: '⭐',
    colors: _green,
    videoPath: LocalizedText(
      'assets/videos/good_habits/telling_truth.mp4',
      ta: 'assets/videos/good_habits/tamil/saying_truth_tamil.mp4',
      en: 'assets/videos/good_habits/english/telling_truth.mp4',
    ),
    storyIdea: LocalizedText(
      'පුංචි තරුක cup එක අහම්බෙන් වැටෙනවා. '
      'එයා "මම වැරදීමෙන් දැම්මා" කියලා ඇත්ත කියනවා. '
      'අම්මා එයාව හොඳ ළමයෙක් කියලා අගය කරනවා.',
      ta: 'குட்டி தருக கையால் தவறுதலாக கோப்பையை விழவைக்கிறான். '
          '"நான் தவறுதலாக விழவைத்தேன்" என்று உண்மையைச் சொல்கிறான். '
          'அம்மா அவனை நல்ல பிள்ளை என்று பாராட்டுகிறாள்.',
      en: 'Little Tharuka accidentally drops a cup. He tells the truth: '
          '"I dropped it by mistake." Mum praises him for being a good child.',
    ),
    question: LocalizedText(
      'වැරැද්දක් උනාම මොකක් කියන්න ඕනේද?',
      ta: 'ஒரு தவறு நடந்தால் என்ன செய்ய வேண்டும்?',
      en: 'When you make a mistake, what should you do?',
    ),
    options: [
      LocalizedText('ඇත්ත කියන්න', ta: 'உண்மையைச் சொல்ல வேண்டும்', en: 'Tell the truth'),
      LocalizedText('හංගන්න', ta: 'மறைக்க வேண்டும்', en: 'Hide it'),
      LocalizedText('බොරුවක් කියන්න', ta: 'பொய் சொல்ல வேண்டும்', en: 'Tell a lie'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'donot_waste',
    title: LocalizedText(
      'කෑම නාස්ති නොකරමු',
      ta: 'உணவை வீணாக்க வேண்டாம்',
      en: 'Let\'s not waste food',
    ),
    emoji: '🍽️',
    colors: _orange,
    videoPath: LocalizedText(
      'assets/videos/good_habits/donot_waste.mp4',
      ta: 'assets/videos/good_habits/tamil/eating_much_tamil.mp4',
      en: 'assets/videos/good_habits/english/not_waste_food.mp4',
    ),
    storyIdea: LocalizedText(
      'නෙතුම් plate එකට ගොඩක් කෑම දාගන්න යනවා. '
      'අම්මා කියනවා "මුලින් ටිකක් ගමු." '
      'නෙතුම් ටිකක් ගෙන ඉවර කරලා තව ගන්නවා.',
      ta: 'நெதும் தட்டில் நிறைய உணவு போட நினைக்கிறான். '
          'அம்மா "முதலில் கொஞ்சம் எடுப்போம்" என்கிறாள். '
          'நெதும் கொஞ்சம் எடுத்து முடித்துவிட்டு மீண்டும் எடுக்கிறான்.',
      en: 'Nethum is about to pile lots of food on his plate. Mum says, '
          '"Let\'s take a little first." Nethum takes a little, finishes it, '
          'then takes more.',
    ),
    question: LocalizedText(
      'කෑම ගන්නකොට හොඳ පුරුද්ද මොකක්ද?',
      ta: 'உணவு எடுக்கும்போது நல்ல பழக்கம் எது?',
      en: 'What is the good habit when taking food?',
    ),
    options: [
      LocalizedText('කන්න පුළුවන් තරමක් ගන්න',
          ta: 'சாப்பிடக்கூடிய அளவு எடுக்க வேண்டும்', en: 'Take only what you can eat'),
      LocalizedText('ගොඩක් ගන්න', ta: 'நிறைய எடுக்க வேண்டும்', en: 'Take a lot'),
      LocalizedText('කෑම විසිකරන්න', ta: 'உணவை வீச வேண்டும்', en: 'Throw food away'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'sleep_on_time',
    title: LocalizedText(
      'නිදාගන්න වෙලාවට නිදාගමු',
      ta: 'தூங்கும் நேரத்தில் தூங்குவோம்',
      en: 'Let\'s sleep at bedtime',
    ),
    emoji: '😴',
    colors: _purple,
    videoPath: LocalizedText(
      'assets/videos/good_habits/sleep_on_time.mp4',
      ta: 'assets/videos/good_habits/tamil/sleep_on_time_tamil.mp4',
      en: 'assets/videos/good_habits/english/sleep_on_time.mp4',
    ),
    storyIdea: LocalizedText(
      'සඳුනි රෑට toys එක්ක තව සෙල්ලම් කරන්න හදනවා. '
      'එයා bedtime story එකක් අහලා නිදාගන්නවා.',
      ta: 'சந்துனி இரவில் பொம்மைகளுடன் இன்னும் விளையாட நினைக்கிறாள். '
          'அவள் ஒரு படுக்கைக்கதையைக் கேட்டுவிட்டு தூங்கிவிடுகிறாள்.',
      en: 'Sanduni wants to keep playing with toys at night. Instead, she '
          'listens to a bedtime story and goes to sleep.',
    ),
    question: LocalizedText(
      'රෑ උනාම මොකක් කරන්න ඕනේද?',
      ta: 'இரவு ஆனதும் என்ன செய்ய வேண்டும்?',
      en: 'What should you do when it is night?',
    ),
    options: [
      LocalizedText('නිදාගන්න', ta: 'தூங்க வேண்டும்', en: 'Go to sleep'),
      LocalizedText('තවත් සෙල්ලම් කරන්න', ta: 'இன்னும் விளையாட வேண்டும்', en: 'Keep playing'),
      LocalizedText('ටීවී බලන්න', ta: 'டிவி பார்க்க வேண்டும்', en: 'Watch TV'),
    ],
    correctIndex: 0,
  ),
  GoodHabitModel(
    id: 'helping_parents',
    title: LocalizedText(
      'අම්මා තාත්තාට උදව් කරමු',
      ta: 'அம்மா அப்பாவுக்கு உதவுவோம்',
      en: 'Let\'s help Mum and Dad',
    ),
    emoji: '💛',
    colors: _yellow,
    videoPath: LocalizedText(
      'assets/videos/good_habits/helping_parents.mp4',
      ta: 'assets/videos/good_habits/tamil/helping_parents_tamil.mp4',
      en: 'assets/videos/good_habits/english/help_parents.mp4',
    ),
    storyIdea: LocalizedText(
      'පුංචි දිනු කුඩා towel එක fold කරලා අම්මාට උදව් කරනවා. '
      'අම්මා "හොඳ ළමයා" කියනවා.',
      ta: 'குட்டி தினு சிறிய துண்டை மடித்து அம்மாவுக்கு உதவுகிறான். '
          'அம்மா "நல்ல பிள்ளை" என்கிறாள்.',
      en: 'Little Dinu folds the small towel and helps Mum. '
          'Mum says, "Good child."',
    ),
    question: LocalizedText(
      'ගෙදරදී අපිට මොකක් කරන්න පුළුවන්ද?',
      ta: 'வீட்டில் நாம் என்ன செய்ய முடியும்?',
      en: 'What can we do at home?',
    ),
    options: [
      LocalizedText('උදව් කරන්න', ta: 'உதவ வேண்டும்', en: 'Help out'),
      LocalizedText('සෙල්ලම් කරන්න විතරක්', ta: 'விளையாட மட்டும் வேண்டும்', en: 'Only play'),
      LocalizedText('නිදාගන්න විතරක්', ta: 'தூங்க மட்டும் வேண்டும்', en: 'Only sleep'),
    ],
    correctIndex: 0,
  ),
];
