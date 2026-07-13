import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/audio/media_focus.dart';
import 'dart:async';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';

// class AudioService {
//   AudioService._() {
//     // Mute the background music while these pre-reading prompts play.
//     MediaFocus.bindAudioPlayer(_player, tag: 'preReadingAudio');
//   }
//   static final AudioService instance = AudioService._();

//   final AudioPlayer _player = AudioPlayer();

//   Future<void> playAsset(String assetPath, {Duration? maxDuration}) async {
//     try {
//       await _player.stop();
//       final effectiveMaxDuration = maxDuration ?? (assetPath.endsWith('dog_bark.wav') ? const Duration(seconds: 4) : null);
//       // AppAssets picks the bundled copy when the clip ships in the app,
//       // otherwise streams (or plays the preloaded cache file) from CloudFront.
//       await _playAndWait(AppAssets.audioSource(assetPath), maxDuration: effectiveMaxDuration);
//     } catch (error) {
//       debugPrint('Audio fallback: $error');
//       await SystemSound.play(SystemSoundType.click);
//     }
//   }

//   Future<void> playDeviceFile(String path) async {
//     try {
//       await _player.stop();
//       await _playAndWait(DeviceFileSource(path));
//     } catch (error) {
//       debugPrint('Recorded audio fallback: $error');
//       await SystemSound.play(SystemSoundType.click);
//     }
//   }

//   Future<void> _playAndWait(Source source, {Duration? maxDuration}) async {
//     final completer = Completer<void>();
//     late final StreamSubscription<void> subscription;
//     Timer? safetyTimer;
//     bool reachedLimit = false;

//     subscription = _player.onPlayerComplete.listen((_) {
//       if (!completer.isCompleted) completer.complete();
//     });

//     try {
//       await _player.play(source);
//       final limit = maxDuration ?? const Duration(seconds: 8);
//       safetyTimer = Timer(limit, () {
//         reachedLimit = true;
//         if (!completer.isCompleted) completer.complete();
//       });
//       await completer.future;
//       if (reachedLimit) await _player.stop();
//     } finally {
//       safetyTimer?.cancel();
//       await subscription.cancel();
//     }
//   }

//   Future<void> stop() async => _player.stop();
// }


class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playAsset(String assetPath, {Duration? maxDuration}) async {
    try {
      await _player.stop();
      final effectiveMaxDuration = maxDuration ?? (assetPath.endsWith('dog_bark.wav') ? const Duration(seconds: 4) : null);
      // AppAssets picks the bundled copy when the clip ships in the app,
      // otherwise streams (or plays the preloaded cache file) from CloudFront.
      await _playAndWait(AppAssets.audioSource(assetPath), maxDuration: effectiveMaxDuration);
    } catch (error) {
      debugPrint('Audio fallback: $error');
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> playDeviceFile(String path) async {
    try {
      await _player.stop();
      await _playAndWait(DeviceFileSource(path));
    } catch (error) {
      debugPrint('Recorded audio fallback: $error');
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> _playAndWait(Source source, {Duration? maxDuration}) async {
    final completer = Completer<void>();
    late final StreamSubscription<void> subscription;
    Timer? safetyTimer;
    bool reachedLimit = false;

    subscription = _player.onPlayerComplete.listen((_) {
      if (!completer.isCompleted) completer.complete();
    });

    try {
      await _player.play(source);
      final limit = maxDuration ?? const Duration(seconds: 8);
      safetyTimer = Timer(limit, () {
        reachedLimit = true;
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future;
      if (reachedLimit) await _player.stop();
    } finally {
      safetyTimer?.cancel();
      await subscription.cancel();
    }
  }

  Future<void> stop() async => _player.stop();
}
