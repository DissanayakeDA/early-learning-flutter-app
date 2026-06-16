import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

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

class DeepawaliListeningGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliListeningGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliListeningGame> createState() => _DeepawaliListeningGameState();
}

class _DeepawaliListeningGameState extends State<DeepawaliListeningGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  late AnimationController _boxAnimCtrl;
  late Animation<double> _boxScaleAnim;

  int _currentQuestionIndex = 0;
  bool _isPlayingSound = false;

  final List<SoundQuestion> _questions = [
    SoundQuestion(
      textToSpeak: 'ටිං ටිං ටිං... කෝවිලේ සීනුව',
      correctAnswer: '🔔',
      options: ['🔔', '🥁', '💥'],
    ),
    SoundQuestion(
      textToSpeak: 'දඩෝං දඩෝං... රතිඤ්ඤා හඬ',
      correctAnswer: '💥',
      options: ['💥', '🥻', '🔔'],
    ),
    SoundQuestion(
      textToSpeak: 'ඩොම් ඩොම් ඩොම්... බෙර හඬ',
      correctAnswer: '🥁',
      options: ['🥁', '💥', '🪔'],
    ),
    SoundQuestion(
      textToSpeak: 'සිලි සිලි සිලි... අලුත් සාරියේ හඬ',
      correctAnswer: '🥻',
      options: ['🥻', '🔔', '🥁'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/deepawali_listening_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _boxAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _boxScaleAnim = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _boxAnimCtrl, curve: Curves.easeInOut),
    );

    for (var q in _questions) {
      q.options.shuffle();
    }
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    _boxAnimCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_currentQuestionIndex >= _questions.length) {
      return 'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා.';
    }
    return 'දීපාවලි ශබ්දය අහලා හරි පින්තූරය තෝරන්න.';
  }

  void _playSound() async {
    if (_isPlayingSound || _currentQuestionIndex >= _questions.length) return;

    setState(() {
      _isPlayingSound = true;
    });

    _boxAnimCtrl.forward().then((_) => _boxAnimCtrl.reverse());
    await ThemeSounds.stop();
    await TtsHelper.speak(_questions[_currentQuestionIndex].textToSpeak);

    setState(() {
      _isPlayingSound = false;
    });
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;

    final question = _questions[_currentQuestionIndex];
    if (selectedAnswer == question.correctAnswer) {
      ThemeSounds.play('audio/themes/deepawali_listening_correct.mp3');
      setState(() {
        _currentQuestionIndex++;
      });

      if (_currentQuestionIndex >= _questions.length) {
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        ThemeSounds.play('audio/themes/deepawali_listening_completed.mp3');
      } else {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _playSound();
        });
      }
    } else {
      ThemeSounds.play('audio/themes/deepawali_listening_wrong.mp3');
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
              Color(0xFF3A0CA3), // Deep Purple
              Color(0xFF7209B7), // Bright Purple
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
                        Border.all(color: const Color(0xFF4CC9F0), width: 3),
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
                        onTap: () {
                          if (isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_listening_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_listening_prompt.mp3');
                          }
                        },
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
                            passed ? const Color(0xFFF72585) : Colors.white54,
                        size: 40,
                      ),
                    );
                  }),
                ),
              ),

              // --- Sound Box Area ---
              Expanded(
                flex: 2,
                child: Center(
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child:
                              const Text('🎉', style: TextStyle(fontSize: 120)),
                        )
                      : GestureDetector(
                          onTap: _playSound,
                          child: ScaleTransition(
                            scale: _boxScaleAnim,
                            child: Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                color: _isPlayingSound
                                    ? Colors.white70
                                    : Colors.white24,
                                borderRadius: BorderRadius.circular(40),
                                border: Border.all(
                                  color: _isPlayingSound
                                      ? const Color(0xFF4CC9F0)
                                      : Colors.white60,
                                  width: _isPlayingSound ? 8 : 4,
                                ),
                                boxShadow: _isPlayingSound
                                    ? const [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 20)
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: Icon(
                                  _isPlayingSound
                                      ? Icons.volume_up
                                      : Icons.play_arrow,
                                  size: 100,
                                  color: _isPlayingSound
                                      ? const Color(0xFFF72585)
                                      : Colors.white,
                                ),
                              ),
                            ),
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
                        Border.all(color: const Color(0xFF4CC9F0), width: 3),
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
                                return GestureDetector(
                                  onTap: () => _checkAnswer(option),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: const Color(0xFF4CC9F0),
                                          width: 2),
                                      boxShadow: const [
                                        BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 4,
                                            offset: Offset(0, 2))
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(option,
                                          style: const TextStyle(fontSize: 60)),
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
      ),
    );
  }
}
