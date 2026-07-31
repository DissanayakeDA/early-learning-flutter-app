import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the original activity set unchanged for the child's first two weeks.
///
/// The first-login date is created only after the child reaches the main home
/// screen (after language and age selection). New expansion activities unlock
/// after 14 complete days. Their visual theme changes every following 14 days.
class ExpansionUnlockService extends ChangeNotifier {
  ExpansionUnlockService._();

  static final ExpansionUnlockService instance = ExpansionUnlockService._();

  static const String _firstLoginKey = 'lhs_expansion_first_child_login_utc';
  static const int unlockAfterDays = 14;

  /// Preview only. Normal `flutter run` keeps the real two-week schedule.
  /// Use `--dart-define=LHS_EXPANSION_TEST=true` to preview the new module.
  static const bool _previewUnlocked = bool.fromEnvironment(
    'LHS_EXPANSION_TEST',
    defaultValue: false,
  );

  SharedPreferences? _prefs;
  DateTime? _firstLoginUtc;
  Timer? _boundaryTimer;

  DateTime? get firstLoginUtc => _firstLoginUtc;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final stored = _prefs!.getString(_firstLoginKey);
    if (stored != null) {
      _firstLoginUtc = DateTime.tryParse(stored)?.toUtc();
    }
    _scheduleNextBoundary();
  }

  /// Called when the child reaches the home screen for the first time.
  Future<void> markFirstLoginIfNeeded() async {
    if (_firstLoginUtc != null) return;
    _prefs ??= await SharedPreferences.getInstance();
    _firstLoginUtc = DateTime.now().toUtc();
    await _prefs!.setString(_firstLoginKey, _firstLoginUtc!.toIso8601String());
    _scheduleNextBoundary();
    notifyListeners();
  }

  Duration get elapsed {
    final first = _firstLoginUtc;
    if (first == null) return Duration.zero;
    final value = DateTime.now().toUtc().difference(first);
    return value.isNegative ? Duration.zero : value;
  }

  int get elapsedDays => elapsed.inDays;

  bool get isUnlocked =>
      _previewUnlocked || elapsed >= const Duration(days: unlockAfterDays);

  int get daysUntilUnlock {
    if (isUnlocked) return 0;
    final remaining = const Duration(days: unlockAfterDays) - elapsed;
    return (remaining.inHours / 24).ceil().clamp(1, unlockAfterDays).toInt();
  }

  /// 0 during the original-only period, 1 on days 15-28, 2 on days 29-42, etc.
  int get visualCycle {
    if (_previewUnlocked && elapsedDays < unlockAfterDays) return 1;
    if (!isUnlocked) return 0;
    return elapsedDays ~/ unlockAfterDays;
  }

  void _scheduleNextBoundary() {
    _boundaryTimer?.cancel();
    if (_previewUnlocked) return;

    final first = _firstLoginUtc;
    if (first == null) return;

    final currentCycle = elapsedDays ~/ unlockAfterDays;
    final nextBoundary = first.add(
      Duration(days: (currentCycle + 1) * unlockAfterDays),
    );
    var wait = nextBoundary.difference(DateTime.now().toUtc());
    if (wait.isNegative || wait == Duration.zero) {
      wait = const Duration(seconds: 1);
    }

    _boundaryTimer = Timer(wait, () {
      notifyListeners();
      _scheduleNextBoundary();
    });
  }

  @override
  void dispose() {
    _boundaryTimer?.cancel();
    super.dispose();
  }
}
