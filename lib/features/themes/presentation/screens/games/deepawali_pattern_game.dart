import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';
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

class DeepawaliPatternGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliPatternGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliPatternGame> createState() => _DeepawaliPatternGameState();
}

class _DeepawaliPatternGameState extends State<DeepawaliPatternGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  int _currentQuestionIndex = 0;
  String? _selectedAnswer;

  final List<PatternQuestion> _questions = [
    PatternQuestion(
      pattern: ['🪔', '🌺', '🪔', '🌺', '🪔'],
      correctAnswer: '🌺',
      options: ['🌺', '✨', '🪔'],
    ),
    PatternQuestion(
      pattern: ['✨', '✨', '🥮', '✨', '✨'],
      correctAnswer: '𥮮',
      options: ['✨', '𥮮', '🎨'],
    ),
    PatternQuestion(
      pattern: ['🎨', '🪔', '🎨', '🪔', '🎨'],
      correctAnswer: '🪔',
      options: ['🎨', '🪔', '✨'],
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
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_pattern_prompt.mp3');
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
      return 'සුපිරි! ඒක හරි තැන.';
    }
    return 'හිස්තැනට ගැලපෙන පින්තූරය තෝරලා රටාව සම්පූර්ණ කරන්න!';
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
      });

      _playFeedbackAndLock(true, onComplete: () {
        setState(() {
          _selectedAnswer = null;
          _currentQuestionIndex++;
        });

        if (_currentQuestionIndex >= _questions.length) {
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        } else {
          setState(() => _isNarrating = true);
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_pattern_prompt.mp3');
            Future.delayed(duration, () {
              if (mounted) setState(() => _isNarrating = false);
            });
          });
        }
      });
    } else {
      _playFeedbackAndLock(false);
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
      body: IgnorePointer(ignoring: _isNarrating, child: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.playCorrectVoice();
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_pattern_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
                  }
                },
                child: Text(
                  _speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              const SizedBox.shrink(),

              // --- Pattern Display Area ---
              Expanded(
                flex: 3,
                child: Center(
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child: const Text('🎉', style: TextStyle(fontSize: 120)),
                        )
                      : _ThreeDContainer(
                          backgroundColor: Colors.white,
                          borderColor: const Color(0xFFFFB703),
                          shadowColor: const Color(0xFFE85D04),
                          borderRadius: 28,
                          borderWidth: 5.0,
                          shadowOffset: 5.0,
                          padding: const EdgeInsets.symmetric(
                              vertical: 30, horizontal: 16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              ..._questions[_currentQuestionIndex]
                                  .pattern
                                  .map((item) {
                                return Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: const Color(0xFFFFB703),
                                        width: 3.0),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Color(0xFF7209B7),
                                          offset: Offset(0, 3),
                                          blurRadius: 0)
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(item,
                                        style: const TextStyle(
                                            fontSize: 40, fontFamily: 'Roboto')),
                                  ),
                                );
                              }),
                              // The empty slot to fill
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: _selectedAnswer != null
                                      ? Colors.white
                                      : const Color(0xFFFFB703).withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFFFB703),
                                    width: 4,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Color(0xFF7209B7),
                                        offset: Offset(0, 4),
                                        blurRadius: 0)
                                  ],
                                ),
                                child: Center(
                                  child: _selectedAnswer != null
                                      ? Text(_selectedAnswer!,
                                          style: const TextStyle(
                                              fontSize: 40, fontFamily: 'Roboto'))
                                      : const Text('?',
                                          style: TextStyle(
                                              fontSize: 34,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFFFB703))),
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
                child: _ThreeDContainer(
                  backgroundColor: Colors.white,
                  borderColor: const Color(0xFFFFB703),
                  shadowColor: const Color(0xFF7209B7),
                  borderRadius: 28,
                  borderWidth: 5.0,
                  shadowOffset: 5.0,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _questions[_currentQuestionIndex]
                                  .options
                                  .map((option) {
                                return _ThreeDButton(
                                  onTap: () => _checkAnswer(option),
                                  borderRadius: 38.0,
                                  backgroundColor: Colors.white,
                                  borderColor: const Color(0xFFFFB703),
                                  shadowColor: const Color(0xFFE85D04),
                                  child: SizedBox(
                                    width: 68,
                                    height: 68,
                                    child: Center(
                                      child: Text(option,
                                          style: const TextStyle(
                                              fontSize: 40, fontFamily: 'Roboto')),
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
      )),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  KIDS-FRIENDLY 3D UI WIDGETS
// ═══════════════════════════════════════════════════════════

class _ThreeDButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;

  const _ThreeDButton({
    required this.child,
    required this.onTap,
    this.backgroundColor = const Color(0xFFFFB703),
    this.borderColor = const Color(0xFFE85D04),
    this.shadowColor = const Color(0xFF7209B7),
    this.borderRadius = 20.0,
    this.borderWidth = 4.0,
    this.shadowOffset = 4.0,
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



class _ThreeDContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxShape shape;

  const _ThreeDContainer({
    required this.child,
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xFFFFB703),
    this.shadowColor = const Color(0xFFE85D04),
    this.borderRadius = 24.0,
    this.borderWidth = 5.0,
    this.shadowOffset = 5.0,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: GlossyThemeCard(
        accentColor: borderColor,
        borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        borderWidth: borderWidth,
        child: child,
      ),
    );
  }
}