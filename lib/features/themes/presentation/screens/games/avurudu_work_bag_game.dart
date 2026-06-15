import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

// 💼 Leaving for Work Game (රැකී රක්ෂා සඳහා පිටත්ව යාම) — Prepare Father's lunchbox with healthy food & select numbers 1-5 in order
class AvuruduWorkBagGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduWorkBagGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduWorkBagGame> createState() => _AvuruduWorkBagGameState();
}

class _AvuruduWorkBagGameState extends State<AvuruduWorkBagGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentStep = 1; // 1: Select healthy plate, 2: Select numbers 1-5
  bool _showError = false;
  String _errorMsg = '';
  bool _roundSuccess = false;
  bool _isCompleted = false;
  bool _isTransitioning = false;

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await TtsHelper.stop();
      await _audioPlayer.play(AssetSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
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

  // Step 1: Food Plates
  final List<Map<String, dynamic>> _plates = [
    {
      'id': 'sweets',
      'label': 'පැනිරස කෑම',
      'emojis': '🍭 🍬 🍩 🍰',
      'desc': 'ලොලිපොප්, ටොෆි, ඩෝනට්ස්',
      'isCorrect': false,
    },
    {
      'id': 'nutritious',
      'label': 'ගුණදායී කෑම',
      'emojis': '🍛 🥦 🐟 🥛 🍎',
      'desc': 'බත්, එළවළු, මාළු, කිරි, ඇපල්',
      'isCorrect': true,
    },
  ];

  // Step 2: Numbers
  final List<int> _shuffledNumbers = [1, 2, 3, 4, 5];
  final List<int> _selectedNumbers = [];

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _plates.shuffle();
    _shuffledNumbers.shuffle();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAudio('audio/avurudu_work_bag_prompt.mp3');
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

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _audioPlayer.dispose();
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _onPlateTap(Map<String, dynamic> plate) async {
    if (_roundSuccess || _isTransitioning || _currentStep != 1) return;

    if (plate['isCorrect'] as bool) {
      setState(() {
        _roundSuccess = true;
        _isTransitioning = true;
      });
      _successCtrl.forward(from: 0);

      await _playAudio('audio/avurudu_work_bag_correct_plate.mp3');
      await _waitForAudioOrTimeout(fallbackSeconds: 10);

      if (!mounted) return;
      setState(() {
        _currentStep = 2;
        _roundSuccess = false;
        _isTransitioning = false;
      });
      // Removed TTS speak to avoid robotic voice
    } else {
      setState(() {
        _showError = true;
        _isTransitioning = true;
        _errorMsg =
            '❌ අයියෝ! පැනිරස කෑම විතරක් සිරුරට ගුණදායක නැහැ. බත් සහ එළවළු තියෙන ගුණදායී කෑම පිඟාන තෝරන්න.';
      });
      _shakeCtrl.forward(from: 0);
      await _playAudio('audio/avurudu_work_bag_wrong.mp3');
      await _waitForAudioOrTimeout(fallbackSeconds: 9);
      if (mounted) {
        setState(() {
          _showError = false;
          _isTransitioning = false;
        });
      }
    }
  }

  void _onNumberTap(int number) {
    if (_isCompleted || _isTransitioning || _currentStep != 2) return;

    final int nextCorrect = _selectedNumbers.length + 1;
    if (number == nextCorrect) {
      setState(() {
        _selectedNumbers.add(number);
        _showError = false;
      });

      if (_selectedNumbers.length == 5) {
        setState(() {
          _isCompleted = true;
          widget.activity.isCompleted = true;
        });
        _successCtrl.forward(from: 0);
        // Removed TTS speak to avoid robotic voice
      }
    } else {
      setState(() {
        _showError = true;
        _errorMsg =
            '❌ වැරදියි! පිළිවෙළට තෝරන්නකෝ! 1 සිට 5 දක්වා පිළිවෙළට තෝරන්න.';
      });
      _shakeCtrl.forward(from: 0);
      // Removed TTS speak to avoid robotic voice
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) {
          setState(() => _showError = false);
        }
      });
    }
  }

  String get _speechText {
    if (_showError) {
      return _errorMsg;
    }
    if (_roundSuccess) {
      if (_currentStep == 1) {
        return '🌟 විශිෂ්ටයි! ඔයා තාත්තාට ගුණදායී කෑම පිඟාන තෝරා දුන්නා! දැන් අපි ඊළඟට යමු!';
      }
    }
    if (_isCompleted) {
      return '✨ නියමයි! තාත්තා සතුටින් වැඩට පිටත් වුණා! සුභ ගමන්! 👨💼🚗';
    }

    switch (_currentStep) {
      case 1:
        return '🍱 තාත්තා වැඩට යන්න ලෑස්ති වෙනවා! තාත්තාට දෙන්න ගුණදායී කෑම තියෙන පිඟාන තෝරන්නකෝ!';
      case 2:
        final int next = _selectedNumbers.length + 1;
        return '🔢 දැන් 1 සිට 5 දක්වා ඉලක්කම් පිළිවෙළට තෝරන්නකෝ! (ඊළඟට තෝරන්න ඕනෑ ඉලක්කම: $next)';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D47A1), // Cute deep blue title
      ),
      body: Container(
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: const AvuruduGardenPainter(
                  skyTopColor: Color(0xFF4FC3F7),
                  skyMidColor: Color(0xFFB3E5FC),
                  skyBotColor: Color(0xFFE8F5E9),
                  backHillTopColor: Color(0xFF9CCC65),
                  foreHillTopColor: Color(0xFF81C784),
                ),
              ),
            ),
            // Floating warm light glows/bokeh
            Positioned(
              top: -50,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.blue.withValues(alpha: 0.1),
                      Colors.blue.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 120,
              right: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.amberAccent.withValues(alpha: 0.08),
                      Colors.amberAccent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 260,
              left: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.amberAccent.withValues(alpha: 0.07),
                      Colors.amberAccent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Scattered background details
            const Positioned(
              top: 130,
              right: 40,
              child: Opacity(
                opacity: 0.15,
                child: Text('✨',
                    style: TextStyle(fontSize: 24, color: Colors.blue)),
              ),
            ),
            const Positioned(
              bottom: 220,
              left: 45,
              child: Opacity(
                opacity: 0.08,
                child: Text('🍱',
                    style: TextStyle(fontSize: 30, color: Colors.blue)),
              ),
            ),
            const Positioned(
              top: 360,
              right: 50,
              child: Opacity(
                opacity: 0.08,
                child: Text('🍛',
                    style: TextStyle(fontSize: 22, color: Colors.blue)),
              ),
            ),
            const Positioned(
              bottom: 90,
              right: 120,
              child: Opacity(
                opacity: 0.06,
                child: Text('🚗',
                    style: TextStyle(fontSize: 26, color: Colors.blue)),
              ),
            ),
            const Positioned(
              top: 240,
              left: 60,
              child: Opacity(
                opacity: 0.06,
                child: Text('👨‍💼',
                    style: TextStyle(fontSize: 28, color: Colors.blue)),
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
                      children: List.generate(2, (idx) {
                        final isCurrent = idx == _currentStep - 1;
                        final isPassed = idx < _currentStep - 1;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: isCurrent ? 24 : 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: isPassed
                                ? Colors.green.shade400
                                : isCurrent
                                    ? Colors.blue.shade400
                                    : Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                  ),

                  // ── Central Scene ─────────────────────────────────────
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: _buildCentralScene(size),
                    ),
                  ),

                  // ── Brain Speech Bubble ───────────────────────────────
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
                                color: Colors.blue.shade200, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(children: [
                            GestureDetector(
                              onTap: () {
                                if (_isTransitioning) return;
                                if (_currentStep == 1) {
                                  _playAudio('audio/avurudu_work_bag_prompt.mp3');
                                } else {
                                  _playAudio('audio/avurudu_work_bag_prompt.mp3');
                                }
                              },
                              child: Image.asset(
                                  'assets/images/fairy_guide.png',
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
                                            : Colors.blue.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: HighlightedTtsText(
                                  text: _speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _roundSuccess || _isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFF0D47A1),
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

                  // ── Interaction Panel ─────────────────────────────────
                  Expanded(
                    flex: 3,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                            width: 1.5),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: _buildInteractionPanel(size),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCentralScene(Size size) {
    if (_currentStep == 1) {
      return AnimatedBuilder(
        animation: _glowAnim,
        builder: (_, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 155,
                height: 155,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent
                          .withValues(alpha: 0.1 + _glowAnim.value * 0.2),
                      blurRadius: 40 + _glowAnim.value * 20,
                      spreadRadius: 8,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.5),
                      border: Border.all(
                        color: Colors.white,
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(65),
                        child: Image.asset(
                          'assets/images/father.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'තාත්තා (Father) 👨‍💼',
                    style: TextStyle(
                      color: Color(0xFF0D47A1),
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    } else {
      // Step 2 central scene: numbers selected trace
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('👨‍💼', style: TextStyle(fontSize: 42)),
              const SizedBox(width: 8),
              Row(
                children: List.generate(
                  5,
                  (index) {
                    final numValue = index + 1;
                    final isPassed = _selectedNumbers.contains(numValue);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color:
                            isPassed ? Colors.green.shade400 : Colors.white70,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isPassed ? Colors.green : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$numValue',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isPassed ? Colors.white : Colors.black54,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              const Text('🚗', style: TextStyle(fontSize: 42)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _isCompleted
                ? 'තාත්තා වැඩට පිටත් වුණා! 🎉'
                : 'පිළිවෙළට ඉලක්කම් තෝරන්න!',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _isCompleted ? Colors.green : const Color(0xFF0D47A1),
            ),
          )
        ],
      );
    }
  }

  Widget _buildInteractionPanel(Size size) {
    if (_currentStep == 1) {
      return Column(
        children: [
          const Text('🍛 ගුණදායී කෑම පිඟාන තෝරන්න:',
              style: TextStyle(
                  color: Color(0xFF0D47A1),
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _plates.map((plate) {
                return GestureDetector(
                  onTap: () => _onPlateTap(plate),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: size.width * 0.32,
                        height: size.width * 0.32,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.orange.shade300,
                            width: 5.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.orange.shade200,
                              width: 1.0,
                            ),
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            plate['emojis'] as String,
                            style: const TextStyle(fontSize: 22, height: 1.2),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        plate['label'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0D47A1),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: size.width * 0.35,
                        child: Text(
                          plate['desc'] as String,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.black54,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else {
      // Step 2 numbers selection
      if (_isCompleted) {
        return Center(
          child: ScaleTransition(
            scale: _successAnim,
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
                icon: const Icon(Icons.star_rounded, size: 22),
                label: const Text('නියමයි! ඊළඟට යමු 🎉',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[500],
                  foregroundColor: const Color(0xFF0D47A1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          const Text('🔢 1 සිට 5 දක්වා පිළිවෙළට තෝරන්න:',
              style: TextStyle(
                  color: Color(0xFF0D47A1),
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _shuffledNumbers.map((number) {
                final isSelected = _selectedNumbers.contains(number);
                return GestureDetector(
                  onTap: () => _onNumberTap(number),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: size.width * 0.15,
                    height: size.width * 0.18,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.green.shade100 : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isSelected ? Colors.green : Colors.orange.shade300,
                        width: 3.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$number',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: isSelected
                              ? Colors.green.shade900
                              : const Color(0xFF0D47A1),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    }
  }
}
