import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/audio/media_focus.dart';

/// Singleton background music player, started after login (see `AuthGate`)
/// so it plays behind every signed-in screen in the app, not just the
/// numeracy section it originated from, and stays silent on the auth screens.
/// Plays `bg-song.mpeg` on loop at low volume so it sits behind voice-overs
/// and game sound effects, and it automatically **mutes** itself whenever
/// another voice-over or video is playing anywhere in the app (tracked by
/// [MediaFocus]), so narration and clips are never drowned out.
///
/// The user can scale (or mute) the music with [setVolume]; the setting is
/// saved and multiplied into the playing level, so the user volume keeps
/// working alongside the automatic muting.
class MathBgMusic {
  MathBgMusic._();

  static const _volumePrefKey = 'bg_music_volume';
  static const double _baseVolume = 0.15;

  static final AudioPlayer _player = AudioPlayer()
    ..setReleaseMode(ReleaseMode.loop);

  static bool _playing = false;

  /// User-set music volume, 0.0 (muted) to 1.0 (full). Observable so the
  /// settings slider can rebuild when it changes.
  static final ValueNotifier<double> volume = ValueNotifier(1.0);

  /// Start the background music if not already playing.
  static Future<void> start() async {
    if (_playing) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      volume.value = (prefs.getDouble(_volumePrefKey) ?? 1.0).clamp(0.0, 1.0);
      await _applyVolume();
      await _player.play(AppAssets.audioSource('images/math-func/audio/bg-song.mpeg'));
      _playing = true;
      MediaFocus.active.addListener(_onFocusChanged);
    } catch (_) {}
  }

  /// Stop the background music.
  static Future<void> stop() async {
    if (!_playing) return;
    try {
      MediaFocus.active.removeListener(_onFocusChanged);
      await _player.stop();
      _playing = false;
    } catch (_) {}
  }

  /// Set the user music volume (0.0–1.0), apply it immediately, and persist it
  /// for the next launch.
  static Future<void> setVolume(double value) async {
    volume.value = value.clamp(0.0, 1.0);
    try {
      await _applyVolume();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_volumePrefKey, volume.value);
    } catch (_) {}
  }

  static Future<void> _applyVolume() {
    // Mute entirely while any other voice-over or video is playing; otherwise
    // play at the user-scaled background level.
    final base = MediaFocus.active.value ? 0.0 : _baseVolume;
    return _player.setVolume(base * volume.value);
  }

  static void _onFocusChanged() {
    _applyVolume();
  }
}
