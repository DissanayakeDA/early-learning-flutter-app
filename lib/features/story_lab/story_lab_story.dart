class StoryLabStory {
  const StoryLabStory({
    required this.title,
    required this.theme,
    required this.scenes,
    required this.vocabulary,
    required this.questions,
    required this.speakingPrompts,
    required this.retellCards,
    required this.parentActivity,
    required this.teacherRubric,
  });

  final String title;
  final String theme;
  final List<StoryScene> scenes;
  final List<VocabularyItem> vocabulary;
  final List<StoryQuestion> questions;
  final List<SpeakingPrompt> speakingPrompts;
  final List<String> retellCards;
  final String parentActivity;
  final List<String> teacherRubric;
}

class StoryScene {
  const StoryScene({
    required this.title,
    required this.text,
    required this.visual,
  });

  final String title;
  final String text;
  final String visual;
}

class VocabularyItem {
  const VocabularyItem({
    required this.word,
    required this.meaning,
    required this.visual,
  });

  final String word;
  final String meaning;
  final String visual;
}

class StoryQuestion {
  const StoryQuestion({
    required this.prompt,
    required this.options,
    required this.correctOption,
  });

  final String prompt;
  final List<String> options;
  final String correctOption;
}

class SpeakingPrompt {
  const SpeakingPrompt({
    required this.label,
    required this.prompt,
  });

  final String label;
  final String prompt;
}

const sampleStoryLabStory = StoryLabStory(
  title: 'අත් සෝදන්න අමතක වූ බිනු',
  theme: 'සෞඛ්‍යය සහ පිරිසිදුකම',
  scenes: [
    StoryScene(
      title: 'සෙල්ලම් වෙලාව',
      text: 'බිනු මිතුරන් සමග සෙල්ලම් කළා. පසුව බිනුට බඩගිනි වුණා.',
      visual: 'play',
    ),
    StoryScene(
      title: 'කෑමට පෙර',
      text: 'කෑමට පෙර අත් සෝදන්න බිනුට අමතක වුණා.',
      visual: 'meal',
    ),
    StoryScene(
      title: 'පිරිසිදු අත්',
      text: 'අම්මා බිනුට මතක් කළා. බිනු සබන් සහ ජලයෙන් අත් සෝදා ගත්තා.',
      visual: 'wash',
    ),
  ],
  vocabulary: [
    VocabularyItem(word: 'අත්', meaning: 'Hands', visual: 'hands'),
    VocabularyItem(word: 'සබන්', meaning: 'Soap', visual: 'soap'),
  ],
  questions: [
    StoryQuestion(
      prompt: 'බිනු කෑමට පෙර මොකක් අමතක කළාද?',
      options: ['අත් සෝදන්න', 'පොත කියවන්න', 'තොප්පිය දාන්න'],
      correctOption: 'අත් සෝදන්න',
    ),
    StoryQuestion(
      prompt: 'අපි අත් සෝදන්නේ ඇයි?',
      options: ['පිරිසිදු වෙන්න', 'නිදාගන්න', 'දුවන්න'],
      correctOption: 'පිරිසිදු වෙන්න',
    ),
  ],
  speakingPrompts: [
    SpeakingPrompt(label: 'වචනය කියමු', prompt: 'පිරිසිදු'),
    SpeakingPrompt(label: 'වාක්‍යය කියමු', prompt: 'මම කෑමට පෙර අත් සෝදනවා.'),
    SpeakingPrompt(label: 'කතාව කියමු', prompt: 'බිනුගේ කතාව ඔයා කියන්න.'),
  ],
  retellCards: [
    'සෙල්ලම් කළා',
    'අත් සෝදන්න අමතක වුණා',
    'සබන් සහ ජලයෙන් අත් සෝදා ගත්තා',
  ],
  parentActivity:
      'රාත්‍රී කෑමට පෙර දරුවාගෙන් අත් සෝදන පියවර තුනක් සිංහලෙන් කියවන්න ඉල්ලන්න.',
  teacherRubric: [
    'චරිතය හඳුනාගැනීම',
    'සිදුවීම් අනුපිළිවෙල',
    'කතාවේ වචන භාවිතය',
    'කෙටි වාක්‍ය භාවිතය',
    'කතා කිරීමට ඇති විශ්වාසය',
  ],
);
