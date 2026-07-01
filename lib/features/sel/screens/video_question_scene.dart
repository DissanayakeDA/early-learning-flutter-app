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

class VideoQuestionAnswer {
  const VideoQuestionAnswer({
    required this.key,
    required this.imageAsset,
    required this.label,
    required this.isCorrect,
  });

  final String key;
  final String imageAsset;
  final String label;
  final bool isCorrect;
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

  /// Optional dub clips (filenames under `assets/images/math-func/audio/`).
  /// When provided, [quizAudio] plays once the video ends, then after a
  /// short pause [ansLoopAudio] loops until an answer is selected. A wrong
  /// answer plays `one-more-time.wav` before the loop resumes; the correct
  /// answer plays [endAudio].
  final String? quizAudio;
  final String? ansLoopAudio;
  final String? endAudio;

  /// Tamil quiz audio clip (filename under the Tamil feelings folder).
  /// Played via [SelDub.playTamilFeeling] when Tamil is the active language.
  final String? tamilQuizAudio;

  /// Optional second Tamil quiz audio clip, played after [tamilQuizAudio].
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
    _controller = AppAssets.videoController(resolvedVideo)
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
        _playQuizThenAnsLoop();
      }
    }
  }

  void _playQuizThenAnsLoop() {
    if (_isTamil && widget.tamilQuizAudio != null) {
      SelDub.playTamilFeelingAndWait(widget.tamilQuizAudio!).then((_) {
        if (widget.tamilQuizAudio2 != null && mounted && !_isCorrect) {
          SelDub.playTamilFeeling(widget.tamilQuizAudio2!);
        }
      });
      return;
    }
    final quizFile = widget.quizAudio;
    final ansLoopFile = widget.ansLoopAudio;
    if (quizFile == null || ansLoopFile == null) return;
    SelDub.quizThenAnsLoop(
      quizFile: quizFile,
      ansLoopFile: ansLoopFile,
      isCorrect: () => _isCorrect,
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    _sparkleCtrl.dispose();
    if (widget.ansLoopAudio != null) SelDub.ansLoopStop();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _onAnswerSelected(VideoQuestionAnswer answer) {
    if (_isCorrect) return;

    final hasDub = widget.quizAudio != null && widget.ansLoopAudio != null;
    if (hasDub) SelDub.ansLoopStop();
    setState(() {
      _selectedAnswer = answer.key;
      if (answer.isCorrect) {
        _isCorrect = true;
        _guideText = widget.correctFeedbackText;
        _sparkleCtrl.forward(from: 0);
        if (_isEnglish) {
          SelDub.englishSpeak(widget.correctFeedbackText);
        } else if (_isTamil) {
          SelDub.tamilVeryGood();
        } else if (hasDub && widget.endAudio != null) {
          SelDub.playFile(widget.endAudio!);
        }
      } else {
        _guideText = widget.incorrectFeedbackText;
        if (_isEnglish) {
          SelDub.englishSpeak(widget.incorrectFeedbackText);
        } else if (hasDub) {
          SelDub.oneMoreTime();
          Future.delayed(const Duration(milliseconds: 2500), () {
            if (mounted && !_isCorrect && !_isTamil) {
              SelDub.playLoopFile(widget.ansLoopAudio!);
            }
          });
        }
      }
    });
  }

  Future<void> _replay() async {
    if (widget.ansLoopAudio != null) SelDub.ansLoopStop();
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _guideText = widget.questionText;
      _sparkleCtrl.reset();
    });
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  /// "kind-words-ask" and "kind-words-thanks" live inside the kind words hub
  /// (කරුණාවන්ත වචන), so they return there instead of the feelings carousel.
  void _goBack(BuildContext context) {
    if (widget.activityId.startsWith('kind-words-')) {
      backToKindWordsHome(context);
    } else {
      backToFeelingsHome(context);
    }
  }

  /// When the child opened this scene — reported as time spent to the parent
  /// progress dashboard on completion.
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
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 84),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 24,
                                runSpacing: 24,
                                children: [
                                  for (final answer in widget.answers)
                                    Stack(
                                      alignment: Alignment.center,
                                      clipBehavior: Clip.none,
                                      children: [
                                        PhotoAnswerCard(
                                          imageAsset: answer.imageAsset,
                                          label: answer.label,
                                          isSelected:
                                              _selectedAnswer == answer.key,
                                          onTap: () =>
                                              _onAnswerSelected(answer),
                                          width: 180,
                                          height: 220,
                                        ),
                                        if (_isCorrect &&
                                            _selectedAnswer == answer.key)
                                          AnimatedBuilder(
                                            animation: _sparkleCtrl,
                                            builder: (context, child) {
                                              return Positioned(
                                                top: -40 *
                                                    (1 - _sparkleCtrl.value),
                                                child: Opacity(
                                                  opacity:
                                                      1 - _sparkleCtrl.value,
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
