import 'package:flutter/material.dart';

import '../../auth/data/services/auth_service.dart';
import '../../numeracy/widgets/math_dub.dart';
import '../data/services/sel_service.dart';
import 'sel_reward_popup.dart';

/// Awards heart points for [activityId] and shows a compact success popup
/// before invoking [onBackToHome] (returns to the SEL home screen).
///
/// The popup opens immediately (optimistically assuming a first-time
/// completion) while the backend sync runs in the background, so tapping
/// "next" never has to wait on a network round-trip.
Future<void> awardSelHeartPoints(
  BuildContext context, {
  required String activityId,
  required VoidCallback onBackToHome,
  int? durationSeconds,
}) async {
  final authService = AuthService();
  final selService = SelService();

  final completionFuture = () async {
    final childId = await authService.activeChildId();
    if (childId == null) return true;
    try {
      return await selService.completeActivity(
        childId,
        activityId,
        durationSeconds: durationSeconds,
      );
    } catch (_) {
      // Ignore — points sync failure shouldn't affect the celebration.
      return true;
    }
  }();

  if (!context.mounted) return;

  MathDub.activityComplete();

  await SelRewardPopup.show(
    context,
    showPoints: true,
    showPointsFuture: completionFuture,
    onBackToHome: () {
      Navigator.of(context).pop();
      onBackToHome();
    },
  );
}

/// Pops every route pushed on top of the SEL home screen (`/feelings-home`),
/// returning the user to the activity cards.
void backToFeelingsHome(BuildContext context) {
  Navigator.of(context)
      .popUntil((route) => route.settings.name == '/feelings-home');
}

/// Pops every route pushed on top of the kind words hub (`/kind-words-home`),
/// returning the user to the "ahala ඉමු" / "ස්තූතියි කියමු" cards.
void backToKindWordsHome(BuildContext context) {
  Navigator.of(context)
      .popUntil((route) => route.settings.name == '/kind-words-home');
}
