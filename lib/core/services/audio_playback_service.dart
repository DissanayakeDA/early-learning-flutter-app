import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioPlaybackProvider = Provider<AudioPlaybackService>((ref) {
  return AudioPlaybackService();
});

class AudioPlaybackService {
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
      await _player.play(AssetSource(relativePath));
    } catch (e) {
      print("Error playing audio: $e");
    }
  }
  
  Future<void> stop() async {
    await _player.stop();
  }

  void dispose() {
    _player.dispose();
  }
}
