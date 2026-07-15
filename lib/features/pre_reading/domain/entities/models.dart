import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/enums.dart';

// class LearningModule {
//   const LearningModule({
//     required this.id,
//     required this.number,
//     required this.titleSi,
//     required this.developerMeaning,
//     required this.purposeSi,
//     required this.backgroundAsset,
//     required this.heroAsset,
//     required this.icon,
//     required this.color,
//     required this.skills,
//     required this.voicePrompts,
//     required this.activities,
//     required this.parentHomeTaskSi,
//   });

//   final String id;
//   final int number;
//   final String titleSi;
//   final String developerMeaning;
//   final String purposeSi;
//   final String backgroundAsset;
//   final String heroAsset;
//   final IconData icon;
//   final Color color;
//   final List<String> skills;
//   final List<String> voicePrompts;
//   final List<LearningActivity> activities;
//   final String parentHomeTaskSi;
// }

// class LearningActivity {
//   const LearningActivity({
//     required this.id,
//     required this.moduleId,
//     required this.titleSi,
//     required this.descriptionSi,
//     required this.kind,
//     required this.levels,
//     required this.skillArea,
//   });

//   final String id;
//   final String moduleId;
//   final String titleSi;
//   final String descriptionSi;
//   final ActivityKind kind;
//   final Set<AgeLevel> levels;
//   final String skillArea;

//   bool supports(AgeLevel level) => levels.contains(level);
// }

// class SoundItem {
//   const SoundItem({
//     required this.id,
//     required this.labelSi,
//     required this.imageAsset,
//     required this.audioAsset,
//     required this.category,
//   });

//   final String id;
//   final String labelSi;
//   final String imageAsset;
//   final String audioAsset;
//   final String category;
// }

// class PictureItem {
//   const PictureItem({
//     required this.id,
//     required this.labelSi,
//     required this.imageAsset,
//     required this.category,
//   });

//   final String id;
//   final String labelSi;
//   final String imageAsset;
//   final String category;
// }

// class LetterItem {
//   const LetterItem({
//     required this.letter,
//     required this.nameSi,
//     required this.imageAsset,
//     required this.pictureWordSi,
//     required this.pictureAsset,
//   });

//   final String letter;
//   final String nameSi;
//   final String imageAsset;
//   final String pictureWordSi;
//   final String pictureAsset;
// }

// class StorySet {
//   const StorySet({
//     required this.id,
//     required this.titleSi,
//     required this.cards,
//     required this.narrationSi,
//     required this.skills,
//   });

//   final String id;
//   final String titleSi;
//   final List<StoryCard> cards;
//   final String narrationSi;
//   final List<String> skills;
// }

// class StoryCard {
//   const StoryCard({required this.order, required this.captionSi, required this.imageAsset});
//   final int order;
//   final String captionSi;
//   final String imageAsset;
// }

// class EvidenceEvent {
//   const EvidenceEvent({
//     required this.moduleId,
//     required this.activityId,
//     required this.skillArea,
//     required this.outcome,
//     required this.correct,
//     required this.attempts,
//     required this.replays,
//     required this.level,
//     required this.timestamp,
//     this.note,
//   });

//   final String moduleId;
//   final String activityId;
//   final String skillArea;
//   final String outcome;
//   final bool correct;
//   final int attempts;
//   final int replays;
//   final AgeLevel level;
//   final DateTime timestamp;
//   final String? note;

//   Map<String, dynamic> toJson() => {
//         'moduleId': moduleId,
//         'activityId': activityId,
//         'skillArea': skillArea,
//         'outcome': outcome,
//         'correct': correct,
//         'attempts': attempts,
//         'replays': replays,
//         'level': level.name,
//         'timestamp': timestamp.toIso8601String(),
//         'note': note,
//       };

//   factory EvidenceEvent.fromJson(Map<String, dynamic> json) {
//     return EvidenceEvent(
//       moduleId: json['moduleId'] as String,
//       activityId: json['activityId'] as String,
//       skillArea: json['skillArea'] as String,
//       outcome: json['outcome'] as String,
//       correct: json['correct'] as bool,
//       attempts: json['attempts'] as int,
//       replays: json['replays'] as int,
//       level: AgeLevel.values.firstWhere((e) => e.name == json['level']),
//       timestamp: DateTime.parse(json['timestamp'] as String),
//       note: json['note'] as String?,
//     );
//   }
// }










class LearningModule {
  const LearningModule({
    required this.id,
    required this.number,
    required this.titleSi,
    required this.developerMeaning,
    required this.purposeSi,
    required this.backgroundAsset,
    required this.heroAsset,
    required this.icon,
    required this.color,
    required this.skills,
    required this.voicePrompts,
    required this.activities,
    required this.parentHomeTaskSi,
  });

  final String id;
  final int number;
  final String titleSi;
  final String developerMeaning;
  final String purposeSi;
  final String backgroundAsset;
  final String heroAsset;
  final IconData icon;
  final Color color;
  final List<String> skills;
  final List<String> voicePrompts;
  final List<LearningActivity> activities;
  final String parentHomeTaskSi;
}

class LearningActivity {
  const LearningActivity({
    required this.id,
    required this.moduleId,
    required this.titleSi,
    required this.descriptionSi,
    required this.kind,
    required this.levels,
    required this.skillArea,
  });

  final String id;
  final String moduleId;
  final String titleSi;
  final String descriptionSi;
  final ActivityKind kind;
  final Set<AgeLevel> levels;
  final String skillArea;

  bool supports(AgeLevel level) => levels.contains(level);
}

class SoundItem {
  const SoundItem({
    required this.id,
    required this.labelSi,
    required this.imageAsset,
    required this.audioAsset,
    required this.category,
  });

  final String id;
  final String labelSi;
  final String imageAsset;
  final String audioAsset;
  final String category;
}

class PictureItem {
  const PictureItem({
    required this.id,
    required this.labelSi,
    required this.imageAsset,
    required this.category,
  });

  final String id;
  final String labelSi;
  final String imageAsset;
  final String category;
}

class LetterItem {
  const LetterItem({
    required this.letter,
    required this.nameSi,
    required this.imageAsset,
    required this.pictureWordSi,
    required this.pictureAsset,
  });

  final String letter;
  final String nameSi;
  final String imageAsset;
  final String pictureWordSi;
  final String pictureAsset;
}

class StorySet {
  const StorySet({
    required this.id,
    required this.titleSi,
    required this.cards,
    required this.narrationSi,
    required this.skills,
  });

  final String id;
  final String titleSi;
  final List<StoryCard> cards;
  final String narrationSi;
  final List<String> skills;
}

class StoryCard {
  const StoryCard({required this.order, required this.captionSi, required this.imageAsset});
  final int order;
  final String captionSi;
  final String imageAsset;
}

class EvidenceEvent {
  const EvidenceEvent({
    required this.moduleId,
    required this.activityId,
    required this.skillArea,
    required this.outcome,
    required this.correct,
    required this.attempts,
    required this.replays,
    required this.level,
    required this.timestamp,
    this.note,
  });

  final String moduleId;
  final String activityId;
  final String skillArea;
  final String outcome;
  final bool correct;
  final int attempts;
  final int replays;
  final AgeLevel level;
  final DateTime timestamp;
  final String? note;

  Map<String, dynamic> toJson() => {
        'moduleId': moduleId,
        'activityId': activityId,
        'skillArea': skillArea,
        'outcome': outcome,
        'correct': correct,
        'attempts': attempts,
        'replays': replays,
        'level': level.name,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
      };

  factory EvidenceEvent.fromJson(Map<String, dynamic> json) {
    return EvidenceEvent(
      moduleId: json['moduleId'] as String,
      activityId: json['activityId'] as String,
      skillArea: json['skillArea'] as String,
      outcome: json['outcome'] as String,
      correct: json['correct'] as bool,
      attempts: json['attempts'] as int,
      replays: json['replays'] as int,
      level: AgeLevel.values.firstWhere((e) => e.name == json['level']),
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
    );
  }
}
