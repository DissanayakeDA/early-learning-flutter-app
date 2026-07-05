import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'math_dub.dart';
import '../../../core/assets/app_assets.dart';

/// Singleton background music player, started after login (see `AuthGate`)
/// so it plays behind every signed-in screen in the app, not just the
/// numeracy section it originated from, and stays silent on the auth screens.
/// Plays `bg-song.mpeg` on loop at low volume so it sits behind voice-overs
/// and game sound effects, and it automatically ducks its volume while a
/// numeracy voice-over is speaking.
///
/// The user can scale (or mute) the music with [setVolume]; the setting is
/// saved and multiplied into both the normal and ducked levels, so ducking
/// keeps working at any user volume.
class MathBgMusic {
  MathBgMusic._();

  static const _volumePrefKey = 'bg_music_volume';
  static const double _baseVolume = 0.15;
  static const double _duckedVolume = 0.02; // While a voice-over is speaking.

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
      MathDub.isSpeaking.addListener(_onSpeakChanged);
    } catch (_) {}
  }

  /// Stop the background music.
  static Future<void> stop() async {
    if (!_playing) return;
    try {
      MathDub.isSpeaking.removeListener(_onSpeakChanged);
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
    final base = MathDub.isSpeaking.value ? _duckedVolume : _baseVolume;
    return _player.setVolume(base * volume.value);
  }

  static void _onSpeakChanged() {
    _applyVolume();
  }
}
