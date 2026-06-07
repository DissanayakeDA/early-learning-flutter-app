import '../models/story_model.dart';

const story01 = StoryModel(
  id: 'story_01',
  title: 'කෑමට කලින් අත් සෝදමු',
  theme: 'සෞඛ්‍යය සහ පිරිසිදුකම',
  coverImagePath: 'assets/images/story_01/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'බිනු උදේ සෙල්ලම් බඩුත් එක්ක සෙල්ලම් කළා.\n'
          'ඊට පස්සේ බිනුට බඩගිනි වුණා.',
      imagePath: 'assets/images/story_01/page_01.jpg',
      audioPath: 'assets/audio/story_01/page_01.mp3',
    ),
    StoryScriptPage(
      text: '"අම්මා… මට කෑම ඕනේ," බිනු කිව්වා.\n\n'
          'අම්මා ආදරෙන් හිනාවුණා.\n'
          '"හරි මගේ පැටියෝ. ඒත් කෑමට කලින් අපි මොනවා කරන්න ඕනේද?"\n\n'
          'බිනු ටිකක් හිතුවා.\n'
          '"අත් සෝදන්න ඕනේද අම්මා?"',
      imagePath: 'assets/images/story_01/page_02.jpg',
      audioPath: 'assets/audio/story_01/page_02.mp3',
    ),
    StoryScriptPage(
      text: '"ඔව් බිනු. අපි සෙල්ලම් කළාම අත්වල කුණුත්,\n'
          'පුංචි ජීවාණුත් තියෙන්න පුළුවන්."\n\n'
          'බිනු අම්මා එක්ක සින්ක් එක ළඟට ගියා.\n'
          'අම්මා වතුර දාලා, සබන් දුන්නා.\n\n'
          'බිනු සබන් ගාලා අත් දෙක හොඳට සෝදුවා.',
      imagePath: 'assets/images/story_01/page_03.jpg',
      audioPath: 'assets/audio/story_01/page_03.mp3',
    ),
    StoryScriptPage(
      text: '"දැන් මගේ අත් පිරිසිදුයි!" බිනු සතුටින් කිව්වා.\n\n'
          '"හොඳ දරුවෙක්! පිරිසිදු අත්වලින් කෑම කන එක\n'
          'අපේ සෞඛ්‍යයට හොඳයි," අම්මා කිව්වා.\n\n'
          'බිනු පිරිසිදු අත්වලින් රසවත් කෑම කෑවා.\n'
          '"කෑමට කලින් හැමදාම අත් සෝදන්න ඕනේ!"',
      imagePath: 'assets/images/story_01/page_04.jpg',
      audioPath: 'assets/audio/story_01/page_04.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'අත්',
      imagePath: 'assets/images/story_01/vocab_01.jpg',
      meaning: 'Hands',
    ),
    StoryVocabWord(
      word: 'සබන්',
      imagePath: 'assets/images/story_01/vocab_02.jpg',
      meaning: 'Soap',
    ),
    StoryVocabWord(
      word: 'කෑම',
      imagePath: 'assets/images/story_01/vocab_03.jpg',
      meaning: 'Food',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'මේ පින්තූරයේ බිනු මොනවා කරමින් ඉන්නවාද?',
      imagePath: 'assets/images/story_01/page_01.jpg',
    ),
    StoryPictureQuestion(
      question: 'බිනු කෑමට කලින් කොහෙට ගියාද?',
      imagePath: 'assets/images/story_01/page_03.jpg',
    ),
    StoryPictureQuestion(
      question: 'අම්මා බිනුට දුන්නේ මොනවාද?',
      imagePath: 'assets/images/story_01/page_03.jpg',
    ),
    StoryPictureQuestion(
      question: 'බිනු අත් සෝදන්නේ ඇයි?',
      imagePath: 'assets/images/story_01/page_02.jpg',
    ),
    StoryPictureQuestion(
      question: 'පිරිසිදු අත්වලින් බිනු මොනවා කළාද?',
      imagePath: 'assets/images/story_01/page_04.jpg',
    ),
  ],
  speakAfterMe: 'කෑමට කලින් මම අත් සෝදනවා.',
  sceneDescriptions: [
    'බිනු සෙල්ලම් බඩු සමඟ සතුටින් සෙල්ලම් කරන දර්ශනයක්.',
    'අම්මා බිනුව සින්ක් එක ළඟට අරගෙන ගොස් සබන් දෙන දර්ශනයක්.',
    'බිනු පිරිසිදු අත්වලින් කෑම කන සතුටු දර්ශනයක්.',
  ],
  parentActivity:
      'අද කෑමට කලින් දරුවා සමඟ අත් සෝදන පුංචි ගීතයක් කියන්න.\n'
      'උදාහරණය: "අත් සෝදමු, සබන් ගාමු, පිරිසිදු වෙමු."\n'
      'ඊට පස්සේ දරුවාට අත් සෝදන පියවර කියන්න දෙන්න.',
);

const story02 = StoryModel(
  id: 'story_02',
  title: 'නෙතු පොළට යනවා',
  theme: 'පලතුරු සහ පොළ',
  coverImagePath: 'assets/images/story_02/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'නෙතු අද අම්මා එක්ක පොළට ගියා.',
      imagePath: 'assets/images/story_02/page_01.jpg',
      audioPath: 'assets/audio/story_02/page_01.mp3',
    ),
    StoryScriptPage(
      text: 'පොළේ පලතුරු ගොඩක් තිබුණා.',
      imagePath: 'assets/images/story_02/page_02.jpg',
      audioPath: 'assets/audio/story_02/page_02.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු ලස්සන කහ පාට අඹ දැක්කා.\n',
      imagePath: 'assets/images/story_02/page_04.jpg',
      audioPath: 'assets/audio/story_02/page_04.mp3',
    ),
    StoryScriptPage(
      text:'ඇය කෙසෙල් ගොඩක් ද දැක්කා.\n\n',
      imagePath: 'assets/images/story_02/page_03.jpg',
      audioPath: 'assets/audio/story_02/page_03.mp3',
    ),
    StoryScriptPage(
      text:'"අම්මා, මේ පලතුරු ලස්සනයි," නෙතු කිව්වා.\n\n'
          'අම්මා සිනාසී කිව්වා,\n'
          '"ඔව් නෙතු. අපි පලතුරු කූඩයට දාමු."',
      imagePath: 'assets/images/story_02/page_05.jpg',
      audioPath: 'assets/audio/story_02/page_05.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු අඹ තුනක් අරගෙන කූඩයට දැම්මා.\n'
          'වෙළෙන්දා සිනාසී කිව්වා,\n'
          '"ස්තුතියි පුංචි දුව."\n\n'
          'නෙතුත් සිනාසී කිව්වා,\n'
          '"ස්තුතියි."',
      imagePath: 'assets/images/story_02/page_06.jpg',
      audioPath: 'assets/audio/story_02/page_06.mp3',
    ),
    StoryScriptPage(
      text: 'අම්මා කිව්වා,\n'
          '"හොඳයි නෙතු. ඔයා හොඳට පලතුරු හඳුනාගත්තා."\n\n'
          'නෙතු සතුටින් කූඩය අරගෙන\n'
          'අම්මා එක්ක ගෙදර ගියා.',
      imagePath: 'assets/images/story_02/page_07.jpg',
      audioPath: 'assets/audio/story_02/page_07.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'පොළ',
      imagePath: 'assets/images/story_02/vocab_04.jpg',
      meaning: 'Market',
    ),
    StoryVocabWord(
      word: 'අඹ',
      imagePath: 'assets/images/story_02/vocab_02.jpg',
      meaning: 'Mango',
    ),
    StoryVocabWord(
      word: 'කෙසෙල්',
      imagePath: 'assets/images/story_02/vocab_03.jpg',
      meaning: 'Banana',
    ),
    StoryVocabWord(
      word: 'කූඩය',
      imagePath: 'assets/images/story_02/vocab_01.jpg',
      meaning: 'Basket',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'නෙතු අද කොහෙට ගියාද?',
      imagePath: 'assets/images/story_02/page_01.jpg',
    ),
    StoryPictureQuestion(
      question: 'නෙතු පොළේ දැක්කේ කුමන පාට අඹද?',
      imagePath: 'assets/images/story_02/page_04.jpg',
    ),
    StoryPictureQuestion(
      question: 'නෙතු කූඩයට දැම්මේ මොනවාද?',
      imagePath: 'assets/images/story_02/page_06.jpg',
    ),
  ],
  speakAfterMe: 'පලතුරු තෝරමු.',
  sceneDescriptions: [
    'නෙතු සහ අම්මා වර්ණවත් පොළේ ඇවිදින දර්ශනයක්.',
    'නෙතු කහ අඹ සහ කෙසෙල් දෙස සතුටින් බලන දර්ශනයක්.',
    'නෙතු කූඩයට පලතුරු දමන දර්ශනයක්.',
  ],
  parentActivity:
      'ගෙදර ඇති පලතුරු දරුවාට පෙන්වා ඒවායේ නම් සිංහලෙන් කියන්නට ඉල්ලන්න.\n'
      'ඊට පස්සේ දරුවා සමඟ කඩේට ගොස් දරුවාට පලතුරු තෝරන්නට ඉඩ දෙන්න.\n'
      '"මේ මොකද?" කියලා අහලා දරුවා කියන එක ඇහෙන්න.',
);

const story03 = StoryModel(
  id: 'story_03',
  title: 'විදුලි පේනු ළඟ සෙල්ලම් නොකරමු',
  theme: 'ආරක්ෂාව',
  coverImagePath: 'assets/images/story_03/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'බිනු ගෙදර සෙල්ලම් කරමින් හිටියා',
      imagePath: 'assets/images/story_03/page_01.jpg',
      audioPath: 'assets/audio/story_03/page_01.mp3',
    ),
    StoryScriptPage(
      text:'ඔහු විදුලි පේනුවක් දැක්කා.',
      imagePath: 'assets/images/story_03/page_02.jpg',
      audioPath: 'assets/audio/story_03/page_02.mp3',
    ),
    StoryScriptPage(
      text: 'බිනු ඒ ළඟට ගියා.',
      imagePath: 'assets/images/story_03/page_03.jpg',
      audioPath: 'assets/audio/story_03/page_03.mp3',
    ),
    StoryScriptPage(
      text:'සීයා කිව්වා,\n'
          '"බිනු, විදුලි පේනු අල්ලන්න එපා.'
          'ඒක අනතුරුදායකයි."',
      imagePath: 'assets/images/story_03/page_04.jpg',
      audioPath: 'assets/audio/story_03/page_04.mp3',
    ),
    StoryScriptPage(
      text: 'බිනු පසුපසට ගියා.\n\n'
          'ඔහු කිව්වා,\n'
          '"මම වැඩිහිටියෙකුට කියනවා."',
      imagePath: 'assets/images/story_03/page_05.jpg',
      audioPath: 'assets/audio/story_03/page_05.mp3',
    ),
    StoryScriptPage(
      text: 'සීයා බිනුට ආදරයෙන් සිනාසුණා.',
      imagePath: 'assets/images/story_03/page_05.jpg',
      audioPath: 'assets/audio/story_03/page_05.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'පේනුව',
      imagePath: 'assets/images/story_03/vocab_01.jpg',
      meaning: 'Power socket',
    ),
    StoryVocabWord(
      word: 'අනතුර',
      imagePath: 'assets/images/story_03/vocab_02.jpg',
      meaning: 'Danger',
    ),
    StoryVocabWord(
      word: 'වැඩිහිටියා',
      imagePath: 'assets/images/story_03/vocab_03.jpg',
      meaning: 'Adult',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'බිනු අල්ලන්න ගියේ මොකක්ද?',
      imagePath: 'assets/images/story_03/page_01.jpg',
    ),
    StoryPictureQuestion(
      question: 'සීයා බිනුට කිව්වේ මොනවාද?',
      imagePath: 'assets/images/story_03/page_02.jpg',
    ),
    StoryPictureQuestion(
      question: 'බිනු අනතුරක් දැක්කාම කළේ කුමක්ද?',
      imagePath: 'assets/images/story_03/page_03.jpg',
    ),
  ],
  speakAfterMe: 'අනතුරක් නම් වැඩිහිටියෙකුට කියනවා.',
  sceneDescriptions: [
    'බිනු ගෙදර සෙල්ලම් කරමින් විදුලි පේනුවක් දෙස බලන දර්ශනයක්.',
    'සීයා මෘදුව බිනුව නවත්වන දර්ශනයක්.',
    'බිනු පසුපසට ගොස් ආරක්ෂිතව සිටින දර්ශනයක්.',
  ],
  parentActivity:
      'ගෙදර ඇති ආරක්ෂිත සහ අනතුරුදායක දේවල් දරුවාට පෙන්වන්න.\n'
      'විදුලි පේනු, කත්තරිය, ගිනිකූරු වැනි දේවල් ළඟ නොයන්නේ ඇයිද කියා කතා කරන්න.\n'
      '"අනතුරක් නම් කාට කියන්නද?" කියා දරුවාගෙන් අහන්න.',
);

const story04 = StoryModel(
  id: 'story_04',
  title: 'දුකින් හිටපු යාලුවා',
  theme: 'හැඟීම් සහ කරුණාව',
  coverImagePath: 'assets/images/story_04/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'රවි පාසලට ආවා.',
      imagePath: 'assets/images/story_04/page_01.jpg',
      audioPath: 'assets/audio/story_04/page_01.mp3',
    ),
    StoryScriptPage(
      text: 'එයා ටිකක් දුකින් හිටියා.',
      imagePath: 'assets/images/story_04/page_02.jpg',
      audioPath: 'assets/audio/story_04/page_02.mp3',
    ),
    StoryScriptPage(
      text: 'කවි රවි ළඟට ආවා.',
      imagePath: 'assets/images/story_04/page_03.jpg',
      audioPath: 'assets/audio/story_04/page_03.mp3',
    ),
    StoryScriptPage(
      text:'කවි ඇහුවා,\n'
          '"ඔයා දුකින්ද?"',
      imagePath: 'assets/images/story_04/page_04.jpg',
      audioPath: 'assets/audio/story_04/page_04.mp3',
    ),
    StoryScriptPage(
      text: 'රවි කිව්වා,\n'
          '"මගේ සෙල්ලම් බෝලය නැතිවුණා."',
      imagePath: 'assets/images/story_04/page_05.jpg',
      audioPath: 'assets/audio/story_04/page_05.mp3',
    ),
    StoryScriptPage(
      text: 'කවි කිව්වා,\n'
          '"අපි එකට සොයමු."',
      imagePath: 'assets/images/story_04/page_06.jpg',
      audioPath: 'assets/audio/story_04/page_06.mp3',
    ),
    StoryScriptPage(
      text: 'දෙන්නා බෝලය සොයාගත්තා.',
      imagePath: 'assets/images/story_04/page_07.jpg',
      audioPath: 'assets/audio/story_04/page_07.mp3',
    ),
    StoryScriptPage(
      text:'රවි සතුටු වුණා.\n'
          'කවි හොඳ මිතුරෙක් වුණා.',
      imagePath: 'assets/images/story_04/page_08.jpg',
      audioPath: 'assets/audio/story_04/page_08.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'දුක',
      imagePath: 'assets/images/story_04/vocab_01.jpg',
      meaning: 'Sadness',
    ),
    StoryVocabWord(
      word: 'සතුට',
      imagePath: 'assets/images/story_04/vocab_02.jpg',
      meaning: 'Happiness',
    ),
    StoryVocabWord(
      word: 'මිතුරා',
      imagePath: 'assets/images/story_04/vocab_03.jpg',
      meaning: 'Friend',
    ),
    StoryVocabWord(
      word: 'බෝලය',
      imagePath: 'assets/images/story_04/vocab_04.jpg',
      meaning: 'Ball',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'රවි දුකින් හිටියේ ඇයි?',
      imagePath: 'assets/images/story_04/page_01.jpg',
    ),
    StoryPictureQuestion(
      question: 'කවි රවිට උදව් කළේ කෙසේද?',
      imagePath: 'assets/images/story_04/page_03.jpg',
    ),
    StoryPictureQuestion(
      question: 'දවස අවසානයේ රවි කෙසේ සිටියාද?',
      imagePath: 'assets/images/story_04/page_04.jpg',
    ),
  ],
  speakAfterMe: 'මම මිතුරාට උදව් කරනවා.',
  sceneDescriptions: [
    'රවි දුකෙන් සිටින දර්ශනයක්.',
    'කවි රවි ළඟට ගොස් දුක ඇහෙන දර්ශනයක්.',
    'දෙදෙනා එකට බෝලය සොයන දර්ශනයක්.',
    'රවි සතුටින් හිනාවෙන දර්ශනයක්.',
  ],
  parentActivity:
      'දරුවා සමඟ හැඟීම් ගැන කතා කරන්න.\n'
      '"ඔයා දුකින් ඉන්නකොට කාට කියනවාද?" කියා අහන්න.\n'
      'දරුවාගේ මිතුරෙකු ගැන කතා කර, "ඔයාගේ යාළුවා දුකින් ඉන්නකොට ඔයා මොනවා කරනවාද?" යැයි විමසන්න.',
);

const story05 = StoryModel(
  id: 'story_05',
  title: 'වැස්ස දවසේ පුංචි ගමන',
  theme: 'ස්වභාවය සහ කාලගුණය',
  coverImagePath: 'assets/images/story_05/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'අද උදේ අහස අඳුරු වුණා.\n'
          'පුංචි වැස්සක් වැටුණා.',
      imagePath: 'assets/images/story_05/page_01.jpg',
      audioPath: 'assets/audio/story_05/page_01.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු ජනේලයෙන් පිටත බැලුවා.',
      imagePath: 'assets/images/story_05/page_01.jpg',
      audioPath: 'assets/audio/story_05/page_01.mp3',
    ),
    StoryScriptPage(
      text:'ඇය කිව්වා,\n'
          '"අම්මා, වැස්ස වැටෙනවා."',
      imagePath: 'assets/images/story_05/page_02.jpg',
      audioPath: 'assets/audio/story_05/page_02.mp3',
    ),
    StoryScriptPage(
      text: 'අම්මා කිව්වා,\n'
          '"වැස්සට අපි කුඩයක් ගන්නවා."',
      imagePath: 'assets/images/story_05/page_03.jpg',
      audioPath: 'assets/audio/story_05/page_03.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු කුඩය අරගෙන අම්මා එක්ක ගියා.',
      imagePath: 'assets/images/story_05/page_04.jpg',
      audioPath: 'assets/audio/story_05/page_04.mp3',
    ),
    StoryScriptPage(
      text: 'පාරේ වතුර බිංදු දිලිසුණා.',
      imagePath: 'assets/images/story_05/page_05.jpg',
      audioPath: 'assets/audio/story_05/page_05.mp3',
    ),
    StoryScriptPage(
      text:'නෙතු වැස්ස හඬ අහලා සතුටු වුණා.',
      imagePath: 'assets/images/story_05/page_06.jpg',
      audioPath: 'assets/audio/story_05/page_06.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'වැස්ස',
      imagePath: 'assets/images/story_05/vocab_01.jpg',
      meaning: 'Rain',
    ),
    StoryVocabWord(
      word: 'කුඩය',
      imagePath: 'assets/images/story_05/vocab_02.jpg',
      meaning: 'Umbrella',
    ),
    StoryVocabWord(
      word: 'අහස',
      imagePath: 'assets/images/story_05/vocab_03.jpg',
      meaning: 'Sky',
    ),
    StoryVocabWord(
      word: 'ජනේලය',
      imagePath: 'assets/images/story_05/vocab_04.jpg',
      meaning: 'Window',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'වැස්සට අපි මොකක් ගන්නවාද?',
      imagePath: 'assets/images/story_05/page_03.jpg',
    ),
    StoryPictureQuestion(
      question: 'නෙතු ජනේලයෙන් දැක්කේ මොකක්ද?',
      imagePath: 'assets/images/story_05/page_02.jpg',
    ),
    StoryPictureQuestion(
      question: 'නෙතු සතුටු වුණේ ඇයි?',
      imagePath: 'assets/images/story_05/page_04.jpg',
    ),
  ],
  speakAfterMe: 'වැස්සට මම කුඩයක් ගන්නවා.',
  sceneDescriptions: [
    'අඳුරු අහස සහ වැස්සෙන් තෙත් වූ ගෙවත්ත දර්ශනයක්.',
    'නෙතු ජනේලය ළඟ සිට වැස්ස බලන දර්ශනයක්.',
    'නෙතු සහ අම්මා කුඩය යටින් ගමන් කරන දර්ශනයක්.',
    'පාරේ ජල බිංදු දිලිසෙන සතුටු දර්ශනයක්.',
  ],
  parentActivity:
      'වැස්ස දවසක ජනේලය ළඟ දරුවා සමඟ ඉඳ, "ඔයාට ඇහෙනවාද?" කියා අහන්න.\n'
      'වැස්ස හඬ, ගිගුරුම, වතුර ගලා යාම ගැන කතා කරන්න.\n'
      '"වැස්සට ගෙදරින් යනකොට අපි මොනවා ගන්නවාද?" කියා දරුවාගෙන් අහන්න.',
);

const story06 = StoryModel(
  id: 'story_06',
  title: 'මගේ පළමු පාසල් දවස',
  theme: 'පාසල් ජීවිතය',
  coverImagePath: 'assets/images/story_06/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'සනු අද පළමු වතාවට පාසලට ආවා.\n'
          'එයාට ටිකක් බය හිතුණා.',
      imagePath: 'assets/images/story_06/page_01.jpg',
      audioPath: 'assets/audio/story_06/page_01.mp3',
    ),
    StoryScriptPage(
      text: 'ගුරුවරිය සිනාසී කිව්වා,'
          '"ආයුබෝවන් සනු."\n'
          'සනුත් සිනාසුණා.',
      imagePath: 'assets/images/story_06/page_02.jpg',
      audioPath: 'assets/audio/story_06/page_02.mp3',
    ),
    StoryScriptPage(
      text: 'පාසලේ ළමයි ගීයක් ගැයුවා.\n\n'
          'සනුත් අත් තට්ටු කළා.',
      imagePath: 'assets/images/story_06/page_03.jpg',
      audioPath: 'assets/audio/story_06/page_03.mp3',
    ),
    StoryScriptPage(
      text:'සනුත් අත් තට්ටු කළා.',
      imagePath: 'assets/images/story_06/page_04.jpg',
      audioPath: 'assets/audio/story_06/page_04.mp3',
    ),
    StoryScriptPage(
      text: 'දවස අවසානයේ සනු කිව්වා,\n'
          '"මට පාසලට එන්න කැමතියි."',
      imagePath: 'assets/images/story_06/page_06.jpg',
      audioPath: 'assets/audio/story_06/page_06.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'පාසල',
      imagePath: 'assets/images/story_06/vocab_01.jpg',
      meaning: 'School',
    ),
    StoryVocabWord(
      word: 'ගුරුවරිය',
      imagePath: 'assets/images/story_06/vocab_02.jpg',
      meaning: 'Teacher',
    ),
    StoryVocabWord(
      word: 'ළමයි',
      imagePath: 'assets/images/story_06/vocab_03.jpg',
      meaning: 'Children',
    ),
    StoryVocabWord(
      word: 'ගීතය',
      imagePath: 'assets/images/story_06/vocab_04.jpg',
      meaning: 'Song',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'සනුට ආයුබෝවන් කිව්වේ කවුද?',
      imagePath: 'assets/images/story_06/page_02.jpg',
    ),
    StoryPictureQuestion(
      question: 'සනු පාසලේ දී කළේ කුමක්ද?',
      imagePath: 'assets/images/story_06/page_03.jpg',
    ),
    StoryPictureQuestion(
      question: 'දවස අවසානයේ සනු කිව්වේ කුමක්ද?',
      imagePath: 'assets/images/story_06/page_04.jpg',
    ),
  ],
  speakAfterMe: 'මට පාසලට එන්න කැමතියි.',
  sceneDescriptions: [
    'සනු පාසල් දොරකඩ ළඟ ටිකක් බය ගතියෙන් සිටින දර්ශනයක්.',
    'ගුරුවරිය සිනාසෙමින් සනුට ආයුබෝවන් කියන දර්ශනයක්.',
    'ළමයි ගීයක් ගයද්දී සනු සතුටින් අත් තට්ටු කරන දර්ශනයක්.',
    'සනු සතුටින් ගෙදර යන දර්ශනයක්.',
  ],
  parentActivity:
      'දරුවා සමඟ පාසල ගැන කතා කරන්න.\n'
      '"ඔයාගේ ගුරුවරියගේ නම මොකද?" "ඔයාගේ යාළුවෝ කවුද?" කියා අහන්න.\n'
      'පාසලේ ළමයෙකුගේ දෙස, ගුරුවරිය, පාසල යන පින්තූර ඇඟිල්ලෙන් පෙන්නන්නට කියන්න.',
);

const allStories = [story01, story02, story03, story04, story05, story06];
