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

class VideoQuestionAnswer {
  const VideoQuestionAnswer({
    required this.key,
    required this.imageAsset,
    required this.label,
    required this.isCorrect,
    this.audioSinhala,
    this.audioTamil,
    this.audioEnglish,
  });

  final String key;
  final String imageAsset;
  final String label;
  final bool isCorrect;

  /// Per-answer Sinhala audio clip (filename under `assets/images/math-func/audio/`).
  final String? audioSinhala;

  /// Per-answer Tamil audio clip (filename under `assets/images/math-func/audio-tamil/feelings/`).
  final String? audioTamil;

  /// Per-answer English TTS text.
  final String? audioEnglish;
}

/// Plays a video, then shows a question with photo answer cards once it ends.
/// Used by the "Kind Words" (කරුණාවන්ත වචන) activities.
class VideoQuestionScene extends StatefulWidget {
  const VideoQuestionScene({
    super.key,
    required this.videoAsset,
    required this.questionText,
    required this.correctFeedbackText,
    required this.incorrectFeedbackText,
    required this.answers,
    required this.activityId,
    this.quizAudio,
    this.ansLoopAudio,
    this.endAudio,
    this.tamilQuizAudio,
    this.tamilQuizAudio2,
  });

  final String videoAsset;
  final String questionText;
  final String correctFeedbackText;
  final String incorrectFeedbackText;
  final List<VideoQuestionAnswer> answers;

  /// SEL activity id used to record heart-point progress on completion.
  final String activityId;

  final String? quizAudio;
  final String? ansLoopAudio;
  final String? endAudio;
  final String? tamilQuizAudio;
  final String? tamilQuizAudio2;

  @override
  State<VideoQuestionScene> createState() => _VideoQuestionSceneState();
}

class _VideoQuestionSceneState extends State<VideoQuestionScene>
    with TickerProviderStateMixin {
  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  late String _guideText;
  late final AnimationController _sparkleCtrl;

  // Splash highlight: which answer key is currently being voiced
  String? _voicedAnswer;

  @override
  void initState() {
    super.initState();
    _guideText = widget.questionText;
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    final resolvedVideo = _isEnglish
        ? widget.videoAsset.replaceFirst('videos/', 'videos/englsih/')
        : _isTamil
            ? widget.videoAsset.replaceFirst('videos/', 'videos/tamil/')
            : widget.videoAsset;
    _controller = VideoPlayerController.asset(resolvedVideo)
      ..initialize().then((_) {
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
        _playQuizThenAns();
      }
    }
  }

  Future<void> _playQuizThenAns() async {
    if (_isTamil && widget.tamilQuizAudio != null) {
      await SelDub.playTamilFeelingAndWait(widget.tamilQuizAudio!);
      if (widget.tamilQuizAudio2 != null && mounted && !_isCorrect) {
        SelDub.playTamilFeeling(widget.tamilQuizAudio2!);
      }
      return;
    }
    final quizFile = widget.quizAudio;
    final ansFile = widget.ansLoopAudio;
    if (quizFile == null || ansFile == null) return;

    // Play quiz audio first
    await SelDub.playFileAndWait(quizFile);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted || _isCorrect) return;

    // Play each answer's audio with a splash highlight
    for (final answer in widget.answers) {
      if (!mounted || _isCorrect) break;
      if (answer.audioSinhala != null) {
        setState(() => _voicedAnswer = answer.key);
        await SelDub.playFileAndWait(answer.audioSinhala!);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _voicedAnswer = null);
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    _sparkleCtrl.dispose();
    SelDub.ansLoopStop();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _onAnswerSelected(VideoQuestionAnswer answer) {
    if (_isCorrect) return;

    SelDub.ansLoopStop();
    setState(() {
      _selectedAnswer = answer.key;
      _voicedAnswer = null;
      if (answer.isCorrect) {
        _isCorrect = true;
        _guideText = widget.correctFeedbackText;
        _sparkleCtrl.forward(from: 0);
        if (_isEnglish) {
          SelDub.englishSpeak(widget.correctFeedbackText);
        } else if (_isTamil) {
          SelDub.tamilVeryGood();
        } else if (widget.endAudio != null) {
          SelDub.playFile(widget.endAudio!);
        }
      } else {
        _guideText = widget.incorrectFeedbackText;
        if (_isEnglish) {
          SelDub.englishSpeak(widget.incorrectFeedbackText);
        } else {
          SelDub.oneMoreTime();
        }
      }
    });
  }

  /// Replay a specific answer's audio via the per-answer speaker icon.
  Future<void> _replayAnswerAudio(VideoQuestionAnswer answer) async {
    if (_isEnglish && answer.audioEnglish != null) {
      SelDub.englishSpeak(answer.audioEnglish!);
    } else if (_isTamil && answer.audioTamil != null) {
      SelDub.playTamilFeeling(answer.audioTamil!);
    } else if (answer.audioSinhala != null) {
      SelDub.playFile(answer.audioSinhala!);
    } else {
      SelDub.playFile(widget.ansLoopAudio ?? '');
    }
  }

  Future<void> _replay() async {
    SelDub.ansLoopStop();
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _voicedAnswer = null;
      _guideText = widget.questionText;
      _sparkleCtrl.reset();
    });
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  void _togglePause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {});
  }

  /// "kind-words-ask" and "kind-words-thanks" live inside the kind words hub
  void _goBack(BuildContext context) {
    if (widget.activityId.startsWith('kind-words-')) {
      backToKindWordsHome(context);
    } else {
      backToFeelingsHome(context);
    }
  }

  final DateTime _startedAt = DateTime.now();

  void _finish() {
    awardSelHeartPoints(
      context,
      activityId: widget.activityId,
      onBackToHome: () => _goBack(context),
      durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _controller.value.isPlaying;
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
                onTap: () => _goBack(context),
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
                        // Question with speaker icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Speaker icon for question
                            GestureDetector(
                              onTap: () {
                                if (_isEnglish) {
                                  SelDub.englishSpeak(widget.questionText);
                                } else {
                                  SelDub.replayQuizAudio();
                                }
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.volume_up_rounded,
                                    color: Colors.white, size: 22),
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
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 84),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 24,
                                runSpacing: 24,
                                children: [
                                  for (final answer in widget.answers)
                                    _buildAnswerWithSpeaker(answer),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Replay, Pause & Next Buttons
          Positioned(
            bottom: 8,
            right: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pause/Resume button (only while video playing)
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
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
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

  Widget _buildAnswerWithSpeaker(VideoQuestionAnswer answer) {
    final isVoiced = _voicedAnswer == answer.key;
    final isSelected = _selectedAnswer == answer.key;
    final isCorrectSelected = _isCorrect && isSelected;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // Splash highlight ring when being voiced
        if (isVoiced)
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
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
          imageAsset: answer.imageAsset,
          label: answer.label,
          isSelected: isSelected || isVoiced,
          onTap: () => _onAnswerSelected(answer),
          width: 180,
          height: 220,
        ),
        // Sparkle on correct answer
        if (isCorrectSelected)
          AnimatedBuilder(
            animation: _sparkleCtrl,
            builder: (context, child) {
              return Positioned(
                top: -40 * (1 - _sparkleCtrl.value),
                child: Opacity(
                  opacity: 1 - _sparkleCtrl.value,
                  child: const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 80),
                ),
              );
            },
          ),
        // Speaker icon on the left side of the card
        Positioned(
          left: -18,
          top: 12,
          child: GestureDetector(
            onTap: () => _replayAnswerAudio(answer),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isVoiced ? Colors.amber : Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 6,
                  )
                ],
              ),
              child: Icon(
                Icons.volume_up_rounded,
                size: 18,
                color: isVoiced ? Colors.white : Colors.deepPurple,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
