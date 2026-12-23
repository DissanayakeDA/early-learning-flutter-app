import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:early_learning_flutter_app/core/models/theme_model.dart';
import 'package:early_learning_flutter_app/core/models/mission_model.dart';
import 'package:early_learning_flutter_app/core/models/mission_record.dart';
import 'package:early_learning_flutter_app/core/models/child_progress.dart';

class StorageService {
  late Isar _isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        ThemeModelSchema,
        MissionModelSchema,
        MissionRecordSchema,
        ChildProgressSchema,
      ],
      directory: dir.path,
    );
  }

  Isar get isar => _isar;

  // Theme methods
  Future<void> saveThemes(List<ThemeModel> themes) async {
    await _isar.writeTxn(() async {
      await _isar.themeModels.putAll(themes);
    });
  }

  Future<List<ThemeModel>> getThemes() async {
    return await _isar.themeModels.where().findAll();
  }

  // Mission methods
  Future<void> saveMissions(List<MissionModel> missions) async {
    await _isar.writeTxn(() async {
      await _isar.missionModels.putAll(missions);
    });
  }

  Future<List<MissionModel>> getMissionsForTheme(String themeId) async {
    return await _isar.missionModels.filter().themeIdEqualTo(themeId).findAll();
  }

  // Record methods
  Future<void> saveMissionRecord(MissionRecord record) async {
    await _isar.writeTxn(() async {
      await _isar.missionRecords.put(record);
    });
  }

  Future<List<MissionRecord>> getUnsyncedRecords() async {
    return await _isar.missionRecords.filter().isSyncedEqualTo(false).findAll();
  }

  // Progress methods
  Future<void> saveChildProgress(ChildProgress progress) async {
    await _isar.writeTxn(() async {
      await _isar.childProgress.put(progress);
    });
  }

  Future<ChildProgress?> getChildProgress(String childId) async {
    return await _isar.childProgress.filter().childIdEqualTo(childId).findFirst();
  }
}
