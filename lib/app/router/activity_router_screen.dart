import 'package:flutter/material.dart';

import '../../shared/models/activity_runtime_type.dart';
import '../../features/activity_player/flutter_activity_screen.dart';
import '../../features/activity_player/audio_story_activity_screen.dart';
import '../../features/activity_player/drawing_task_screen.dart';
import '../../features/activity_player/parent_task_screen.dart';
import '../../features/activity_player/teacher_observation_screen.dart';
import '../../features/activity_player/unsupported_activity_screen.dart';
import '../../features/healthy_me/healthy_me_quest_map_screen.dart';

class ActivityRouterScreen extends StatelessWidget {
  const ActivityRouterScreen({
    required this.activityRuntimeType,
    super.key,
  });

  final ActivityRuntimeType activityRuntimeType;

  @override
  Widget build(BuildContext context) {
    switch (activityRuntimeType) {
      case ActivityRuntimeType.flutterNative:
        return const FlutterActivityScreen();
      case ActivityRuntimeType.audioStory:
        return const AudioStoryActivityScreen();
      case ActivityRuntimeType.drawingTask:
        return const DrawingTaskScreen();
      case ActivityRuntimeType.parentTask:
        return const ParentTaskScreen();
      case ActivityRuntimeType.teacherObservation:
        return const TeacherObservationScreen();
      case ActivityRuntimeType.healthyMeQuest:
        return const HealthyMeQuestMapScreen();
      case ActivityRuntimeType.video:
        return const UnsupportedActivityScreen(
          title: 'Video activity',
          message: 'Video activity support is planned but not yet available.',
        );
      case ActivityRuntimeType.unityModule:
        return const UnsupportedActivityScreen(
          title: 'Future activity type',
          message: 'This activity type will be supported in a future version.',
        );
    }
  }
}
