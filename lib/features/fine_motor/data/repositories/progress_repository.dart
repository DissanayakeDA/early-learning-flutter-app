import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:early_learning_flutter_app/core/services/learning_progress_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';

/// Offline-first store (spec: "offline-first", "Progress analytics", "Portfolio").
/// Holds total stars, the child's portfolio of evidence, and a per-skill
/// progress level derived from completed activities.
class ProgressRepository extends ChangeNotifier {
  ProgressRepository._();
  static final ProgressRepository instance = ProgressRepository._();

  static const _kStars = 'lhs_stars';
  static const _kPortfolio = 'lhs_portfolio';
  static const _kSkills = 'lhs_skills';
  static const _kAudio = 'lhs_audio';
  static const _kLanguage = 'lhs_language';
  static const _kAgeBand = 'lhs_age_band';

  SharedPreferences? _prefs;

  int _stars = 0;
  final List<PortfolioItem> _portfolio = [];
  final Map<FineMotorSkill, ProgressLevel> _skills = {
    for (final s in FineMotorSkill.values) s: ProgressLevel.emerging,
  };
  bool _audioOn = true;
  AppLanguage? _selectedLanguage;
  AgeBand? _selectedAgeBand;

  int get stars => _stars;
  bool get audioOn => _audioOn;
  AppLanguage? get selectedLanguage => _selectedLanguage;
  AgeBand? get selectedAgeBand => _selectedAgeBand;
  bool get hasCompletedOnboarding => _selectedLanguage != null && _selectedAgeBand != null;
  List<PortfolioItem> get portfolio => List.unmodifiable(_portfolio.reversed);
  Map<FineMotorSkill, ProgressLevel> get skills => Map.unmodifiable(_skills);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _stars = _prefs!.getInt(_kStars) ?? 0;
    _audioOn = _prefs!.getBool(_kAudio) ?? true;

    final languageCode = _prefs!.getString(_kLanguage);
    _selectedLanguage = switch (languageCode) {
      'ta' => AppLanguage.tamil,
      'si' => AppLanguage.sinhala,
      _ => null,
    };

    final ageCode = _prefs!.getString(_kAgeBand);
    _selectedAgeBand = switch (ageCode) {
      '3-4' => AgeBand.nursery,
      '4-5' => AgeBand.schoolReadiness,
      _ => null,
    };

    final raw = _prefs!.getString(_kPortfolio);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _portfolio
        ..clear()
        ..addAll(list.map(PortfolioItem.fromJson));
    }

    final skillRaw = _prefs!.getString(_kSkills);
    if (skillRaw != null) {
      final m = (jsonDecode(skillRaw) as Map).cast<String, dynamic>();
      for (final s in FineMotorSkill.values) {
        final idx = m[s.index.toString()];
        if (idx is int) _skills[s] = ProgressLevel.values[idx];
      }
    }
    notifyListeners();
  }


  Future<void> setLanguage(AppLanguage language) async {
    _selectedLanguage = language;
    await _prefs?.setString(_kLanguage, language.code);
    notifyListeners();
  }

  Future<void> setAgeBand(AgeBand ageBand) async {
    _selectedAgeBand = ageBand;
    await _prefs?.setString(_kAgeBand, ageBand.code);
    notifyListeners();
  }

  Future<void> clearLanguageAndAge() async {
    _selectedLanguage = null;
    _selectedAgeBand = null;
    await _prefs?.remove(_kLanguage);
    await _prefs?.remove(_kAgeBand);
    notifyListeners();
  }

  Future<void> setAudio(bool on) async {
    _audioOn = on;
    await _prefs?.setBool(_kAudio, on);
    notifyListeners();
  }

  /// Record a completed attempt. Adds stars, stores the portfolio evidence,
  /// and gently advances the relevant skill (never downgrades — no-fail design).
  Future<void> recordCompletion({
    required String activityId,
    required String titleSi,
    required FineMotorSkill skill,
    required int stars,
    double? accuracy,
  }) async {
    _stars += stars;

    // Advance the skill one step when the child does well (>= 2 stars).
    final current = _skills[skill] ?? ProgressLevel.emerging;
    final newLevel = stars >= 2 ? current.next : current;
    _skills[skill] = newLevel;

    _portfolio.add(PortfolioItem(
      activityId: activityId,
      titleSi: titleSi,
      when: DateTime.now(),
      stars: stars,
      accuracy: accuracy,
      skill: skill,
      level: newLevel,
    ));

    // Mirror the completion into the shared backend so it shows up in the
    // app's own teacher/parent dashboards alongside every other domain. Every
    // fine-motor activity is a physical / fine-motor skill. Fire-and-forget:
    // the helper resolves the active child and swallows errors itself, so a
    // sync failure never disrupts the child's celebration.
    recordLearningCompletion(
      source: 'fine_motor',
      gameActivityId: activityId,
      domainId: LearningDomains.physicalFineMotor,
      title: titleSi,
      score: stars,
    );

    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs?.setInt(_kStars, _stars);
    await _prefs?.setString(
      _kPortfolio,
      jsonEncode(_portfolio.map((e) => e.toJson()).toList()),
    );
    await _prefs?.setString(
      _kSkills,
      jsonEncode({for (final e in _skills.entries) e.key.index.toString(): e.value.index}),
    );
  }

  Future<void> reset() async {
    _stars = 0;
    _portfolio.clear();
    for (final s in FineMotorSkill.values) {
      _skills[s] = ProgressLevel.emerging;
    }
    await _persist();
    notifyListeners();
  }
}
