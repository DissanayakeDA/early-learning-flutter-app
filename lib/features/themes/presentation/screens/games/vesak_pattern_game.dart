import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';

import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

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

  int _currentQuestionIndex = 0;
  String? _wrongAnswer;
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
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      int correctIndex = _questions[0].options.indexOf(_questions[0].correctAnswer);
      Alignment correctAlignment = const Alignment(0.0, 0.66);
      if (correctIndex == 0) correctAlignment = const Alignment(-0.6, 0.66);
      if (correctIndex == 2) correctAlignment = const Alignment(0.6, 0.66);

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.wand,
        start: correctAlignment, // Pointer starts from correct tile
        end: const Alignment(0.0, 0.18), // Moves to empty box
        targets: [
          correctAlignment,
          const Alignment(0.0, 0.18),
        ],
      );
    });
    ThemeSounds.play('audio/themes/vesak_pattern_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    for (var q in _questions) {
      q.options.shuffle();
    }
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_currentQuestionIndex >= _questions.length) {
      return 'හරිම හොඳයි! ඔයා රටා ඔක්කොම සම්පූර්ණ කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;

    final question = _questions[_currentQuestionIndex];
    if (selectedAnswer == question.correctAnswer) {
      setState(() {
        _selectedAnswer = selectedAnswer;
      });
      ThemeSounds.playCorrectVoice();

      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          _selectedAnswer = null;
          _currentQuestionIndex++;
        });

        if (_currentQuestionIndex >= _questions.length) {
          widget.activity.isCompleted = true;
          _successCtrl.forward();
          ThemeSounds.playCorrectVoice();
        } else {
          ThemeSounds.play('audio/themes/vesak_pattern_prompt.mp3');
        }
      });
    } else {
      ThemeSounds.playWrongVoice();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _currentQuestionIndex >= _questions.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: "", // Textless
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: Stack(
        children: [
          const Positioned.fill(
            child: VesakMagicalBackground(),
          ),
          SafeArea(
          child: Column(
            children: [
              // --- Instruction Card Removed ---

              // --- Progress Stars ---
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF2EC4B6),
                      width: 5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF1B8278),
                        offset: Offset(0, 5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_questions.length, (index) {
                      bool passed = index < _currentQuestionIndex;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Icon(
                          passed
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color:
                              passed ? const Color(0xFFFFB703) : Colors.white54,
                          size: 40,
                        ),
                      );
                    }),
                  ),
                ),
              ),

              // --- Pattern Display Area ---
              Expanded(
                flex: 2,
                child: Center(
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child:
                              const Text('🎉', style: TextStyle(fontSize: 120)),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 30, horizontal: 16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8F0),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: const Color(0xFFFFB703), width: 5),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0xFFD49702),
                                  offset: Offset(0, 5),
                                  blurRadius: 0)
                            ],
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              ..._questions[_currentQuestionIndex]
                                  .pattern
                                  .map((item) {
                                return Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: Colors.black12, width: 2),
                                  ),
                                  child: Text(item,
                                      style: const TextStyle(fontSize: 50)),
                                );
                              }),
                              // The empty slot to fill
                              Container(
                                padding: const EdgeInsets.all(8),
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: _selectedAnswer != null
                                      ? Colors.white
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _selectedAnswer != null
                                        ? const Color(0xFF2EC4B6)
                                        : Colors.grey.shade400,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _selectedAnswer != null
                                          ? const Color(0xFF1B8278)
                                          : Colors.black12,
                                      offset: const Offset(0, 4),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: _selectedAnswer != null
                                      ? Text(_selectedAnswer!,
                                          style: const TextStyle(fontSize: 50))
                                      : const Text('?',
                                          style: TextStyle(
                                              fontSize: 40,
                                              color: Colors.grey)),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),

              // --- Options Area ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFFD49702),
                        offset: Offset(0, 5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _questions[_currentQuestionIndex]
                                  .options
                                  .map((option) {
                                return _Vesak3DButton(
                                  onTap: () => _checkAnswer(option),
                                  backgroundColor: Colors.white,
                                  borderColor: const Color(0xFF2EC4B6),
                                  shadowColor: const Color(0xFF1B8278),
                                  child: Center(
                                    child: Text(option,
                                        style: const TextStyle(fontSize: 60)),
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
      )),
    );
  }
}

class _Vesak3DButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;

  const _Vesak3DButton({
    required this.child,
    required this.onTap,
    this.backgroundColor = const Color(0xFFFFB703),
    this.borderColor = const Color(0xFF2EC4B6),
    this.shadowColor = const Color(0xFF1B8278),
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyThemeOptionCard(
      accentColor: borderColor,
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }
}


