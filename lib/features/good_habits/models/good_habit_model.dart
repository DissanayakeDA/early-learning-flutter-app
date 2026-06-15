import 'package:flutter/material.dart';

/// A single "good habit" lesson: a short video plus a quick picture/word
/// question that checks if the child understood the habit.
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

  /// Short Sinhala title shown on the card and player screen.
  final String title;

  /// A single emoji used as the cute card icon (no extra image assets needed).
  final String emoji;

  /// Card gradient colors (light → dark) for a playful, varied grid.
  final List<Color> colors;

  /// Path to the habit video under `assets/videos/good_habits/`.
  final String videoPath;

  /// A one or two sentence story used as the intro/caption.
  final String storyIdea;

  /// The follow-up question shown after the video.
  final String question;

  /// Answer choices; [correctIndex] points at the correct one.
  final List<String> options;

  /// Index into [options] that is the correct answer.
  final int correctIndex;
}
