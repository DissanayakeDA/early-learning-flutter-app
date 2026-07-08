import '../../../core/localization/localized_text.dart';
import '../models/story_model.dart';

// ─── Story 01 ─────────────────────────────────────────────────────────────────
const story01 = StoryModel(
  id: 'story_01',
  title: LocalizedText(
    'කෑමට කලින් අත් සෝදමු',
    ta: 'சாப்பிடும் முன் கைகளைக் கழுவுவோம்',
    en: 'Let\'s wash hands before eating',
  ),
  theme: LocalizedText(
    'සෞඛ්‍යය සහ පිරිසිදුකම',
    ta: 'சுகாதாரம் மற்றும் தூய்மை',
    en: 'Health and cleanliness',
  ),
  coverImagePath: 'assets/images/story_01/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText(
        'බිනු උදේ සෙල්ලම් බඩුත් එක්ක සෙල්ලම් කළා. '
        'ඊට පස්සේ බිනුට බඩගිනි වුණා.',
        ta: 'பினு காலையில் பொம்மைகளுடன் விளையாடினான். '
            'அதன் பிறகு பினுவுக்கு பசி எடுத்தது.',
        en: 'Binu played with his toys in the morning. '
            'After that, Binu felt hungry.',
      ),
      imagePath: 'assets/images/story_01/page_01.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/pg_01_sin.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 p1.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        '"අම්මා… මට කෑම ඕනේ," බිනු කිව්වා.\n'
        'අම්මා ආදරෙන් හිනාවුණා. '
        '"හරි මගේ පැටියෝ. ඒත් කෑමට කලින් අපි මොනවා කරන්න ඕනේද?"\n'
        'බිනු ටිකක් හිතුවා. '
        '"අත් සෝදන්න ඕනේද අම්මා?"',
        ta: '"அம்மா… எனக்கு சாப்பாடு வேண்டும்," பினு சொன்னான்.\n'
            'அம்மா அன்புடன் சிரித்தாள். '
            '"சரி என் குட்டியே. ஆனால் சாப்பிடும் முன் நாம் என்ன செய்ய வேண்டும்?"\n'
            'பினு கொஞ்சம் யோசித்தான். '
            '"கைகளைக் கழுவ வேண்டுமா அம்மா?"',
        en: '"Mum… I want food," said Binu.\n'
            'Mum smiled lovingly. '
            '"Okay my dear. But what should we do before eating?"\n'
            'Binu thought for a moment. '
            '"Should we wash our hands, Mum?"',
      ),
      imagePath: 'assets/images/story_01/page_02.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/pg_02_sin.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 p2.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        '"ඔව් බිනු. අපි සෙල්ලම් කළාම අත්වල කුණුත්, '
        'පුංචි ජීවාණුත් තියෙන්න පුළුවන්."\n'
        'බිනු අම්මා එක්ක සින්ක් එක ළඟට ගියා.',
        ta: '"ஆமாம் பினு. நாம் விளையாடிய பிறகு கைகளில் அழுக்கும், '
            'சிறிய கிருமிகளும் இருக்கலாம்."\n'
            'பினு அம்மாவுடன் சிங்க் அருகில் சென்றான்.',
        en: '"Yes, Binu. After we play, our hands can have dirt '
            'and tiny germs."\n'
            'Binu went to the sink with Mum.',
      ),
      imagePath: 'assets/images/story_01/page_03.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/pg_03_sin.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 p3.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        '"දැන් මගේ අත් පිරිසිදුයි!" බිනු සතුටින් කිව්වා.\n'
        'බිනු පිරිසිදු අත්වලින් රසවත් කෑම කෑවා. '
        '"කෑමට කලින් හැමදාම අත් සෝදන්න ඕනේ!"',
        ta: '"இப்போது என் கைகள் சுத்தமாக இருக்கிறது!" பினு மகிழ்ச்சியுடன் சொன்னான்.\n'
            'பினு சுத்தமான கைகளால் சுவையான உணவைச் சாப்பிட்டான். '
            '"சாப்பிடும் முன் தினமும் கைகளைக் கழுவ வேண்டும்!"',
        en: '"Now my hands are clean!" said Binu happily.\n'
            'Binu ate delicious food with clean hands. '
            '"We must always wash our hands before eating!"',
      ),
      imagePath: 'assets/images/story_01/page_04.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/pg_04_sin.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 p4.wav',
      ),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: LocalizedText('අත්', ta: 'கைகள்', en: 'Hands'),
      imagePath: 'assets/images/story_01/vocab_01.jpg',
      meaning: 'Hands',
    ),
    StoryVocabWord(
      word: LocalizedText('සබන්', ta: 'சோப்பு', en: 'Soap'),
      imagePath: 'assets/images/story_01/vocab_02.jpg',
      meaning: 'Soap',
    ),
    StoryVocabWord(
      word: LocalizedText('කෑම', ta: 'உணவு', en: 'Food'),
      imagePath: 'assets/images/story_01/vocab_03.jpg',
      meaning: 'Food',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText(
        'මේ පින්තූරේ බිනු මොනවද කරන්නේ?',
        ta: 'இந்தப் படத்தில் பினு என்ன செய்து கொண்டிருக்கிறான்?',
        en: 'What is Binu doing in this picture?',
      ),
      answer: LocalizedText(
        'බිනු සෙල්ලම් බඩු සමඟ සෙල්ලම් කරනවා.',
        ta: 'பினு பொம்மைகளுடன் விளையாடுகிறான்.',
        en: 'Binu is playing with his toys.',
      ),
      imagePath: 'assets/images/story_01/page_01.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/q_01.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 q1.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_01_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'බිනු කන්න කලින් කොහෙටද ගියේ?',
        ta: 'பினு சாப்பிடும் முன் எங்கு சென்றான்?',
        en: 'Where did Binu go before eating?',
      ),
      answer: LocalizedText(
        'බිනු සින්ක් එක ළඟට ගියා — අත් සෝදන්න.',
        ta: 'பினு சிங்க் அருகில் சென்றான் — கைகளைக் கழுவ.',
        en: 'Binu went to the sink to wash his hands.',
      ),
      imagePath: 'assets/images/story_01/page_03.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/q_02.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 q2.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_01_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'බිනු අත් සෝදන්නේ ඇයි?',
        ta: 'பினு கைகளைக் கழுவுவது ஏன்?',
        en: 'Why does Binu wash his hands?',
      ),
      answer: LocalizedText(
        'අතේ කුණු සහ ජීවාණු ඇතිවෙන නිසා.',
        ta: 'கைகளில் அழுக்கும் கிருமிகளும் இருக்கலாம்.',
        en: 'Because his hands can have dirt and germs.',
      ),
      imagePath: 'assets/images/story_01/page_02.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/q_03.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 q3.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_01_q_ans_03.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'අත් පිරිසිදු කරගෙන බිනු මොනවද කළේ?',
        ta: 'சுத்தமான கைகளால் பினு என்ன செய்தான்?',
        en: 'What did Binu do with clean hands?',
      ),
      answer: LocalizedText(
        'බිනු රසවත් කෑම කෑවා.',
        ta: 'பினு சுவையான உணவைச் சாப்பிட்டான்.',
        en: 'Binu ate delicious food.',
      ),
      imagePath: 'assets/images/story_01/page_04.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_01/sinhala/q_04.mp3',
        ta: 'assets/audio/story_01/tamil/v__s1 q4.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_01_q_ans_04.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText(
    'කෑමට කලින් මම අත් සෝදනවා.',
    ta: 'சாப்பிடும் முன் நான் கைகளைக் கழுவுவேன்.',
    en: 'I wash my hands before eating.',
  ),
  sceneDescriptions: [
    LocalizedText(
      'බිනු සෙල්ලම් බඩු සමඟ සතුටින් සෙල්ලම් කරන දර්ශනයක්.',
      ta: 'பினு பொம்மைகளுடன் மகிழ்ச்சியாக விளையாடும் காட்சி.',
      en: 'A scene of Binu happily playing with toys.',
    ),
    LocalizedText(
      'අම්මා බිනුව සින්ක් එක ළඟට අරගෙන ගොස් සබන් දෙන දර්ශනයක්.',
      ta: 'அம்மா பினுவை சிங்க் அருகில் கூட்டிச் சென்று சோப்பு கொடுக்கும் காட்சி.',
      en: 'A scene of Mum taking Binu to the sink and giving him soap.',
    ),
    LocalizedText(
      'බිනු පිරිසිදු අත්වලින් කෑම කන සතුටු දර්ශනයක්.',
      ta: 'பினு சுத்தமான கைகளால் உணவு சாப்பிடும் மகிழ்ச்சியான காட்சி.',
      en: 'A happy scene of Binu eating food with clean hands.',
    ),
  ],
  parentActivity: LocalizedText(
    'අද කෑමට කලින් දරුවා සමඟ අත් සෝදන පුංචි ගීතයක් කියන්න.\n'
    'උදාහරණය: "අත් සෝදමු, සබන් ගාමු, පිරිසිදු වෙමු."\n'
    'ඊට පස්සේ දරුවාට අත් සෝදන පියවර කියන්න දෙන්න.',
    ta: 'இன்று சாப்பிடும் முன் குழந்தையுடன் சேர்ந்து கை கழுவும் சிறிய பாடலைப் பாடுங்கள்.\n'
        'உதாரணம்: "கைகளைக் கழுவுவோம், சோப்பு போடுவோம், சுத்தமாவோம்."\n'
        'அதன் பிறகு குழந்தைக்கு கை கழுவும் படிகளைச் சொல்லக் கொடுங்கள்.',
    en: 'Sing a little hand-washing song with your child before eating today.\n'
        'Example: "Let\'s wash our hands, use soap, stay clean."\n'
        'Then let the child describe the hand-washing steps.',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_01/tamil/v__s1 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_01/tamil/v__s1 speak_with_me.wav'),
  parentActivityAudioPath: LocalizedText('',
      ta: 'assets/audio/story_01/tamil/v__s1 parent_work.wav'),
  vocabularyVideoPath: 'assets/videos/story_01/vocabulary_sin.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_01/speak_after_me_sin.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_01_title.m4a.wav'),
);

// ─── Story 02 ─────────────────────────────────────────────────────────────────
const story02 = StoryModel(
  id: 'story_02',
  title: LocalizedText(
    'නෙතු පොළට යනවා',
    ta: 'நெது கடைக்குச் செல்கிறாள்',
    en: 'Nethu goes to the market',
  ),
  theme: LocalizedText(
    'පලතුරු සහ පොළ',
    ta: 'பழங்கள் மற்றும் கடை',
    en: 'Fruits and the market',
  ),
  coverImagePath: 'assets/images/story_02/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText(
        'නෙතු අද අම්මා එක්ක පොළට ගියා.',
        ta: 'நெது இன்று அம்மாவுடன் கடைக்குச் சென்றாள்.',
        en: 'Nethu went to the market with Mum today.',
      ),
      imagePath: 'assets/images/story_02/page_01.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_01_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p1.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'පොළේ පලතුරු ගොඩක් තිබුණා.',
        ta: 'கடையில் நிறைய பழங்கள் இருந்தன.',
        en: 'There were many fruits at the market.',
      ),
      imagePath: 'assets/images/story_02/page_02.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_02_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p2.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'නෙතු ලස්සන කහ පාට අඹ දැක්කා.\n',
        ta: 'நெது அழகான மஞ்சள் நிற மாம்பழத்தைப் பார்த்தாள்.\n',
        en: 'Nethu saw beautiful yellow mangoes.\n',
      ),
      imagePath: 'assets/images/story_02/page_04.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_03_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p3.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'ඇය කෙසෙල් ගොඩක් ද දැක්කා.',
        ta: 'அவள் நிறைய வாழைப்பழங்களையும் பார்த்தாள்.',
        en: 'She also saw many bananas.',
      ),
      imagePath: 'assets/images/story_02/page_03.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_04_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p4.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        '"අම්මා, මේ පලතුරු ලස්සනයි," නෙතු කිව්වා.\n'
        'අම්මා සිනාසී කිව්වා, '
        '"ඔව් නෙතු. අපි පලතුරු කූඩයට දාමු."',
        ta: '"அம்மா, இந்தப் பழங்கள் அழகாக இருக்கின்றன," நெது சொன்னாள்.\n'
            'அம்மா சிரித்துக்கொண்டே சொன்னாள், '
            '"ஆமாம் நெது. நாம் பழங்களை கூடையில் போடுவோம்."',
        en: '"Mum, these fruits are beautiful," said Nethu.\n'
            'Mum smiled and said, '
            '"Yes Nethu. Let\'s put the fruits in the basket."',
      ),
      imagePath: 'assets/images/story_02/page_05.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_05_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p5.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'නෙතු අඹ තුනක් අරගෙන කූඩයට දැම්මා.\n'
        'වෙළෙන්දා සිනාසී කිව්වා, '
        '"ස්තුතියි පුංචි දුව."\n'
        'නෙතුත් සිනාසී කිව්වා, '
        '"ස්තුතියි."',
        ta: 'நெது மூன்று மாம்பழங்களை எடுத்து கூடையில் போட்டாள்.\n'
            'கடைக்காரர் சிரித்துக்கொண்டே சொன்னார், '
            '"நன்றி குட்டிப் பெண்ணே."\n'
            'நெதுவும் சிரித்துக்கொண்டே சொன்னாள், '
            '"நன்றி."',
        en: 'Nethu took three mangoes and put them in the basket.\n'
            'The vendor smiled and said, '
            '"Thank you, little one."\n'
            'Nethu also smiled and said, '
            '"Thank you."',
      ),
      imagePath: 'assets/images/story_02/page_06.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_06_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p6.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'අම්මා කිව්වා,\n'
        '"හොඳයි නෙතු. ඔයා හොඳට පලතුරු හඳුනාගත්තා."\n'
        'නෙතු සතුටින් කූඩය අරගෙන '
        'අම්මා එක්ක ගෙදර ගියා.',
        ta: 'அம்மா சொன்னாள்,\n'
            '"நல்லது நெது. நீ பழங்களை நன்றாக அடையாளம் கண்டுகொண்டாய்."\n'
            'நெது மகிழ்ச்சியுடன் கூடையை எடுத்துக்கொண்டு '
            'அம்மாவுடன் வீட்டிற்குச் சென்றாள்.',
        en: 'Mum said,\n'
            '"Well done, Nethu. You recognised the fruits well."\n'
            'Nethu happily took the basket '
            'and went home with Mum.',
      ),
      imagePath: 'assets/images/story_02/page_07.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/pg_07_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 p7.wav',
      ),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: LocalizedText('පොළ', ta: 'கடை', en: 'Market'),
      imagePath: 'assets/images/story_02/vocab_04.jpg',
      meaning: 'Market',
    ),
    StoryVocabWord(
      word: LocalizedText('අඹ', ta: 'மாம்பழம்', en: 'Mango'),
      imagePath: 'assets/images/story_02/vocab_02.jpg',
      meaning: 'Mango',
    ),
    StoryVocabWord(
      word: LocalizedText('කෙසෙල්', ta: 'வாழைப்பழம்', en: 'Banana'),
      imagePath: 'assets/images/story_02/vocab_03.jpg',
      meaning: 'Banana',
    ),
    StoryVocabWord(
      word: LocalizedText('කූඩය', ta: 'கூடை', en: 'Basket'),
      imagePath: 'assets/images/story_02/vocab_01.jpg',
      meaning: 'Basket',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText(
        'නෙතු අද කොහෙටද ගියේ?',
        ta: 'நெது இன்று எங்கு சென்றாள்?',
        en: 'Where did Nethu go today?',
      ),
      answer: LocalizedText(
        'නෙතු අම්මා සමඟ පොළට ගියා.',
        ta: 'நெது அம்மாவுடன் கடைக்குச் சென்றாள்.',
        en: 'Nethu went to the market with Mum.',
      ),
      imagePath: 'assets/images/story_02/page_01.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/q_01_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 q1.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_02_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'නෙතු පොළේ දැක්කේ කුමන පාට අඹද?',
        ta: 'நெது கடையில் என்ன நிற மாம்பழத்தைப் பார்த்தாள்?',
        en: 'What colour mangoes did Nethu see at the market?',
      ),
      answer: LocalizedText(
        'ලස්සන කහ පාට අඹ.',
        ta: 'அழகான மஞ்சள் நிற மாம்பழங்கள்.',
        en: 'Beautiful yellow mangoes.',
      ),
      imagePath: 'assets/images/story_02/page_04.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/q_02_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2 q2.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_02_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'නෙතු කූඩයට දැම්මේ මොනවාද?',
        ta: 'நெது கூடையில் என்ன போட்டாள்?',
        en: 'What did Nethu put in the basket?',
      ),
      answer: LocalizedText(
        'නෙතු අඹ තුනක් කූඩයට දැම්මා.',
        ta: 'நெது மூன்று மாம்பழங்களை கூடையில் போட்டாள்.',
        en: 'Nethu put three mangoes in the basket.',
      ),
      imagePath: 'assets/images/story_02/page_06.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_02/sinhala/q_03_sin.mp3',
        ta: 'assets/audio/story_02/tamil/v__s2q3.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_02_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText(
    'පලතුරු තෝරමු.',
    ta: 'பழங்களைத் தேர்வு செய்வோம்.',
    en: 'Let\'s choose fruits.',
  ),
  sceneDescriptions: [
    LocalizedText(
      'නෙතු සහ අම්මා වර්ණවත් පොළේ ඇවිදින දර්ශනයක්.',
      ta: 'நெதுவும் அம்மாவும் வண்ணமயமான கடையில் நடக்கும் காட்சி.',
      en: 'A scene of Nethu and Mum walking in a colourful market.',
    ),
    LocalizedText(
      'නෙතු කහ අඹ සහ කෙසෙල් දෙස සතුටින් බලන දර්ශනයක්.',
      ta: 'நெது மஞ்சள் மாம்பழம் மற்றும் வாழைப்பழங்களை மகிழ்ச்சியுடன் பார்க்கும் காட்சி.',
      en: 'A scene of Nethu happily looking at yellow mangoes and bananas.',
    ),
    LocalizedText(
      'නෙතු කූඩයට පලතුරු දමන දර්ශනයක්.',
      ta: 'நெது கூடையில் பழங்களைப் போடும் காட்சி.',
      en: 'A scene of Nethu putting fruits into the basket.',
    ),
  ],
  parentActivity: LocalizedText(
    'ගෙදර ඇති පලතුරු දරුවාට පෙන්වා ඒවායේ නම් සිංහලෙන් කියන්නට ඉල්ලන්න.\n'
    'ඊට පස්සේ දරුවා සමඟ කඩේට ගොස් දරුවාට පලතුරු තෝරන්නට ඉඩ දෙන්න.\n'
    '"මේ මොකද?" කියලා අහලා දරුවා කියන එක ඇහෙන්න.',
    ta: 'வீட்டில் உள்ள பழங்களைக் குழந்தைக்குக் காட்டி அவற்றின் பெயர்களைத் தமிழில் சொல்லச் சொல்லுங்கள்.\n'
        'அதன் பிறகு குழந்தையுடன் கடைக்குச் சென்று பழங்களைத் தேர்வு செய்ய அனுமதியுங்கள்.\n'
        '"இது என்ன?" என்று கேட்டு குழந்தை சொல்வதைக் கேளுங்கள்.',
    en: 'Show your child the fruits at home and ask them to name them.\n'
        'Then go shopping together and let the child choose fruits.\n'
        'Ask "What is this?" and listen to the child\'s answer.',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_02/tamil/v__s2 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_02/tamil/v__s2 speak_with_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_02/tamil/v__s2 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_02/vocabulary_sin.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_02/speak_after_me_sin.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_02_title.m4a.wav'),
);

// ─── Story 03 ─────────────────────────────────────────────────────────────────
const story03 = StoryModel(
  id: 'story_03',
  title: LocalizedText(
    'විදුලි පේනු ළඟ සෙල්ලම් නොකරමු',
    ta: 'மின் சாக்கெட் அருகில் விளையாட வேண்டாம்',
    en: 'Don\'t play near power sockets',
  ),
  theme: LocalizedText(
    'ආරක්ෂාව',
    ta: 'பாதுகாப்பு',
    en: 'Safety',
  ),
  coverImagePath: 'assets/images/story_03/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText(
        'බිනු ගෙදර සෙල්ලම් කරමින් හිටියා',
        ta: 'பினு வீட்டில் விளையாடிக் கொண்டிருந்தான்',
        en: 'Binu was playing at home',
      ),
      imagePath: 'assets/images/story_03/page_01.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/pg_01_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 p1.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'ඔහු විදුලි පේනුවක් දැක්කා.',
        ta: 'அவன் ஒரு மின் சாக்கெட்டைப் பார்த்தான்.',
        en: 'He saw a power socket.',
      ),
      imagePath: 'assets/images/story_03/page_02.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/pg_02_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 p2.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'බිනු ඒ ළඟට ගියා.',
        ta: 'பினு அதன் அருகில் சென்றான்.',
        en: 'Binu went near it.',
      ),
      imagePath: 'assets/images/story_03/page_03.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/pg_03_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 p3.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'සීයා කිව්වා,\n'
        '"බිනු, විදුලි පේනු අල්ලන්න එපා. '
        'ඒක අනතුරුදායකයි."',
        ta: 'தாத்தா சொன்னார்,\n'
            '"பினு, மின் சாக்கெட்டைத் தொடாதே. '
            'அது ஆபத்தானது."',
        en: 'Grandpa said,\n'
            '"Binu, don\'t touch the power socket. '
            'It\'s dangerous."',
      ),
      imagePath: 'assets/images/story_03/page_04.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/pg_04_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 p4.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'බිනු පසුපසට ගියා.\n'
        'ඔහු කිව්වා, '
        '"මම වැඩිහිටියෙකුට කියනවා."',
        ta: 'பினு பின்னால் சென்றான்.\n'
            'அவன் சொன்னான், '
            '"நான் பெரியவரிடம் சொல்கிறேன்."',
        en: 'Binu stepped back.\n'
            'He said, '
            '"I will tell a grown-up."',
      ),
      imagePath: 'assets/images/story_03/page_05.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/pg_05_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 p5.wav',
      ),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'සීයා බිනුට ආදරයෙන් සිනාසුණා.',
        ta: 'தாத்தா பினுவிடம் அன்புடன் சிரித்தார்.',
        en: 'Grandpa smiled at Binu lovingly.',
      ),
      imagePath: 'assets/images/story_03/page_05.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/pg_06_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 p6.wav',
      ),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
      word: LocalizedText('පේනුව', ta: 'சாக்கெட்', en: 'Socket'),
      imagePath: 'assets/images/story_03/vocab_01.jpg',
      meaning: 'Power socket',
    ),
    StoryVocabWord(
      word: LocalizedText('අනතුර', ta: 'ஆபத்து', en: 'Danger'),
      imagePath: 'assets/images/story_03/vocab_02.jpg',
      meaning: 'Danger',
    ),
    StoryVocabWord(
      word: LocalizedText('වැඩිහිටියා', ta: 'பெரியவர்', en: 'Adult'),
      imagePath: 'assets/images/story_03/vocab_03.jpg',
      meaning: 'Adult',
    ),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText(
        'බිනු අල්ලන්න ගියේ මොකක්ද?',
        ta: 'பினு தொட போனது என்ன?',
        en: 'What did Binu try to touch?',
      ),
      answer: LocalizedText(
        'බිනු විදුලි පේනුව අල්ලන්න ගියා.',
        ta: 'பினு மின் சாக்கெட்டைத் தொட போனான்.',
        en: 'Binu tried to touch the power socket.',
      ),
      imagePath: 'assets/images/story_03/page_01.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/q_01_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 q1.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_03_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'සීයා බිනුට මොනවද කිව්වේ?',
        ta: 'தாத்தா பினுவிடம் என்ன சொன்னார்?',
        en: 'What did Grandpa tell Binu?',
      ),
      answer: LocalizedText(
        '"විදුලි පේනු අල්ලන්න එපා — ඒක අනතුරුදායකයි."',
        ta: '"மின் சாக்கெட்டைத் தொடாதே — அது ஆபத்தானது."',
        en: '"Don\'t touch the power socket — it is dangerous."',
      ),
      imagePath: 'assets/images/story_03/page_02.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/q_02_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 q2.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_03_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText(
        'අනතුරක් දැක්කම බිනු මොකද කළේ?',
        ta: 'பினு ஆபத்தைப் பார்த்தபோது என்ன செய்தான்?',
        en: 'What did Binu do when he saw danger?',
      ),
      answer: LocalizedText(
        'බිනු පසුපසට ගොස් වැඩිහිටියෙකුට කිව්වා.',
        ta: 'பினு பின்னால் சென்று பெரியவரிடம் சொன்னான்.',
        en: 'Binu stepped back and told a grown-up.',
      ),
      imagePath: 'assets/images/story_03/page_03.jpg',
      audioPath: LocalizedText(
        'assets/audio/story_03/sinhala/q_03_sin.mp3',
        ta: 'assets/audio/story_03/tamil/v__s3 q3.wav',
      ),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_03_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText(
    'අනතුරක් නම් වැඩිහිටියෙකුට කියනවා.',
    ta: 'ஆபத்தானால் பெரியவரிடம் சொல்கிறேன்.',
    en: 'If there is danger, I tell a grown-up.',
  ),
  sceneDescriptions: [
    LocalizedText(
      'බිනු ගෙදර සෙල්ලම් කරමින් විදුලි පේනුවක් දෙස බලන දර්ශනයක්.',
      ta: 'பினு வீட்டில் விளையாடிக்கொண்டே மின் சாக்கெட்டைப் பார்க்கும் காட்சி.',
      en: 'A scene of Binu playing at home and looking at a power socket.',
    ),
    LocalizedText(
      'සීයා මෘදුව බිනුව නවත්වන දර්ශනයක්.',
      ta: 'தாத்தா மெதுவாக பினுவை நிறுத்தும் காட்சி.',
      en: 'A scene of Grandpa gently stopping Binu.',
    ),
    LocalizedText(
      'බිනු පසුපසට ගොස් ආරක්ෂිතව සිටින දර්ශනයක්.',
      ta: 'பினு பின்னால் சென்று பாதுகாப்பாக நிற்கும் காட்சி.',
      en: 'A scene of Binu stepping back and staying safe.',
    ),
  ],
  parentActivity: LocalizedText(
    'ගෙදර ඇති ආරක්ෂිත සහ අනතුරුදායක දේවල් දරුවාට පෙන්වන්න.\n'
    'විදුලි පේනු, කත්තරිය, ගිනිකූරු වැනි දේවල් ළඟ නොයන්නේ ඇයිද කියා කතා කරන්න.\n'
    '"අනතුරක් නම් කාට කියන්නද?" කියා දරුවාගෙන් අහන්න.',
    ta: 'வீட்டில் உள்ள பாதுகாப்பான மற்றும் ஆபத்தான பொருட்களைக் குழந்தைக்குக் காட்டுங்கள்.\n'
        'மின் சாக்கெட், கத்தரிக்கோல், தீப்பெட்டி போன்றவற்றின் அருகில் செல்லக்கூடாது என்று பேசுங்கள்.\n'
        '"ஆபத்தானால் யாரிடம் சொல்வாய்?" என்று குழந்தையிடம் கேளுங்கள்.',
    en: 'Show the child safe and dangerous things at home.\n'
        'Talk about why we don\'t go near power sockets, scissors, and matches.\n'
        'Ask the child, "If there is danger, who would you tell?"',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_03/tamil/v__s3 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_03/tamil/v__s3 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_03/tamil/v__s3 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_03/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_03/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_03_title.m4a.wav'),
);

// ─── Story 04 ─────────────────────────────────────────────────────────────────
const story04 = StoryModel(
  id: 'story_04',
  title: LocalizedText(
    'දුකින් හිටපු යාලුවා',
    ta: 'வருத்தமாக இருந்த நண்பன்',
    en: 'The sad friend',
  ),
  theme: LocalizedText(
    'හැඟීම් සහ කරුණාව',
    ta: 'உணர்வுகள் மற்றும் கருணை',
    en: 'Feelings and kindness',
  ),
  coverImagePath: 'assets/images/story_04/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText('රවි පාසලට ආවා.',
          ta: 'ரவி பள்ளிக்கு வந்தான்.', en: 'Ravi came to school.'),
      imagePath: 'assets/images/story_04/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_01_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p1.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('එයා ටිකක් දුකින් හිටියා.',
          ta: 'அவன் கொஞ்சம் வருத்தமாக இருந்தான்.', en: 'He was a little sad.'),
      imagePath: 'assets/images/story_04/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_02_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p2.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('කවි රවි ළඟට ආවා.',
          ta: 'கவி ரவி அருகில் வந்தான்.', en: 'Kavi came to Ravi.'),
      imagePath: 'assets/images/story_04/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_03_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p3.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'කවි ඇහුවා,"ඔයා දුකින්ද?"',
        ta: 'கவி கேட்டான்,"நீ வருத்தமாக இருக்கிறாயா?"',
        en: 'Kavi asked, "Are you sad?"',
      ),
      imagePath: 'assets/images/story_04/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_04_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p4.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'රවි කිව්වා,"මගේ සෙල්ලම් බෝලය නැතිවුණා."',
        ta: 'ரவி சொன்னான்,"என் விளையாட்டு பந்து தொலைந்துவிட்டது."',
        en: 'Ravi said, "I lost my play ball."',
      ),
      imagePath: 'assets/images/story_04/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_05_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p5.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'කවි කිව්වා,"අපි එකට සොයමු."',
        ta: 'கவி சொன்னான்,"நாம் சேர்ந்து தேடுவோம்."',
        en: 'Kavi said, "Let\'s search together."',
      ),
      imagePath: 'assets/images/story_04/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_06_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p6.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('දෙන්නා බෝලය සොයාගත්තා.',
          ta: 'இருவரும் பந்தைக் கண்டுபிடித்தார்கள்.',
          en: 'They found the ball.'),
      imagePath: 'assets/images/story_04/page_07.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_07_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p7.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'රවි සතුටු වුණා.කවි හොඳ මිතුරෙක් වුණා.',
        ta: 'ரவி மகிழ்ச்சியடைந்தான்.கவி நல்ல நண்பனாக இருந்தான்.',
        en: 'Ravi became happy. Kavi was a good friend.',
      ),
      imagePath: 'assets/images/story_04/page_08.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/pg_08_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 p8.wav'),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
        word: LocalizedText('දුක', ta: 'வருத்தம்', en: 'Sadness'),
        imagePath: 'assets/images/story_04/vocab_01.jpg',
        meaning: 'Sadness'),
    StoryVocabWord(
        word: LocalizedText('සතුට', ta: 'மகிழ்ச்சி', en: 'Happiness'),
        imagePath: 'assets/images/story_04/vocab_02.jpg',
        meaning: 'Happiness'),
    StoryVocabWord(
        word: LocalizedText('මිතුරා', ta: 'நண்பன்', en: 'Friend'),
        imagePath: 'assets/images/story_04/vocab_03.jpg',
        meaning: 'Friend'),
    StoryVocabWord(
        word: LocalizedText('බෝලය', ta: 'பந்து', en: 'Ball'),
        imagePath: 'assets/images/story_04/vocab_04.jpg',
        meaning: 'Ball'),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText('රවි දුකින් හිටියේ ඇයි?',
          ta: 'ரவி ஏன் வருத்தமாக இருந்தான்?', en: 'Why was Ravi sad?'),
      answer: LocalizedText('රවිගේ සෙල්ලම් බෝලය නැතිවූ නිසා.',
          ta: 'ரவியின் விளையாட்டு பந்து தொலைந்ததால்.',
          en: 'Because his play ball was lost.'),
      imagePath: 'assets/images/story_04/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/q_01_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 q1.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_04_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('කවි රවිට උදව් කළේ කොහොමද?',
          ta: 'கவி ரவிக்கு எப்படி உதவினான்?', en: 'How did Kavi help Ravi?'),
      answer: LocalizedText('කවි රවි සමඟ එකට බෝලය සොයාගත්තා.',
          ta: 'கவி ரவியுடன் சேர்ந்து பந்தைத் தேடினான்.',
          en: 'Kavi searched for the ball together with Ravi.'),
      imagePath: 'assets/images/story_04/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/q_02_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 q2.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_04_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('දවස අන්තිමට රවි කොහොමද හිටියේ?',
          ta: 'நாள் முடிவில் ரவி எப்படி இருந்தான்?',
          en: 'How was Ravi at the end of the day?'),
      answer: LocalizedText('රවි සතුටු වුණා.',
          ta: 'ரவி மகிழ்ச்சியடைந்தான்.', en: 'Ravi was happy.'),
      imagePath: 'assets/images/story_04/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_04/sinhala/q_03_sin.mp3',
          ta: 'assets/audio/story_04/tamil/v__s4 q3.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_04_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText('මම මිතුරාට උදව් කරනවා.',
      ta: 'நான் நண்பனுக்கு உதவுவேன்.', en: 'I help my friend.'),
  sceneDescriptions: [
    LocalizedText('රවි දුකෙන් සිටින දර්ශනයක්.',
        ta: 'ரவி வருத்தமாக இருக்கும் காட்சி.',
        en: 'A scene of Ravi being sad.'),
    LocalizedText('කවි රවි ළඟට ගොස් දුක ඇහෙන දර්ශනයක්.',
        ta: 'கவி ரவி அருகில் சென்று வருத்தம் கேட்கும் காட்சி.',
        en: 'A scene of Kavi going to Ravi and asking about his sadness.'),
    LocalizedText('දෙදෙනා එකට බෝලය සොයන දර්ශනයක්.',
        ta: 'இருவரும் சேர்ந்து பந்தைத் தேடும் காட்சி.',
        en: 'A scene of both searching for the ball together.'),
    LocalizedText('රවි සතුටින් හිනාවෙන දර්ශනයක්.',
        ta: 'ரவி மகிழ்ச்சியுடன் சிரிக்கும் காட்சி.',
        en: 'A scene of Ravi smiling happily.'),
  ],
  parentActivity: LocalizedText(
    'දරුවා සමඟ හැඟීම් ගැන කතා කරන්න.\n'
    '"ඔයා දුකින් ඉන්නකොට කාට කියනවාද?" කියා අහන්න.\n'
    'දරුවාගේ මිතුරෙකු ගැන කතා කර, "ඔයාගේ යාළුවා දුකින් ඉන්නකොට ඔයා මොනවා කරනවාද?" යැයි විමසන්න.',
    ta: 'குழந்தையுடன் உணர்வுகளைப் பற்றி பேசுங்கள்.\n'
        '"நீ வருத்தமாக இருக்கும்போது யாரிடம் சொல்வாய்?" என்று கேளுங்கள்.\n'
        'குழந்தையின் நண்பனைப் பற்றி பேசி, "உன் நண்பன் வருத்தமாக இருக்கும்போது நீ என்ன செய்வாய்?" என்று கேளுங்கள்.',
    en: 'Talk about feelings with the child.\n'
        'Ask, "When you are sad, who do you tell?"\n'
        'Talk about a friend and ask, "What would you do if your friend was sad?"',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_04/tamil/v__s4 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_04/tamil/v__s4 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_04/tamil/v__s4_parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_04/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_04/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_04_title.m4a.wav'),
);

// ─── Story 05 ─────────────────────────────────────────────────────────────────
const story05 = StoryModel(
  id: 'story_05',
  title: LocalizedText('වැස්ස දවසේ පුංචි ගමන',
      ta: 'மழை நாளின் சிறிய பயணம்', en: 'A little trip on a rainy day'),
  theme: LocalizedText('ස්වභාවය සහ කාලගුණය',
      ta: 'இயற்கை மற்றும் வானிலை', en: 'Nature and weather'),
  coverImagePath: 'assets/images/story_05/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText(
        'අද උදේ අහස අඳුරු වුණා.පුංචි වැස්සක් වැටුණා.',
        ta: 'இன்று காலையில் வானம் இருண்டது.சிறிய மழை பெய்தது.',
        en: 'The sky was dark this morning. A little rain fell.',
      ),
      imagePath: 'assets/images/story_05/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_01_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 p1.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('නෙතු ජනේලයෙන් පිටත බැලුවා.',
          ta: 'நெது ஜன்னலிலிருந்து வெளியே பார்த்தாள்.',
          en: 'Nethu looked outside from the window.'),
      imagePath: 'assets/images/story_05/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_02_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 p2.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'ඇය කිව්වා,"අම්මා, වැස්ස වැටෙනවා."',
        ta: 'அவள் சொன்னாள்,"அம்மா, மழை பெய்கிறது."',
        en: 'She said, "Mum, it\'s raining."',
      ),
      imagePath: 'assets/images/story_05/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_03_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 p3.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'අම්මා කිව්වා,"වැස්සට අපි කුඩයක් ගන්නවා."',
        ta: 'அம்மா சொன்னாள்,"மழைக்கு நாம் குடை எடுப்போம்."',
        en: 'Mum said, "For the rain, we take an umbrella."',
      ),
      imagePath: 'assets/images/story_05/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_04_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 p4.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('නෙතු කුඩය අරගෙන අම්මා එක්ක ගියා.',
          ta: 'நெது குடையை எடுத்துக்கொண்டு அம்மாவுடன் சென்றாள்.',
          en: 'Nethu took the umbrella and went with Mum.'),
      imagePath: 'assets/images/story_05/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_05_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 p5.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('පාරේ වතුර බිංදු දිලිසුණා.',
          ta: 'சாலையில் நீர்த்துளிகள் மின்னின.',
          en: 'Water drops sparkled on the road.'),
      imagePath: 'assets/images/story_05/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_06_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 p6.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('නෙතු වැස්ස හඬ අහලා සතුටු වුණා.',
          ta: 'நெது மழை சத்தத்தைக் கேட்டு மகிழ்ச்சியடைந்தாள்.',
          en: 'Nethu heard the rain sound and was happy.'),
      imagePath: 'assets/images/story_05/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/pg_07_sin.mp3'),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
        word: LocalizedText('වැස්ස', ta: 'மழை', en: 'Rain'),
        imagePath: 'assets/images/story_05/vocab_01.jpg',
        meaning: 'Rain'),
    StoryVocabWord(
        word: LocalizedText('කුඩය', ta: 'குடை', en: 'Umbrella'),
        imagePath: 'assets/images/story_05/vocab_02.jpg',
        meaning: 'Umbrella'),
    StoryVocabWord(
        word: LocalizedText('අහස', ta: 'வானம்', en: 'Sky'),
        imagePath: 'assets/images/story_05/vocab_03.jpg',
        meaning: 'Sky'),
    StoryVocabWord(
        word: LocalizedText('ජනේලය', ta: 'ஜன்னல்', en: 'Window'),
        imagePath: 'assets/images/story_05/vocab_04.jpg',
        meaning: 'Window'),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText('වැස්ස වෙලාවට අපි මොකක්ද ගන්නේ?',
          ta: 'மழைக்கு நாம் என்ன எடுப்போம்?',
          en: 'What do we take for the rain?'),
      answer: LocalizedText('කුඩයක් ගන්නවා.',
          ta: 'குடை எடுப்போம்.', en: 'We take an umbrella.'),
      imagePath: 'assets/images/story_05/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/q_01_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 q1.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_05_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('නෙතු ජනේලයෙන් දැක්කේ මොකක්ද?',
          ta: 'நெது ஜன்னலிலிருந்து என்ன பார்த்தாள்?',
          en: 'What did Nethu see from the window?'),
      answer: LocalizedText('නෙතු ජනේලයෙන් වැස්ස දැක්කා.',
          ta: 'நெது ஜன்னலிலிருந்து மழையைப் பார்த்தாள்.',
          en: 'Nethu saw the rain from the window.'),
      imagePath: 'assets/images/story_05/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/q_02_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 q2.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_05_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('නෙතු සතුටු වුණේ ඇයි?',
          ta: 'நெது ஏன் மகிழ்ச்சியடைந்தாள்?', en: 'Why was Nethu happy?'),
      answer: LocalizedText('නෙතු වැස්ස හඬ අහලා සතුටු වුණා.',
          ta: 'நெது மழை சத்தத்தைக் கேட்டு மகிழ்ச்சியடைந்தாள்.',
          en: 'Nethu was happy hearing the sound of the rain.'),
      imagePath: 'assets/images/story_05/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_05/sinhala/q_03_sin.mp3',
          ta: 'assets/audio/story_05/tamil/v__s5 q3.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_05_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText('වැස්සට මම කුඩයක් ගන්නවා.',
      ta: 'மழைக்கு நான் குடை எடுப்பேன்.',
      en: 'I take an umbrella for the rain.'),
  sceneDescriptions: [
    LocalizedText('අඳුරු අහස සහ වැස්සෙන් තෙත් වූ ගෙවත්ත දර්ශනයක්.',
        ta: 'இருண்ட வானமும் மழையில் நனைந்த தோட்டமும் காட்சி.',
        en: 'A scene of a dark sky and rain-wet garden.'),
    LocalizedText('නෙතු ජනේලය ළඟ සිට වැස්ස බලන දර්ශනයක්.',
        ta: 'நெது ஜன்னல் அருகில் நின்று மழை பார்க்கும் காட்சி.',
        en: 'A scene of Nethu watching the rain from the window.'),
    LocalizedText('නෙතු සහ අම්මා කුඩය යටින් ගමන් කරන දර්ශනයක්.',
        ta: 'நெதுவும் அம்மாவும் குடையின் கீழ் நடக்கும் காட்சி.',
        en: 'A scene of Nethu and Mum walking under the umbrella.'),
    LocalizedText('පාරේ ජල බිංදු දිලිසෙන සතුටු දර්ශනයක්.',
        ta: 'சாலையில் நீர்த்துளிகள் மின்னும் மகிழ்ச்சியான காட்சி.',
        en: 'A happy scene of water drops sparkling on the road.'),
  ],
  parentActivity: LocalizedText(
    'වැස්ස දවසක ජනේලය ළඟ දරුවා සමඟ ඉඳ, "ඔයාට ඇහෙනවාද?" කියා අහන්න.\n'
    'වැස්ස හඬ, ගිගුරුම, වතුර ගලා යාම ගැන කතා කරන්න.\n'
    '"වැස්සට ගෙදරින් යනකොට අපි මොනවා ගන්නවාද?" කියා දරුවාගෙන් අහන්න.',
    ta: 'மழை நாளில் ஜன்னல் அருகில் குழந்தையுடன் அமர்ந்து, "உனக்குக் கேட்கிறதா?" என்று கேளுங்கள்.\n'
        'மழை சத்தம், இடி, நீர் ஓடுவது பற்றி பேசுங்கள்.\n'
        '"மழையில் வீட்டிலிருந்து செல்லும்போது நாம் என்ன எடுப்போம்?" என்று குழந்தையிடம் கேளுங்கள்.',
    en: 'On a rainy day, sit by the window with the child and ask, "Can you hear it?"\n'
        'Talk about the rain sound, thunder, and flowing water.\n'
        'Ask the child, "What do we take when leaving home in the rain?"',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_05/tamil/v__s5 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_05/tamil/v__s5 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_05/tamil/v__s5 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_05/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_05/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_05_title.m4a.wav'),
);

// ─── Story 06 ─────────────────────────────────────────────────────────────────
const story06 = StoryModel(
  id: 'story_06',
  title: LocalizedText('මගේ පළමු පාසල් දවස',
      ta: 'என் முதல் பள்ளி நாள்', en: 'My first school day'),
  theme: LocalizedText('පාසල් ජීවිතය', ta: 'பள்ளி வாழ்க்கை', en: 'School life'),
  coverImagePath: 'assets/images/story_06/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText(
        'සනු අද පළමු වතාවට පාසලට ආවා.එයාට ටිකක් බය හිතුණා.',
        ta: 'சனு இன்று முதல் முறையாக பள்ளிக்கு வந்தான்.அவனுக்கு கொஞ்சம் பயமாக இருந்தது.',
        en: 'Sanu came to school for the first time today. He was a little scared.',
      ),
      imagePath: 'assets/images/story_06/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/pg_01_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 p1.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'ගුරුවරිය සිනාසී කිව්වා,"ආයුබෝවන් සනු."\nසනුත් සිනාසුණා.',
        ta: 'ஆசிரியை சிரித்துக்கொண்டே சொன்னாள்,"வணக்கம் சனு."\nசனுவும் சிரித்தான்.',
        en: 'The teacher smiled and said, "Welcome Sanu." Sanu also smiled.',
      ),
      imagePath: 'assets/images/story_06/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/pg_02_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 p2.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'පාසලේ ළමයි ගීයක් ගැයුවා.සනුත් අත් තට්ටු කළා.',
        ta: 'பள்ளிக் குழந்தைகள் ஒரு பாடல் பாடினார்கள்.சனுவும் கைதட்டினான்.',
        en: 'The school children sang a song. Sanu also clapped.',
      ),
      imagePath: 'assets/images/story_06/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/pg_03_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 p3.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('සනුත් අත් තට්ටු කළා.',
          ta: 'சனுவும் கைதட்டினான்.', en: 'Sanu also clapped.'),
      imagePath: 'assets/images/story_06/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/pg_04_sin.mp3'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'දවස අවසානයේ සනු කිව්වා,"මට පාසලට එන්න කැමතියි."',
        ta: 'நாள் முடிவில் சனு சொன்னான்,"எனக்கு பள்ளிக்கு வர பிடிக்கும்."',
        en: 'At the end of the day Sanu said, "I like coming to school."',
      ),
      imagePath: 'assets/images/story_06/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/pg_05_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 p5.wav'),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
        word: LocalizedText('පාසල', ta: 'பள்ளி', en: 'School'),
        imagePath: 'assets/images/story_06/vocab_01.jpg',
        meaning: 'School'),
    StoryVocabWord(
        word: LocalizedText('ගුරුවරිය', ta: 'ஆசிரியை', en: 'Teacher'),
        imagePath: 'assets/images/story_06/vocab_02.jpg',
        meaning: 'Teacher'),
    StoryVocabWord(
        word: LocalizedText('ළමයි', ta: 'குழந்தைகள்', en: 'Children'),
        imagePath: 'assets/images/story_06/vocab_03.jpg',
        meaning: 'Children'),
    StoryVocabWord(
        word: LocalizedText('ගීතය', ta: 'பாடல்', en: 'Song'),
        imagePath: 'assets/images/story_06/vocab_04.jpg',
        meaning: 'Song'),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText('සනුට ආයුබෝවන් කිව්වේ කවුද?',
          ta: 'சனுவுக்கு வணக்கம் சொன்னது யார்?',
          en: 'Who said welcome to Sanu?'),
      answer: LocalizedText('ගුරුවරිය සනුට ආයුබෝවන් කිව්වා.',
          ta: 'ஆசிரியை சனுவுக்கு வணக்கம் சொன்னாள்.',
          en: 'The teacher said welcome to Sanu.'),
      imagePath: 'assets/images/story_06/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/q_01_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 q1.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_06_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('සනු පාසලේදී මොකද කළේ?',
          ta: 'சனு பள்ளியில் என்ன செய்தான்?',
          en: 'What did Sanu do at school?'),
      answer: LocalizedText('සනු ගීයට අත් තට්ටු කළා.',
          ta: 'சனு பாடலுக்கு கைதட்டினான்.', en: 'Sanu clapped to the song.'),
      imagePath: 'assets/images/story_06/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/q_02_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 q2.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_06_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('දවස අන්තිමට සනු මොකක්ද කිව්වේ?',
          ta: 'நாள் முடிவில் சனு என்ன சொன்னான்?',
          en: 'What did Sanu say at the end of the day?'),
      answer: LocalizedText('"මට පාසලට එන්න කැමතියි" කිව්වා.',
          ta: '"எனக்கு பள்ளிக்கு வர பிடிக்கும்" என்று சொன்னான்.',
          en: 'He said "I like coming to school."'),
      imagePath: 'assets/images/story_06/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_06/sinhala/q_03_sin.mp3',
          ta: 'assets/audio/story_06/tamil/v__s6 q3.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_06_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText('මට පාසලට එන්න කැමතියි.',
      ta: 'எனக்கு பள்ளிக்கு வர பிடிக்கும்.', en: 'I like coming to school.'),
  sceneDescriptions: [
    LocalizedText('සනු පාසල් දොරකඩ ළඟ ටිකක් බය ගතියෙන් සිටින දර්ශනයක්.',
        ta: 'சனு பள்ளி வாசலில் கொஞ்சம் பயமாக நிற்கும் காட்சி.',
        en: 'A scene of Sanu standing a little scared at the school gate.'),
    LocalizedText('ගුරුවරිය සිනාසෙමින් සනුට ආයුබෝවන් කියන දර්ශනයක්.',
        ta: 'ஆசிரியை சிரித்துக்கொண்டே சனுவுக்கு வணக்கம் சொல்லும் காட்சி.',
        en: 'A scene of the teacher smiling and welcoming Sanu.'),
    LocalizedText('ළමයි ගීයක් ගයද්දී සනු සතුටින් අත් තට්ටු කරන දර්ශනයක්.',
        ta: 'குழந்தைகள் பாடும்போது சனு மகிழ்ச்சியுடன் கைதட்டும் காட்சி.',
        en: 'A scene of Sanu happily clapping while the children sing.'),
    LocalizedText('සනු සතුටින් ගෙදර යන දර්ශනයක්.',
        ta: 'சனு மகிழ்ச்சியுடன் வீட்டிற்குச் செல்லும் காட்சி.',
        en: 'A scene of Sanu going home happily.'),
  ],
  parentActivity: LocalizedText(
    'දරුවා සමඟ පාසල ගැන කතා කරන්න.\n'
    '"ඔයාගේ ගුරුවරියගේ නම මොකද?" "ඔයාගේ යාළුවෝ කවුද?" කියා අහන්න.\n'
    'පාසලේ ළමයෙකුගේ දෙස, ගුරුවරිය, පාසල යන පින්තූර ඇඟිල්ලෙන් පෙන්නන්නට කියන්න.',
    ta: 'குழந்தையுடன் பள்ளியைப் பற்றி பேசுங்கள்.\n'
        '"உன் ஆசிரியையின் பெயர் என்ன?" "உன் நண்பர்கள் யார்?" என்று கேளுங்கள்.\n'
        'குழந்தை, ஆசிரியை, பள்ளி ஆகிய படங்களை விரலால் காட்டச் சொல்லுங்கள்.',
    en: 'Talk to the child about school.\n'
        'Ask, "What is your teacher\'s name?" "Who are your friends?"\n'
        'Ask the child to point at pictures of a child, teacher, and school.',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_06/tamil/v__s6 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_06/tamil/v__s6 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_06/tamil/v__s6 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_06/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_06/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_06_title.m4a.wav'),
);

// ─── Story 07 ─────────────────────────────────────────────────────────────────
const story07 = StoryModel(
  id: 'story_07',
  title: LocalizedText('කුරුල්ලාගේ අලුත් මිතුරා',
      ta: 'குருவியின் புதிய நண்பன்', en: 'The bird\'s new friend'),
  theme: LocalizedText('සතුන් සහ මිතුරුකම',
      ta: 'விலங்குகள் மற்றும் நட்பு', en: 'Animals and friendship'),
  coverImagePath: 'assets/images/story_07/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText('පුංචි කුරුල්ලා ගසක ඉඳගෙන හිටියා.',
          ta: 'சிறிய குருவி ஒரு மரத்தில் அமர்ந்திருந்தது.',
          en: 'The little bird was sitting on a tree.'),
      imagePath: 'assets/images/story_07/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_01_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p1.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('එයාට සෙල්ලම් කරන්න මිතුරෙක් ඕන වුණා.',
          ta: 'அதற்கு விளையாட ஒரு நண்பன் வேண்டும்.',
          en: 'It wanted a friend to play with.'),
      imagePath: 'assets/images/story_07/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_02_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p2.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('එතකොට පුංචි හාවා වත්තට ආවා.',
          ta: 'அப்போது சிறிய முயல் தோட்டத்திற்கு வந்தது.',
          en: 'Then the little rabbit came to the garden.'),
      imagePath: 'assets/images/story_07/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_03_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p3.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'කුරුල්ලා කිව්වා, "ආයුබෝවන් හාවෝ."\nහාවා කිව්වා, "අපි එකට සෙල්ලම් කරමු."',
        ta: 'குருவி சொன்னது, "வணக்கம் முயலே."\nமுயல் சொன்னது, "நாம் சேர்ந்து விளையாடுவோம்."',
        en: 'The bird said, "Hello Rabbit." The rabbit said, "Let\'s play together."',
      ),
      imagePath: 'assets/images/story_07/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_04_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p4.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('කුරුල්ලා ගීයක් ගැයුවා.',
          ta: 'குருவி ஒரு பாடல் பாடியது.', en: 'The bird sang a song.'),
      imagePath: 'assets/images/story_07/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_05_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p5.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('හාවා සතුටින් නැටුවා.',
          ta: 'முயல் மகிழ்ச்சியுடன் நடனமாடியது.',
          en: 'The rabbit danced happily.'),
      imagePath: 'assets/images/story_07/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_06_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p6.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('දෙන්නා හොඳ මිතුරෝ වුණා.',
          ta: 'இருவரும் நல்ல நண்பர்களானார்கள்.',
          en: 'They became good friends.'),
      imagePath: 'assets/images/story_07/page_07.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/pg_07_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 p7.wav'),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
        word: LocalizedText('කුරුල්ලා', ta: 'குருவி', en: 'Bird'),
        imagePath: 'assets/images/story_07/vocab_01.jpg',
        meaning: 'Bird'),
    StoryVocabWord(
        word: LocalizedText('හාවා', ta: 'முயல்', en: 'Rabbit'),
        imagePath: 'assets/images/story_07/vocab_02.jpg',
        meaning: 'Rabbit'),
    StoryVocabWord(
        word: LocalizedText('මල්', ta: 'பூக்கள்', en: 'Flowers'),
        imagePath: 'assets/images/story_07/vocab_03.jpg',
        meaning: 'Flower'),
    StoryVocabWord(
        word: LocalizedText('ගස', ta: 'மரம்', en: 'Tree'),
        imagePath: 'assets/images/story_07/vocab_04.jpg',
        meaning: 'Tree'),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText('කුරුල්ලාට හමුවුණේ කවුද?',
          ta: 'குருவிக்கு யார் சந்தித்தது?', en: 'Who did the bird meet?'),
      answer: LocalizedText('කුරුල්ලාට හාවා හමු වුණා.',
          ta: 'குருவிக்கு முயல் சந்தித்தது.', en: 'The bird met the rabbit.'),
      imagePath: 'assets/images/story_07/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/q_01_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 q1.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_07_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('කුරුල්ලා මොකක්ද කළේ?',
          ta: 'குருவி என்ன செய்தது?', en: 'What did the bird do?'),
      answer: LocalizedText('කුරුල්ලා ගීයක් ගැයුවා.',
          ta: 'குருவி பாடல் பாடியது.', en: 'The bird sang a song.'),
      imagePath: 'assets/images/story_07/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/q_02_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 q2.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_07_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('හාවා සතුටින් කළේ මොකක්ද?',
          ta: 'முயல் மகிழ்ச்சியுடன் என்ன செய்தது?',
          en: 'What did the rabbit do happily?'),
      answer: LocalizedText('හාවා සතුටින් නැටුවා.',
          ta: 'முயல் மகிழ்ச்சியுடன் நடனமாடியது.',
          en: 'The rabbit danced happily.'),
      imagePath: 'assets/images/story_07/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_07/sinhala/q_03_sin.mp3',
          ta: 'assets/audio/story_07/tamil/v__s7 q3.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_07_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText('ඔයා මගේ මිතුරා.',
      ta: 'நீ என் நண்பன்.', en: 'You are my friend.'),
  sceneDescriptions: [
    LocalizedText('පුංචි කුරුල්ලා ගසක අතු මත සතුටින් සිටින දර්ශනයක්.',
        ta: 'சிறிய குருவி மரக்கிளையில் மகிழ்ச்சியாக அமர்ந்திருக்கும் காட்சி.',
        en: 'A scene of the little bird sitting happily on a tree branch.'),
    LocalizedText('පුංචි හාවා වත්තේ මල් අතරින් ඇවිදින දර්ශනයක්.',
        ta: 'சிறிய முயல் தோட்டத்தில் பூக்களுக்கிடையே நடக்கும் காட்சி.',
        en: 'A scene of the little rabbit walking among the flowers in the garden.'),
    LocalizedText('කුරුල්ලා සහ හාවා එකට කතා කරන දර්ශනයක්.',
        ta: 'குருவியும் முயலும் சேர்ந்து பேசும் காட்சி.',
        en: 'A scene of the bird and rabbit talking together.'),
    LocalizedText('කුරුල්ලා ගීයක් ගයද්දී හාවා සතුටින් නටන දර්ශනයක්.',
        ta: 'குருவி பாடும்போது முயல் மகிழ்ச்சியுடன் நடனமாடும் காட்சி.',
        en: 'A scene of the rabbit dancing happily while the bird sings.'),
  ],
  parentActivity: LocalizedText(
    'සතුන්ගේ හඬවලින් සෙල්ලමක් කරමු.\n'
    '"කිවි කිවි" කියලා කුරුල්ලාගේ හඬ කියලා, ඒ හඬට ගැලපෙන කුරුල්ලාගේ පින්තූරය දරුවාට පෙන්වන්න කියන්න.\n'
    'ඊට පස්සේ හාවාගේ පින්තූරය පෙන්නලා, "හාවා මොන හඬක් දෙයිද?" කියා දරුවාගෙන් අහන්න.',
    ta: 'விலங்குகளின் குரல்களால் விளையாடுவோம்.\n'
        '"கீ கீ" என்று குருவியின் குரலைச் சொல்லி, அந்தக் குரலுக்கு பொருத்தமான குருவியின் படத்தைக் காட்டச் சொல்லுங்கள்.\n'
        'அதன் பிறகு முயலின் படத்தைக் காட்டி, "முயல் என்ன சத்தம் போடும்?" என்று குழந்தையிடம் கேளுங்கள்.',
    en: 'Let\'s play with animal sounds.\n'
        'Say "tweet tweet" for the bird sound and ask the child to point at the bird picture.\n'
        'Then show the rabbit picture and ask, "What sound does the rabbit make?"',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_07/tamil/v__s7 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_07/tamil/v__s7 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_07/tamil/v__s7 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_07/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_07/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_07_title.m4a.wav'),
);

// ─── Story 08 ─────────────────────────────────────────────────────────────────
const story08 = StoryModel(
  id: 'story_08',
  title: LocalizedText('වත්ත පිරිසිදු කරමු',
      ta: 'தோட்டத்தை சுத்தம் செய்வோம்', en: 'Let\'s clean the garden'),
  theme: LocalizedText('පරිසරය', ta: 'சுற்றுச்சூழல்', en: 'Environment'),
  coverImagePath: 'assets/images/story_08/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText('බිනු වත්තේ කොළ වැටී තිබෙනවා දැක්කා.',
          ta: 'பினு தோட்டத்தில் இலைகள் விழுந்திருப்பதைப் பார்த்தான்.',
          en: 'Binu saw leaves had fallen in the garden.'),
      imagePath: 'assets/images/story_08/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/pg_01_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 p1.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('ඔහු අම්මාට කිව්වා, "වත්ත අපිරිසිදුයි."',
          ta: 'அவன் அம்மாவிடம் சொன்னான், "தோட்டம் அழுக்காக இருக்கிறது."',
          en: 'He told Mum, "The garden is dirty."'),
      imagePath: 'assets/images/story_08/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/pg_02_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 p2.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('අම්මා කිව්වා, "අපි එකට පිරිසිදු කරමු."',
          ta: 'அம்மா சொன்னாள், "நாம் சேர்ந்து சுத்தம் செய்வோம்."',
          en: 'Mum said, "Let\'s clean it together."'),
      imagePath: 'assets/images/story_08/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/pg_03_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 p3.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('බිනු කොළ ටික කූඩයට දැම්මා.',
          ta: 'பினு இலைகளை கூடையில் போட்டான்.',
          en: 'Binu put the leaves in the basket.'),
      imagePath: 'assets/images/story_08/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/pg_04_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 p4.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('අම්මා මල් පැළයට වතුර දැම්මා.',
          ta: 'அம்மா பூச்செடிக்கு தண்ணீர் ஊற்றினாள்.',
          en: 'Mum watered the flower plant.'),
      imagePath: 'assets/images/story_08/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/pg_05_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 p5.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText(
        'වත්ත ලස්සන වුණා.\nබිනු කිව්වා, "මම වත්තට ආදරෙයි."',
        ta: 'தோட்டம் அழகாக மாறியது.\nபினு சொன்னான், "நான் தோட்டத்தை நேசிக்கிறேன்."',
        en: 'The garden became beautiful.\nBinu said, "I love the garden."',
      ),
      imagePath: 'assets/images/story_08/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/pg_06_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 p6.wav'),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
        word: LocalizedText('කොළ', ta: 'இலைகள்', en: 'Leaves'),
        imagePath: 'assets/images/story_08/vocab_01.jpg',
        meaning: 'Leaves'),
    StoryVocabWord(
        word: LocalizedText('මල්', ta: 'பூக்கள்', en: 'Flowers'),
        imagePath: 'assets/images/story_08/vocab_02.jpg',
        meaning: 'Flower'),
    StoryVocabWord(
        word: LocalizedText('වත්ත', ta: 'தோட்டம்', en: 'Garden'),
        imagePath: 'assets/images/story_07/vocab_03.jpg',
        meaning: 'Garden'),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText('බිනු කොළ දැම්මේ කොහෙටද?',
          ta: 'பினு இலைகளை எங்கே போட்டான்?',
          en: 'Where did Binu put the leaves?'),
      answer: LocalizedText('බිනු කොළ කූඩයට දැම්මා.',
          ta: 'பினு இலைகளை கூடையில் போட்டான்.',
          en: 'Binu put the leaves in the basket.'),
      imagePath: 'assets/images/story_08/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/q_01_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 q1.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_08_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('අම්මා මොකටද වතුර දැම්මේ?',
          ta: 'அம்மா எதற்கு தண்ணீர் ஊற்றினாள்?', en: 'What did Mum water?'),
      answer: LocalizedText('අම්මා මල් පැළයට වතුර දැම්මා.',
          ta: 'அம்மா பூச்செடிக்கு தண்ணீர் ஊற்றினாள்.',
          en: 'Mum watered the flower plant.'),
      imagePath: 'assets/images/story_08/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/q_02_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 q2.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_08_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('වත්ත අන්තිමේ කොහොමද වුණේ?',
          ta: 'தோட்டம் இறுதியில் எப்படி ஆனது?',
          en: 'How did the garden end up?'),
      answer: LocalizedText('වත්ත ලස්සන (පිරිසිදු) වුණා.',
          ta: 'தோட்டம் அழகாக (சுத்தமாக) மாறியது.',
          en: 'The garden became beautiful and clean.'),
      imagePath: 'assets/images/story_08/page_06.jpg',
      audioPath: LocalizedText('assets/audio/story_08/sinhala/q_03_sin.mp3',
          ta: 'assets/audio/story_08/tamil/v__s8 q3.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_08_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText('මම වත්ත පිරිසිදු කරනවා.',
      ta: 'நான் தோட்டத்தை சுத்தம் செய்கிறேன்.', en: 'I clean the garden.'),
  sceneDescriptions: [
    LocalizedText('බිනු වත්තේ වැටුණු කොළ දෙස බලන දර්ශනයක්.',
        ta: 'பினு தோட்டத்தில் விழுந்த இலைகளைப் பார்க்கும் காட்சி.',
        en: 'A scene of Binu looking at the fallen leaves in the garden.'),
    LocalizedText('බිනු සහ අම්මා එකට කොළ එකතු කරන දර්ශනයක්.',
        ta: 'பினுவும் அம்மாவும் சேர்ந்து இலைகளை சேகரிக்கும் காட்சி.',
        en: 'A scene of Binu and Mum collecting leaves together.'),
    LocalizedText('අම්මා මල් පැළයට වතුර දෙන දර්ශනයක්.',
        ta: 'அம்மா பூச்செடிக்கு தண்ணீர் ஊற்றும் காட்சி.',
        en: 'A scene of Mum watering the flower plant.'),
    LocalizedText(
        'පිරිසිදු වූ ලස්සන වත්තේ බිනු සහ අම්මා සතුටින් සිටින දර්ශනයක්.',
        ta: 'சுத்தமான அழகான தோட்டத்தில் பினுவும் அம்மாவும் மகிழ்ச்சியாக இருக்கும் காட்சி.',
        en: 'A scene of Binu and Mum being happy in the clean beautiful garden.'),
  ],
  parentActivity: LocalizedText(
    'කොළ, මල් පැළ සහ කසළ පින්තූර කපාගෙන වර්ග කරමු.\n'
    '"මේක කූඩයට දාන්න ඕනේද, නැත්නම් වතුර දාන්න ඕනේද?" කියා දරුවාගෙන් අහන්න.\n'
    'ඊට පස්සේ දරුවා සමඟ ගෙදර වත්තේ පුංචි පිරිසිදු කිරීමේ වැඩක් කරන්න.',
    ta: 'இலைகள், பூச்செடிகள் மற்றும் குப்பை படங்களை வெட்டி வகைப்படுத்துவோம்.\n'
        '"இதை கூடையில் போட வேண்டுமா, இல்லை தண்ணீர் ஊற்ற வேண்டுமா?" என்று குழந்தையிடம் கேளுங்கள்.\n'
        'அதன் பிறகு குழந்தையுடன் வீட்டு தோட்டத்தில் சிறிய சுத்தம் செய்யுங்கள்.',
    en: 'Cut out pictures of leaves, plants and rubbish and sort them.\n'
        'Ask the child, "Should this go in the basket or should we water it?"\n'
        'Then do a small cleaning activity in the garden with the child.',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_08/tamil/v__s8 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_08/tamil/v__s8 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_08/tamil/v__s8 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_08/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_08/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_08_title.m4a.wav'),
);

// ─── Story 09 ─────────────────────────────────────────────────────────────────
const story09 = StoryModel(
  id: 'story_09',
  title: LocalizedText('අඹ බෙදාගත් නෙතු',
      ta: 'மாம்பழம் பகிர்ந்த நெது', en: 'Nethu who shared the mango'),
  theme: LocalizedText('බෙදාගැනීම සහ වටිනාකම්',
      ta: 'பகிர்வும் மதிப்பீடுகளும்', en: 'Sharing and values'),
  coverImagePath: 'assets/images/story_09/cover.jpg',
  scriptPages: [
    StoryScriptPage(
      text: LocalizedText('නෙතුට අඹ දෙකක් තිබුණා.\nරවිට අඹ තිබුණේ නැහැ.',
          ta: 'நெதுவிடம் இரண்டு மாம்பழங்கள் இருந்தன.\nரவியிடம் மாம்பழம் இல்லை.',
          en: 'Nethu had two mangoes.\nRavi had no mangoes.'),
      imagePath: 'assets/images/story_09/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/pg_01_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 p1.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('නෙතු රවි දිහා බැලුවා.\nරවි ටිකක් නිහඬව හිටියා.',
          ta: 'நெது ரவியைப் பார்த்தாள்.\nரவி கொஞ்சம் அமைதியாக இருந்தான்.',
          en: 'Nethu looked at Ravi.\nRavi was quiet.'),
      imagePath: 'assets/images/story_09/page_02.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/pg_02_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 p2.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('නෙතු කිව්වා, "රවි, මේ අඹ එක ඔයාට."',
          ta: 'நெது சொன்னாள், "ரவி, இந்த மாம்பழம் உனக்கு."',
          en: 'Nethu said, "Ravi, this mango is for you."'),
      imagePath: 'assets/images/story_09/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/pg_03_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 p3.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('රවි සතුටින් කිව්වා, "ස්තුතියි නෙතු."',
          ta: 'ரவி மகிழ்ச்சியுடன் சொன்னான், "நன்றி நெது."',
          en: 'Ravi said happily, "Thank you Nethu."'),
      imagePath: 'assets/images/story_09/page_04.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/pg_04_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 p4.wav'),
    ),
    StoryScriptPage(
      text: LocalizedText('දෙන්නා එකට අඹ කෑවා.\nබෙදාගන්න එක හොඳ දෙයක්.',
          ta: 'இருவரும் சேர்ந்து மாம்பழம் சாப்பிட்டார்கள்.\nபகிர்வது நல்ல விஷயம்.',
          en: 'They ate mangoes together.\nSharing is a good thing.'),
      imagePath: 'assets/images/story_09/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/pg_05_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 p5.wav'),
    ),
  ],
  vocabulary: [
    StoryVocabWord(
        word: LocalizedText('අඹ', ta: 'மாம்பழம்', en: 'Mango'),
        imagePath: 'assets/images/story_09/vocab_02.jpg',
        meaning: 'Mango'),
    StoryVocabWord(
        word: LocalizedText('බෙදාගන්න', ta: 'பகிர்வது', en: 'Share'),
        imagePath: 'assets/images/story_09/vocab_01.jpg',
        meaning: 'Share'),
  ],
  questions: [
    StoryPictureQuestion(
      question: LocalizedText('නෙතුට මුලින් තිබුණේ මොනවාද?',
          ta: 'நெதுவிடம் முதலில் என்ன இருந்தது?',
          en: 'What did Nethu have at first?'),
      answer: LocalizedText('නෙතුට අඹ දෙකක් තිබුණා.',
          ta: 'நெதுவிடம் இரண்டு மாம்பழங்கள் இருந்தன.',
          en: 'Nethu had two mangoes.'),
      imagePath: 'assets/images/story_09/page_01.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/q_01_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 q1.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_09_q_ans_01.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('නෙතු රවිට මොකක්ද දුන්නේ?',
          ta: 'நெது ரவிக்கு என்ன கொடுத்தாள்?', en: 'What did Nethu give Ravi?'),
      answer: LocalizedText('නෙතු රවිට අඹ එකක් දුන්නා.',
          ta: 'நெது ரவிக்கு ஒரு மாம்பழம் கொடுத்தாள்.',
          en: 'Nethu gave Ravi one mango.'),
      imagePath: 'assets/images/story_09/page_03.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/q_02_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 q2.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_09_q_ans_02.m4a.wav'),
    ),
    StoryPictureQuestion(
      question: LocalizedText('අන්තිමට දෙන්නා මොකද කළේ?',
          ta: 'இருவரும் இறுதியில் என்ன செய்தார்கள்?',
          en: 'What did they do at the end?'),
      answer: LocalizedText('දෙන්නා එකට අඹ කෑවා.',
          ta: 'இருவரும் சேர்ந்து மாம்பழம் சாப்பிட்டார்கள்.',
          en: 'They ate mangoes together.'),
      imagePath: 'assets/images/story_09/page_05.jpg',
      audioPath: LocalizedText('assets/audio/story_09/sinhala/q_03_sin.mp3',
          ta: 'assets/audio/story_09/tamil/v__s9 q3.wav'),
      answerAudioPath:
          LocalizedText('assets/audio/stories/story_09_q_ans_03.m4a.wav'),
    ),
  ],
  speakAfterMe: LocalizedText('මම මගේ මිතුරා සමඟ බෙදාගන්නවා.',
      ta: 'நான் என் நண்பனுடன் பகிர்ந்துகொள்வேன்.',
      en: 'I share with my friend.'),
  sceneDescriptions: [
    LocalizedText('නෙතු අඹ දෙකක් අතේ තියාගෙන සිටින දර්ශනයක්.',
        ta: 'நெது இரண்டு மாம்பழங்களை கையில் வைத்திருக்கும் காட்சி.',
        en: 'A scene of Nethu holding two mangoes.'),
    LocalizedText('රවි අඹක් නැතිව නිහඬව සිටින දර්ශනයක්.',
        ta: 'ரவி மாம்பழம் இல்லாமல் அமைதியாக இருக்கும் காட்சி.',
        en: 'A scene of Ravi sitting quietly without a mango.'),
    LocalizedText('නෙතු රවිට අඹක් දෙන දර්ශනයක්.',
        ta: 'நெது ரவிக்கு மாம்பழம் கொடுக்கும் காட்சி.',
        en: 'A scene of Nethu giving a mango to Ravi.'),
    LocalizedText('දෙන්නා එකට අඹ කන සතුටු දර්ශනයක්.',
        ta: 'இருவரும் சேர்ந்து மாம்பழம் சாப்பிடும் மகிழ்ச்சியான காட்சி.',
        en: 'A happy scene of both eating mangoes together.'),
  ],
  parentActivity: LocalizedText(
    'හොඳ ක්‍රියාවක් සහ නරක ක්‍රියාවක් පෙන්වන පින්තූර දෙකක් දරුවාට පෙන්වන්න.\n'
    '"කුමන එකද හොඳ ක්‍රියාව?" කියා දරුවාගෙන් අහන්න.\n'
    'දරුවා මොකක් හරි බෙදාගත් අවස්ථාවක් මතක් කරලා, "ඔයා බෙදාගත්තාම ඔයාටත් යාළුවාටත් සතුටුද?" කියා කතා කරන්න.',
    ta: 'நல்ல செயல் மற்றும் கெட்ட செயலைக் காட்டும் இரண்டு படங்களைக் குழந்தைக்குக் காட்டுங்கள்.\n'
        '"எது நல்ல செயல்?" என்று குழந்தையிடம் கேளுங்கள்.\n'
        'குழந்தை ஏதாவது பகிர்ந்த நிகழ்வை நினைவுபடுத்தி, "நீ பகிர்ந்தபோது உனக்கும் நண்பனுக்கும் மகிழ்ச்சியா?" என்று பேசுங்கள்.',
    en: 'Show the child two pictures showing a good deed and a bad deed.\n'
        'Ask the child, "Which one is the good deed?"\n'
        'Recall a time the child shared something and ask, "Were you and your friend both happy when you shared?"',
  ),
  vocabularyAudioPath:
      LocalizedText('', ta: 'assets/audio/story_09/tamil/v__s9 vocab.wav'),
  speakAfterMeAudioPath: LocalizedText('',
      ta: 'assets/audio/story_09/tamil/v__s9 speak_after_me.wav'),
  parentActivityAudioPath:
      LocalizedText('', ta: 'assets/audio/story_09/tamil/v__s9 parent.wav'),
  vocabularyVideoPath: 'assets/videos/story_09/vocabulary.mp4',
  speakAfterMeVideoPath: 'assets/videos/story_09/speak_after_me.mp4',
  titleAudioPath: LocalizedText('assets/audio/stories/story_09_title.m4a.wav'),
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
