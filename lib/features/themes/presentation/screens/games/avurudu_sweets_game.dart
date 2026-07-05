import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/assets/app_assets.dart';

// 🥨 Sweets Counting Game (ගණන් කරන්න) — Count Kokis, Kevum, Asmi, and Aluwa!
class AvuruduSweetsGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduSweetsGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduSweetsGame> createState() => _AvuruduSweetsGameState();
}

class _AvuruduSweetsGameState extends State<AvuruduSweetsGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isNarrating = false;
  int _narrationToken = 0;

  Future<void> _playAudio(String path) async {
    final token = ++_narrationToken;
    if (mounted) setState(() => _isNarrating = true);
    try {
      await _audioPlayer.stop();
      if (ThemeSounds.isEnglish) {
        await ThemeSounds.play(path, text: _speechText);
        _unlockNarration(token);
        return;
      }
      final actualPath = path == 'audio/themes/avurudu_sweets_wrong.mp3'
          ? 'audio/wrong.mp3'
          : path;
      await _audioPlayer.play(AppAssets.audioSource(actualPath));
      _unlockNarrationWhenComplete(token);
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
      _unlockNarration(token);
    }
  }

  void _unlockNarration(int token) {
    if (mounted && token == _narrationToken) {
      setState(() => _isNarrating = false);
    }
  }

  void _unlockNarrationWhenComplete(int token, {int fallbackSeconds = 10}) {
    Future.any([
      _audioPlayer.onPlayerComplete.first,
      Future.delayed(Duration(seconds: fallbackSeconds)),
    ]).then((_) => _unlockNarration(token));
  }

  Future<void> _waitForAudioOrTimeout({int fallbackSeconds = 8}) async {
    try {
      await Future.any([
        _audioPlayer.onPlayerComplete.first,
        Future.delayed(Duration(seconds: fallbackSeconds)),
      ]);
    } catch (e) {
      debugPrint("Error waiting for audio: $e");
    }
  }

  // 2 rounds of counting sweets
  final List<Map<String, dynamic>> _rounds = [
    {
      'imagePath': 'assets/images/items_and_objects/kokis.png',
      'label': 'කොකිස්',
      'count': 3,
      'options': [2, 3, 4, 5],
    },
    {
      'imagePath': 'assets/images/aluwa.png',
      'label': 'අළුවා',
      'count': 2,
      'options': [1, 2, 3, 4],
    },
  ];

  int _currentRound = 0;
  bool _showError = false;
  int _selectedWrongAnswer = -1;
  bool _roundSuccess = false;
  bool _isCompleted = false;

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _bounceCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.42, 0.68),
        end: const Alignment(0.42, 0.68),
        targets: const [
          Alignment(-0.42, 0.68),
          Alignment(0.0, 0.68),
          Alignment(0.42, 0.68),
        ],
      );
      _playAudio('audio/themes/avurudu_sweets_prompt.mp3');
    });

    _brainCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7)
        .animate(CurvedAnimation(parent: _brainCtrl, curve: Curves.easeInOut));

    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    // Bouncing animation for sweets inside the tray
    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _bounceAnim = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _bounceCtrl.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onOptionTap(int option) {
    if (_roundSuccess || _isCompleted) return;

    final roundData = _rounds[_currentRound];
    final correctCount = roundData['count'] as int;

    if (option == correctCount) {
      // Correct answer!
      setState(() {
        _roundSuccess = true;
        _showError = false;
        _selectedWrongAnswer = -1;
      });

      _successCtrl.forward(from: 0);

      if (_currentRound < _rounds.length - 1) {
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (mounted) {
            setState(() {
              _currentRound++;
              _roundSuccess = false;
            });
          }
        });
      } else {
        _playAudio('audio/themes/avurudu_sweets_completed.mp3');
        _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
          if (mounted) {
            setState(() {
              _isCompleted = true;
              widget.activity.isCompleted = true;
            });
            _successCtrl.forward();

            // Automatically navigate to Stage 2 UI (Completion Screen)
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
      }
    } else {
      // Wrong answer!
      setState(() {
        _showError = true;
        _selectedWrongAnswer = option;
      });
      _shakeCtrl.forward(from: 0);
      _playAudio('audio/themes/avurudu_sweets_wrong.mp3');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _showError = false;
            _selectedWrongAnswer = -1;
          });
        }
      });
    }
  }

  String _localizedLabel(String label) {
    switch (label) {
      case 'කොකිස්':
        return ThemeLocalizer.translate('sweets_label_kokis', label);
      case 'අළුවා':
        return ThemeLocalizer.translate('sweets_label_aluwa', label);
    }
    return label;
  }

  String get _speechText {
    if (_isCompleted) {
      return ThemeLocalizer.translate(
          'sweets_done', '🎉 නියමයි! රස කැවිලි ඔක්කොම හරි!');
    }
    if (_roundSuccess) {
      return ThemeLocalizer.translate('sweets_next', '🌟 නියමයි! ඊළඟ එක බලමු!');
    }

    final roundData = _rounds[_currentRound];
    final label = roundData['label'] as String;

    if (_showError) {
      return ThemeLocalizer.translate('sweets_err', '❌ ආයෙත් ගණන් කරමු!');
    }

    return ThemeLocalizer.translate('sweets_count_q', '🧮 {item} කීයද?')
        .replaceFirst('{item}', _localizedLabel(label));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final roundData = _rounds[_currentRound];
    final imagePath = roundData['imagePath'] as String;
    final count = roundData['count'] as int;
    final options = roundData['options'] as List<int>;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: () {
              if (_isCompleted) {
                _playAudio('audio/themes/avurudu_sweets_completed.mp3');
              } else {
                _playAudio('audio/themes/avurudu_sweets_prompt.mp3');
              }
            },
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: const Icon(Icons.replay_rounded, key: ValueKey('replay')),
            ),
            tooltip: ThemeLocalizer.translate('replay', 'නැවත අහන්න'),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              shape: const CircleBorder(),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: const CustomPaint(
              painter: const AvuruduGardenPainter(
                  skyTopColor: Color(0xFFF8BBD0),
                  skyMidColor: Color(0xFFFFF59D),
                  skyBotColor: Color(0xFFFFFFFF)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Top Progress Dots ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_rounds.length, (idx) {
                      final isCurrent = idx == _currentRound;
                      final isPassed = idx < _currentRound;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: isCurrent ? 24 : 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isPassed
                              ? Colors.green.shade400
                              : isCurrent
                                  ? Colors.pink.shade400
                                  : Colors.pink.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                ),

                // ── Sweets Tray Scene (Counting Board) ─────────────────
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Traditional Tray (වට්ටිය)
                        ScaleTransition(
                          scale: _bounceAnim,
                          child: Container(
                            width: size.width * 0.75,
                            height: size.width * 0.75,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF8D6E63)
                                  .withValues(alpha: 0.85),
                              border: Border.all(
                                color: Colors.amber.shade200,
                                width: 6.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                )
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Tray texture pattern lines
                                ...List.generate(4, (i) {
                                  return Transform.rotate(
                                    angle: i * 45 * 3.14159 / 180,
                                    child: Container(
                                      width: double.infinity,
                                      height: 1.5,
                                      color: Colors.amber.shade100
                                          .withValues(alpha: 0.12),
                                    ),
                                  );
                                }),

                                // Sweets emojis grid inside the tray
                                if (_roundSuccess)
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Text('🌟🎉🌟',
                                            style: TextStyle(fontSize: 48)),
                                        const SizedBox(height: 6),
                                        Text(
                                          ThemeLocalizer.translate(
                                                  'sweets_great',
                                                  'හරිම දක්ෂයි! ({count})')
                                              .replaceFirst(
                                                  '{count}', '$count'),
                                          style: const TextStyle(
                                            color: Color(0xFFC2185B),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Center(
                                    child: Wrap(
                                      spacing: 14,
                                      runSpacing: 14,
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: List.generate(count, (idx) {
                                        return AnimatedBuilder(
                                          animation: _bounceAnim,
                                          builder: (context, child) {
                                            return Transform.rotate(
                                              angle: idx * 0.2 +
                                                  (_bounceAnim.value * 0.05),
                                              child: child,
                                            );
                                          },
                                          child: Image(
                                            image: AppAssets.image(imagePath),
                                            width: 75,
                                            height: 75,
                                            fit: BoxFit.contain,
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Mascot Speech Bubble ──────────────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  AnimatedBuilder(
                    animation: _brainAnim,
                    builder: (_, child) => Transform.translate(
                        offset: Offset(0, _brainAnim.value), child: child),
                    child: AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) => Transform.translate(
                          offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                          child: child),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.pink.shade100, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(children: [
                            GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  _playAudio(
                                      'audio/themes/avurudu_sweets_completed.mp3');
                                } else {
                                  _playAudio(
                                      'audio/themes/avurudu_sweets_prompt.mp3');
                                }
                              },
                              child: Image(
                                  image: AppAssets.image(
                                      'assets/images/items_and_objects/fairy_guide.png'),
                                  height: 62,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧚',
                                      style: TextStyle(fontSize: 40))),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: _showError
                                      ? const Color(0xFFFFEBEE)
                                      : _roundSuccess || _isCompleted
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                  border: Border.all(
                                    color: _showError
                                        ? Colors.red.shade200
                                        : _roundSuccess || _isCompleted
                                            ? Colors.green.shade300
                                            : Colors.pink.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  _speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _roundSuccess || _isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFF880E4F),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),

                // ── Number Buttons (Choices) ───────────────────────────
                Expanded(
                  flex: 2,
                  child: Center(
                    child: _isCompleted
                        ? ScaleTransition(
                            scale: _successAnim,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 32),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AvuruduCompletionScreen(
                                        completedActivity: widget.activity,
                                        module: widget.module,
                                      ),
                                    ),
                                  ),
                                  icon:
                                      const Icon(Icons.star_rounded, size: 24),
                                  label:
                                      AvuruduTeacherGuideConfig.showActivityText
                                          ? Text(
                                              ThemeLocalizer.translate(
                                                  'great_next',
                                                  'නියමයි! ඊළඟට යමු 🎉'),
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold),
                                            )
                                          : const SizedBox.shrink(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber[500],
                                    foregroundColor: const Color(0xFF880E4F),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    elevation: 8,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20)),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: options.map((option) {
                                final isWrong = _selectedWrongAnswer == option;
                                return GestureDetector(
                                  onTap: () => _onOptionTap(option),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: size.width * 0.20,
                                    height: 105,
                                    decoration: BoxDecoration(
                                      color: isWrong
                                          ? Colors.red.shade50
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isWrong
                                            ? Colors.red
                                            : Colors.pink.shade200,
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.pink.shade900
                                              .withValues(alpha: 0.08),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        )
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$option',
                                        style: TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w900,
                                          color: isWrong
                                              ? Colors.red[800]
                                              : const Color(0xFFC2185B),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: AvuruduNarrationLock(locked: _isNarrating),
          ),
        ],
      ),
    );
  }
}
