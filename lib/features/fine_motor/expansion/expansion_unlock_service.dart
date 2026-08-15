import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the original activities visible first.
///
/// New expansion activities replace the original activities 14 days after the child
/// first reaches the home screen. Expansion visual variants change every 14 days.
class ExpansionUnlockService extends ChangeNotifier {
  ExpansionUnlockService._();

  static final ExpansionUnlockService instance = ExpansionUnlockService._();

  static const String _firstLoginKey =
      'lhs_expansion_first_child_login_utc';

  // Original activities remain available for the first 14 days.
  static const Duration unlockDelay = Duration(days: 14);

  // Visual variants change every 14 days after unlocking.
  static const int visualCycleDays = 14;

  /// Preview mode:
  /// flutter run --dart-define=LHS_EXPANSION_TEST=true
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

    await _prefs!.setString(
      _firstLoginKey,
      _firstLoginUtc!.toIso8601String(),
    );

    _scheduleNextBoundary();
    notifyListeners();
  }

  Duration get elapsed {
    final firstLogin = _firstLoginUtc;

    if (firstLogin == null) {
      return Duration.zero;
    }

    final difference =
        DateTime.now().toUtc().difference(firstLogin);

    return difference.isNegative
        ? Duration.zero
        : difference;
  }

  /// True after 14 full days from the child's first home-screen visit.
  bool get isUnlocked {
    return _previewUnlocked || elapsed >= unlockDelay;
  }

  Duration get remainingUntilUnlock {
    if (isUnlocked) {
      return Duration.zero;
    }

    final remaining = unlockDelay - elapsed;

    return remaining.isNegative
        ? Duration.zero
        : remaining;
  }

  int get minutesUntilUnlock {
    if (isUnlocked) {
      return 0;
    }

    return (remainingUntilUnlock.inSeconds / 60).ceil();
  }

  int get daysUntilUnlock {
    if (isUnlocked) {
      return 0;
    }

    return (remainingUntilUnlock.inSeconds / Duration.secondsPerDay).ceil();
  }

  /// Returns 0 before unlocking.
  ///
  /// Cycle 1: First 14 days after unlocking
  /// Cycle 2: Next 14 days
  /// Cycle 3: Following 14 days
  int get visualCycle {
    if (_previewUnlocked) {
      return 1;
    }

    if (!isUnlocked) {
      return 0;
    }

    final elapsedAfterUnlock = elapsed - unlockDelay;

    return 1 +
        (elapsedAfterUnlock.inDays ~/ visualCycleDays);
  }

  void _scheduleNextBoundary() {
    _boundaryTimer?.cancel();

    if (_previewUnlocked) {
      return;
    }

    final firstLogin = _firstLoginUtc;

    if (firstLogin == null) {
      return;
    }

    final now = DateTime.now().toUtc();
    final unlockTime = firstLogin.add(unlockDelay);

    DateTime nextBoundary;

    // First boundary: switch to the new activities after 14 days.
    if (now.isBefore(unlockTime)) {
      nextBoundary = unlockTime;
    } else {
      // Following boundaries: change visual variant every 14 days.
      final elapsedAfterUnlock = now.difference(unlockTime);

      final currentCycle =
          elapsedAfterUnlock.inDays ~/ visualCycleDays;

      nextBoundary = unlockTime.add(
        Duration(
          days: (currentCycle + 1) * visualCycleDays,
        ),
      );
    }

    var waitingTime = nextBoundary.difference(now);

    if (waitingTime.isNegative ||
        waitingTime == Duration.zero) {
      waitingTime = const Duration(seconds: 1);
    }

    _boundaryTimer = Timer(waitingTime, () {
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
