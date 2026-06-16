import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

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
    TtsHelper.stop();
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
        } else {
          // Play fairy guide sound or simply let the next question display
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
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE63946), // Christmas Red
              Color(0xFF2A9D8F), // Pine Green
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFD166), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => ThemeSounds.play('audio/themes/christmas_pattern_prompt.mp3'),
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A1F2B),
                          ),
                        ),
                      ),
                    ],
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
                        passed
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color:
                            passed ? const Color(0xFFFFD166) : Colors.white54,
                        size: 40,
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
                                color: const Color(0xFFFFD166), width: 5),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                  offset: Offset(0, 5))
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
                                          ? const Color(0xFF2A9D8F)
                                          : Colors.black26,
                                      width: 4,
                                      style: _selectedAnswer != null
                                          ? BorderStyle.solid
                                          : BorderStyle.solid),
                                ),
                                child: Center(
                                  child: _selectedAnswer != null
                                      ? Text(_selectedAnswer!,
                                          style: const TextStyle(fontSize: 50))
                                      : const Text('?',
                                          style: TextStyle(
                                              fontSize: 40,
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
                              ? _questions[_currentQuestionIndex]
                                  .options
                                  .map((option) {
                                  return GestureDetector(
                                    onTap: _selectedAnswer == null
                                        ? () => _checkAnswer(option)
                                        : null,
                                    child: AnimatedScale(
                                      scale:
                                          _selectedAnswer == option ? 1.1 : 1.0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(24),
                                          border: Border.all(
                                              color: _selectedAnswer == option
                                                  ? const Color(0xFF2A9D8F)
                                                  : const Color(0xFFFFD166),
                                              width: 4),
                                          boxShadow: const [
                                            BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 8,
                                                offset: Offset(0, 4))
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(option,
                                              style: const TextStyle(
                                                  fontSize: 60)),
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
