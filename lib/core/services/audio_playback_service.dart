import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../assets/app_assets.dart';
import '../audio/media_focus.dart';

final audioPlaybackProvider = Provider<AudioPlaybackService>((ref) {
  return AudioPlaybackService();
});

class AudioPlaybackService {
  AudioPlaybackService() {
    // Mute the background music while this service plays voice-over / narration
    // (e.g. story-page narration).
    MediaFocus.bindAudioPlayer(_player, tag: this);
  }

  final AudioPlayer _player = AudioPlayer();

  Stream<void> get onPlayerComplete => _player.onPlayerComplete;

  /// Plays an audio file from the assets directory (e.g., 'audio/story_01/prompt.mp3')
  Future<void> playAssetAudio(String assetPath) async {
    try {
      await _player.stop();
      // audioplayers expects path relative to 'assets/' by default with AssetSource
      // If passing 'assets/audio/voice.mp3', we should pass 'audio/voice.mp3'
      final relativePath = assetPath.startsWith('assets/')
          ? assetPath.replaceFirst('assets/', '')
          : assetPath;
      await _player.setAudioContext(AudioContext(
        iOS: AudioContextIOS(
          options: {AVAudioSessionOptions.mixWithOthers},
        ),
        android: AudioContextAndroid(
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
      await _player.play(AppAssets.audioSource(relativePath));
    } catch (e) {
      print("Error playing audio: $e");
    }
  }

  /// Sets the playback speed for whatever plays next (1.0 = normal speed).
  Future<void> setPlaybackRate(double rate) async {
    try {
      await _player.setPlaybackRate(rate);
    } catch (e) {
      print("Error setting playback rate: $e");
    }
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.resume();
  }

  void dispose() {
    _player.dispose();
  }
}
