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
  bool isCompleted;
}
