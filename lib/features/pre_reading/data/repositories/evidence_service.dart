import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

// class EvidenceService extends ChangeNotifier {
//   EvidenceService._();
//   static final EvidenceService instance = EvidenceService._();

//   static const _eventsKey = 'evidence_events_v1';
//   static const _nameKey = 'child_name_v1';
//   static const _levelKey = 'selected_level_v1';
//   static const _languageKey = 'selected_language_v1';

//   final List<EvidenceEvent> _events = [];
//   String childName = 'මගේ නම';
//   AgeLevel? selectedLevel;
//   AppLanguage? selectedLanguage;
//   bool _ready = false;

//   List<EvidenceEvent> get events => List.unmodifiable(_events);
//   bool get ready => _ready;

//   Future<void> load() async {
//     final prefs = await SharedPreferences.getInstance();
//     childName = prefs.getString(_nameKey) ?? 'මගේ නම';
//     final language = prefs.getString(_languageKey);
//     if (language != null) {
//       selectedLanguage = AppLanguage.values.firstWhere((e) => e.name == language, orElse: () => AppLanguage.sinhala);
//     }
//     if (prefs.getString(_nameKey) == null) {
//       if (selectedLanguage == AppLanguage.tamil) {
//         childName = 'என் பெயர்';
//       } else if (selectedLanguage == AppLanguage.english) {
//         childName = 'My Name';
//       }
//     }
//     final level = prefs.getString(_levelKey);
//     if (level != null) {
//       selectedLevel = AgeLevel.values.firstWhere((e) => e.name == level, orElse: () => AgeLevel.nursery);
//     }
//     final raw = prefs.getStringList(_eventsKey) ?? [];
//     _events
//       ..clear()
//       ..addAll(raw.map((e) => EvidenceEvent.fromJson(jsonDecode(e) as Map<String, dynamic>)));
//     _ready = true;
//     notifyListeners();
//   }

//   Future<void> setLanguage(AppLanguage language) async {
//     selectedLanguage = language;
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_languageKey, language.name);
//     notifyListeners();
//   }

//   Future<void> resetOnboarding() async {
//     selectedLanguage = null;
//     selectedLevel = null;
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_languageKey);
//     await prefs.remove(_levelKey);
//     notifyListeners();
//   }

//   Future<void> setChild(String name, AgeLevel level) async {
//     childName = name.trim().isEmpty
//         ? (selectedLanguage == AppLanguage.tamil
//             ? 'என் பெயர்'
//             : selectedLanguage == AppLanguage.english
//                 ? 'My Name'
//                 : 'මගේ නම')
//         : name.trim();
//     selectedLevel = level;
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_nameKey, childName);
//     await prefs.setString(_levelKey, level.name);
//     notifyListeners();
//   }

//   Future<void> add(EvidenceEvent event) async {
//     _events.add(event);
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList(_eventsKey, _events.map((e) => jsonEncode(e.toJson())).toList());
//     notifyListeners();
//   }

//   Future<void> clear() async {
//     _events.clear();
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_eventsKey);
//     notifyListeners();
//   }

//   double accuracyForSkill(String skill) {
//     final scoped = _events.where((e) => e.skillArea == skill).toList();
//     if (scoped.isEmpty) return 0;
//     return scoped.where((e) => e.correct).length / scoped.length;
//   }

//   String statusForSkill(String skill) {
//     final scoped = _events.where((e) => e.skillArea == skill).toList();
//     if (scoped.isEmpty) return 'Emerging';
//     final accuracy = scoped.where((e) => e.correct).length / scoped.length;
//     if (accuracy >= .9 && scoped.length >= 3) return 'Extending';
//     if (accuracy >= .75) return 'Achieved';
//     if (accuracy >= .45) return 'Developing';
//     return 'Emerging';
//   }
// }









class EvidenceService extends ChangeNotifier {
  EvidenceService._();

  static final EvidenceService instance = EvidenceService._();

  static const _eventsKey = 'evidence_events_v1';
  static const _nameKey = 'child_name_v1';
  static const _levelKey = 'selected_level_v1';
  static const _languageKey = 'selected_language_v1';

  final List<EvidenceEvent> _events = [];

  String childName = 'මගේ නම';
  AgeLevel? selectedLevel;
  AppLanguage? selectedLanguage;
  bool _ready = false;

  List<EvidenceEvent> get events => List.unmodifiable(_events);

  bool get ready => _ready;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    childName = prefs.getString(_nameKey) ?? 'මගේ නම';

    final language = prefs.getString(_languageKey);

    if (language != null) {
      selectedLanguage = AppLanguage.values.firstWhere(
        (languageItem) => languageItem.name == language,
        orElse: () => AppLanguage.sinhala,
      );
    }

    if (prefs.getString(_nameKey) == null) {
      if (selectedLanguage == AppLanguage.tamil) {
        childName = 'என் பெயர்';
      } else if (selectedLanguage == AppLanguage.english) {
        childName = 'My Name';
      }
    }

    final level = prefs.getString(_levelKey);

    if (level != null) {
      selectedLevel = AgeLevel.values.firstWhere(
        (levelItem) => levelItem.name == level,
        orElse: () => AgeLevel.nursery,
      );
    }

    final rawEvents = prefs.getStringList(_eventsKey) ?? [];

    _events
      ..clear()
      ..addAll(
        rawEvents.map(
          (event) => EvidenceEvent.fromJson(
            jsonDecode(event) as Map<String, dynamic>,
          ),
        ),
      );

    _ready = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    selectedLanguage = language;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language.name);

    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    selectedLanguage = null;
    selectedLevel = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_languageKey);
    await prefs.remove(_levelKey);

    notifyListeners();
  }

  Future<void> setChild(String name, AgeLevel level) async {
    childName = name.trim().isEmpty
        ? selectedLanguage == AppLanguage.tamil
            ? 'என் பெயர்'
            : selectedLanguage == AppLanguage.english
                ? 'My Name'
                : 'මගේ නම'
        : name.trim();

    selectedLevel = level;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_nameKey, childName);
    await prefs.setString(_levelKey, level.name);

    notifyListeners();
  }

  Future<void> clearSelectedLevel() async {
    selectedLevel = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_levelKey);

    notifyListeners();
  }

  Future<void> add(EvidenceEvent event) async {
    _events.add(event);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _eventsKey,
      _events
          .map(
            (evidenceEvent) => jsonEncode(evidenceEvent.toJson()),
          )
          .toList(),
    );

    notifyListeners();
  }

  Future<void> clear() async {
    _events.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_eventsKey);

    notifyListeners();
  }

  double accuracyForSkill(String skill) {
    final scopedEvents = _events
        .where(
          (event) => event.skillArea == skill,
        )
        .toList();

    if (scopedEvents.isEmpty) {
      return 0;
    }

    return scopedEvents
            .where(
              (event) => event.correct,
            )
            .length /
        scopedEvents.length;
  }

  String statusForSkill(String skill) {
    final scopedEvents = _events
        .where(
          (event) => event.skillArea == skill,
        )
        .toList();

    if (scopedEvents.isEmpty) {
      return 'Emerging';
    }

    final accuracy = scopedEvents
            .where(
              (event) => event.correct,
            )
            .length /
        scopedEvents.length;

    if (accuracy >= .9 && scopedEvents.length >= 3) {
      return 'Extending';
    }

    if (accuracy >= .75) {
      return 'Achieved';
    }

    if (accuracy >= .45) {
      return 'Developing';
    }

    return 'Emerging';
  }
}
