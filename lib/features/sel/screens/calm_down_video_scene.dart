import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../widgets/sel_completion.dart';

class CalmDownVideoScene extends StatefulWidget {
  const CalmDownVideoScene({super.key});

  @override
  State<CalmDownVideoScene> createState() => _CalmDownVideoSceneState();
}

class _CalmDownVideoSceneState extends State<CalmDownVideoScene> {
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    final videoPath = AppLanguageScope.code == 'en'
        ? 'assets/images/math-func/videos/englsih/breathing.mp4'
        : AppLanguageScope.code == 'ta'
            ? 'assets/images/math-func/videos/tamil/breathing.mp4'
            : 'assets/images/math-func/videos/breathing.mp4';
    _controller = VideoPlayerController.asset(videoPath)
      ..initialize().then((_) {
        // Ensure the first frame is shown after the video is initialized
        setState(() {});
        _controller.play();
      });

    _controller.addListener(_videoListener);
  }

  void _videoListener() {
    if (_controller.value.position == _controller.value.duration &&
        _controller.value.duration > Duration.zero) {
      if (!_isVideoCompleted) {
        _controller.pause();
        setState(() {
          _isVideoCompleted = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  Future<void> _replay() async {
    _controller.removeListener(_videoListener);
    setState(() {
      _isVideoCompleted = false;
    });
    await _controller.seekTo(Duration.zero);
    _controller.addListener(_videoListener);
    await _controller.play();
  }

  /// When the child opened this scene — reported as time spent to the parent
  /// progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();

  void _finish() {
    awardSelHeartPoints(
      context,
      activityId: 'calm-down',
      onBackToHome: () => backToFeelingsHome(context),
      durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full Screen Video Player
          if (_controller.value.isInitialized)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            )
          else
            const Positioned.fill(
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),

          // Back button
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => backToFeelingsHome(context),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 28),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 8,
            right: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_isVideoCompleted) ...[
                  GestureDetector(
                    onTap: () {
                      if (_controller.value.isPlaying) {
                        _controller.pause();
                      } else {
                        _controller.play();
                      }
                      setState(() {});
                    },
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.deepPurple,
                        size: 34,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                GestureDetector(
                  onTap: _replay,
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
                const SizedBox(width: 16),
                if (_isVideoCompleted)
                  SharedNextButton(
                    size: 68,
                    onPressed: _finish,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
