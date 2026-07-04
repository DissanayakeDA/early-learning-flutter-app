import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../widgets/sel_completion.dart';
import '../../../core/assets/app_assets.dart';

class CalmDownVideoScene extends StatefulWidget {
  const CalmDownVideoScene({super.key});

  @override
  State<CalmDownVideoScene> createState() => _CalmDownVideoSceneState();
}

class _CalmDownVideoSceneState extends State<CalmDownVideoScene>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _isVideoCompleted = false;

  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Await the orientation change before initializing the video — on real
    // devices the physical rotation is slower than on an emulator, so
    // starting playback immediately can leave the first frames rendering
    // while the device is still in portrait.
    SystemChrome.setPreferredOrientations(_landscape).then((_) {
      if (!mounted) return;
      final videoPath = AppLanguageScope.code == 'en'
          ? 'assets/images/math-func/videos/englsih/breathing.mp4'
          : AppLanguageScope.code == 'ta'
              ? 'assets/images/math-func/videos/tamil/breathing.mp4'
              : 'assets/images/math-func/videos/breathing.mp4';
      final controller = AppAssets.videoController(videoPath);
      controller.addListener(_videoListener);
      controller.initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        controller.play();
      });
      setState(() => _controller = controller);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Some Android devices fire inactive/resumed transitions during video
    // playback (audio focus, surface changes). Re-assert landscape so a
    // stray resume event from elsewhere in the app can't flip us back to
    // portrait while this screen is still the one on screen.
    if (state == AppLifecycleState.resumed &&
        mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      SystemChrome.setPreferredOrientations(_landscape);
    }
  }

  void _videoListener() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.position == controller.value.duration &&
        controller.value.duration > Duration.zero) {
      if (!_isVideoCompleted) {
        controller.pause();
        setState(() {
          _isVideoCompleted = true;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> _replay() async {
    final controller = _controller;
    if (controller == null) return;
    controller.removeListener(_videoListener);
    setState(() {
      _isVideoCompleted = false;
    });
    await controller.seekTo(Duration.zero);
    controller.addListener(_videoListener);
    await controller.play();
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
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full Screen Video Player
          if (controller != null && controller.value.isInitialized)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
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
                if (!_isVideoCompleted && controller != null) ...[
                  GestureDetector(
                    onTap: () {
                      if (controller.value.isPlaying) {
                        controller.pause();
                      } else {
                        controller.play();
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
                        controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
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
