import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/module_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

class ModuleMenuScreen extends ModuleScreen {
  const ModuleMenuScreen({super.key, required LearningModule module, required AgeLevel level}) : super(module: module, level: level);
}
