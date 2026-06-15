class StoryModel {
  const StoryModel({
    required this.id,
    required this.title,
    required this.theme,
    this.coverImagePath,
    required this.scriptPages,
    required this.vocabulary,
    required this.questions,
    required this.speakAfterMe,
    required this.sceneDescriptions,
    required this.parentActivity,
    this.vocabularyVideoPath,
    this.speakAfterMeVideoPath,
  });

  final String id;
  final String title;
  final String theme;
  final String? coverImagePath;
  final List<StoryScriptPage> scriptPages;
  final List<StoryVocabWord> vocabulary;
  final List<StoryPictureQuestion> questions;
  final String speakAfterMe;
  final List<String> sceneDescriptions;
  final String parentActivity;

  /// Video shown right after the vocabulary title page.
  final String? vocabularyVideoPath;

  /// Video shown right after the "speak after me" page.
  final String? speakAfterMeVideoPath;
}

class StoryScriptPage {
  const StoryScriptPage({
    required this.text,
    this.imagePath,
    this.audioPath,
  });

  final String text;
  final String? imagePath;
  final String? audioPath;
}

class StoryVocabWord {
  const StoryVocabWord({
    required this.word,
    this.imagePath,
    this.meaning,
  });

  final String word;
  final String? imagePath;
  final String? meaning;
}

class StoryPictureQuestion {
  const StoryPictureQuestion({
    required this.question,
    this.imagePath,
    this.audioPath,
  });

  final String question;
  final String? imagePath;
  final String? audioPath;
}
