import 'package:flutter/material.dart';
import 'enums.dart';

/// One of the ten MVP modules (spec section 14).
class StudioModule {
  final String id;
  final String titleSi;
  final String heroAsset; // full illustrated card image
  final Color tint;
  final IconData icon;
  final List<Activity> activities;

  const StudioModule({
    required this.id,
    required this.titleSi,
    required this.heroAsset,
    required this.tint,
    required this.icon,
    required this.activities,
  });
}

/// Which interactive engine an activity uses.
enum ActivityKind {
  bubblePop, // Finger Gym
  lineTrace, // Line Land
  shapeTrace, // Shape Garden
  sandTray, // Digital Sand
  colouring, // Colour & Control
  patternPath, // Pattern Path
  pegBoard, // Peg Board
  puzzle, // Puzzle Corner
  cutting, // Cutting readiness
  freeDraw, // My Drawing Book
  letterPractice, // Connected Sinhala letter practice
}

/// A single micro-activity (maps to FineMotorActivity / ActivityLevel in the spec).
class Activity {
  final String id; // e.g. FM_TRACE_CURVE_001
  final String titleSi;
  final String promptSi; // spoken instruction
  final ActivityKind kind;
  final FineMotorSkill primarySkill;
  final AgeBand ageBand;
  final int difficulty; // 1..5 progressive difficulty
  final String homeTaskSi; // real-world extension (spec section 8)
  final Map<String, dynamic> config; // engine-specific parameters

  const Activity({
    required this.id,
    required this.titleSi,
    required this.promptSi,
    required this.kind,
    required this.primarySkill,
    required this.ageBand,
    required this.difficulty,
    required this.homeTaskSi,
    this.config = const {},
  });
}

/// Persisted evidence of a completed attempt (PortfolioItem + TraceAttempt).
class PortfolioItem {
  final String activityId;
  final String titleSi;
  final DateTime when;
  final int stars; // 1..3 positive reinforcement
  final double? accuracy; // 0..1 for trace/colour activities
  final FineMotorSkill skill;
  final ProgressLevel level;

  PortfolioItem({
    required this.activityId,
    required this.titleSi,
    required this.when,
    required this.stars,
    required this.skill,
    required this.level,
    this.accuracy,
  });

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'titleSi': titleSi,
        'when': when.toIso8601String(),
        'stars': stars,
        'accuracy': accuracy,
        'skill': skill.index,
        'level': level.index,
      };

  factory PortfolioItem.fromJson(Map<String, dynamic> j) => PortfolioItem(
        activityId: j['activityId'] as String,
        titleSi: j['titleSi'] as String,
        when: DateTime.parse(j['when'] as String),
        stars: j['stars'] as int,
        accuracy: (j['accuracy'] as num?)?.toDouble(),
        skill: FineMotorSkill.values[j['skill'] as int],
        level: ProgressLevel.values[j['level'] as int],
      );
}
