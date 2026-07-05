/// A single saved day in a child's "My Seed Diary" plant-growth activity.
/// Mirrors the backend's `SeedDiaryObservation` (see
/// `early-learning-api/src/modules/seed-diary`). Day 1 always carries
/// `selectedOptionKey == 'seed_planted'`; later days use one of
/// `grew_taller` / `more_leaves` / `no_change`.
class SeedDiaryObservation {
  const SeedDiaryObservation({
    this.id,
    required this.childId,
    required this.activityId,
    required this.observationDate,
    required this.selectedOptionKey,
    required this.selectedLabelSi,
    required this.selectedLabelTa,
    required this.selectedLabelEn,
    required this.selectedImageAsset,
    this.predictionKey,
    this.predictionLabelSi,
    this.predictionLabelTa,
    this.predictionLabelEn,
    this.note,
    this.photoUrl,
    this.leafCount,
    this.heightNote,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String childId;
  final String activityId;
  final DateTime observationDate;

  final String selectedOptionKey;
  final String selectedLabelSi;
  final String selectedLabelTa;
  final String selectedLabelEn;
  final String selectedImageAsset;

  final String? predictionKey;
  final String? predictionLabelSi;
  final String? predictionLabelTa;
  final String? predictionLabelEn;

  final String? note;
  final String? photoUrl;
  final int? leafCount;
  final String? heightNote;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Selected label for the given BCP-47 language code (`si`/`ta`/`en`),
  /// falling back to Sinhala.
  String selectedLabelFor(String languageCode) {
    switch (languageCode) {
      case 'ta':
        return selectedLabelTa.isNotEmpty ? selectedLabelTa : selectedLabelSi;
      case 'en':
        return selectedLabelEn.isNotEmpty ? selectedLabelEn : selectedLabelSi;
      default:
        return selectedLabelSi;
    }
  }

  String? predictionLabelFor(String languageCode) {
    switch (languageCode) {
      case 'ta':
        return predictionLabelTa ?? predictionLabelSi;
      case 'en':
        return predictionLabelEn ?? predictionLabelSi;
      default:
        return predictionLabelSi;
    }
  }

  static DateTime _parseDateOnly(String value) {
    // Backend returns an ISO datetime for a `@db.Date` column
    // (e.g. `2026-07-04T00:00:00.000Z`) — keep just the calendar date.
    final date = DateTime.parse(value);
    return DateTime(date.year, date.month, date.day);
  }

  static String _formatDateOnly(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  factory SeedDiaryObservation.fromJson(Map<String, dynamic> json) {
    return SeedDiaryObservation(
      id: json['id'] as String?,
      childId: json['childId'] as String,
      activityId: json['activityId'] as String,
      observationDate: _parseDateOnly(json['observationDate'] as String),
      selectedOptionKey: json['selectedOptionKey'] as String,
      selectedLabelSi: json['selectedLabelSi'] as String,
      selectedLabelTa: json['selectedLabelTa'] as String,
      selectedLabelEn: json['selectedLabelEn'] as String,
      selectedImageAsset: json['selectedImageAsset'] as String,
      predictionKey: json['predictionKey'] as String?,
      predictionLabelSi: json['predictionLabelSi'] as String?,
      predictionLabelTa: json['predictionLabelTa'] as String?,
      predictionLabelEn: json['predictionLabelEn'] as String?,
      note: json['note'] as String?,
      photoUrl: json['photoUrl'] as String?,
      leafCount: (json['leafCount'] as num?)?.toInt(),
      heightNote: json['heightNote'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'childId': childId,
      'activityId': activityId,
      'observationDate': _formatDateOnly(observationDate),
      'selectedOptionKey': selectedOptionKey,
      'selectedLabelSi': selectedLabelSi,
      'selectedLabelTa': selectedLabelTa,
      'selectedLabelEn': selectedLabelEn,
      'selectedImageAsset': selectedImageAsset,
      if (predictionKey != null) 'predictionKey': predictionKey,
      if (predictionLabelSi != null) 'predictionLabelSi': predictionLabelSi,
      if (predictionLabelTa != null) 'predictionLabelTa': predictionLabelTa,
      if (predictionLabelEn != null) 'predictionLabelEn': predictionLabelEn,
      if (note != null) 'note': note,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (leafCount != null) 'leafCount': leafCount,
      if (heightNote != null) 'heightNote': heightNote,
    };
  }

  SeedDiaryObservation copyWith({
    String? id,
    String? childId,
    String? activityId,
    DateTime? observationDate,
    String? selectedOptionKey,
    String? selectedLabelSi,
    String? selectedLabelTa,
    String? selectedLabelEn,
    String? selectedImageAsset,
    String? predictionKey,
    String? predictionLabelSi,
    String? predictionLabelTa,
    String? predictionLabelEn,
    String? note,
    String? photoUrl,
    int? leafCount,
    String? heightNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SeedDiaryObservation(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      activityId: activityId ?? this.activityId,
      observationDate: observationDate ?? this.observationDate,
      selectedOptionKey: selectedOptionKey ?? this.selectedOptionKey,
      selectedLabelSi: selectedLabelSi ?? this.selectedLabelSi,
      selectedLabelTa: selectedLabelTa ?? this.selectedLabelTa,
      selectedLabelEn: selectedLabelEn ?? this.selectedLabelEn,
      selectedImageAsset: selectedImageAsset ?? this.selectedImageAsset,
      predictionKey: predictionKey ?? this.predictionKey,
      predictionLabelSi: predictionLabelSi ?? this.predictionLabelSi,
      predictionLabelTa: predictionLabelTa ?? this.predictionLabelTa,
      predictionLabelEn: predictionLabelEn ?? this.predictionLabelEn,
      note: note ?? this.note,
      photoUrl: photoUrl ?? this.photoUrl,
      leafCount: leafCount ?? this.leafCount,
      heightNote: heightNote ?? this.heightNote,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Well-known `selectedOptionKey` values (mirrors the backend's
/// `SEED_DIARY_OPTION_KEYS`).
class SeedDiaryOptionKeys {
  SeedDiaryOptionKeys._();

  static const seedPlanted = 'seed_planted';
  static const grewTaller = 'grew_taller';
  static const moreLeaves = 'more_leaves';
  static const noChange = 'no_change';
}
