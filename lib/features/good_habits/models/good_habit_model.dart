import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';

/// A single "good habit" lesson: a short video plus a quick picture/word
/// question that checks if the child understood the habit.
///
/// All child-facing copy is [LocalizedText] (Sinhala-first, with Tamil/English
/// filled in as translations land). Resolve it at render time with
/// `field.of(context)` so it follows the app's active language.
class GoodHabitModel {
  const GoodHabitModel({
    required this.id,
    required this.title,
    required this.emoji,
    required this.colors,
    required this.videoPath,
    required this.storyIdea,
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  /// Stable identifier, also used as the asset file name (without extension).
  final String id;

  /// Short title shown on the card and player screen.
  final LocalizedText title;

  /// A single emoji used as the cute card icon (no extra image assets needed).
  final String emoji;

  /// Card gradient colors (light → dark) for a playful, varied grid.
  final List<Color> colors;

  /// Path to the habit video under `assets/videos/good_habits/`.
  final String videoPath;

  /// A one or two sentence story used as the intro/caption.
  final LocalizedText storyIdea;

  /// The follow-up question shown after the video.
  final LocalizedText question;

  /// Answer choices; [correctIndex] points at the correct one.
  final List<LocalizedText> options;

  /// Index into [options] that is the correct answer.
  final int correctIndex;
}
