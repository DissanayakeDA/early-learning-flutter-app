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
