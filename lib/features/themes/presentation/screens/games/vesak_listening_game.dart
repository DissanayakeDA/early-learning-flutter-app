import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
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
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AppAssets.audioSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
  }
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  late AnimationController _boxAnimCtrl;
  late Animation<double> _boxScaleAnim;

  int _currentQuestionIndex = 0;
  bool _isPlayingSound = false;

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
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(0.0, -0.05),
        end: const Alignment(0.0, 0.62),
        targets: const [
          Alignment(0.0, -0.05),
          Alignment(-0.42, 0.62),
          Alignment(0.0, 0.62),
          Alignment(0.42, 0.62),
        ],
      );
    });
    _playAudio('audio/themes/vesak_listening_prompt.mp3');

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
    _audioPlayer.dispose();
    _successCtrl.dispose();
    _boxAnimCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_currentQuestionIndex >= _questions.length) {
      return 'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා.';
    }
    return 'වෙසක් ශබ්ද පෙට්ටිය ඔබලා, ඇහෙන ශබ්දයට ගැළපෙන පින්තූරය තෝරන්න.';
  }

  void _playSound() async {
    if (_isPlayingSound || _currentQuestionIndex >= _questions.length) return;

    setState(() {
      _isPlayingSound = true;
    });

    _boxAnimCtrl.forward().then((_) => _boxAnimCtrl.reverse());
    String qText = _questions[_currentQuestionIndex].textToSpeak;
    String audioPath = 'audio/themes/vesak_listening_sadhu.mp3';
    if (qText.contains('සීනුව')) {
      audioPath = 'audio/themes/vesak_listening_bell.mp3';
    } else if (qText.contains('බෙර')) {
      audioPath = 'audio/themes/vesak_listening_drum.mp3';
    }
    await _playAudio(audioPath);

    setState(() {
      _isPlayingSound = false;
    });
  }

  void _checkAnswer(String selectedAnswer) {
    if (_currentQuestionIndex >= _questions.length) return;

    final question = _questions[_currentQuestionIndex];
    if (selectedAnswer == question.correctAnswer) {
      _playAudio('audio/themes/vesak_listening_correct.mp3');
      setState(() {
        _currentQuestionIndex++;
      });

      if (_currentQuestionIndex >= _questions.length) {
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        _playAudio('audio/themes/vesak_listening_complete.mp3');
      } else {
        // Automatically play next sound after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _playSound();
        });
      }
    } else {
      _playAudio('audio/themes/vesak_listening_wrong.mp3');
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8ECAE6),
              Color(0xFF219EBC),
              Color(0xFF023047),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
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
                        onTap: () => _playAudio('audio/themes/vesak_listening_prompt.mp3'),
                        child: Image(image: AppAssets.image('assets/images/items_and_objects/fairy_guide.png'),
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
_speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF023047),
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
                            passed ? const Color(0xFFFFB703) : Colors.white54,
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
                                color: const Color(0xFFFFB703),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFB703)
                                        .withValues(alpha: 0.5),
                                    blurRadius: 30,
                                    spreadRadius: 10,
                                  ),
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 24.0),
                  child: isCompleted
                      ? Stack(
                          children: [
                            AutoNavigateOverlay(
                                activity: widget.activity, module: widget.module),
                            Center(
                              child: ScaleTransition(
                                scale: _successAnim,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Future.delayed(const Duration(seconds: 4), () {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AvuruduCompletionScreen(
                      completedActivity: widget.activity,
                      module: widget.module,
                    ),
                  ),
                );
              }
            });
                                    },
                                    icon: const Icon(Icons.star_rounded, size: 24),
                                    label: const Text('ඊළඟට',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFB703),
                                      foregroundColor: const Color(0xFF023047),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 40, vertical: 16),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20)),
                                      elevation: 8,
                                    ),
                                  ),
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
                            return GestureDetector(
                              onTap: () => _checkAnswer(option),
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    )
                                  ],
                                ),
                                child: Center(
                                  child: Text(option,
                                      style: const TextStyle(fontSize: 50)),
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
      ),
    );
  }
}
