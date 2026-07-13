import 'package:flutter/material.dart';

/// The play/pause + replay button pair used on every "Feelings" (SEL) video
/// scene — e.g. `features/sel/screens/calm_down_video_scene.dart` — reused
/// here so every other video screen in the app (Stories, Little Explorer)
/// shares that exact look: a 68x68 white circle with a deepPurple play/pause
/// icon, a 12px gap, then a 68x68 white circle with an orange replay icon,
/// both icons sized 34.
class VideoPlayPauseReplayButtons extends StatelessWidget {
  const VideoPlayPauseReplayButtons({
    super.key,
    required this.isPlaying,
    required this.onTogglePlay,
    required this.onReplay,
    this.showPlayPause = true,
  });

  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final VoidCallback onReplay;

  /// Hide the play/pause button once the clip has finished — matches the
  /// SEL scenes, which only offer Replay (and "next") after completion.
  final bool showPlayPause;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPlayPause) ...[
          GestureDetector(
            onTap: onTogglePlay,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.deepPurple,
                size: 34,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        GestureDetector(
          onTap: onReplay,
          child: Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.replay_rounded,
              color: Colors.orange,
              size: 34,
            ),
          ),
        ),
      ],
    );
  }
}
