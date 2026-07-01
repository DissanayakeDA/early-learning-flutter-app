import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_completion.dart';
import '../widgets/sel_dub.dart';
import '../../../core/assets/app_assets.dart';

class HelpFriendVideoScene extends StatefulWidget {
  const HelpFriendVideoScene({super.key});

  @override
  State<HelpFriendVideoScene> createState() => _HelpFriendVideoSceneState();
}

class _HelpFriendVideoSceneState extends State<HelpFriendVideoScene>
    with TickerProviderStateMixin {
  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = const LocalizedText('යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?', ta: 'நண்பன் விழுந்தால் நீ என்ன செய்வாய்?', en: 'If your friend falls, what would you do?').current;
  late final AnimationController _sparkleCtrl;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    final videoPath = AppLanguageScope.code == 'en'
        ? 'assets/images/math-func/videos/englsih/help.mp4'
        : AppLanguageScope.code == 'ta'
            ? 'assets/images/math-func/videos/tamil/help.mp4'
            : 'assets/images/math-func/videos/help.mp4';
    _controller = AppAssets.videoController(videoPath)
          ..initialize().then((_) {
            // Ensure the first frame is shown after the video is initialized
            setState(() {});
            _controller.play();
          });

    _controller.addListener(_videoListener);
  }

  void _videoListener() {
    final position = _controller.value.position;
    final duration = _controller.value.duration;
    if (duration <= Duration.zero) return;

    if (position >= duration) {
      if (!_isVideoCompleted) {
        _controller.pause();
        setState(() {
          _isVideoCompleted = true;
        });
        _playQuizThenAnsLoop();
      }
    } else if (_isVideoCompleted) {
      // The video has restarted (e.g. after replay) — hide the overlay.
      setState(() {
        _isVideoCompleted = false;
      });
    }
  }

  void _playQuizThenAnsLoop() {
    if (_isTamil) {
      SelDub.playTamilFeeling('help-friend-fell.mp3');
    } else if (_isEnglish) {
      SelDub.englishSpeak('If your friend falls, what would you do?');
    } else {
      SelDub.quizThenAnsLoop(
        quizFile: 'help-quiz.wav',
        ansLoopFile: 'help-ans.wav',
        isCorrect: () => _isCorrect,
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    _sparkleCtrl.dispose();
    SelDub.ansLoopStop();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect) return;

    SelDub.ansLoopStop();
    setState(() {
      _selectedAnswer = answer;
      if (answer == 'help') {
        _isCorrect = true;
        _guideText = const LocalizedText('හරිම හොඳයි! යාළුවාට උදව් කරන එක නියමයි.', ta: 'மிகவும் நன்று! நண்பனுக்கு உதவுவது அருமை.', en: 'Very good! Helping your friend is great.').current;
        _sparkleCtrl.forward(from: 0);
        if (_isTamil) {
          SelDub.tamilVeryGood();
        } else if (_isEnglish) {
          SelDub.englishSpeak('Very good!');
        } else {
          SelDub.playFile('help-end.wav');
        }
      } else {
        _guideText = const LocalizedText('තව වරක් බලමු. යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?', ta: 'மீண்டும் பாருங்கள். நண்பன் விழுந்தால் நீ என்ன செய்வாய்?', en: "Let's look again. If your friend falls, what would you do?").current;
        SelDub.oneMoreTime();
        Future.delayed(const Duration(milliseconds: 2500), () {
          if (mounted && !_isCorrect && !_isTamil && !_isEnglish) SelDub.playLoopFile('help-ans.wav');
        });
      }
    });
  }

  Future<void> _replay() async {
    SelDub.ansLoopStop();
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _guideText = const LocalizedText('යාළුවා වැටුණා නම් ඔයා මොකද කරන්නේ?', ta: 'நண்பன் விழுந்தால் நீ என்ன செய்வாய்?', en: 'If your friend falls, what would you do?').current;
      _sparkleCtrl.reset();
    });
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  /// When the child opened this scene — reported as time spent to the parent
  /// progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();

  void _finish() {
    awardSelHeartPoints(
      context,
      activityId: 'help-friend',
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
                                      imageAsset:
                                          'assets/images/math-func/fell-help.png',
                                      label: const LocalizedText('උදව් කරනවා', ta: 'உதவுவேன்', en: "I'll help").current,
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
                                              child: const Icon(
                                                  Icons.star_rounded,
                                                  color: Colors.amber,
                                                  size: 80),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                                PhotoAnswerCard(
                                  imageAsset:
                                      'assets/images/math-func/fell-run.png',
                                  label: const LocalizedText('උදව් නොකර දුවනවා', ta: 'உதவாமல் ஓடுவேன்', en: "I'll run away without helping").current,
                                  isSelected: _selectedAnswer == 'run',
                                  onTap: () => _onAnswerSelected('run'),
                                  width: 180,
                                  height: 220,
                                ),
                                PhotoAnswerCard(
                                  imageAsset:
                                      'assets/images/math-func/fell-laugh.png',
                                  label: const LocalizedText('සිනාසෙනවා', ta: 'சிரிப்பேன்', en: "I'll laugh").current,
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
            bottom: 8,
            right: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                if (_isVideoCompleted && _isCorrect)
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
