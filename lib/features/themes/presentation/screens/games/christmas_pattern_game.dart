import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/christmas_game_kit.dart';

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

class ChristmasPatternGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasPatternGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasPatternGame> createState() => _ChristmasPatternGameState();
}

class _ChristmasPatternGameState extends State<ChristmasPatternGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _slotPulseCtrl;

  int _currentQuestionIndex = 0;
  String? _selectedAnswer;
  String? _wrongAnswer;
  int _wrongTrigger = 0;

  final List<PatternQuestion> _questions = [
    PatternQuestion(
      pattern: ['🎄', '⭐', '🎄', '⭐', '🎄'],
      correctAnswer: '⭐',
      options: ['⭐', '🎁', '🎄'],
    ),
    PatternQuestion(
      pattern: ['🎁', '🎁', '🔔', '🎁', '🎁'],
      correctAnswer: '🔔',
      options: ['🎁', '🔔', '🍬'],
    ),
    PatternQuestion(
      pattern: ['🧦', '🍬', '⭐', '🧦', '🍬'],
      correctAnswer: '⭐',
      options: ['🧦', '⭐', '🍬'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      int correctIndex =
          _questions[0].options.indexOf(_questions[0].correctAnswer);
      Alignment correctAlignment = const Alignment(0.0, 0.66);
      if (correctIndex == 0) correctAlignment = const Alignment(-0.6, 0.66);
      if (correctIndex == 2) correctAlignment = const Alignment(0.6, 0.66);

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.pointer,
        start: const Alignment(0.0, 0.18),
        end: correctAlignment,
        targets: [
          const Alignment(0.0, 0.18),
          correctAlignment,
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_pattern_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _slotPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    // Randomize options for each question
    for (var q in _questions) {
      q.options.shuffle();
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    _slotPulseCtrl.dispose();
    super.dispose();
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;

    final question = _questions[_currentQuestionIndex];
    if (selectedAnswer == question.correctAnswer) {
      setState(() {
        _selectedAnswer = selectedAnswer;
        _wrongAnswer = null;
      });
      ThemeSounds.playCorrectVoice();

      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          _selectedAnswer = null;
          _currentQuestionIndex++;
        });

        if (_currentQuestionIndex >= _questions.length) {
          ThemeSounds.play('audio/themes/christmas_pattern_completed.mp3');
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_pattern_prompt.mp3');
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
      ThemeSounds.playWrongVoice();
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _wrongAnswer = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _currentQuestionIndex >= _questions.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: ChristmasBackground(
          child: SafeArea(
            child: Column(
              children: [
                // ── Progress Tracker ───────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 10.0),
                  child: ChristmasProgressBar(
                    total: _questions.length,
                    filled: _currentQuestionIndex,
                  ),
                ),

                // ── Pattern Display Area ───────────────────────────
                Expanded(
                  flex: 2,
                  child: Center(
                    child: isCompleted
                        ? Stack(
                            alignment: Alignment.center,
                            children: [
                              const ChristmasCompletionBurst(),
                              ScaleTransition(
                                scale: _successAnim,
                                child: const Text('🎉',
                                    style: TextStyle(fontSize: 120)),
                              ),
                            ],
                          )
                        : Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: christmasGlassCard(
                              borderColor: kChristmasGold,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 24, horizontal: 16),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  ..._questions[_currentQuestionIndex]
                                      .pattern
                                      .map((item) {
                                    return ChristmasGlassOption(
                                      accent: kChristmasGold,
                                      radius: 16,
                                      padding: const EdgeInsets.all(6),
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 46)),
                                    );
                                  }).toList(),

                                  // The empty slot to fill
                                  AnimatedBuilder(
                                    animation: _slotPulseCtrl,
                                    builder: (context, child) {
                                      final glow = _slotPulseCtrl.value;
                                      return Container(
                                        width: 76,
                                        height: 76,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16 + 3),
                                          border: Border.all(
                                            color: _selectedAnswer != null
                                                ? kChristmasTeal
                                                : kChristmasGold.withOpacity(
                                                    0.4 + 0.6 * glow),
                                            width: 4,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: kChristmasGold.withOpacity(
                                                  0.3 + 0.45 * glow),
                                              blurRadius: 10 + 12 * glow,
                                              spreadRadius: 1 + 3 * glow,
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
                                                  ? kChristmasTeal
                                                      .withOpacity(0.2)
                                                  : Colors.white.withOpacity(0.12),
                                              child: Center(
                                                child: _selectedAnswer != null
                                                    ? Text(_selectedAnswer!,
                                                        style: const TextStyle(
                                                            fontSize: 46))
                                                    : Text(
                                                        '?',
                                                        style: TextStyle(
                                                          fontSize: 36,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          color: kChristmasGold
                                                              .withOpacity(0.7),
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

                // ── Options Area ───────────────────────────────────
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: isCompleted
                        ? Stack(
                            children: [
                              AutoNavigateOverlay(
                                activity: widget.activity,
                                module: widget.module,
                              ),
                              ScaleTransition(
                                scale: _successAnim,
                                child: ChristmasNextButton(
                                  onTap: () {
                                    final nav = Navigator.of(context);
                                    Future.delayed(const Duration(seconds: 4),
                                        () {
                                      if (mounted) {
                                        nav.pushReplacement(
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
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _currentQuestionIndex < _questions.length
                                ? _questions[_currentQuestionIndex]
                                    .options
                                    .map((option) {
                                    final isCorrect =
                                        _selectedAnswer == option;
                                    final isWrong = _wrongAnswer == option;

                                    return ChristmasShakeWidget(
                                      trigger: isWrong ? _wrongTrigger : 0,
                                      child: SizedBox(
                                        width: 100,
                                        height: 100,
                                        child: ChristmasGlassOption(
                                          accent: isCorrect
                                              ? kChristmasTeal
                                              : isWrong
                                                  ? kChristmasRed
                                                  : kChristmasGold,
                                          onTap: _selectedAnswer == null
                                              ? () => _checkAnswer(option)
                                              : null,
                                          padding: EdgeInsets.zero,
                                          radius: kChristmasOptionRadius,
                                          child: Center(
                                            child: Text(option,
                                                style: const TextStyle(
                                                    fontSize: 54)),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList()
                                : [],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
