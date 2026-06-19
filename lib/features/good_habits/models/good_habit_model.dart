import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';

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

  final String id;
  final LocalizedText title;
  final String emoji;
  final List<Color> colors;
  final LocalizedText videoPath;
  final LocalizedText storyIdea;
  final LocalizedText question;
  final List<LocalizedText> options;
  final int correctIndex;
}
