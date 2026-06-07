enum AttemptStatus { emerging, developing, achieved }

class BirdFeedingAttempt {
  final String activityId;
  final String ageBand;
  final String concept;
  final int totalBirds;
  final int totalSeeds;
  int correctDrops;
  int wrongDrops;
  int attempts;
  AttemptStatus status;

  BirdFeedingAttempt({
    required this.activityId,
    required this.ageBand,
    required this.concept,
    required this.totalBirds,
    required this.totalSeeds,
    this.correctDrops = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordCompletion() {
    attempts++;
    if (wrongDrops == 0) {
      status = AttemptStatus.achieved;
    } else if (wrongDrops <= 2) {
      status = AttemptStatus.developing;
    } else {
      status = AttemptStatus.emerging;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'concept': concept,
        'totalBirds': totalBirds,
        'totalSeeds': totalSeeds,
        'correctDrops': correctDrops,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
      };
}

class SortingAttempt {
  final String activityId;
  final String ageBand;
  final String concept;
  final int itemsTotal;
  int correctDrops;
  int wrongDrops;
  int attempts;
  AttemptStatus status;

  SortingAttempt({
    required this.activityId,
    required this.ageBand,
    required this.concept,
    required this.itemsTotal,
    this.correctDrops = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordCompletion() {
    attempts++;
    if (wrongDrops == 0) {
      status = AttemptStatus.achieved;
    } else if (wrongDrops <= 2) {
      status = AttemptStatus.developing;
    } else {
      status = AttemptStatus.emerging;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'concept': concept,
        'itemsTotal': itemsTotal,
        'correctDrops': correctDrops,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
      };
}

class ShapeAttempt {
  final String activityId;
  final String ageBand;
  final String concept;
  int shapesPlaced;
  int wrongDrops;
  int attempts;
  AttemptStatus status;

  ShapeAttempt({
    required this.activityId,
    required this.ageBand,
    required this.concept,
    this.shapesPlaced = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordCompletion() {
    attempts++;
    if (wrongDrops == 0) {
      status = AttemptStatus.achieved;
    } else if (wrongDrops <= 3) {
      status = AttemptStatus.developing;
    } else {
      status = AttemptStatus.emerging;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'concept': concept,
        'shapesPlaced': shapesPlaced,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
      };
}

class ActivityAttempt {
  final String activityId;
  final String ageBand;
  final String concept;
  final int correctAnswer;
  int attempts;
  AttemptStatus status;

  ActivityAttempt({
    required this.activityId,
    required this.ageBand,
    required this.concept,
    required this.correctAnswer,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordAnswer(int answer) {
    attempts++;
    if (answer == correctAnswer) {
      if (attempts == 1) {
        status = AttemptStatus.achieved;
      } else if (attempts == 2) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'concept': concept,
        'correctAnswer': correctAnswer,
        'attempts': attempts,
        'status': status.name,
      };
}

class CountAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final int correctAnswer;
  int attempts;
  int tappedCount;
  int wrongAnswers;
  AttemptStatus status;

  CountAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.correctAnswer,
    this.attempts = 0,
    this.tappedCount = 0,
    this.wrongAnswers = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordTap() {
    tappedCount++;
  }

  void recordAnswer(int answer) {
    attempts++;
    if (answer == correctAnswer) {
      if (wrongAnswers == 0) {
        status = AttemptStatus.achieved;
      } else if (wrongAnswers == 1) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
    } else {
      wrongAnswers++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'correctAnswer': correctAnswer,
        'attempts': attempts,
        'tappedCount': tappedCount,
        'wrongAnswers': wrongAnswers,
        'status': status.name,
      };
}

class MatchNumberAttempt {
  final String activityId;
  final String previousActivityId;
  final String ageBand;
  final String zone;
  final String concept;
  final int numberCard;
  final List<int> basketCounts;
  final int correctBasketCount;
  int attempts;
  int wrongDrops;
  AttemptStatus status;
  String? completedAt;

  MatchNumberAttempt({
    required this.activityId,
    required this.previousActivityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.numberCard,
    required this.basketCounts,
    required this.correctBasketCount,
    this.attempts = 0,
    this.wrongDrops = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordDrop(int basketCount) {
    attempts++;
    if (basketCount == correctBasketCount) {
      if (wrongDrops == 0) {
        status = AttemptStatus.achieved;
      } else if (wrongDrops == 1) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
      completedAt = DateTime.now().toIso8601String();
    } else {
      wrongDrops++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'previousActivityId': previousActivityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'numberCard': numberCard,
        'basketCounts': basketCounts,
        'correctBasketCount': correctBasketCount,
        'attempts': attempts,
        'wrongDrops': wrongDrops,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class SortColorAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final int itemsTotal;
  int correctDrops;
  int wrongDrops;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  SortColorAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.itemsTotal,
    this.correctDrops = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordDrop(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctDrops++;
      if (correctDrops == itemsTotal) {
        if (wrongDrops <= 1) {
          status = AttemptStatus.achieved;
        } else if (wrongDrops <= 3) {
          status = AttemptStatus.developing;
        } else {
          status = AttemptStatus.emerging;
        }
        completedAt = DateTime.now().toIso8601String();
      }
    } else {
      wrongDrops++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'itemsTotal': itemsTotal,
        'correctDrops': correctDrops,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class ShapeThreeSidesAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final String correctAnswer;
  int attempts;
  int wrongTaps;
  AttemptStatus status;
  String? completedAt;

  ShapeThreeSidesAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.correctAnswer,
    this.attempts = 0,
    this.wrongTaps = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordTap(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      if (wrongTaps == 0) {
        status = AttemptStatus.achieved;
      } else if (wrongTaps == 1) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
      completedAt = DateTime.now().toIso8601String();
    } else {
      wrongTaps++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'correctAnswer': correctAnswer,
        'attempts': attempts,
        'wrongTaps': wrongTaps,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class BuildPlaygroundShapesAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final int shapesTotal;
  int correctDrops;
  int wrongDrops;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  BuildPlaygroundShapesAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.shapesTotal,
    this.correctDrops = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordDrop(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctDrops++;
      if (correctDrops == shapesTotal) {
        if (wrongDrops <= 1) {
          status = AttemptStatus.achieved;
        } else if (wrongDrops <= 3) {
          status = AttemptStatus.developing;
        } else {
          status = AttemptStatus.emerging;
        }
        completedAt = DateTime.now().toIso8601String();
      }
    } else {
      wrongDrops++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'shapesTotal': shapesTotal,
        'correctDrops': correctDrops,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class ShapeHuntAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final String targetShape;
  final int targetCount;
  int correctTaps;
  int wrongTaps;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  ShapeHuntAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.targetShape,
    required this.targetCount,
    this.correctTaps = 0,
    this.wrongTaps = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordTap(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctTaps++;
      if (correctTaps == targetCount) {
        if (wrongTaps == 0) {
          status = AttemptStatus.achieved;
        } else if (wrongTaps <= 2) {
          status = AttemptStatus.developing;
        } else {
          status = AttemptStatus.emerging;
        }
        completedAt = DateTime.now().toIso8601String();
      }
    } else {
      wrongTaps++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'targetShape': targetShape,
        'targetCount': targetCount,
        'correctTaps': correctTaps,
        'wrongTaps': wrongTaps,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class SortShapeAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final int itemsTotal;
  int correctDrops;
  int wrongDrops;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  SortShapeAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.itemsTotal,
    this.correctDrops = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordDrop(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctDrops++;
      if (correctDrops == itemsTotal) {
        if (wrongDrops <= 1) {
          status = AttemptStatus.achieved;
        } else if (wrongDrops <= 3) {
          status = AttemptStatus.developing;
        } else {
          status = AttemptStatus.emerging;
        }
        completedAt = DateTime.now().toIso8601String();
      }
    } else {
      wrongDrops++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'itemsTotal': itemsTotal,
        'correctDrops': correctDrops,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class PatternContinueAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  int correctActions;
  int wrongActions;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  PatternContinueAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    this.correctActions = 0,
    this.wrongActions = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordAction(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctActions++;
      if (wrongActions <= 1) {
        status = AttemptStatus.achieved;
      } else if (wrongActions <= 3) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
      completedAt = DateTime.now().toIso8601String();
    } else {
      wrongActions++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'correctActions': correctActions,
        'wrongActions': wrongActions,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class PatternFixAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  int correctActions;
  int wrongActions;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  PatternFixAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    this.correctActions = 0,
    this.wrongActions = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordAction(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctActions++;
      if (wrongActions <= 1) {
        status = AttemptStatus.achieved;
      } else if (wrongActions <= 3) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
      completedAt = DateTime.now().toIso8601String();
    } else {
      wrongActions++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'correctActions': correctActions,
        'wrongActions': wrongActions,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class PatternCreateAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  int correctActions;
  int wrongActions;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  PatternCreateAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    this.correctActions = 0,
    this.wrongActions = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordCompletion(int mistakes) {
    attempts++;
    correctActions++;
    wrongActions += mistakes;
    
    if (mistakes <= 1) {
      status = AttemptStatus.achieved;
    } else if (mistakes <= 3) {
      status = AttemptStatus.developing;
    } else {
      status = AttemptStatus.emerging;
    }
    completedAt = DateTime.now().toIso8601String();
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'correctActions': correctActions,
        'wrongActions': wrongActions,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}

class PositionAttempt {
  final String activityId;
  final String ageBand;
  final String zone;
  final String concept;
  final String targetPosition; // 'under' or 'between'
  int correctDrops;
  int wrongDrops;
  int attempts;
  AttemptStatus status;
  String? completedAt;

  PositionAttempt({
    required this.activityId,
    required this.ageBand,
    required this.zone,
    required this.concept,
    required this.targetPosition,
    this.correctDrops = 0,
    this.wrongDrops = 0,
    this.attempts = 0,
    this.status = AttemptStatus.emerging,
  });

  void recordDrop(bool isCorrect) {
    attempts++;
    if (isCorrect) {
      correctDrops++;
      if (wrongDrops == 0) {
        status = AttemptStatus.achieved;
      } else if (wrongDrops <= 2) {
        status = AttemptStatus.developing;
      } else {
        status = AttemptStatus.emerging;
      }
      completedAt = DateTime.now().toIso8601String();
    } else {
      wrongDrops++;
    }
  }

  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'ageBand': ageBand,
        'zone': zone,
        'concept': concept,
        'targetPosition': targetPosition,
        'correctDrops': correctDrops,
        'wrongDrops': wrongDrops,
        'attempts': attempts,
        'status': status.name,
        'completedAt': completedAt,
      };
}
