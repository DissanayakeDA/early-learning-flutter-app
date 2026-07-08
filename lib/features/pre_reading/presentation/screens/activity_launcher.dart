import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/activity_router.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

class ActivityLauncher extends ActivityRouter {
  const ActivityLauncher({super.key, required LearningModule module, required LearningActivity activity, required AgeLevel level}) : super(module: module, activity: activity, level: level);
}
