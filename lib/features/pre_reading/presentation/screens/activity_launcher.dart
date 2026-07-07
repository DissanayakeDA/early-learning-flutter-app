import 'package:sinhala_pre_reading_app/presentation/screens/activity_router.dart';
import 'package:sinhala_pre_reading_app/domain/entities/app_models.dart';

class ActivityLauncher extends ActivityRouter {
  const ActivityLauncher({super.key, required LearningModule module, required LearningActivity activity, required AgeLevel level}) : super(module: module, activity: activity, level: level);
}
