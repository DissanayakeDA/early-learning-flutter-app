import 'package:flutter/material.dart';
import '../../../../core/services/learning_progress_service.dart';
import '../../core/audio/audio_service.dart';
import '../../core/audio/sfx_player.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/models.dart';
import '../widgets/celebration_overlay.dart';
import 'activities/bubble_pop_screen.dart';
import 'activities/colouring_screen.dart';
import 'activities/drawing_book_screen.dart';
import 'activities/pattern_path_screen.dart';
import 'activities/peg_board_screen.dart';
import 'activities/puzzle_screen.dart';
import 'activities/sand_tray_screen.dart';
import 'activities/trace_activity_screen.dart';
import '../../features/letter_practice/presentation/screens/letter_practice_screen.dart';

/// Builds the correct engine screen for an [Activity]. Adding a new activity to
/// the catalog automatically routes here — no extra wiring needed.
Widget buildActivityScreen(
  Activity activity, {
  Activity? next,
  bool autoPlayIntro = true,
}) {
  switch (activity.kind) {
    case ActivityKind.bubblePop:
      return BubblePopScreen(
        activity: activity,
        next: next,
        autoPlayIntro: autoPlayIntro,
      );
    case ActivityKind.lineTrace:
    case ActivityKind.shapeTrace:
    case ActivityKind.cutting:
      return TraceActivityScreen(activity: activity, next: next);
    case ActivityKind.sandTray:
      return SandTrayScreen(
        activity: activity,
        next: next,
        autoPlayIntro: autoPlayIntro,
      );
    case ActivityKind.colouring:
      return ColouringScreen(activity: activity, next: next);
    case ActivityKind.patternPath:
      return PatternPathScreen(
        activity: activity,
        next: next,
        autoPlayIntro: autoPlayIntro,
      );
    case ActivityKind.pegBoard:
      return PegBoardScreen(activity: activity, next: next);
    case ActivityKind.puzzle:
      return PuzzleScreen(activity: activity, next: next);
    case ActivityKind.freeDraw:
      return DrawingBookScreen(activity: activity, next: next);
    case ActivityKind.letterPractice:
      return const LetterPracticeScreen();
  }
}

void openActivity(BuildContext context, Activity activity, {Activity? next}) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => buildActivityScreen(activity, next: next)),
  );
}

/// Shared end-of-activity flow: record evidence, then celebrate and offer
/// "next" (the following activity) or "home" (back to the module menu).
mixin ActivityCompletion<T extends StatefulWidget> on State<T> {
  Activity get activity;
  Activity? get next;

  Future<void> finishActivity({required int stars, double? accuracy}) async {
    await ProgressRepository.instance.recordCompletion(
      activityId: activity.id,
      titleSi: activity.titleSi,
      skill: activity.primarySkill,
      stars: stars,
      accuracy: accuracy,
    );

    // Sync to the teacher dashboard under the Physical / Fine-Motor domain.
    // Every fine-motor engine screen finishes through this mixin, so this one
    // call covers all studio activities. (The embedded letter-practice screen
    // has its own flow and never calls finishActivity, so it stays unmapped.)
    recordLearningCompletion(
      source: 'fine_motor',
      gameActivityId: activity.id,
      domainId: LearningDomains.physicalFineMotor,
      title: activity.titleSi,
      score: stars,
    );

    if (!mounted) return;

    SfxPlayer.playOnce('audio/success-sound-effect.mp3');

    await showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      pageBuilder: (_, __, ___) => CelebrationOverlay(
        stars: stars,
        hasNext: next != null,
        onHome: () {
          Navigator.of(context).pop(); // close overlay
          Navigator.of(context).pop(); // back to menu
        },
        onNext: () {
          Navigator.of(context).pop(); // close overlay
          final n = next;
          if (n != null) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => buildActivityScreen(n, autoPlayIntro: false),
              ),
            );
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void praise() => AudioService.instance.say('හරි!');
}
