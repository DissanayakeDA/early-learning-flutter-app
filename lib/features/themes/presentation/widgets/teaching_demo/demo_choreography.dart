import 'package:flutter/widgets.dart';
import '../../../models/theme_activity.dart';
import 'drag_to_target_demo.dart';
import 'tap_find_demo.dart';

/// A small, reusable auto-play "how to play" demo for one interaction
/// archetype (e.g. drag-to-target, tap-sequence, flip-pair). Concrete
/// choreographies are generic: they teach the gesture, not the exact art
/// of any one of the ~40 bespoke game widgets.
abstract class DemoChoreography {
  const DemoChoreography();

  Widget build(BuildContext context, ThemeActivity activity, VoidCallback onDone);

  /// Looks up which choreography (if any) applies to [activity], keyed by
  /// its `gameData['demoArchetype']` tag. Returns null when the activity
  /// hasn't been migrated yet, so callers can fall back to skipping the
  /// demo entirely.
  static DemoChoreography? resolve(ThemeActivity activity) {
    switch (activity.demoArchetype) {
      case 'dragToTarget':
        return const DragToTargetDemo();
      case 'tapFind':
        return const TapFindDemo();
      default:
        return null;
    }
  }
}
