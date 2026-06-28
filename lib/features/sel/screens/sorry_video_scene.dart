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

class SorryVideoScene extends StatefulWidget {
  const SorryVideoScene({super.key});

  @override
  State<SorryVideoScene> createState() => _SorryVideoSceneState();
}

class _SorryVideoSceneState extends State<SorryVideoScene>
    with TickerProviderStateMixin {
  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = const LocalizedText('ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?', ta: 'நீ தவறு செய்துவிட்டால் நீ என்ன செய்வாய்?', en: 'If you make a mistake, what would you do?').current;
  late final AnimationController _sparkleCtrl;
  String? _voicedAnswer; // key of answer currently being voiced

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
        ? 'assets/images/math-func/videos/englsih/sorry.mp4'
        : AppLanguageScope.code == 'ta'
            ? 'assets/images/math-func/videos/tamil/sorry.mp4'
            : 'assets/images/math-func/videos/sorry.mp4';
    _controller = VideoPlayerController.asset(videoPath)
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
        _playQuizThenAns();
      }
    } else if (_isVideoCompleted) {
      // The video has restarted (e.g. after replay) — hide the overlay.
      setState(() {
        _isVideoCompleted = false;
      });
    }
  }

  Future<void> _playQuizThenAns() async {
    if (_isTamil) {
      SelDub.playTamilFeeling('sorry.mp3');
    } else if (_isEnglish) {
      await SelDub.englishSpeakAndWait('If you make a mistake, what would you do?');
      if (!mounted || _isCorrect) return;
      // Voice each answer once
      final answers = [
        ('sorry', "I'll say sorry"),
        ('laugh', "I'll laugh"),
      ];
      for (final pair in answers) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = pair.$1);
        await SelDub.englishSpeakAndWait(pair.$2);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _voicedAnswer = null);
      }
    } else {
      await SelDub.playFileAndWait('sorry-quiz.wav');
      if (!mounted || _isCorrect) return;
      await Future.delayed(const Duration(milliseconds: 600));
      // Voice each Sinhala answer once with splash
      final answers = [('sorry', 'sorry-ans.wav')];
      for (final pair in answers) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = pair.$1);
        await SelDub.playFileAndWait(pair.$2);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _voicedAnswer = null);
      }
    }
  }

  void _togglePause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {});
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
      _voicedAnswer = null;
      if (answer == 'sorry') {
        _isCorrect = true;
        _guideText = const LocalizedText('හරිම හොඳයි! සමාව ඉල්ලන එක නියමයි.', ta: 'மிகவும் நன்று! மன்னிப்பு கேட்பது அருமை.', en: 'Very good! Saying sorry is great.').current;
        _sparkleCtrl.forward(from: 0);
        if (_isTamil) {
          SelDub.tamilVeryGood();
        } else if (_isEnglish) {
          SelDub.englishSpeak('Very good!');
        } else {
          SelDub.playFile('sorry-end.wav');
        }
      } else {
        _guideText = const LocalizedText('තව වරක් බලමු. ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?', ta: 'மீண்டும் பாருங்கள். நீ தவறு செய்துவிட்டால் நீ என்ன செய்வாய்?', en: "Let's look again. If you make a mistake, what would you do?").current;
        SelDub.oneMoreTime();
      }
    });
  }

  Future<void> _replay() async {
    SelDub.ansLoopStop();
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _voicedAnswer = null;
      _guideText = const LocalizedText('ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?', ta: 'நீ தவறு செய்துவிட்டால் நீ என்ன செய்வாய்?', en: 'If you make a mistake, what would you do?').current;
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
      activityId: 'say-sorry',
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
                            GestureDetector(
                              onTap: () {
                                if (_isEnglish) SelDub.englishSpeak('If you make a mistake, what would you do?');
                                else SelDub.playFile('sorry-quiz.wav');
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22),
                              ),
                            ),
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
                              spacing: 32,
                              runSpacing: 24,
                              children: [
                                _buildAnswerCard(
                                  key: 'sorry',
                                  imageAsset: 'assets/images/math-func/block-sorry.png',
                                  label: const LocalizedText('සමාව ඉල්ලනවා', ta: 'மன்னிப்பு கேட்பேன்', en: "I'll say sorry").current,
                                  onReplay: () {
                                    if (_isEnglish) SelDub.englishSpeak("I'll say sorry");
                                    else SelDub.playFile('sorry-ans.wav');
                                  },
                                ),
                                _buildAnswerCard(
                                  key: 'laugh',
                                  imageAsset: 'assets/images/math-func/block-laugh.png',
                                  label: const LocalizedText('හිනා වෙනවා', ta: 'சிரிப்பேன்', en: "I'll laugh").current,
                                  onReplay: () {
                                    if (_isEnglish) SelDub.englishSpeak("I'll laugh");
                                  },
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

          // Pause, Replay & Next Buttons
          Positioned(
            bottom: 8,
            right: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_isVideoCompleted) ...[
                  GestureDetector(
                    onTap: _togglePause,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.deepPurple,
                        size: 30,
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

  Widget _buildAnswerCard({
    required String key,
    required String imageAsset,
    required String label,
    required VoidCallback onReplay,
  }) {
    final isVoiced = _voicedAnswer == key;
    final isSelected = _selectedAnswer == key;
    final isCorrectSelected = _isCorrect && isSelected;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (isVoiced)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withValues(alpha: 0.7),
                    blurRadius: 24,
                    spreadRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        PhotoAnswerCard(
          imageAsset: imageAsset,
          label: label,
          isSelected: isSelected || isVoiced,
          onTap: () => _onAnswerSelected(key),
          width: 180,
          height: 220,
        ),
        if (isCorrectSelected)
          AnimatedBuilder(
            animation: _sparkleCtrl,
            builder: (context, child) => Positioned(
              top: -40 * (1 - _sparkleCtrl.value),
              child: Opacity(
                opacity: 1 - _sparkleCtrl.value,
                child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80),
              ),
            ),
          ),
        Positioned(
          left: -18,
          top: 12,
          child: GestureDetector(
            onTap: onReplay,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isVoiced ? Colors.amber : Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6)],
              ),
              child: Icon(Icons.volume_up_rounded, size: 18,
                  color: isVoiced ? Colors.white : Colors.deepPurple),
            ),
          ),
        ),
      ],
    );
  }
}
