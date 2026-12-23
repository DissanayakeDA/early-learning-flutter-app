import 'package:isar_community/isar.dart';

part 'theme_model.g.dart';

@collection
class ThemeModel {
  ThemeModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String themeId;

  late String titleKey;
  late String ageBand;
  
  late List<String> languages;
  late List<String> learningAreas;
  
  // Storing mission IDs that belong to this theme
  late List<String> missions;

  bool offlineEnabled = false;
  
  String? parentActivityId;

  // Additional fields for UI
  String? iconPath;
  String? backgroundPath;

  // JSON serialization (manual or use json_serializable later)
  factory ThemeModel.fromJson(Map<String, dynamic> json) {
    return ThemeModel()
      ..themeId = json['theme_id'] as String
      ..titleKey = json['title_key'] as String
      ..ageBand = json['age_band'] as String
      ..languages = (json['languages'] as List).cast<String>()
      ..learningAreas = (json['learning_areas'] as List).cast<String>()
      ..missions = (json['missions'] as List).cast<String>()
      ..offlineEnabled = json['offline_enabled'] as bool? ?? false
      ..parentActivityId = json['parent_activity_id'] as String?
      ..iconPath = json['icon_path'] as String?
      ..backgroundPath = json['background_path'] as String?;
  }

  Map<String, dynamic> toJson() => {
        'theme_id': themeId,
        'title_key': titleKey,
        'age_band': ageBand,
        'languages': languages,
        'learning_areas': learningAreas,
        'missions': missions,
        'offline_enabled': offlineEnabled,
        'parent_activity_id': parentActivityId,
        'icon_path': iconPath,
        'background_path': backgroundPath,
      };
}
