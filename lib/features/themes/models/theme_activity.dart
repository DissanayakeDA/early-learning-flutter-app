import 'package:early_learning_flutter_app/core/localization/language_controller.dart';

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

  ThemeActivity copyWithLocalizedStrings(AppLanguage lang) {
    if (lang == AppLanguage.tamil && gameData['tamil'] != null) {
      final tamil = gameData['tamil'] as Map<String, dynamic>;
      return ThemeActivity(
        id: id,
        title: tamil['title'] as String? ?? title,
        description: tamil['description'] as String? ?? description,
        gameType: gameType,
        voicePrompt: tamil['voicePrompt'] as String? ?? voicePrompt,
        gameData: gameData,
        isCompleted: isCompleted,
      );
    } else if (lang == AppLanguage.english && gameData['english'] != null) {
      final english = gameData['english'] as Map<String, dynamic>;
      return ThemeActivity(
        id: id,
        title: english['title'] as String? ?? title,
        description: english['description'] as String? ?? description,
        gameType: gameType,
        voicePrompt: english['voicePrompt'] as String? ?? voicePrompt,
        gameData: gameData,
        isCompleted: isCompleted,
      );
    }
    return this;
  }

  /// Which pre-game demo choreography to auto-play before this activity
  /// becomes interactive, e.g. 'dragToTarget'. Null means no demo is shown
  /// and the activity behaves exactly as before.
  String? get demoArchetype => gameData['demoArchetype'] as String?;
}
