import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/activities/activity_pages.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

// class ActivityRouter extends StatelessWidget {
//   const ActivityRouter({super.key, required this.module, required this.activity, required this.level});
//   final LearningModule module;
//   final LearningActivity activity;
//   final AgeLevel level;

//   @override
//   Widget build(BuildContext context) {
//     return switch (activity.kind) {
//       ActivityKind.listen => SoundChoiceActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.soundPicture => SoundPictureDragActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.rhythm => RhythmActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.sameDifferent => SameDifferentActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.pictureStory => StoryBuilderActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.bookExplore => BookExploreActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.visualDiscrimination => VisualDiscriminationActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.letterSearch => LetterSearchActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.myName => MyNameActivityPage(module: module, activity: activity, level: level),
//       ActivityKind.wordPicture => WordPictureActivityPage(module: module, activity: activity, level: level),
//     };
//   }
// }



class ActivityRouter extends StatelessWidget {
  const ActivityRouter({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  Widget build(BuildContext context) {
    return switch (activity.kind) {
      ActivityKind.listen => SoundChoiceActivityPage(module: module, activity: activity, level: level),
      ActivityKind.soundPicture => SoundPictureDragActivityPage(module: module, activity: activity, level: level),
      ActivityKind.rhythm => RhythmActivityPage(module: module, activity: activity, level: level),
      ActivityKind.sameDifferent => SameDifferentActivityPage(module: module, activity: activity, level: level),
      ActivityKind.pictureStory => StoryBuilderActivityPage(module: module, activity: activity, level: level),
      ActivityKind.bookExplore => BookExploreActivityPage(module: module, activity: activity, level: level),
      ActivityKind.visualDiscrimination => VisualDiscriminationActivityPage(module: module, activity: activity, level: level),
      ActivityKind.letterSearch => LetterSearchActivityPage(module: module, activity: activity, level: level),
      ActivityKind.myName => MyNameActivityPage(module: module, activity: activity, level: level),
      ActivityKind.wordPicture => WordPictureActivityPage(module: module, activity: activity, level: level),
    };
  }

}
