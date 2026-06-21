import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playAsset(String assetPath) async {
    try {
      await _player.stop();
      final sourcePath = assetPath.replaceFirst('assets/', '');
      await _player.play(AssetSource(sourcePath));
    } catch (error) {
      debugPrint('Audio fallback: $error');
      await SystemSound.play(SystemSoundType.click);
    }
  }


  Future<void> playDeviceFile(String path) async {
    try {
      await _player.stop();
      await _player.play(DeviceFileSource(path));
    } catch (error) {
      debugPrint('Recorded audio fallback: $error');
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> stop() async => _player.stop();
}
