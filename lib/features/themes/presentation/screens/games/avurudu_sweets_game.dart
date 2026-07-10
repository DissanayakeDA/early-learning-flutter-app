import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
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
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();
  bool _isNarrating = false;
  int _narrationToken = 0;

  int _countedIndex = -1;
  bool _isCounting = false;
  final List<GlobalKey> _sweetKeys = List.generate(5, (_) => GlobalKey());

  final Map<int, GlobalKey> _optionKeys = {
    1: GlobalKey(),
    2: GlobalKey(),
    3: GlobalKey(),
    4: GlobalKey(),
    5: GlobalKey(),
  };

  Future<void> _playAudio(String path) async {
    final token = ++_narrationToken;
    if (mounted) setState(() => _isNarrating = true);
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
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

  /// Plays the wrong-answer sound immediately, bypassing the narration lock.
  /// This ensures the wrong sound always plays regardless of counting state.
  Future<void> _playWrongSound() async {
    try {
      if (ThemeSounds.isEnglish) {
        await ThemeSounds.play('audio/themes/avurudu_sweets_wrong.mp3', text: _speechText);
        return;
      }
      final player = AudioPlayer();
      await player.play(AppAssets.audioSource('audio/wrong.mp3'));
      player.onPlayerComplete.first.then((_) => player.dispose()).catchError((_) => player.dispose());
    } catch (e) {
      debugPrint("Error playing wrong sound: $e");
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

  void _runCountingSequence() {
    if (!mounted) return;
    setState(() {
      _isCounting = true;
      _countedIndex = -1;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final roundData = _rounds[_currentRound];
      final count = roundData['count'] as int;

      // 1. Counting phase
      for (int i = 0; i < count; i++) {
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;

        setState(() {
          _countedIndex = i;
        });

        // Trigger tactile haptics click feedback
        HapticFeedback.selectionClick();

        // Play cute pop sound
        await _audioPlayer.stop();
        await _audioPlayer.play(AppAssets.audioSource('audio/pop.wav'));

        // Move guide finger to point to this sweet
        final RenderBox? box = _sweetKeys[i].currentContext?.findRenderObject() as RenderBox?;
        if (box != null && mounted) {
          final pos = box.localToGlobal(Offset.zero);
          final size = box.size;
          final center = pos + Offset(size.width / 2, size.height / 2);

          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;

          final startX = (center.dx / screenSize.width) * 2 - 1;
          final startY = (center.dy / screenSize.height) * 2 - 1;
          final align = Alignment(startX, startY);

          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.tap,
            guideType: TeacherGuideType.hand,
            start: align,
            end: align,
            targets: [align],
          );
        }
      }

      // 2. Options phase
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      setState(() {
        _isCounting = false;
      });

      // Show guide hand pointing/tapping the correct option
      final correctCount = roundData['count'] as int;
      final RenderBox? optionBox = _optionKeys[correctCount]?.currentContext?.findRenderObject() as RenderBox?;
      if (optionBox != null && mounted) {
        final pos = optionBox.localToGlobal(Offset.zero);
        final size = optionBox.size;
        final center = pos + Offset(size.width / 2, size.height / 2);

        final mediaQuery = MediaQuery.of(context);
        final screenSize = mediaQuery.size;

        final startX = (center.dx / screenSize.width) * 2 - 1;
        final startY = (center.dy / screenSize.height) * 2 - 1;
        final align = Alignment(startX, startY);

        showAvuruduTeacherGuide(
          context,
          action: AvuruduGuideAction.tap,
          guideType: TeacherGuideType.hand,
          start: align,
          end: align,
          targets: [align],
        );
      } else {
        // Fallback options alignment
        const fallbackAlignMap = {
          2: Alignment(-0.42, 0.68),
          3: Alignment(0.0, 0.68),
          4: Alignment(0.42, 0.68),
        };
        final fallbackAlign = fallbackAlignMap[correctCount] ?? Alignment.center;
        showAvuruduTeacherGuide(
          context,
          guideType: TeacherGuideType.hand,
          start: fallbackAlign,
          end: fallbackAlign,
          targets: [fallbackAlign],
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Play the intro voice prompt first
      await _playAudio('audio/themes/avurudu_sweets_prompt.mp3');
      // Wait for it to finish playing (or fallback timeout of 5 seconds) before starting count
      await _waitForAudioOrTimeout(fallbackSeconds: 5);
      if (mounted) {
        _runCountingSequence();
      }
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
    if (_isCounting || _roundSuccess || _isCompleted) return;

    final roundData = _rounds[_currentRound];
    final correctCount = roundData['count'] as int;

    if (option == correctCount) {
      // Correct answer!
      setState(() {
        _roundSuccess = true;
        _showError = false;
        _selectedWrongAnswer = -1;
      });

      HapticFeedback.mediumImpact();
      _successCtrl.forward(from: 0);

      if (_currentRound < _rounds.length - 1) {
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (mounted) {
            setState(() {
              _currentRound++;
              _roundSuccess = false;
            });
            _runCountingSequence();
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
      _playWrongSound();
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
                _runCountingSequence();
                _playAudio('audio/themes/avurudu_sweets_prompt.mp3');
              }
            },
            icon: const AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: Icon(Icons.replay_rounded, key: ValueKey('replay')),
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
          const Positioned.fill(
            child: CustomPaint(
              painter: AvuruduGardenPainter(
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
                                        final isCounted = _countedIndex >= idx;
                                        final isActive = _countedIndex == idx;

                                        return AnimatedScale(
                                          scale: isActive ? 1.25 : isCounted ? 1.12 : 1.0,
                                          duration: const Duration(milliseconds: 500),
                                          curve: Curves.elasticOut,
                                          child: AnimatedBuilder(
                                            key: _sweetKeys[idx],
                                            animation: _bounceAnim,
                                            builder: (context, child) {
                                              return Transform.rotate(
                                                angle: idx * 0.2 +
                                                    (_bounceAnim.value * 0.05),
                                                child: child,
                                              );
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isActive
                                                      ? Colors.amber.shade600
                                                      : isCounted
                                                          ? Colors.green.shade400
                                                          : Colors.transparent,
                                                  width: 4.0,
                                                ),
                                                boxShadow: isActive
                                                    ? [
                                                        BoxShadow(
                                                          color: Colors.amber.shade400
                                                              .withValues(alpha: 0.8),
                                                          blurRadius: 15,
                                                          spreadRadius: 4,
                                                        )
                                                      ]
                                                    : isCounted
                                                        ? [
                                                            BoxShadow(
                                                              color: Colors.green.shade300
                                                                  .withValues(alpha: 0.5),
                                                              blurRadius: 10,
                                                            )
                                                          ]
                                                        : [],
                                              ),
                                              child: Stack(
                                                clipBehavior: Clip.none,
                                                children: [
                                                  Image(
                                                    image: AppAssets.image(imagePath),
                                                    width: 75,
                                                    height: 75,
                                                    fit: BoxFit.contain,
                                                  ),
                                                  AnimatedPositioned(
                                                    duration: const Duration(milliseconds: 400),
                                                    curve: Curves.elasticOut,
                                                    top: isCounted ? 0 : 20,
                                                    bottom: isCounted ? 0 : 20,
                                                    left: isCounted ? 0 : 20,
                                                    right: isCounted ? 0 : 20,
                                                    child: AnimatedOpacity(
                                                      duration: const Duration(milliseconds: 250),
                                                      opacity: isCounted ? 1.0 : 0.0,
                                                      child: const _CuteSmilingFace(),
                                                    ),
                                                  ),
                                                  Positioned(
                                                    right: -6,
                                                    top: -6,
                                                    child: AnimatedScale(
                                                      scale: isCounted ? 1.0 : 0.0,
                                                      duration: const Duration(milliseconds: 600),
                                                      curve: Curves.elasticOut,
                                                      child: Container(
                                                        padding: const EdgeInsets.all(6),
                                                        decoration: BoxDecoration(
                                                          color: isActive
                                                              ? Colors.amber.shade700
                                                              : Colors.green.shade600,
                                                          shape: BoxShape.circle,
                                                          border: Border.all(
                                                            color: Colors.white,
                                                            width: 1.5,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          '${idx + 1}',
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.bold,
                                                            height: 1.0,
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
                            child: const Padding(
                              padding:
                                  EdgeInsets.symmetric(horizontal: 32),
                              child: SizedBox(
                                width: double.infinity,
                                child: SizedBox.shrink(),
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
                                    key: _optionKeys[option],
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

class _CuteSmilingFace extends StatelessWidget {
  const _CuteSmilingFace();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CuteFacePainter(),
    );
  }
}

class _CuteFacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 1. Draw rosy cheeks (blush)
    paint.color = Colors.pink.shade300.withValues(alpha: 0.6);
    // Left cheek
    canvas.drawCircle(Offset(size.width * 0.22, size.height * 0.55), 7.0, paint);
    // Right cheek
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.55), 7.0, paint);

    // 2. Draw cute curved happy eyes (^ ^)
    final eyePaint = Paint()
      ..color = const Color(0xFF4E342E) // Dark brown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    // Left eye path
    final leftEyePath = Path()
      ..moveTo(size.width * 0.22, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.33,
        size.width * 0.38,
        size.height * 0.44,
      );
    canvas.drawPath(leftEyePath, eyePaint);

    // Right eye path
    final rightEyePath = Path()
      ..moveTo(size.width * 0.62, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.33,
        size.width * 0.78,
        size.height * 0.44,
      );
    canvas.drawPath(rightEyePath, eyePaint);

    // 3. Draw a happy cute open mouth
    final mouthPaint = Paint()
      ..color = const Color(0xFFD81B60) // Rose/pink
      ..style = PaintingStyle.fill;

    final mouthPath = Path()
      ..moveTo(size.width * 0.42, size.height * 0.58)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.76,
        size.width * 0.58,
        size.height * 0.58,
      )
      ..close();
    canvas.drawPath(mouthPath, mouthPaint);

    // Dark line for the mouth border
    final mouthBorderPaint = Paint()
      ..color = const Color(0xFF4E342E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final mouthBorderPath = Path()
      ..moveTo(size.width * 0.42, size.height * 0.58)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.76,
        size.width * 0.58,
        size.height * 0.58,
      );
    canvas.drawPath(mouthBorderPath, mouthBorderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
