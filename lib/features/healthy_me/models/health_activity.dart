enum HealthGameType {
  sequence,
  sorting,
  scenario,
  storybook,
}

class HealthActivity {
  final String id;
  final String title;
  final String description;
  final HealthGameType gameType;
  final String voicePrompt;
  final Map<String, dynamic> gameData; // Specific data for each game type
  bool isCompleted;

  HealthActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.gameType,
    required this.voicePrompt,
    required this.gameData,
    this.isCompleted = false,
  });
}
