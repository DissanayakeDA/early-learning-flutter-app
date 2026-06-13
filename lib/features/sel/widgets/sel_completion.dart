import 'package:flutter/material.dart';

import '../../auth/data/services/auth_service.dart';
import '../data/services/sel_service.dart';
import 'sel_reward_popup.dart';

/// Awards heart points for [activityId] and shows a compact success popup
/// before invoking [onBackToHome] (returns to the SEL home screen).
Future<void> awardSelHeartPoints(
  BuildContext context, {
  required String activityId,
  required VoidCallback onBackToHome,
}) async {
  final authService = AuthService();
  final selService = SelService();

  var isFirstCompletion = false;
  final childId = await authService.activeChildId();
  if (childId != null) {
    try {
      isFirstCompletion =
          await selService.completeActivity(childId, activityId);
    } catch (_) {
      // Ignore — points sync failure shouldn't block the celebration.
    }
  }

  if (!context.mounted) {
    onBackToHome();
    return;
  }

  await SelRewardPopup.show(
    context,
    showPoints: isFirstCompletion,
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
