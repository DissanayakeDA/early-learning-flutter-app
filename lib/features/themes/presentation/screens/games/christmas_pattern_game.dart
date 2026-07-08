import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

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
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  int _currentQuestionIndex = 0;
  String? _selectedAnswer;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(0.0, 0.18),
        end: const Alignment(0.42, 0.66),
        targets: const [
          Alignment(0.0, 0.18),
          Alignment(-0.42, 0.66),
          Alignment(0.0, 0.66),
          Alignment(0.42, 0.66),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_pattern_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    // Randomize options for each question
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
          ThemeSounds.play('audio/themes/christmas_pattern_completed.mp3');
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        } else {
          ThemeSounds.play('audio/themes/christmas_pattern_prompt.mp3');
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
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_pattern_prompt.mp3'),
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              // --- Progress Stars ---
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_questions.length, (index) {
                    bool passed = index < _currentQuestionIndex;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Icon(
                        passed ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: passed ? const Color(0xFFFFD166) : Colors.white30,
                        size: 42,
                      ),
                    );
                  }),
                ),
              ),

              // --- Pattern Display Area ---
              Expanded(
                flex: 2,
                child: Center(
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child: const Text('🎉', style: TextStyle(fontSize: 120)),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFDF9).withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: const Color(0xFFFFD166), width: 4),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 12,
                                  offset: Offset(0, 5))
                            ],
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              ..._questions[_currentQuestionIndex].pattern.map((item) {
                                return Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: Colors.black12, width: 2),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                                    ],
                                  ),
                                  child: Text(item, style: const TextStyle(fontSize: 48)),
                                );
                              }),
                              // The empty slot to fill
                              Container(
                                padding: const EdgeInsets.all(8),
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: _selectedAnswer != null ? Colors.white : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _selectedAnswer != null ? const Color(0xFF2A9D8F) : Colors.black26,
                                    width: 4,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: Center(
                                  child: _selectedAnswer != null
                                      ? Text(_selectedAnswer!, style: const TextStyle(fontSize: 48))
                                      : const Text('?',
                                          style: TextStyle(
                                              fontSize: 38,
                                              color: Colors.black38,
                                              fontWeight: FontWeight.bold)),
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
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _currentQuestionIndex < _questions.length
                              ? _questions[_currentQuestionIndex].options.map((option) {
                                  return GestureDetector(
                                    onTap: _selectedAnswer == null ? () => _checkAnswer(option) : null,
                                    child: AnimatedScale(
                                      scale: _selectedAnswer == option ? 1.15 : 1.0,
                                      duration: const Duration(milliseconds: 200),
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(24),
                                          border: Border.all(
                                              color: _selectedAnswer == option
                                                  ? const Color(0xFF2A9D8F)
                                                  : const Color(0xFFFFD166),
                                              width: 4.5),
                                          boxShadow: const [
                                            BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 10,
                                                offset: Offset(0, 4))
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(option, style: const TextStyle(fontSize: 58)),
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
    );
  }
}
