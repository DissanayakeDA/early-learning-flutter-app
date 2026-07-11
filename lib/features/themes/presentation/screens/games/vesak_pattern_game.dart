import 'dart:ui';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../../../core/localization/localized_text.dart';

class PatternQuestion {
  final List<String> pattern;
  final String correctAnswer;
  final List<String> options;

  PatternQuestion({
    required this.pattern,
    required this.correctAnswer,
    required this.options,
  });
}

class VesakPatternGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakPatternGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakPatternGame> createState() => _VesakPatternGameState();
}

class _VesakPatternGameState extends State<VesakPatternGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _slotPulseCtrl;

  int _currentQuestionIndex = 0;
  String? _wrongAnswer;
  int _wrongTrigger = 0;
  String? _selectedAnswer;

  final List<PatternQuestion> _questions = [
    PatternQuestion(
      pattern: ['🏮', '🪷', '🏮', '🪷', '🏮'],
      correctAnswer: '🪷',
      options: ['🪷', '✨', '🏮'],
    ),
    PatternQuestion(
      pattern: ['✨', '✨', '🏮', '✨', '✨'],
      correctAnswer: '🏮',
      options: ['✨', '🏮', '🪷'],
    ),
    PatternQuestion(
      pattern: ['🪷', '🏮', '🪷', '🏮', '🪷'],
      correctAnswer: '🏮',
      options: ['🪷', '🏮', '✨'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      int correctIndex =
          _questions[0].options.indexOf(_questions[0].correctAnswer);
      Alignment correctAlignment = const Alignment(0.0, 0.62);
      if (correctIndex == 0) correctAlignment = const Alignment(-0.6, 0.62);
      if (correctIndex == 2) correctAlignment = const Alignment(0.6, 0.62);

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.pointer,
        action: AvuruduGuideAction.tap,
        start: correctAlignment,
        end: correctAlignment,
        targets: [correctAlignment],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_pattern_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _slotPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    for (var q in _questions) {
      q.options.shuffle();
    }
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _slotPulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _playFeedbackAndLock(bool isCorrect, {VoidCallback? onComplete}) async {
    setState(() => _isNarrating = true);
    final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
    final path = isCorrect
        ? 'audio/themes/vesak_sorting_correct.mp3'
        : (isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) {
        setState(() => _isNarrating = false);
        if (onComplete != null) onComplete();
      }
    });
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;
    final question = _questions[_currentQuestionIndex];

    if (selectedAnswer == question.correctAnswer) {
      setState(() {
        _selectedAnswer = selectedAnswer;
        _wrongAnswer = null;
      });

      _playFeedbackAndLock(true, onComplete: () {
        setState(() {
          _selectedAnswer = null;
          _currentQuestionIndex++;
        });

        if (_currentQuestionIndex >= _questions.length) {
          widget.activity.isCompleted = true;
          _successCtrl.forward();
          _playFeedbackAndLock(true);
        } else {
          setState(() => _isNarrating = true);
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            final duration = await ThemeSounds.playPrompt('audio/themes/vesak_pattern_prompt.mp3');
            Future.delayed(duration, () {
              if (mounted) setState(() => _isNarrating = false);
            });
          });
        }
      });
    } else {
      setState(() {
        _wrongAnswer = selectedAnswer;
        _wrongTrigger++;
      });
      _playFeedbackAndLock(false, onComplete: () {
        setState(() => _wrongAnswer = null);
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

                  // ── Pattern Display ────────────────────────────────
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: isCompleted
                          ? Stack(
                              alignment: Alignment.center,
                              children: [
                                const VesakCompletionBurst(),
                                ScaleTransition(
                                  scale: _successAnim,
                                  child: const Text('🎉',
                                      style: TextStyle(fontSize: 110)),
                                ),
                              ],
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0),
                              child: vesakGlassCard(
                                borderColor: kVesakGold,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 24, horizontal: 12),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    // Pattern tiles
                                    ..._questions[_currentQuestionIndex]
                                        .pattern
                                        .map((item) {
                                      return VesakGlassOption(
                                        accent: kVesakGold,
                                        radius: 16,
                                        padding: const EdgeInsets.all(6),
                                        child: Text(item,
                                            style:
                                                const TextStyle(fontSize: 46)),
                                      );
                                    }).toList(),
                                    // Empty slot with pulse
                                    AnimatedBuilder(
                                      animation: _slotPulseCtrl,
                                      builder: (context, child) {
                                        final glow = _slotPulseCtrl.value;
                                        return Container(
                                          width: 70,
                                          height: 70,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(16 + 3),
                                            border: Border.all(
                                              color: _selectedAnswer != null
                                                  ? kVesakTeal
                                                  : kVesakGold.withValues(
                                                      alpha: 0.5 + 0.5 * glow),
                                              width: 4,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: kVesakGold.withValues(
                                                    alpha:
                                                        0.3 + 0.4 * glow),
                                                blurRadius:
                                                    10 + 12 * glow,
                                                spreadRadius:
                                                    1 + 3 * glow,
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: BackdropFilter(
                                              filter: ImageFilter.blur(
                                                  sigmaX: 8, sigmaY: 8),
                                              child: Container(
                                                color: _selectedAnswer != null
                                                    ? kVesakTeal.withValues(
                                                        alpha: 0.3)
                                                    : Colors.white.withValues(
                                                        alpha: 0.12),
                                                child: Center(
                                                  child: _selectedAnswer != null
                                                      ? Text(
                                                          _selectedAnswer!,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 46),
                                                        )
                                                      : Text(
                                                          '?',
                                                          style: TextStyle(
                                                            fontSize: 36,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            color: kVesakGold
                                                                .withValues(
                                                                    alpha:
                                                                        0.7),
                                                          ),
                                                        ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),

                  // ── Options ────────────────────────────────────────
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: isCompleted
                          ? AutoNavigateOverlay(
                              activity: widget.activity,
                              module: widget.module)
                          : vesakGlassCard(
                              borderColor: kVesakGold,
                              padding: const EdgeInsets.all(12),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: _questions[
                                          _currentQuestionIndex]
                                      .options
                                      .map((option) {
                                    final isWrong = _wrongAnswer == option;
                                    return VesakShakeWidget(
                                      trigger:
                                          isWrong ? _wrongTrigger : 0,
                                      child: SizedBox(
                                        width: 100,
                                        height: 100,
                                        child: VesakGlassOption(
                                          accent: isWrong
                                              ? kVesakCoral
                                              : kVesakTeal,
                                          onTap: () => _checkAnswer(option),
                                          padding: EdgeInsets.zero,
                                          radius: kVesakOptionRadius,
                                          child: Center(
                                            child: Text(option,
                                                style: const TextStyle(
                                                    fontSize: 54)),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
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
