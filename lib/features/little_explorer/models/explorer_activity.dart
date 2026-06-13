enum ExplorerActivityType {
  predictionExperiment,
  sorting,
  observationJournal,
  communityMatch,
  steamChallenge,
  ecoMission,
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
    this.videoPath,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final ExplorerActivityType type;
  final String prompt;
  final String learningArea;
  final String subArea;
  final List<String> evidenceTypes;
  final bool requiresAdult;
  final Map<String, dynamic> data;
  final String? videoPath;
  bool isCompleted;
}
