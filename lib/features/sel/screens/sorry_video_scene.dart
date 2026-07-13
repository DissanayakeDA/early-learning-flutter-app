import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_completion.dart';
import '../widgets/sel_dub.dart';
import '../../../core/assets/app_assets.dart';

class SorryVideoScene extends StatefulWidget {
  const SorryVideoScene({super.key});

  @override
  State<SorryVideoScene> createState() => _SorryVideoSceneState();
}

class _SorryVideoSceneState extends State<SorryVideoScene>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';
  VideoPlayerController? _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  bool _wrongFlash = false;
  String _guideText = const LocalizedText('ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?', ta: 'நீ தவறு செய்துவிட்டால் நீ என்ன செய்வாய்?', en: 'If you make a mistake, what would you do?').current;
  late final AnimationController _sparkleCtrl;
  String? _voicedAnswer;
  bool _isReplaying = false;
  bool _quizSpeaking = false;
  bool _narrationActive = false;

  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    SelDub.isSpeaking.addListener(_onSelSpeakingChanged);
    WidgetsBinding.instance.addObserver(this);
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    // Await the orientation change before initializing the video — on real
    // devices the physical rotation is slower than on an emulator, so
    // starting playback immediately can leave the first frames rendering
    // while the device is still in portrait.
    SystemChrome.setPreferredOrientations(_landscape).then((_) {
      if (!mounted) return;
      final videoPath = _isEnglish
          ? 'assets/images/math-func/videos/englsih/sorry.mp4'
          : _isTamil
              ? 'assets/images/math-func/videos/tamil/sorry.mp4'
              : 'assets/images/math-func/videos/sorry.mp4';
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
    if (state == AppLifecycleState.resumed &&
        mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      SystemChrome.setPreferredOrientations(_landscape);
    }
  }

  void _videoListener() {
    final controller = _controller;
    if (controller == null) return;
    final position = controller.value.position;
    final duration = controller.value.duration;
    if (duration <= Duration.zero) return;
    if (position >= duration) {
      if (!_isVideoCompleted) {
        controller.pause();
        setState(() => _isVideoCompleted = true);
        if (!_isReplaying) _runNarration();
        _isReplaying = false;
      }
    } else if (_isVideoCompleted) {
      setState(() => _isVideoCompleted = false);
    }
  }

  Future<void> _runNarration() async {
    setState(() => _narrationActive = true);
    await _playQuizThenAns();
    if (mounted) setState(() => _narrationActive = false);
  }

  Future<void> _playQuizThenAns() async {
    setState(() => _quizSpeaking = true);
    if (_isTamil) {
      SelDub.playTamilFeeling('sorry.mp3');
      await Future.delayed(const Duration(milliseconds: 6000));
      if (mounted) setState(() => _quizSpeaking = false);
      if (!mounted || _isCorrect) return;
      const keys = ['sorry', 'laugh'];
      for (final key in keys) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = key);
        await Future.delayed(const Duration(milliseconds: 2200));
        if (mounted) setState(() => _voicedAnswer = null);
        await Future.delayed(const Duration(milliseconds: 200));
      }
      return;
    }
    if (_isEnglish) {
      await SelDub.englishSpeakAndWait('If you make a mistake, what would you do?');
      if (mounted) setState(() => _quizSpeaking = false);
      if (!mounted || _isCorrect) return;
      await _voiceAnswersEnglish();
      return;
    }
    await SelDub.playFileAndWait('sorry-quiz.wav');
    if (mounted) setState(() => _quizSpeaking = false);
    if (!mounted || _isCorrect) return;
    await Future.delayed(const Duration(milliseconds: 600));
    await _voiceAnswersSinhala();
  }

  Future<void> _voiceAnswersEnglish() async {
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
  }

  Future<void> _voiceAnswersSinhala() async {
    SelDub.playFile('sorry-ans.wav');
    const keys = ['sorry', 'laugh'];
    for (final key in keys) {
      if (!mounted || _isCorrect) break;
      setState(() => _voicedAnswer = key);
      await Future.delayed(const Duration(milliseconds: 2200));
      if (mounted) setState(() => _voicedAnswer = null);
      await Future.delayed(const Duration(milliseconds: 200));
    }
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

  void _onSelSpeakingChanged() {
    if (mounted) setState(() {});
  }


  @override
  void dispose() {
    SelDub.isSpeaking.removeListener(_onSelSpeakingChanged);
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    _sparkleCtrl.dispose();
    SelDub.stopAll();
    SystemChrome.setPreferredOrientations(_landscape);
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
        _wrongFlash = false;
        _guideText = const LocalizedText('හරිම හොඳයි! සමාව ඉල්ලන එක නියමයි.', ta: 'மிகவும் நன்று! மன்னிப்பு கேட்பது அருமை.', en: 'Very good! Saying sorry is great.').current;
        _sparkleCtrl.forward(from: 0);
        _playEndVoiceThenFinish();
      } else {
        _wrongFlash = true;
        _guideText = const LocalizedText('තව වරක් බලමු. ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?', ta: 'மீண்டும் பாருங்கள். நீ தவறு செய்துவிட்டால் நீ என்ன செய்வாய்?', en: "Let's look again. If you make a mistake, what would you do?").current;
        SelDub.oneMoreTime();
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted && !_isCorrect) setState(() { _selectedAnswer = null; _wrongFlash = false; });
        });
      }
    });
  }

  Future<void> _replayQuizVoice() async {
    await _runNarration();
  }

  /// Plays the correct-answer end voice, then shows the completion popup
  /// 0.5 seconds after it finishes — no manual "next" tap required.
  Future<void> _playEndVoiceThenFinish() async {
    if (_isTamil) {
      await SelDub.tamilVeryGood();
    } else if (_isEnglish) {
      await SelDub.englishSpeakAndWait('Very good!');
    } else {
      await SelDub.playFileAndWait('sorry-end.wav');
    }
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _finish();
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
      _narrationActive = false;
      _guideText = const LocalizedText('ඔයා අතින් වැරැද්දක් උනොත් ඔයා මොකද කරන්නේ?', ta: 'நீ தவறு செய்துவிட்டால் நீ என்ன செய்வாய்?', en: 'If you make a mistake, what would you do?').current;
      _sparkleCtrl.reset();
    });
    await controller.seekTo(Duration.zero);
    controller.addListener(_videoListener);
    await controller.play();
  }

  final DateTime _startedAt = DateTime.now();

  void _finish() {
    awardSelHeartPoints(context, activityId: 'say-sorry', onBackToHome: () => backToFeelingsHome(context), durationSeconds: DateTime.now().difference(_startedAt).inSeconds);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (controller != null && controller.value.isInitialized)
            Positioned.fill(child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: controller.value.size.width, height: controller.value.size.height, child: VideoPlayer(controller))))
          else
            const Positioned.fill(child: Center(child: CircularProgressIndicator(color: Colors.white))),
          Positioned(top: 16, left: 16, child: SafeArea(child: GestureDetector(onTap: () => backToFeelingsHome(context), child: Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle), child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28))))),
          if (_isVideoCompleted) ...[
            // Backdrop + answer cards centered against the FULL screen —
            // not inside a Column squeezed by the header row above and an
            // estimated bottom-control reservation below, which previously
            // made the visual center drift depending on each device's
            // SafeArea insets and header height.
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.black.withValues(alpha: 0.4)),
              ),
            ),
            Positioned.fill(
              child: Center(
                child: IgnorePointer(
                  ignoring: _narrationActive || SelDub.isSpeaking.value,
                  child: Wrap(alignment: WrapAlignment.center, spacing: 32, runSpacing: 24, children: [
                    _buildAnswerCard(key: 'sorry', imageAsset: 'assets/images/math-func/block-sorry.png', label: const LocalizedText('සමාව ඉල්ලනවා', ta: 'மன்னிப்பு கேட்பேன்', en: "I'll say sorry").current, isCorrect: true),
                    _buildAnswerCard(key: 'laugh', imageAsset: 'assets/images/math-func/block-laugh.png', label: const LocalizedText('හිනා වෙනවා', ta: 'சிரிப்பேன்', en: "I'll laugh").current, isCorrect: false),
                  ]),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: MascotGuide(text: _guideText, imageAsset: null),
                ),
              ),
            ),
            // Quiz speaker only — answers are silent, highlighted by a
            // timed blink instead of narration. Hidden once answered
            // correctly since there's nothing left to replay.
            if (!_isCorrect)
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: GestureDetector(onTap: _replayQuizVoice, child: SizedBox(width: 56, height: 56, child: _quizSpeaking ? AppAssets.lottie('assets/images/math-func/basic/speaking.json', fit: BoxFit.contain) : Container(margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22)))),
              ),
            ),
          ],
          Positioned(
            bottom: 8, right: 40,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (!_isVideoCompleted && controller != null) ...[
                GestureDetector(onTap: _togglePause, child: Container(width: 68, height: 68, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), shape: BoxShape.circle), child: Icon(controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.deepPurple, size: 34))),
                const SizedBox(width: 12),
              ],
              if (!_isCorrect)
                GestureDetector(onTap: (_narrationActive || SelDub.isSpeaking.value) ? null : _replay, child: Container(width: 68, height: 68, decoration: BoxDecoration(color: (_narrationActive || SelDub.isSpeaking.value) ? Colors.white.withValues(alpha: 0.4) : Colors.white, shape: BoxShape.circle), child: Icon(Icons.replay_rounded, color: (_narrationActive || SelDub.isSpeaking.value) ? Colors.orange.withValues(alpha: 0.4) : Colors.orange, size: 34))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerCard({required String key, required String imageAsset, required String label, required bool isCorrect}) {
    final isVoiced = _voicedAnswer == key;
    final isSelected = _selectedAnswer == key;
    final isCorrectSelected = _isCorrect && isSelected && isCorrect;
    final isWrongSelected = _wrongFlash && isSelected;
    final Color glowColor = isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : Colors.amber;

    return AnimatedScale(
      scale: isVoiced ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        if (isVoiced || isSelected)
          Positioned.fill(child: AnimatedContainer(duration: const Duration(milliseconds: 200), decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: glowColor.withValues(alpha: 0.7), blurRadius: 24, spreadRadius: 6)]))),
        PhotoAnswerCard(imageAsset: imageAsset, label: label, isSelected: isSelected || isVoiced, onTap: () => _onAnswerSelected(key), width: 180, height: 220, borderColor: isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : null),
        if (isCorrectSelected)
          AnimatedBuilder(animation: _sparkleCtrl, builder: (context, child) => Positioned(top: -40 * (1 - _sparkleCtrl.value), child: Opacity(opacity: 1 - _sparkleCtrl.value, child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80)))),
      ]),
    );
  }
}
