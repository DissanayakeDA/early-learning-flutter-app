import 'package:audioplayers/audioplayers.dart';

import '../../../../core/assets/app_assets.dart';

/// Fire-and-forget short sound-effect player.
///
/// Each call spins up its own short-lived [AudioPlayer] so a one-shot cue
/// (like a "success" chime or a "wrong" buzz) never fights with any other
/// sound already playing (e.g. the looping sand-drawing sound), and cleans
/// itself up automatically once the clip finishes.
class SfxPlayer {
  SfxPlayer._();

  static Future<void> playOnce(String assetPath, {double volume = 1.0}) async {
    final player = AudioPlayer();
    try {
      await player.setReleaseMode(ReleaseMode.release);
      player.onPlayerComplete.listen((_) => player.dispose());
      await player.play(AppAssets.audioSource(assetPath), volume: volume);
    } catch (_) {
      player.dispose();
    }
  }
}
