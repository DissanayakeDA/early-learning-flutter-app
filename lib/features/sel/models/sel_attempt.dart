import 'package:flutter/foundation.dart';

class SelAttempt {
  SelAttempt({
    required this.activityId,
    required this.ageBand,
    required this.concepts,
  });

  final String activityId;
  final String ageBand;
  final List<String> concepts;

  String? selectedEmotion;
  String? selectedChoice;
  int emotionAttempts = 0;
  int choiceAttempts = 0;
  bool completed = false;
  String? status;
  DateTime? completedAt;

  void recordEmotionAttempt(String emotion, bool isCorrect) {
    if (!isCorrect) emotionAttempts++;
    selectedEmotion = emotion;
  }

  void recordChoiceAttempt(String choice, bool isCorrect) {
    if (!isCorrect) choiceAttempts++;
    selectedChoice = choice;
  }

  void recordCompletion() {
    completed = true;
    completedAt = DateTime.now();
    
    final totalMistakes = emotionAttempts + choiceAttempts;
    if (totalMistakes == 0) {
      status = 'Achieved';
    } else if (totalMistakes <= 2) {
      status = 'Developing';
    } else {
      status = 'Emerging';
    }
    
    // In a real app, this would be saved to local DB or backend
    debugPrint('Saved SEL Attempt: $activityId ($status)');
  }
}
