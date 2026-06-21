import '../../../core/localization/localized_text.dart';

enum ExplorerActivityType {
  predictionExperiment,
  sorting,
  observationJournal,
  communityMatch,
  steamChallenge,
  ecoMission,
  animalExploration,
}

class ExplorerActivity {
  ExplorerActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.prompt,
    required this.learningArea,
    required this.subArea,
    required this.evidenceTypes,
    required this.requiresAdult,
    required this.data,
    this.videoPaths = const [],
    this.voiceOverPaths = const {},
    this.siIntroAudio = const [],
    this.isCompleted = false,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final ExplorerActivityType type;
  final LocalizedText prompt;
  final String learningArea;
  final String subArea;
  final List<String> evidenceTypes;
  final bool requiresAdult;
  final Map<String, dynamic> data;

  /// Ordered sequence of intro/teaching videos played before the activity
  /// (e.g. intro -> teaching -> demo -> questioning). Empty if none.
  final List<String> videoPaths;

  /// Language-keyed voice-over audio paths that play in sync with [videoPaths].
  /// Key = language code ('ta', 'en'), value = list of audio file paths
  /// (same length and order as [videoPaths]).
  final Map<String, List<String>> voiceOverPaths;

  /// Sinhala audio sequence played when the main activity screen opens.
  /// Typically [title, prompt] or [title] for animal exploration.
  final List<String> siIntroAudio;
  bool isCompleted;
}
