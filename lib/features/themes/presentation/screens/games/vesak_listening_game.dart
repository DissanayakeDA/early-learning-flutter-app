import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import '../../../../../core/assets/app_assets.dart';

class SoundQuestion {
  final String textToSpeak;
  final String correctAnswer;
  final List<String> options;

  SoundQuestion({
    required this.textToSpeak,
    required this.correctAnswer,
    required this.options,
  });
}

class VesakListeningGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakListeningGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakListeningGame> createState() => _VesakListeningGameState();
}

class _VesakListeningGameState extends State<VesakListeningGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
      await _audioPlayer.play(AppAssets.audioSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
  }

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _pulseCtrl;

  int _currentQuestionIndex = 0;
  String? _wrongAnswer;
  int _wrongTrigger = 0;
  bool _isPlayingSound = false;
  String? _correctFlash; // emoji that just got correct

  final List<SoundQuestion> _questions = [
    SoundQuestion(
      textToSpeak: 'සාදු සාදු සාදු',
      correctAnswer: '🙏',
      options: ['🙏', '🔔', '🥁'],
    ),
    SoundQuestion(
      textToSpeak: 'ඩිං ඩිං ඩිං... පන්සලේ සීනුව',
      correctAnswer: '🔔',
      options: ['🔔', '🥁', '🙏'],
    ),
    SoundQuestion(
      textToSpeak: 'ඩොං ඩොං... බෙර හඬ',
      correctAnswer: '🥁',
      options: ['🥁', '🙏', '🔔'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      int correctIndex = _questions[0].options.indexOf(_questions[0].correctAnswer);
      Alignment correctAlignment = const Alignment(0.0, 0.62);
      if (correctIndex == 0) correctAlignment = const Alignment(-0.6, 0.62);
      if (correctIndex == 2) correctAlignment = const Alignment(0.6, 0.62);

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.ear,
        start: const Alignment(0.0, -0.05),
        end: correctAlignment,
        targets: [const Alignment(0.0, -0.05), correctAlignment],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_listening_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    for (var q in _questions) {
      q.options.shuffle();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _successCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _playSound() async {
    if (_isPlayingSound || _currentQuestionIndex >= _questions.length) return;
    setState(() => _isPlayingSound = true);
    String qText = _questions[_currentQuestionIndex].textToSpeak;
    String audioPath = 'audio/themes/vesak_listening_sadhu.mp3';
    if (qText.contains('සීනුව')) {
      audioPath = 'audio/themes/vesak_listening_bell.mp3';
    } else if (qText.contains('බෙර')) {
      audioPath = 'audio/themes/vesak_listening_drum.mp3';
    }
    await _playAudio(audioPath);
    setState(() => _isPlayingSound = false);
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;
    final question = _questions[_currentQuestionIndex];
    if (selectedAnswer == question.correctAnswer) {
      setState(() {
        _wrongAnswer = null;
        _correctFlash = selectedAnswer;
      });
      _playAudio('audio/themes/vesak_listening_correct.mp3');

      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _correctFlash = null;
          _currentQuestionIndex++;
        });

        if (_currentQuestionIndex >= _questions.length) {
          widget.activity.isCompleted = true;
          _successCtrl.forward();
          _playAudio('audio/themes/vesak_listening_complete.mp3');
        } else {
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) _playSound();
          });
        }
      });
    } else {
      setState(() {
        _wrongAnswer = selectedAnswer;
        _wrongTrigger++;
      });
      _playAudio('audio/themes/vesak_listening_wrong.mp3');
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _wrongAnswer = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _currentQuestionIndex >= _questions.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(title: widget.activity.title, themeColor: const Color(0xFFE85D04)),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: Stack(
          children: [
            const Positioned.fill(child: VesakMagicalBackground()),
            SafeArea(
              child: Column(
                children: [
                  // ── Progress ───────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 10.0),
                    child: VesakProgressBar(
                      total: _questions.length,
                      filled: _currentQuestionIndex,
                    ),
                  ),

                  // ── Sound Box ──────────────────────────────────────
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: isCompleted
                          ? ScaleTransition(
                              scale: _successAnim,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const VesakCompletionBurst(),
                                  const Text('🎉',
                                      style: TextStyle(fontSize: 120)),
                                ],
                              ),
                            )
                          : GestureDetector(
                              onTap: _playSound,
                              child: VesakPulseGlow(
                                active: _isPlayingSound,
                                color: kVesakGold,
                                borderRadius: 999,
                                child: AnimatedBuilder(
                                  animation: _pulseCtrl,
                                  builder: (context, child) {
                                    final scale = _isPlayingSound
                                        ? 1.0 + 0.08 * _pulseCtrl.value
                                        : 1.0;
                                    return Transform.scale(
                                        scale: scale, child: child);
                                  },
                                  child: Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          kVesakGold,
                                          kVesakGoldDeep,
                                        ],
                                      ),
                                      border: Border.all(
                                          color: kVesakTeal, width: 5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: kVesakGold.withValues(alpha: 0.5),
                                          blurRadius: 20,
                                          spreadRadius: 4,
                                        ),
                                        const BoxShadow(
                                          color: kVesakTealDeep,
                                          blurRadius: 0,
                                          offset: Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Icon(
                                        _isPlayingSound
                                            ? Icons.volume_up_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 90,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),

                  // ── Options ────────────────────────────────────────
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      child: isCompleted
                          ? Stack(
                              children: [
                                AutoNavigateOverlay(
                                    activity: widget.activity,
                                    module: widget.module),
                                Center(
                                  child: ScaleTransition(
                                    scale: _successAnim,
                                    child: VesakNextButton(
                                      onTap: () {
                                        Future.delayed(
                                            const Duration(seconds: 4), () {
                                          if (mounted) {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AvuruduCompletionScreen(
                                                  completedActivity:
                                                      widget.activity,
                                                  module: widget.module,
                                                ),
                                              ),
                                            );
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: _questions[_currentQuestionIndex]
                                  .options
                                  .map((option) {
                                final isWrong = _wrongAnswer == option;
                                final isCorrectFlash = _correctFlash == option;

                                return VesakShakeWidget(
                                  trigger: isWrong ? _wrongTrigger : 0,
                                  child: SizedBox(
                                    width: 110,
                                    height: 110,
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            kVesakOptionRadius + 3),
                                        border: Border.all(
                                          color: isCorrectFlash
                                              ? kVesakTeal
                                              : isWrong
                                                  ? kVesakCoral
                                                  : kVesakGold,
                                          width: 5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: isCorrectFlash
                                                ? kVesakTeal.withValues(
                                                    alpha: 0.6)
                                                : isWrong
                                                    ? kVesakCoral.withValues(
                                                        alpha: 0.5)
                                                    : kVesakGoldDeep,
                                            blurRadius: isCorrectFlash ? 20 : 0,
                                            offset: isCorrectFlash
                                                ? Offset.zero
                                                : const Offset(0, 5),
                                            spreadRadius:
                                                isCorrectFlash ? 4 : 0,
                                          ),
                                        ],
                                      ),
                                      child: VesakGlassOption(
                                        accent: isCorrectFlash
                                            ? kVesakTeal
                                            : isWrong
                                                ? kVesakCoral
                                                : kVesakGold,
                                        onTap: () => _checkAnswer(option),
                                        padding: EdgeInsets.zero,
                                        radius: kVesakOptionRadius,
                                        child: Center(
                                          child: Text(option,
                                              style: const TextStyle(
                                                  fontSize: 52)),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
