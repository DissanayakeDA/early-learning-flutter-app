import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/language_controller.dart'
    show sharedPreferencesProvider;
import '../../auth/data/services/auth_service.dart';

/// The daily screen-time limits a parent can pick (minutes). 15-minute steps
/// from a quarter-hour up to a full hour, per the product spec.
const List<int> kScreenTimeLimitOptions = [15, 30, 45, 60];

/// Default daily limit applied to a child before the parent changes it.
const int kDefaultScreenTimeLimitMinutes = 30;

/// Immutable snapshot describing the screen-time situation for the *active*
/// child. The settings screen reads per-child values directly off the
/// controller (see [ScreenTimeController.limitFor] etc.); this state only
/// drives the global lock, so it is intentionally scoped to the active child.
class ScreenTimeState {
  const ScreenTimeState({
    required this.activeChildId,
    required this.enabled,
    required this.limitMinutes,
    required this.usedSeconds,
    required this.hasPin,
    required this.locked,
  });

  /// The child the app is currently acting for, or null when none is resolved.
  final String? activeChildId;

  /// Whether the limit is switched on for the active child.
  final bool enabled;

  /// The active child's daily allowance, in minutes.
  final int limitMinutes;

  /// Seconds the active child has already used today.
  final int usedSeconds;

  /// Whether a parent PIN has been set (account-wide).
  final bool hasPin;

  /// Whether the app is currently locked behind the PIN.
  final bool locked;

  int get limitSeconds => limitMinutes * 60;

  /// We only meter time when the limit is on *and* a PIN exists — without a PIN
  /// there is no way to unlock, so locking would strand the family.
  bool get metering => enabled && hasPin && activeChildId != null;

  ScreenTimeState copyWith({
    String? activeChildId,
    bool? enabled,
    int? limitMinutes,
    int? usedSeconds,
    bool? hasPin,
    bool? locked,
  }) {
    return ScreenTimeState(
      activeChildId: activeChildId ?? this.activeChildId,
      enabled: enabled ?? this.enabled,
      limitMinutes: limitMinutes ?? this.limitMinutes,
      usedSeconds: usedSeconds ?? this.usedSeconds,
      hasPin: hasPin ?? this.hasPin,
      locked: locked ?? this.locked,
    );
  }

  static const empty = ScreenTimeState(
    activeChildId: null,
    enabled: false,
    limitMinutes: kDefaultScreenTimeLimitMinutes,
    usedSeconds: 0,
    hasPin: false,
    locked: false,
  );
}

/// Owns all screen-time state and persistence. Mirrors [LanguageController]:
/// reads/writes the already-initialised [SharedPreferences] synchronously, so
/// the lock decision is available on the very first frame.
///
/// The controller follows the *active child* by re-reading
/// [AuthService.activeChildIdPrefsKey] from prefs (the same key the auth layer
/// already persists), so switching children needs no extra wiring.
class ScreenTimeController extends StateNotifier<ScreenTimeState> {
  ScreenTimeController(this._prefs) : super(ScreenTimeState.empty) {
    syncActiveChild();
  }

  final SharedPreferences _prefs;

  /// How often (in counted seconds) we flush the running total to disk while
  /// the child keeps playing. Lock transitions flush immediately regardless.
  static const _persistEverySeconds = 15;

  static const _pinHashKey = 'screentime.pinHash';

  String _enabledKey(String id) => 'screentime.enabled.$id';
  String _limitKey(String id) => 'screentime.limit.$id';
  String _usedKey(String id) => 'screentime.used.$id';
  String _usedDateKey(String id) => 'screentime.usedDate.$id';

  // ── Date helpers ───────────────────────────────────────────────────────────

  String _today() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year.toString().padLeft(4, '0')}-$m-$d';
  }

  // ── Per-child config (read by the settings screen for every child) ─────────

  bool isEnabledFor(String childId) =>
      _prefs.getBool(_enabledKey(childId)) ?? false;

  int limitFor(String childId) =>
      _prefs.getInt(_limitKey(childId)) ?? kDefaultScreenTimeLimitMinutes;

  /// Seconds used today by [childId], accounting for a midnight rollover
  /// (a stale date reads as zero).
  int usedSecondsFor(String childId) {
    if (_prefs.getString(_usedDateKey(childId)) != _today()) return 0;
    return _prefs.getInt(_usedKey(childId)) ?? 0;
  }

  Future<void> setEnabled(String childId, bool enabled) async {
    await _prefs.setBool(_enabledKey(childId), enabled);
    if (childId == state.activeChildId) syncActiveChild();
  }

  Future<void> setLimit(String childId, int minutes) async {
    await _prefs.setInt(_limitKey(childId), minutes);
    if (childId == state.activeChildId) syncActiveChild();
  }

  // ── PIN (account-wide) ─────────────────────────────────────────────────────

  bool get hasPin => (_prefs.getString(_pinHashKey) ?? '').isNotEmpty;

  String _hash(String pin) => sha256.convert(utf8.encode(pin)).toString();

  Future<void> setPin(String pin) async {
    await _prefs.setString(_pinHashKey, _hash(pin));
    state = state.copyWith(hasPin: true, locked: _computeLocked(hasPin: true));
  }

  bool verifyPin(String pin) {
    final stored = _prefs.getString(_pinHashKey);
    return stored != null && stored.isNotEmpty && stored == _hash(pin);
  }

  Future<void> clearPin() async {
    await _prefs.remove(_pinHashKey);
    // No PIN ⇒ never locked.
    state = state.copyWith(hasPin: false, locked: false);
  }

  // ── Active-child tracking & metering ───────────────────────────────────────

  /// Re-reads the active child from prefs, rolls the daily counter over at
  /// midnight, and recomputes the lock. Call on startup and on app resume.
  void syncActiveChild() {
    final childId = _prefs.getString(AuthService.activeChildIdPrefsKey);
    if (childId == null) {
      state = ScreenTimeState.empty.copyWith(hasPin: hasPin);
      return;
    }

    // Roll over a stale day to zero so a new day starts fresh.
    if (_prefs.getString(_usedDateKey(childId)) != _today()) {
      _prefs.setInt(_usedKey(childId), 0);
      _prefs.setString(_usedDateKey(childId), _today());
    }

    final used = _prefs.getInt(_usedKey(childId)) ?? 0;
    final enabled = isEnabledFor(childId);
    final limitMinutes = limitFor(childId);
    final pin = hasPin;
    state = ScreenTimeState(
      activeChildId: childId,
      enabled: enabled,
      limitMinutes: limitMinutes,
      usedSeconds: used,
      hasPin: pin,
      locked: enabled && pin && used >= limitMinutes * 60,
    );
  }

  bool _computeLocked({bool? hasPin}) {
    final pin = hasPin ?? state.hasPin;
    if (!state.enabled || !pin || state.activeChildId == null) return false;
    return state.usedSeconds >= state.limitSeconds;
  }

  /// Advance the meter by one second. Called once per second by the gate while
  /// the app is in the foreground. No-ops while locked or not metering.
  void tick() {
    // Pick up an active-child change (switch / login / logout) without waiting
    // for an app resume. SharedPreferences reads from an in-memory cache, so
    // this per-second lookup is cheap.
    if (_prefs.getString(AuthService.activeChildIdPrefsKey) !=
        state.activeChildId) {
      syncActiveChild();
      return;
    }

    final childId = state.activeChildId;
    if (childId == null || state.locked || !state.metering) return;

    // Guard a midnight crossing while the app stayed open.
    if (_prefs.getString(_usedDateKey(childId)) != _today()) {
      _prefs.setInt(_usedKey(childId), 0);
      _prefs.setString(_usedDateKey(childId), _today());
      state = state.copyWith(usedSeconds: 0);
    }

    final used = state.usedSeconds + 1;
    final locked = used >= state.limitSeconds;
    state = state.copyWith(usedSeconds: used, locked: locked);

    if (locked || used % _persistEverySeconds == 0) _persist(childId, used);
  }

  void _persist(String childId, int used) {
    _prefs.setInt(_usedKey(childId), used);
    _prefs.setString(_usedDateKey(childId), _today());
  }

  /// Force the running total to disk — called when the app is backgrounded.
  void flush() {
    final childId = state.activeChildId;
    if (childId != null) _persist(childId, state.usedSeconds);
  }

  /// Parent override: clears the lock and grants a fresh full session by
  /// resetting today's used time to zero.
  Future<void> unlock() async {
    final childId = state.activeChildId;
    if (childId != null) {
      await _prefs.setInt(_usedKey(childId), 0);
      await _prefs.setString(_usedDateKey(childId), _today());
    }
    state = state.copyWith(usedSeconds: 0, locked: false);
  }
}

final screenTimeControllerProvider =
    StateNotifierProvider<ScreenTimeController, ScreenTimeState>((ref) {
  return ScreenTimeController(ref.watch(sharedPreferencesProvider));
});
