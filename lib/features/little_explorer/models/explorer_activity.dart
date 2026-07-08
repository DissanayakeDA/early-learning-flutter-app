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
    this.tileLabel,
    this.isCompleted = false,
  });

  final String id;
  final LocalizedText title;

  /// Short 1-2 word caption shown on the zone's activity tile — the full
  /// [title] is often a whole question/sentence, too much for a small child
  /// to read at a glance. Falls back to [title] when an activity hasn't
  /// been given a short one yet.
  final LocalizedText? tileLabel;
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