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
      text: 'නෙතු අද අම්මා එක්ක පොළට ගියා.\n'
          'පොළේ පලතුරු ගොඩක් තිබුණා.',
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

const allStories = [story01, story02];
