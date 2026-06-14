enum ThemeGameType {
  sequence,
  sorting,
  scenario,
  storybook,
  custom,
}

class ThemeActivity {
  final String id;
  final String title;
  final String description;
  final ThemeGameType gameType;
  final String voicePrompt;
  final Map<String, dynamic> gameData; // Specific data for each game type
  bool isCompleted;

  ThemeActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.gameType,
    required this.voicePrompt,
    required this.gameData,
    this.isCompleted = false,
  });
}
