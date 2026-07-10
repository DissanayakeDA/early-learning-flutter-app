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
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.pointer,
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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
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
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: ChristmasBackground(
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
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Display3DContainer(
                  borderAccent: const Color(0xFF4361EE), // Snowy Blue
                  backgroundColor: Colors.white.withOpacity(0.9),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(_questions.length, (index) {
                      bool passed = index < _currentQuestionIndex;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6.0),
                        child: Icon(
                          passed ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: passed ? const Color(0xFFFFD166) : Colors.grey.shade300,
                          size: 38,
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
                          child: const Text('🎉', style: TextStyle(fontSize: 120)),
                        )
                      : Display3DContainer(
                          borderAccent: const Color(0xFF2F9E44), // Forest Green
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              ..._questions[_currentQuestionIndex].pattern.map((item) {
                                return Option3DCard(
                                  borderAccent: const Color(0xFF4361EE), // Snowy Blue
                                  borderRadius: 18,
                                  width: 80,
                                  height: 80,
                                  child: Center(
                                    child: Text(item, style: const TextStyle(fontSize: 48)),
                                  ),
                                );
                              }),
                              // The empty slot to fill
                              Option3DCard(
                                borderAccent: _selectedAnswer != null ? const Color(0xFF2F9E44) : const Color(0xFFE53935), // Green if correct, Red if empty
                                borderRadius: 18,
                                width: 80,
                                height: 80,
                                backgroundColor: _selectedAnswer != null ? const Color(0xFFE8F5E9) : Colors.grey.shade100,
                                child: Center(
                                  child: _selectedAnswer != null
                                      ? Text(_selectedAnswer!, style: const TextStyle(fontSize: 48))
                                      : const Text(
                                          '?',
                                          style: TextStyle(
                                            fontSize: 38,
                                            color: Colors.black38,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity,
                          module: widget.module,
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _currentQuestionIndex < _questions.length
                              ? _questions[_currentQuestionIndex].options.map((option) {
                                  final isCorrect = _selectedAnswer == option;
                                  return Pressable3DCard(
                                    onTap: _selectedAnswer == null ? () => _checkAnswer(option) : () {},
                                    borderAccent: isCorrect ? const Color(0xFF2F9E44) : const Color(0xFFE53935), // Green for correct option, Red for others
                                    borderRadius: 24,
                                    width: 100,
                                    height: 100,
                                    backgroundColor: isCorrect ? const Color(0xFFE8F5E9) : Colors.white,
                                    scale: isCorrect ? 1.15 : 1.0,
                                    child: Center(
                                      child: Text(option, style: const TextStyle(fontSize: 58)),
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
      )),
    );
  }
}

class Display3DContainer extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;

  const Display3DContainer({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width,
    this.height,
    this.borderRadius = 28,
    this.backgroundColor = Colors.white,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class Option3DCard extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;

  const Option3DCard({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: EdgeInsets.zero,
        child: child,
      ),
    );
  }
}

class Pressable3DCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color borderAccent;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;
  final double scale;

  const Pressable3DCard({
    super.key,
    required this.child,
    required this.onTap,
    required this.borderAccent,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeOptionCard(
        accentColor: borderAccent,
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Center(child: child),
      ),
    );
  }
}


