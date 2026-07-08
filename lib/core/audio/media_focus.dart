import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// Tracks whether any "foreground" voice-over or video is currently playing so
/// the app-wide background music ([MathBgMusic]) can mute itself while a child
/// listens to narration or watches a clip, then restore afterwards.
///
/// Anything that plays *voice* or *video* registers here; short game
/// sound-effects (taps, pops, dings on dedicated SFX players) deliberately do
/// **not**, so the music isn't constantly pumping during play.
///
/// Every contributor is released automatically:
///  * audio players release when they stop/complete or are disposed (their
///    event stream closes),
///  * video controllers release when paused/finished, and a watchdog releases
///    them if the controller is disposed mid-play (its position ticks stop),
///  * boolean "speaking" flags release when they flip back to false,
///  * manual [acquire]/[release] holders (e.g. text-to-speech) balance out.
class MediaFocus {
  MediaFocus._();

  /// True while at least one voice-over or video is playing. Listen to this to
  /// duck/mute other audio.
  static final ValueNotifier<bool> active = ValueNotifier(false);

  static final Set<Object> _holders = <Object>{};
  static Timer? _releaseTimer;

  /// Short grace period so two back-to-back clips (e.g. a quiz prompt followed
  /// by its answer prompt) don't briefly un-mute the music in the gap between.
  static const Duration _releaseGrace = Duration(milliseconds: 350);

  static void _acquire(Object token) {
    if (_holders.add(token)) _recompute();
  }

  static void _release(Object token) {
    if (_holders.remove(token)) _recompute();
  }

  static void _recompute() {
    if (_holders.isNotEmpty) {
      _releaseTimer?.cancel();
      _releaseTimer = null;
      if (!active.value) active.value = true;
    } else {
      _releaseTimer?.cancel();
      _releaseTimer = Timer(_releaseGrace, () {
        _releaseTimer = null;
        if (_holders.isEmpty) active.value = false;
      });
    }
  }

  /// Bridge a boolean "is speaking" flag (e.g. `MathDub.isSpeaking`). The music
  /// mutes while the flag is true. [token] identifies this source.
  static void bindFlag(ValueListenable<bool> flag, Object token) {
    void update() => flag.value ? _acquire(token) : _release(token);
    flag.addListener(update);
    update();
  }

  /// Bridge an audioplayers [AudioPlayer] used for voice-over / narration. Do
  /// NOT pass short sound-effect players. Safe for both singleton players and
  /// per-widget players — the token is released when the player is disposed and
  /// its event stream closes.
  static void bindAudioPlayer(AudioPlayer player, {Object? tag}) {
    final token = tag ?? player;
    player.onPlayerStateChanged.listen(
      (state) {
        if (state == PlayerState.playing) {
          _acquire(token);
        } else {
          _release(token); // paused / stopped / completed / disposed
        }
      },
      onError: (_) => _release(token),
      onDone: () => _release(token),
      cancelOnError: false,
    );
  }

  /// Bridge a [VideoPlayerController]. Mutes the music while the video plays and
  /// releases when it pauses, finishes, or the scene disposes the controller.
  static void bindVideoController(VideoPlayerController controller) {
    final Object token = controller;
    Timer? watchdog;
    void stopWatchdog() {
      watchdog?.cancel();
      watchdog = null;
    }

    controller.addListener(() {
      if (controller.value.isPlaying) {
        _acquire(token);
        // While playing, the controller ticks its position roughly every
        // 500ms. If those ticks stop (the scene disposed the controller
        // mid-play), this watchdog releases the hold so the music can't stay
        // muted forever.
        stopWatchdog();
        watchdog = Timer(const Duration(seconds: 2), () => _release(token));
      } else {
        stopWatchdog();
        _release(token);
      }
    });
  }

  /// Creates an [AudioPlayer] for voice-over / narration that is already bound
  /// to this tracker, so the background music mutes while it plays. Use for a
  /// player that plays voice prompts (not a dedicated sound-effects player).
  static AudioPlayer voicePlayer() {
    final player = AudioPlayer();
    bindAudioPlayer(player);
    return player;
  }

  /// Manually acquire a hold for a source that doesn't fit the helpers above
  /// (e.g. a text-to-speech engine). Must be balanced with [release].
  static void acquire(Object token) => _acquire(token);

  /// Release a hold taken with [acquire].
  static void release(Object token) => _release(token);
}
