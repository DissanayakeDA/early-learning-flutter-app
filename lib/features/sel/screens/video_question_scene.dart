import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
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
  final String? audioSinhala;
  final String? audioTamil;
  final String? audioEnglish;
}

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
    this.tamilAnsDelayMs,
    this.tamilHideLastAnswer = false,
    this.answerZoomMs = 2200,
  });

  final String videoAsset;
  final String questionText;
  final String correctFeedbackText;
  final String incorrectFeedbackText;
  final List<VideoQuestionAnswer> answers;
  final String activityId;
  final String? quizAudio;
  final String? ansLoopAudio;
  final String? endAudio;
  final String? tamilQuizAudio;
  final String? tamilQuizAudio2;
  final int? tamilAnsDelayMs;
  final bool tamilHideLastAnswer;
  final int answerZoomMs;

  @override
  State<VideoQuestionScene> createState() => _VideoQuestionSceneState();
}

class _VideoQuestionSceneState extends State<VideoQuestionScene>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';
  VideoPlayerController? _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  bool _wrongFlash = false;
  late String _guideText;
  late final AnimationController _sparkleCtrl;
  String? _voicedAnswer;
  bool _isReplaying = false;
  bool _quizSpeaking = false;

  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _guideText = widget.questionText;
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    // Await the orientation change before initializing the video — on real
    // devices the physical rotation is slower than on an emulator, so
    // starting playback immediately can leave the first frames rendering
    // while the device is still in portrait.
    SystemChrome.setPreferredOrientations(_landscape).then((_) {
      if (!mounted) return;
      final resolvedVideo = _isEnglish
          ? widget.videoAsset.replaceFirst('videos/', 'videos/englsih/')
          : _isTamil
              ? widget.videoAsset.replaceFirst('videos/', 'videos/tamil/')
              : widget.videoAsset;
      final controller = VideoPlayerController.asset(resolvedVideo);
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
        setState(() => _isVideoCompleted = true);
        if (!_isReplaying) {
          _playQuizThenAns();
        }
        _isReplaying = false;
      }
    }
  }

  Future<void> _playQuizThenAns() async {
    if (_isTamil && widget.tamilQuizAudio != null) {
      setState(() => _quizSpeaking = true);
      if (widget.tamilAnsDelayMs != null && widget.tamilQuizAudio2 != null) {
        final tamilAnswers = widget.tamilHideLastAnswer
            ? widget.answers.sublist(0, widget.answers.length - 1)
            : widget.answers;
        // Play audio1 fully, zoom first answer during it
        await SelDub.playTamilFeelingAndWait(widget.tamilQuizAudio!);
        if (mounted) setState(() => _quizSpeaking = false);
        if (!mounted || _isCorrect) return;
        if (tamilAnswers.isNotEmpty) {
          setState(() => _voicedAnswer = tamilAnswers[0].key);
          await Future.delayed(Duration(milliseconds: widget.answerZoomMs));
          if (mounted) setState(() => _voicedAnswer = null);
          await Future.delayed(const Duration(milliseconds: 200));
        }
        if (!mounted || _isCorrect) return;
        // Play audio2 fully, zoom second answer during it
        SelDub.playTamilFeeling(widget.tamilQuizAudio2!);
        if (tamilAnswers.length > 1) {
          setState(() => _voicedAnswer = tamilAnswers[1].key);
          await Future.delayed(Duration(milliseconds: widget.answerZoomMs));
          if (mounted) setState(() => _voicedAnswer = null);
        }
      } else if (widget.tamilAnsDelayMs != null) {
        SelDub.playTamilFeeling(widget.tamilQuizAudio!);
        await Future.delayed(Duration(milliseconds: widget.tamilAnsDelayMs!));
        if (mounted) setState(() => _quizSpeaking = false);
        if (!mounted || _isCorrect) return;
        final tamilAnswers = widget.tamilHideLastAnswer
            ? widget.answers.sublist(0, widget.answers.length - 1)
            : widget.answers;
        for (final answer in tamilAnswers) {
          if (!mounted || _isCorrect) break;
          setState(() => _voicedAnswer = answer.key);
          await Future.delayed(Duration(milliseconds: widget.answerZoomMs));
          if (mounted) setState(() => _voicedAnswer = null);
          await Future.delayed(const Duration(milliseconds: 200));
        }
      } else {
        await SelDub.playTamilFeelingAndWait(widget.tamilQuizAudio!);
        if (mounted) setState(() => _quizSpeaking = false);
        if (widget.tamilQuizAudio2 != null && mounted && !_isCorrect) {
          SelDub.playTamilFeeling(widget.tamilQuizAudio2!);
        }
      }
      return;
    }

    if (_isEnglish) {
      setState(() => _quizSpeaking = true);
      await SelDub.englishSpeakAndWait(widget.questionText);
      if (mounted) setState(() => _quizSpeaking = false);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted || _isCorrect) return;
      await _voiceAnswersEnglish();
      return;
    }

    final quizFile = widget.quizAudio;
    if (quizFile == null) return;
    setState(() => _quizSpeaking = true);
    await SelDub.playFileAndWait(quizFile);
    if (mounted) setState(() => _quizSpeaking = false);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted || _isCorrect) return;
    await _voiceAnswersSinhala();
  }

  Future<void> _voiceAnswersEnglish() async {
    for (final answer in widget.answers) {
      if (!mounted || _isCorrect) break;
      final text = answer.audioEnglish ?? answer.label;
      setState(() => _voicedAnswer = answer.key);
      await SelDub.englishSpeakAndWait(text);
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) setState(() => _voicedAnswer = null);
    }
  }

  Future<void> _voiceAnswersSinhala() async {
    final hasPerAnswer = widget.answers.any((a) => a.audioSinhala != null);
    if (hasPerAnswer) {
      for (final answer in widget.answers) {
        if (!mounted || _isCorrect) break;
        if (answer.audioSinhala != null) {
          setState(() => _voicedAnswer = answer.key);
          await SelDub.playFileAndWait(answer.audioSinhala!);
          await Future.delayed(const Duration(milliseconds: 300));
          if (mounted) setState(() => _voicedAnswer = null);
        }
      }
    } else if (widget.ansLoopAudio != null) {
      SelDub.playFile(widget.ansLoopAudio!);
      for (final answer in widget.answers) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = answer.key);
        await Future.delayed(Duration(milliseconds: widget.answerZoomMs));
        if (mounted) setState(() => _voicedAnswer = null);
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    _sparkleCtrl.dispose();
    SelDub.stopAll();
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
        _wrongFlash = false;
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
        _wrongFlash = true;
        _guideText = widget.incorrectFeedbackText;
        if (_isEnglish) {
          SelDub.englishSpeak(widget.incorrectFeedbackText);
        } else {
          SelDub.oneMoreTime();
        }
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted && !_isCorrect) {
            setState(() {
              _selectedAnswer = null;
              _wrongFlash = false;
            });
          }
        });
      }
    });
  }

  Future<void> _replayQuizVoice() async {
    await _playQuizThenAns();
  }

  Future<void> _replay() async {
    final controller = _controller;
    if (controller == null) return;
    SelDub.ansLoopStop();
    controller.removeListener(_videoListener);
    _isReplaying = true;
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _wrongFlash = false;
      _voicedAnswer = null;
      _quizSpeaking = false;
      _guideText = widget.questionText;
      _sparkleCtrl.reset();
    });
    await controller.seekTo(Duration.zero);
    controller.addListener(_videoListener);
    await controller.play();
  }

  void _togglePause() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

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
    final controller = _controller;
    final isPlaying = controller?.value.isPlaying ?? false;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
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
              child: Center(child: CircularProgressIndicator(color: Colors.white)),
            ),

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
                  child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                ),
              ),
            ),
          ),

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
                              onTap: _replayQuizVoice,
                              child: SizedBox(
                                width: 68,
                                height: 68,
                                child: _quizSpeaking
                                    ? Lottie.asset('assets/images/math-func/basic/speaking.json', fit: BoxFit.contain)
                                    : Container(
                                        margin: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                                        child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 28),
                                      ),
                              ),
                            ),
                            MascotGuide(text: _guideText, imageAsset: null),
                            const SizedBox(width: 16),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 24,
                                  runSpacing: 24,
                                  children: [
                                    for (int i = 0; i < widget.answers.length; i++)
                                      if (!(_isTamil && widget.tamilHideLastAnswer && i == widget.answers.length - 1))
                                        _buildAnswerCard(widget.answers[i]),
                                  ],
                                ),
                              ),
                              if (!_isTamil)
                                Positioned(
                                  right: 0,
                                  child: _buildAnswerSpeakerButton(),
                                ),
                            ],
                          ),
                        ),
                        // Reserve space so the centered answers never sit
                        // under the bottom-right play/replay/next controls.
                        const SizedBox(height: 84),
                      ],
                    ),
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
                    onTap: _togglePause,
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
                  onTap: _replay,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.replay_rounded, color: Colors.orange, size: 34),
                  ),
                ),
                const SizedBox(width: 16),
                if (_isVideoCompleted && _isCorrect)
                  SharedNextButton(size: 68, onPressed: _finish),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerSpeakerButton() {
    return GestureDetector(
      onTap: () async {
        if (_isEnglish) {
          await _voiceAnswersEnglish();
        } else if (_isTamil) {
          for (final answer in widget.answers) {
            if (!mounted || _isCorrect) break;
            if (answer.audioTamil != null) {
              setState(() => _voicedAnswer = answer.key);
              await SelDub.playTamilFeelingAndWait(answer.audioTamil!);
              await Future.delayed(const Duration(milliseconds: 300));
              if (mounted) setState(() => _voicedAnswer = null);
            }
          }
        } else {
          await _voiceAnswersSinhala();
        }
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6)],
        ),
        child: const Icon(Icons.volume_up_rounded, size: 24, color: Colors.deepPurple),
      ),
    );
  }

  Widget _buildAnswerCard(VideoQuestionAnswer answer) {
    final isVoiced = _voicedAnswer == answer.key;
    final isSelected = _selectedAnswer == answer.key;
    final isCorrectSelected = _isCorrect && isSelected;
    final isWrongSelected = _wrongFlash && isSelected;

    final Color glowColor = isCorrectSelected
        ? Colors.green
        : isWrongSelected
            ? Colors.red
            : Colors.amber;

    return AnimatedScale(
      scale: isVoiced ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (isVoiced || isSelected)
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: glowColor.withValues(alpha: 0.7),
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
            borderColor: isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : null,
          ),
          if (isCorrectSelected)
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
    );
  }
}
