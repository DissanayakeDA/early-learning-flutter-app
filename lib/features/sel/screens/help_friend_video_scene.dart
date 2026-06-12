import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../widgets/photo_answer_card.dart';

class HelpFriendVideoScene extends StatefulWidget {
  const HelpFriendVideoScene({super.key});

  @override
  State<HelpFriendVideoScene> createState() => _HelpFriendVideoSceneState();
}

class _HelpFriendVideoSceneState extends State<HelpFriendVideoScene> with TickerProviderStateMixin {
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = 'යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?';
  late final AnimationController _sparkleCtrl;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _sparkleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _controller = VideoPlayerController.asset('assets/images/math-func/videos/help.mp4')
      ..initialize().then((_) {
        // Ensure the first frame is shown after the video is initialized
        setState(() {});
        _controller.play();
      });

    _controller.addListener(_videoListener);
  }

  void _videoListener() {
    if (_controller.value.position == _controller.value.duration && _controller.value.duration > Duration.zero) {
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
    _sparkleCtrl.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect) return;

    setState(() {
      _selectedAnswer = answer;
      if (answer == 'help') {
        _isCorrect = true;
        _guideText = 'හරිම හොඳයි! යාළුවාට උදව් කරන එක නියමයි.';
        _sparkleCtrl.forward(from: 0);
      } else {
        _guideText = 'තව වරක් බලමු. යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?';
      }
    });
  }

  Future<void> _replay() async {
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _guideText = 'යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?';
      _sparkleCtrl.reset();
    });
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  void _finish() {
    Navigator.of(context).popUntil((route) => route.isFirst);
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

          // Question overlay after video ends
          if (_isVideoCompleted)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.4),
                  child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          MascotGuide(
                            text: _guideText,
                            imageAsset: null,
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 24,
                            runSpacing: 24,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  PhotoAnswerCard(
                                    imageAsset: 'assets/images/math-func/fell-help.png',
                                    label: 'උදව් කරනවා',
                                    isSelected: _selectedAnswer == 'help',
                                    onTap: () => _onAnswerSelected('help'),
                                    width: 180,
                                    height: 220,
                                  ),
                                  if (_isCorrect)
                                    AnimatedBuilder(
                                      animation: _sparkleCtrl,
                                      builder: (context, child) {
                                        return Positioned(
                                          top: -40 * (1 - _sparkleCtrl.value),
                                          child: Opacity(
                                            opacity: 1 - _sparkleCtrl.value,
                                            child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80),
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                              PhotoAnswerCard(
                                imageAsset: 'assets/images/math-func/fell-run.png',
                                label: 'උදව් නොකර දුවනවා',
                                isSelected: _selectedAnswer == 'run',
                                onTap: () => _onAnswerSelected('run'),
                                width: 180,
                                height: 220,
                              ),
                              PhotoAnswerCard(
                                imageAsset: 'assets/images/math-func/fell-laugh.png',
                                label: 'සිනාසෙනවා',
                                isSelected: _selectedAnswer == 'laugh',
                                onTap: () => _onAnswerSelected('laugh'),
                                width: 180,
                                height: 220,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ),
            ),

          // Replay & Next Buttons
          Positioned(
            bottom: 24,
            right: 24,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _replay,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.replay_rounded,
                      color: Colors.orange,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                if (_isVideoCompleted && _isCorrect)
                  SharedNextButton(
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
