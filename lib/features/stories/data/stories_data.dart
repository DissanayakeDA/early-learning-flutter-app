import '../models/story_model.dart';

const story01 = StoryModel(
  id: 'story_01',
  title: 'කෑමට කලින් අත් සෝදමු',
  theme: 'සෞඛ්‍යය සහ පිරිසිදුකම',
  coverImagePath: 'assets/images/story_01/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'බිනු උදේ සෙල්ලම් බඩුත් එක්ක සෙල්ලම් කළා.'
          'ඊට පස්සේ බිනුට බඩගිනි වුණා.',
      imagePath: 'assets/images/story_01/page_01.jpg',
      audioPath: 'assets/audio/story_01/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: '"අම්මා… මට කෑම ඕනේ," බිනු කිව්වා.\n'
          'අම්මා ආදරෙන් හිනාවුණා.'
          '"හරි මගේ පැටියෝ. ඒත් කෑමට කලින් අපි මොනවා කරන්න ඕනේද?"\n'
          'බිනු ටිකක් හිතුවා.'
          '"අත් සෝදන්න ඕනේද අම්මා?"',
      imagePath: 'assets/images/story_01/page_02.jpg',
      audioPath: 'assets/audio/story_01/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: '"ඔව් බිනු. අපි සෙල්ලම් කළාම අත්වල කුණුත්,'
          'පුංචි ජීවාණුත් තියෙන්න පුළුවන්."\n'
          'බිනු අම්මා එක්ක සින්ක් එක ළඟට ගියා.',
      imagePath: 'assets/images/story_01/page_03.jpg',
      audioPath: 'assets/audio/story_01/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text: '"දැන් මගේ අත් පිරිසිදුයි!" බිනු සතුටින් කිව්වා.\n'
          'බිනු පිරිසිදු අත්වලින් රසවත් කෑම කෑවා.'
          '"කෑමට කලින් හැමදාම අත් සෝදන්න ඕනේ!"',
      imagePath: 'assets/images/story_01/page_04.jpg',
      audioPath: 'assets/audio/story_01/sinhala/pg_04_sin.mp3',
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
      audioPath: 'assets/audio/story_01/sinhala/q_01.mp3',
    ),
    StoryPictureQuestion(
      question: 'බිනු කෑමට කලින් කොහෙට ගියාද?',
      imagePath: 'assets/images/story_01/page_03.jpg',
      audioPath: 'assets/audio/story_01/sinhala/q_02.mp3',
    ),
    StoryPictureQuestion(
      question: 'බිනු අත් සෝදන්නේ ඇයි?',
      imagePath: 'assets/images/story_01/page_02.jpg',
      audioPath: 'assets/audio/story_01/sinhala/q_03.mp3',
    ),
    StoryPictureQuestion(
      question: 'පිරිසිදු අත්වලින් බිනු මොනවා කළාද?',
      imagePath: 'assets/images/story_01/page_04.jpg',
      audioPath: 'assets/audio/story_01/sinhala/q_04.mp3',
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
  vocabularyVideoPath: 'assets/videos/story_01/vocabulary_sin.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_01/speak_after_me_sin.mp4',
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
      audioPath: 'assets/audio/story_02/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'පොළේ පලතුරු ගොඩක් තිබුණා.',
      imagePath: 'assets/images/story_02/page_02.jpg',
      audioPath: 'assets/audio/story_02/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු ලස්සන කහ පාට අඹ දැක්කා.\n',
      imagePath: 'assets/images/story_02/page_04.jpg',
      audioPath: 'assets/audio/story_02/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text:'ඇය කෙසෙල් ගොඩක් ද දැක්කා.',
      imagePath: 'assets/images/story_02/page_03.jpg',
      audioPath: 'assets/audio/story_02/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text:'"අම්මා, මේ පලතුරු ලස්සනයි," නෙතු කිව්වා.\n'
          'අම්මා සිනාසී කිව්වා,'
          '"ඔව් නෙතු. අපි පලතුරු කූඩයට දාමු."',
      imagePath: 'assets/images/story_02/page_05.jpg',
      audioPath: 'assets/audio/story_02/sinhala/pg_05_sin.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු අඹ තුනක් අරගෙන කූඩයට දැම්මා.\n'
          'වෙළෙන්දා සිනාසී කිව්වා,'
          '"ස්තුතියි පුංචි දුව."\n'
          'නෙතුත් සිනාසී කිව්වා,'
          '"ස්තුතියි."',
      imagePath: 'assets/images/story_02/page_06.jpg',
      audioPath: 'assets/audio/story_02/sinhala/pg_06_sin.mp3',
    ),
    StoryScriptPage(
      text: 'අම්මා කිව්වා,\n'
          '"හොඳයි නෙතු. ඔයා හොඳට පලතුරු හඳුනාගත්තා."\n'
          'නෙතු සතුටින් කූඩය අරගෙන'
          'අම්මා එක්ක ගෙදර ගියා.',
      imagePath: 'assets/images/story_02/page_07.jpg',
      audioPath: 'assets/audio/story_02/sinhala/pg_07_sin.mp3',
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
      audioPath: 'assets/audio/story_02/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'නෙතු පොළේ දැක්කේ කුමන පාට අඹද?',
      imagePath: 'assets/images/story_02/page_04.jpg',
      audioPath: 'assets/audio/story_02/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'නෙතු කූඩයට දැම්මේ මොනවාද?',
      imagePath: 'assets/images/story_02/page_06.jpg',
      audioPath: 'assets/audio/story_02/sinhala/q_03_sin.mp3',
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
  vocabularyVideoPath: 'assets/videos/story_02/vocabulary_sin.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_02/speak_after_me_sin.mp4',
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
      audioPath: 'assets/audio/story_03/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text:'ඔහු විදුලි පේනුවක් දැක්කා.',
      imagePath: 'assets/images/story_03/page_02.jpg',
      audioPath: 'assets/audio/story_03/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'බිනු ඒ ළඟට ගියා.',
      imagePath: 'assets/images/story_03/page_03.jpg',
      audioPath: 'assets/audio/story_03/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text:'සීයා කිව්වා,\n'
          '"බිනු, විදුලි පේනු අල්ලන්න එපා.'
          'ඒක අනතුරුදායකයි."',
      imagePath: 'assets/images/story_03/page_04.jpg',
      audioPath: 'assets/audio/story_03/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'බිනු පසුපසට ගියා.\n'
          'ඔහු කිව්වා,'
          '"මම වැඩිහිටියෙකුට කියනවා."',
      imagePath: 'assets/images/story_03/page_05.jpg',
      audioPath: 'assets/audio/story_03/sinhala/pg_05_sin.mp3',
    ),
    StoryScriptPage(
      text: 'සීයා බිනුට ආදරයෙන් සිනාසුණා.',
      imagePath: 'assets/images/story_03/page_05.jpg',
      audioPath: 'assets/audio/story_03/sinhala/pg_06_sin.mp3',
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
      audioPath: 'assets/audio/story_03/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'සීයා බිනුට කිව්වේ මොනවාද?',
      imagePath: 'assets/images/story_03/page_02.jpg',
      audioPath: 'assets/audio/story_03/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'බිනු අනතුරක් දැක්කාම කළේ කුමක්ද?',
      imagePath: 'assets/images/story_03/page_03.jpg',
      audioPath: 'assets/audio/story_03/sinhala/q_03_sin.mp3',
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
  vocabularyVideoPath: 'assets/videos/story_03/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_03/speak_after_me.mp4',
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
      audioPath: 'assets/audio/story_04/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'එයා ටිකක් දුකින් හිටියා.',
      imagePath: 'assets/images/story_04/page_02.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'කවි රවි ළඟට ආවා.',
      imagePath: 'assets/images/story_04/page_03.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text:'කවි ඇහුවා,'
          '"ඔයා දුකින්ද?"',
      imagePath: 'assets/images/story_04/page_04.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'රවි කිව්වා,'
          '"මගේ සෙල්ලම් බෝලය නැතිවුණා."',
      imagePath: 'assets/images/story_04/page_05.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_05_sin.mp3',
    ),
    StoryScriptPage(
      text: 'කවි කිව්වා,'
          '"අපි එකට සොයමු."',
      imagePath: 'assets/images/story_04/page_06.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_06_sin.mp3',
    ),
    StoryScriptPage(
      text: 'දෙන්නා බෝලය සොයාගත්තා.',
      imagePath: 'assets/images/story_04/page_07.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_07_sin.mp3',
    ),
    StoryScriptPage(
      text:'රවි සතුටු වුණා.'
          'කවි හොඳ මිතුරෙක් වුණා.',
      imagePath: 'assets/images/story_04/page_08.jpg',
      audioPath: 'assets/audio/story_04/sinhala/pg_08_sin.mp3',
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
      audioPath: 'assets/audio/story_04/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'කවි රවිට උදව් කළේ කෙසේද?',
      imagePath: 'assets/images/story_04/page_03.jpg',
      audioPath: 'assets/audio/story_04/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'දවස අවසානයේ රවි කෙසේ සිටියාද?',
      imagePath: 'assets/images/story_04/page_04.jpg',
      audioPath: 'assets/audio/story_04/sinhala/q_03_sin.mp3',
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
  vocabularyVideoPath: 'assets/videos/story_04/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_04/speak_after_me.mp4',
);

const story05 = StoryModel(
  id: 'story_05',
  title: 'වැස්ස දවසේ පුංචි ගමන',
  theme: 'ස්වභාවය සහ කාලගුණය',
  coverImagePath: 'assets/images/story_05/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'අද උදේ අහස අඳුරු වුණා.'
          'පුංචි වැස්සක් වැටුණා.',
      imagePath: 'assets/images/story_05/page_01.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු ජනේලයෙන් පිටත බැලුවා.',
      imagePath: 'assets/images/story_05/page_01.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text:'ඇය කිව්වා,'
          '"අම්මා, වැස්ස වැටෙනවා."',
      imagePath: 'assets/images/story_05/page_02.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text: 'අම්මා කිව්වා,'
          '"වැස්සට අපි කුඩයක් ගන්නවා."',
      imagePath: 'assets/images/story_05/page_03.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු කුඩය අරගෙන අම්මා එක්ක ගියා.',
      imagePath: 'assets/images/story_05/page_04.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_05_sin.mp3',
    ),
    StoryScriptPage(
      text: 'පාරේ වතුර බිංදු දිලිසුණා.',
      imagePath: 'assets/images/story_05/page_05.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_06_sin.mp3',
    ),
    StoryScriptPage(
      text:'නෙතු වැස්ස හඬ අහලා සතුටු වුණා.',
      imagePath: 'assets/images/story_05/page_06.jpg',
      audioPath: 'assets/audio/story_05/sinhala/pg_07_sin.mp3',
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
      audioPath: 'assets/audio/story_05/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'නෙතු ජනේලයෙන් දැක්කේ මොකක්ද?',
      imagePath: 'assets/images/story_05/page_02.jpg',
      audioPath: 'assets/audio/story_05/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'නෙතු සතුටු වුණේ ඇයි?',
      imagePath: 'assets/images/story_05/page_04.jpg',
      audioPath: 'assets/audio/story_05/sinhala/q_03_sin.mp3',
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
  vocabularyVideoPath: 'assets/videos/story_05/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_05/speak_after_me.mp4',
);

const story06 = StoryModel(
  id: 'story_06',
  title: 'මගේ පළමු පාසල් දවස',
  theme: 'පාසල් ජීවිතය',
  coverImagePath: 'assets/images/story_06/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'සනු අද පළමු වතාවට පාසලට ආවා.'
          'එයාට ටිකක් බය හිතුණා.',
      imagePath: 'assets/images/story_06/page_01.jpg',
      audioPath: 'assets/audio/story_06/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'ගුරුවරිය සිනාසී කිව්වා,'
          '"ආයුබෝවන් සනු."\n'
          'සනුත් සිනාසුණා.',
      imagePath: 'assets/images/story_06/page_02.jpg',
      audioPath: 'assets/audio/story_06/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'පාසලේ ළමයි ගීයක් ගැයුවා.'
          'සනුත් අත් තට්ටු කළා.',
      imagePath: 'assets/images/story_06/page_03.jpg',
      audioPath: 'assets/audio/story_06/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text:'සනුත් අත් තට්ටු කළා.',
      imagePath: 'assets/images/story_06/page_04.jpg',
      audioPath: 'assets/audio/story_06/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'දවස අවසානයේ සනු කිව්වා,'
          '"මට පාසලට එන්න කැමතියි."',
      imagePath: 'assets/images/story_06/page_06.jpg',
      audioPath: 'assets/audio/story_06/sinhala/pg_05_sin.mp3',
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
      audioPath: 'assets/audio/story_06/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'සනු පාසලේ දී කළේ කුමක්ද?',
      imagePath: 'assets/images/story_06/page_03.jpg',
      audioPath: 'assets/audio/story_06/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'දවස අවසානයේ සනු කිව්වේ කුමක්ද?',
      imagePath: 'assets/images/story_06/page_04.jpg',
      audioPath: 'assets/audio/story_06/sinhala/q_03_sin.mp3',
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
  vocabularyVideoPath: 'assets/videos/story_06/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_06/speak_after_me.mp4',
);

const story07 = StoryModel(
  id: 'story_07',
  title: 'කුරුල්ලාගේ අලුත් මිතුරා',
  theme: 'සතුන් සහ මිතුරුකම',
  coverImagePath: 'assets/images/story_07/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'පුංචි කුරුල්ලා ගසක ඉඳගෙන හිටියා.',
      imagePath: 'assets/images/story_07/page_01.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'එයාට සෙල්ලම් කරන්න මිතුරෙක් ඕන වුණා.',
      imagePath: 'assets/images/story_07/page_02.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'එතකොට පුංචි හාවා වත්තට ආවා.',
      imagePath: 'assets/images/story_07/page_03.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text: 'කුරුල්ලා කිව්වා, "ආයුබෝවන් හාවෝ."\n'
          'හාවා කිව්වා, "අපි එකට සෙල්ලම් කරමු."',
      imagePath: 'assets/images/story_07/page_04.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'කුරුල්ලා ගීයක් ගැයුවා.',
      imagePath: 'assets/images/story_07/page_05.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_05_sin.mp3',
    ),
    StoryScriptPage(
      text: 'හාවා සතුටින් නැටුවා.',
      imagePath: 'assets/images/story_07/page_06.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_06_sin.mp3',
    ),
    StoryScriptPage(
      text: 'දෙන්නා හොඳ මිතුරෝ වුණා.',
      imagePath: 'assets/images/story_07/page_07.jpg',
      audioPath: 'assets/audio/story_07/sinhala/pg_07_sin.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'කුරුල්ලා',
      imagePath: 'assets/images/story_07/vocab_01.jpg',
      meaning: 'Bird',
    ),
    StoryVocabWord(
      word: 'හාවා',
      imagePath: 'assets/images/story_07/vocab_02.jpg',
      meaning: 'Rabbit',
    ),
    StoryVocabWord(
      word: 'මල්',
      imagePath: 'assets/images/story_07/vocab_03.jpg',
      meaning: 'Flower',
    ),
    StoryVocabWord(
      word: 'ගස',
      imagePath: 'assets/images/story_07/vocab_04.jpg',
      meaning: 'Tree',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'කුරුල්ලාට හමුවුණේ කවුද?',
      imagePath: 'assets/images/story_07/page_04.jpg',
      audioPath: 'assets/audio/story_07/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'කුරුල්ලා මොකක් කළාද?',
      imagePath: 'assets/images/story_07/page_05.jpg',
      audioPath: 'assets/audio/story_07/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'හාවා සතුටින් මොකක් කළාද?',
      imagePath: 'assets/images/story_07/page_06.jpg',
      audioPath: 'assets/audio/story_07/sinhala/q_03_sin.mp3',
    ),
  ],
  speakAfterMe: 'ඔයා මගේ මිතුරා.',
  sceneDescriptions: [
    'පුංචි කුරුල්ලා ගසක අතු මත සතුටින් සිටින දර්ශනයක්.',
    'පුංචි හාවා වත්තේ මල් අතරින් ඇවිදින දර්ශනයක්.',
    'කුරුල්ලා සහ හාවා එකට කතා කරන දර්ශනයක්.',
    'කුරුල්ලා ගීයක් ගයද්දී හාවා සතුටින් නටන දර්ශනයක්.',
  ],
  parentActivity:
      'සතුන්ගේ හඬවලින් සෙල්ලමක් කරමු.\n'
      '"කිවි කිවි" කියලා කුරුල්ලාගේ හඬ කියලා, ඒ හඬට ගැලපෙන කුරුල්ලාගේ පින්තූරය දරුවාට පෙන්වන්න කියන්න.\n'
      'ඊට පස්සේ හාවාගේ පින්තූරය පෙන්නලා, "හාවා මොන හඬක් දෙයිද?" කියා දරුවාගෙන් අහන්න.',
  vocabularyVideoPath: 'assets/videos/story_07/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_07/speak_after_me.mp4',
);

const story08 = StoryModel(
  id: 'story_08',
  title: 'වත්ත පිරිසිදු කරමු',
  theme: 'පරිසරය',
  coverImagePath: 'assets/images/story_08/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'බිනු වත්තේ කොළ වැටී තිබෙනවා දැක්කා.',
      imagePath: 'assets/images/story_08/page_01.jpg',
      audioPath: 'assets/audio/story_08/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'ඔහු අම්මාට කිව්වා, "වත්ත අපිරිසිදුයි."',
      imagePath: 'assets/images/story_08/page_02.jpg',
      audioPath: 'assets/audio/story_08/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'අම්මා කිව්වා, "අපි එකට පිරිසිදු කරමු."',
      imagePath: 'assets/images/story_08/page_03.jpg',
      audioPath: 'assets/audio/story_08/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text: 'බිනු කොළ ටික කූඩයට දැම්මා.',
      imagePath: 'assets/images/story_08/page_04.jpg',
      audioPath: 'assets/audio/story_08/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'අම්මා මල් පැළයට වතුර දැම්මා.',
      imagePath: 'assets/images/story_08/page_05.jpg',
      audioPath: 'assets/audio/story_08/sinhala/pg_05_sin.mp3',
    ),
    StoryScriptPage(
      text: 'වත්ත ලස්සන වුණා.\n'
          'බිනු කිව්වා, "මම වත්තට ආදරෙයි."',
      imagePath: 'assets/images/story_08/page_06.jpg',
      audioPath: 'assets/audio/story_08/sinhala/pg_06_sin.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'කොළ',
      imagePath: 'assets/images/story_08/vocab_01.jpg',
      meaning: 'Leaves',
    ),
    StoryVocabWord(
      word: 'මල්',
      imagePath: 'assets/images/story_08/vocab_02.jpg',
      meaning: 'Flower',
    ),
    StoryVocabWord(
      word: 'වත්ත',
      imagePath: 'assets/images/story_07/vocab_03.jpg',
      meaning: 'Garden',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'බිනු කොළ දැම්මේ කොහෙටද?',
      imagePath: 'assets/images/story_08/page_04.jpg',
      audioPath: 'assets/audio/story_08/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'අම්මා මොකටද වතුර දැම්මේ?',
      imagePath: 'assets/images/story_08/page_05.jpg',
      audioPath: 'assets/audio/story_08/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'වත්ත අන්තිමේ කොහොමද වුණේ?',
      imagePath: 'assets/images/story_08/page_06.jpg',
      audioPath: 'assets/audio/story_08/sinhala/q_03_sin.mp3',
    ),
  ],
  speakAfterMe: 'මම වත්ත පිරිසිදු කරනවා.',
  sceneDescriptions: [
    'බිනු වත්තේ වැටුණු කොළ දෙස බලන දර්ශනයක්.',
    'බිනු සහ අම්මා එකට කොළ එකතු කරන දර්ශනයක්.',
    'අම්මා මල් පැළයට වතුර දෙන දර්ශනයක්.',
    'පිරිසිදු වූ ලස්සන වත්තේ බිනු සහ අම්මා සතුටින් සිටින දර්ශනයක්.',
  ],
  parentActivity:
      'කොළ, මල් පැළ සහ කසළ පින්තූර කපාගෙන වර්ග කරමු.\n'
      '"මේක කූඩයට දාන්න ඕනේද, නැත්නම් වතුර දාන්න ඕනේද?" කියා දරුවාගෙන් අහන්න.\n'
      'ඊට පස්සේ දරුවා සමඟ ගෙදර වත්තේ පුංචි පිරිසිදු කිරීමේ වැඩක් කරන්න.',
  vocabularyVideoPath: 'assets/videos/story_08/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_08/speak_after_me.mp4',
);

const story09 = StoryModel(
  id: 'story_09',
  title: 'අඹ බෙදාගත් නෙතු',
  theme: 'බෙදාගැනීම සහ වටිනාකම්',
  coverImagePath: 'assets/images/story_09/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: 'නෙතුට අඹ දෙකක් තිබුණා.\n'
          'රවිට අඹ තිබුණේ නැහැ.',
      imagePath: 'assets/images/story_09/page_01.jpg',
      audioPath: 'assets/audio/story_09/sinhala/pg_01_sin.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු රවි දිහා බැලුවා.\n'
          'රවි ටිකක් නිහඬව හිටියා.',
      imagePath: 'assets/images/story_09/page_02.jpg',
      audioPath: 'assets/audio/story_09/sinhala/pg_02_sin.mp3',
    ),
    StoryScriptPage(
      text: 'නෙතු කිව්වා, "රවි, මේ අඹ එක ඔයාට."',
      imagePath: 'assets/images/story_09/page_03.jpg',
      audioPath: 'assets/audio/story_09/sinhala/pg_03_sin.mp3',
    ),
    StoryScriptPage(
      text: 'රවි සතුටින් කිව්වා, "ස්තුතියි නෙතු."',
      imagePath: 'assets/images/story_09/page_04.jpg',
      audioPath: 'assets/audio/story_09/sinhala/pg_04_sin.mp3',
    ),
    StoryScriptPage(
      text: 'දෙන්නා එකට අඹ කෑවා.\n'
          'බෙදාගන්න එක හොඳ දෙයක්.',
      imagePath: 'assets/images/story_09/page_05.jpg',
      audioPath: 'assets/audio/story_09/sinhala/pg_05_sin.mp3',
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: 'අඹ',
      imagePath: 'assets/images/story_09/vocab_02.jpg',
      meaning: 'Mango',
    ),
    StoryVocabWord(
      word: 'බෙදාගන්න',
      imagePath: 'assets/images/story_09/vocab_01.jpg',
      meaning: 'Share',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: 'නෙතුට මුලින් තිබුණේ මොනවාද?',
      imagePath: 'assets/images/story_09/page_01.jpg',
      audioPath: 'assets/audio/story_09/sinhala/q_01_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'නෙතු රවිට මොකක් දුන්නාද?',
      imagePath: 'assets/images/story_09/page_03.jpg',
      audioPath: 'assets/audio/story_09/sinhala/q_02_sin.mp3',
    ),
    StoryPictureQuestion(
      question: 'දෙන්නා අන්තිමේ මොකද කළේ?',
      imagePath: 'assets/images/story_09/page_05.jpg',
      audioPath: 'assets/audio/story_09/sinhala/q_03_sin.mp3',
    ),
  ],
  speakAfterMe: 'මම මගේ මිතුරා සමඟ බෙදාගන්නවා.',
  sceneDescriptions: [
    'නෙතු අඹ දෙකක් අතේ තියාගෙන සිටින දර්ශනයක්.',
    'රවි අඹක් නැතිව නිහඬව සිටින දර්ශනයක්.',
    'නෙතු රවිට අඹක් දෙන දර්ශනයක්.',
    'දෙන්නා එකට අඹ කන සතුටු දර්ශනයක්.',
  ],
  parentActivity:
      'හොඳ ක්‍රියාවක් සහ නරක ක්‍රියාවක් පෙන්වන පින්තූර දෙකක් දරුවාට පෙන්වන්න.\n'
      '"කුමන එකද හොඳ ක්‍රියාව?" කියා දරුවාගෙන් අහන්න.\n'
      'දරුවා මොකක් හරි බෙදාගත් අවස්ථාවක් මතක් කරලා, "ඔයා බෙදාගත්තාම ඔයාටත් යාළුවාටත් සතුටුද?" කියා කතා කරන්න.',
  vocabularyVideoPath: 'assets/videos/story_09/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_09/speak_after_me.mp4',
);

const allStories = [
  story01,
  story02,
  story03,
  story04,
  story05,
  story06,
  story07,
  story08,
  story09,
];
