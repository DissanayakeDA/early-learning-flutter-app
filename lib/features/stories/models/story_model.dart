import '../../../core/localization/localized_text.dart';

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
    this.vocabularyAudioPath,
    this.speakAfterMeAudioPath,
    this.parentActivityAudioPath,
    this.vocabularyVideoPath,
    this.speakAfterMeVideoPath,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText theme;
  final String? coverImagePath;
  final List<StoryScriptPage> scriptPages;
  final List<StoryVocabWord> vocabulary;
  final List<StoryPictureQuestion> questions;
  final LocalizedText speakAfterMe;
  final List<LocalizedText> sceneDescriptions;
  final LocalizedText parentActivity;
  final LocalizedText? vocabularyAudioPath;
  final LocalizedText? speakAfterMeAudioPath;
  final LocalizedText? parentActivityAudioPath;
  final String? vocabularyVideoPath;
  final String? speakAfterMeVideoPath;
}

class StoryScriptPage {
  const StoryScriptPage({
    required this.text,
    this.imagePath,
    this.audioPath,
  });

  final LocalizedText text;
  final String? imagePath;
  final LocalizedText? audioPath;
}

class StoryVocabWord {
  const StoryVocabWord({
    required this.word,
    this.imagePath,
    this.meaning,
  });

  final LocalizedText word;
  final String? imagePath;
  final String? meaning;
}

class StoryPictureQuestion {
  const StoryPictureQuestion({
    required this.question,
    this.answer,
    this.imagePath,
    this.audioPath,
  });

  final LocalizedText question;
  final LocalizedText? answer;
  final String? imagePath;
  final LocalizedText? audioPath;
}
