import 'package:flutter/material.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

class SoundQuestion {
  final String textToSpeak;
  final String? audioPath;
  final String correctAnswer;
  final List<String> options;

  SoundQuestion({
    required this.textToSpeak,
    this.audioPath,
    required this.correctAnswer,
    required this.options,
  });
}

class ChristmasListeningGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasListeningGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasListeningGame> createState() => _ChristmasListeningGameState();
}

class _ChristmasListeningGameState extends State<ChristmasListeningGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  late AnimationController _boxAnimCtrl;
  late Animation<double> _boxScaleAnim;

  int _currentQuestionIndex = 0;
  bool _isPlayingSound = false;

  final List<SoundQuestion> _questions = [
    SoundQuestion(
      textToSpeak: 'ඩිං ඩිං ඩිං... නත්තල් සීනුව',
      audioPath: 'audio/themes/christmas_listening_bell.mp3',
      correctAnswer: '🔔',
      options: ['🔔', '🎁', '🎵'],
    ),
    SoundQuestion(
      textToSpeak: 'චිරි චිරි... තෑගි කඩදාසිය',
      audioPath: 'audio/themes/christmas_listening_gift.mp3',
      correctAnswer: '🎁',
      options: ['🎁', '🚪', '🔔'],
    ),
    SoundQuestion(
      textToSpeak: 'ටොක් ටොක්... කවුද දොරට තට්ටු කරන්නේ?',
      audioPath: 'audio/themes/christmas_listening_knock.mp3',
      correctAnswer: '🚪',
      options: ['🚪', '🎵', '🎁'],
    ),
    SoundQuestion(
      textToSpeak: 'ලා ලා ලා... ලස්සන නත්තල් ගීතයක්',
      correctAnswer: '🎵',
      options: ['🎵', '🔔', '🚪'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/christmas_listening_prompt.mp3');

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

    // Randomize options for each question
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
    return widget.activity.voicePrompt;
  }

  void _playSound() async {
    if (_isPlayingSound || _currentQuestionIndex >= _questions.length) return;

    setState(() {
      _isPlayingSound = true;
    });

    _boxAnimCtrl.forward().then((_) => _boxAnimCtrl.reverse());
    final q = _questions[_currentQuestionIndex];
    if (q.audioPath != null) {
      ThemeSounds.play(q.audioPath!);
      await Future.delayed(const Duration(seconds: 2));
    } else {
      await TtsHelper.speak(q.textToSpeak);
    }

    setState(() {
      _isPlayingSound = false;
    });
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;

    final question = _questions[_currentQuestionIndex];
    if (selectedAnswer == question.correctAnswer) {
      ThemeSounds.playCorrectVoice();
      setState(() {
        _currentQuestionIndex++;
      });

      if (_currentQuestionIndex >= _questions.length) {
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        ThemeSounds.play('audio/themes/christmas_listening_completed.mp3');
      } else {
        // Automatically play next sound after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _playSound();
        });
      }
    } else {
      ThemeSounds.play('audio/themes/christmas_listening_wrong.mp3');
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
              Color(0xFFBDE0FE), // Snow Blue
              Color(0xFF2A9D8F), // Pine Green
              Color(0xFF1D3557), // Night Blue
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
                        onTap: () => ThemeSounds.play('audio/themes/christmas_listening_prompt.mp3'),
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
                                color: const Color(0xFFE63946), // Christmas Red
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFFFFD166), width: 8),
                                boxShadow: [
                                  BoxShadow(
                                    color: _isPlayingSound
                                        ? const Color(0xFFFFD166)
                                        : Colors.black26,
                                    blurRadius: _isPlayingSound ? 30 : 10,
                                    spreadRadius: _isPlayingSound ? 10 : 0,
                                  )
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  _isPlayingSound
                                      ? Icons.volume_up_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 100,
                                  color: Colors.white,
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
                                    onTap: () => _checkAnswer(option),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                            color: const Color(0xFFFFD166),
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
                                            style:
                                                const TextStyle(fontSize: 60)),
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
