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
    this.taIntroAudio = const [],
    this.iconAsset,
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

  final List<String> videoPaths;

  final Map<String, List<String>> voiceOverPaths;

  final List<String> siIntroAudio;
  final List<String> taIntroAudio;
  final String? iconAsset;
  bool isCompleted;
}
