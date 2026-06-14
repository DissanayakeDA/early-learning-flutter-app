import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../avurudu_node_painters.dart';

// 🛕 Temple Game (පන්සල් යමු) — Refactored to Flower Tray & Lamp Lighting
class AvuruduTempleGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduTempleGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<AvuruduTempleGame> createState() => _AvuruduTempleGameState();
}

class _AvuruduTempleGameState extends State<AvuruduTempleGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _stage = 1; // 1: Prepare Flower Tray, 2: Light Clay Lamps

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


  int _targetFlowerCount = 3;
  List<int> _numberOptions = [];
  final List<Map<String, dynamic>> _flowers = [];

  // Stage 2: Clay Lamps lighting state
  final List<bool> _lampsLit = [false, false, false];
  final List<int> _lampsLitOrder = [0, 0, 0];
  List<int> _lampNumberOptions = [];

  bool _showError = false;
  String _errorMsg = '';
  bool _isCompleted = false;

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _targetFlowerCount = random.nextInt(4) + 3; // 3 to 6
    _numberOptions = [_targetFlowerCount];
    while (_numberOptions.length < 3) {
      int option = random.nextInt(6) + 2; // 2 to 7
      if (!_numberOptions.contains(option)) {
        _numberOptions.add(option);
      }
    }
    _numberOptions.shuffle();

    final flowerTypes = ['jasmine', 'lotus', 'araliya'];
    final double radius = 70.0;
    for (int i = 0; i < _targetFlowerCount; i++) {
      final double angle =
          (i * 2 * math.pi) / _targetFlowerCount - (math.pi / 2);
      _flowers.add({
        'type': flowerTypes[random.nextInt(flowerTypes.length)],
        'angle': angle,
        'radius': radius,
      });
    }

    // Initialize lamp count options
    _lampNumberOptions = [3];
    while (_lampNumberOptions.length < 3) {
      int option = random.nextInt(4) + 1; // 1 to 4
      if (!_lampNumberOptions.contains(option)) {
        _lampNumberOptions.add(option);
      }
    }
    _lampNumberOptions.shuffle();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAudio('audio/avurudu_temple_prompt.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 12).then((_) {
        if (mounted && _stage == 1) {
          setState(() {
            _stage = 2;
          });
          _successCtrl.forward(from: 0);
        }
      });
    });

    _brainBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _brainBounce, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }


  void _onNumberSelected(int number) {
    // Disabled during auto-transition to Stage 2 after voice prompt
  }

  void _onLampNumberSelected(int number) {
    if (_stage != 2) return;

    if (number == 3) {
      setState(() {
        _stage = 3;
        _showError = false;
      });
      TtsHelper.speak(_speechText);
      _successCtrl.forward(from: 0);
    } else {
      setState(() {
        _showError = true;
        _errorMsg = '❌ අයියෝ වැරදියි! පහන් කීයක් තියෙනවද කියලා ආයෙත් බලමු!';
      });
      _shakeCtrl.forward(from: 0);
      _playAudio('audio/avurudu_temple_wrong.mp3');
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showError = false;
          });
        }
      });
    }
  }

  void _checkStage2Completion() {
    if (_lampsLit[0] && _lampsLit[1] && _lampsLit[2]) {
      _playAudio('audio/avurudu_temple_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 8).then((_) {
        if (mounted) {
          setState(() {
            _isCompleted = true;
            widget.activity.isCompleted = true;
          });
          _successCtrl.forward();
        }
      });
    }
  }


  String _getFlowerEmoji(String id) {
    if (id == 'jasmine') return '💮';
    if (id == 'lotus') return '🪷';
    return '🌼';
  }

  String get _speechText {
    if (_isCompleted) {
      return '🙏 සාධු! සාධු! ලස්සනයි! 🙏';
    }
    if (_showError) {
      return _errorMsg;
    }
    if (_stage == 1) {
      return '🪷 මල් වට්ටියේ මල් කීයක් තියෙනවද ගණන් කරමු!';
    } else if (_stage == 2) {
      return '🪔 මේසය උඩ පහන් කීයක් තියෙනවද කියලා ගණන් කරලා, නිවැරදි අංකය තෝරන්න!';
    } else {
      return '🪔 නියමයි! පහන් තුනයි! දැන් ඉටිපන්දමෙන් පහන් පත්තු කරමු!';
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
        foregroundColor: const Color(0xFF4A148C),
      ),
      body: Stack(
        children: [
          // ── Beautiful Custom Garden/Temple Background ──
          Positioned.fill(
            child: const CustomPaint(
              painter: const AvuruduGardenPainter(
                showStupa: true,
                skyTopColor: Color(0xFFE0F7FA),
                skyMidColor: Color(0xFFFFF9C4),
                skyBotColor: Color(0xFFFFFFFF),
                backHillTopColor: Color(0xFFC5E1A5),
                foreHillTopColor: Color(0xFFD4E157),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Game Play Area ───────────────────────────────────────
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.purple.shade100,
                          width: 2.0,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_stage == 1) ...[
                            // Stage 1: Wicker Flower Tray Preparing
                            Positioned(
                              top: 8,
                              child: const Text(
                                '🪷',
                                style: TextStyle(fontSize: 32),
                              ),
                            ),

                            // The Wicker Tray (මල් වට්ටිය)
                            Positioned(
                              top: 35,
                              bottom: 10,
                              left: 10,
                              right: 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const RadialGradient(
                                    colors: [
                                      Color(0xFFF5F5F5),
                                      Color(0xFFE0D4C3),
                                      Color(0xFFD2B48C)
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFF8D6E63),
                                      width: 6.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.15),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    )
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Inner wicker weave ring 1
                                    Center(
                                      child: Container(
                                        width: size.width * 0.55,
                                        height: size.width * 0.55,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFF8D6E63)
                                                .withValues(alpha: 0.25),
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Inner wicker weave ring 2
                                    Center(
                                      child: Container(
                                        width: size.width * 0.35,
                                        height: size.width * 0.35,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFF8D6E63)
                                                .withValues(alpha: 0.15),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Scattered flowers in the tray
                                    Positioned.fill(
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          for (final flower in _flowers)
                                            Transform.translate(
                                              offset: Offset(
                                                math.cos(flower['angle']
                                                        as double) *
                                                    (flower['radius']
                                                        as double),
                                                math.sin(flower['angle']
                                                        as double) *
                                                    (flower['radius']
                                                        as double),
                                              ),
                                              child: Text(
                                                _getFlowerEmoji(
                                                    flower['type'] as String),
                                                style: const TextStyle(
                                                    fontSize: 70),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ] else ...[
                            // Stage 2: Lighting Lamps

                            // Altar table with lamps
                            Positioned(
                              bottom: 15,
                              left: 20,
                              right: 20,
                              child: Column(
                                children: [
                                  // The lamps row
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildClayLamp(0),
                                      _buildClayLamp(1),
                                      _buildClayLamp(2),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Wooden altar base
                                  Container(
                                    width: double.infinity,
                                    height: 25,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF5D4037),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFF3E2723),
                                          width: 2),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        )
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      '🙏',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Completed flower tray placed on a pedestal above the altar
                            Positioned(
                              top: 30,
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const RadialGradient(
                                    colors: [
                                      Color(0xFFF5F5F5),
                                      Color(0xFFE0D4C3),
                                      Color(0xFFD2B48C)
                                    ],
                                  ),
                                  border: Border.all(
                                      color: const Color(0xFF8D6E63),
                                      width: 3.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    )
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                      top: 15,
                                      child: Text('💮',
                                          style: const TextStyle(fontSize: 20)),
                                    ),
                                    Positioned(
                                      bottom: 15,
                                      left: 15,
                                      child: Text('🪷',
                                          style: const TextStyle(fontSize: 20)),
                                    ),
                                    Positioned(
                                      bottom: 15,
                                      right: 15,
                                      child: Text('🌼',
                                          style: const TextStyle(fontSize: 20)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Brain Mascot + Speech Bubble ────────────────────────
                AnimatedBuilder(
                  animation: _brainAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _brainAnim.value),
                    child: child,
                  ),
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      child: GestureDetector(
                        onTap: () {
                          if (_isCompleted) {
                            _playAudio('audio/avurudu_temple_completed.mp3');
                          } else if (_stage == 1 || _stage == 2) {
                            _playAudio('audio/avurudu_temple_prompt.mp3');
                          } else {
                            TtsHelper.speak(_speechText);
                          }
                        },

                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.purple.shade200, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              // Brain mascot
                              Image.asset('assets/images/fairy_guide.png',
                                  height: 60,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧚',
                                      style: TextStyle(fontSize: 38))),

                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: _showError
                                        ? const Color(0xFFFFEBEE)
                                        : _isCompleted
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
                                          : _isCompleted
                                              ? Colors.green.shade300
                                              : Colors.purple.shade200,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: HighlightedTtsText(
                                    text: _speechText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _showError
                                          ? Colors.red[800]
                                          : _isCompleted
                                              ? Colors.green[800]
                                              : const Color(0xFF4A148C),
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Interactive Actions Bottom Panel ───────────────────────
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.75),
                          width: 1.5),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: _isCompleted
                        ? ScaleTransition(
                            scale: _successAnim,
                            child: Center(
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
                                      const Icon(Icons.star_rounded, size: 22),
                                  label: const Text('නියමයි! ඊළඟට යමු 🎉',
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber[500],
                                    foregroundColor: const Color(0xFF4A148C),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 13),
                                    elevation: 8,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20)),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : _stage == 1
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: _numberOptions
                                    .map((num) => GestureDetector(
                                          onTap: () => _onNumberSelected(num),
                                          child: Container(
                                            width: 70,
                                            height: 70,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.purple.shade200,
                                                  width: 3),
                                              boxShadow: const [
                                                BoxShadow(
                                                    color: Colors.black12,
                                                    blurRadius: 4,
                                                    offset: Offset(0, 3)),
                                              ],
                                            ),
                                            alignment: Alignment.center,
                                            child: Text('$num',
                                                style: const TextStyle(
                                                    fontSize: 32,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF4A148C))),
                                          ),
                                        ))
                                    .toList(),
                              )
                            : _stage == 2
                                ? Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: _lampNumberOptions
                                        .map((num) => GestureDetector(
                                              onTap: () =>
                                                  _onLampNumberSelected(num),
                                              child: Container(
                                                width: 70,
                                                height: 70,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      color:
                                                          Colors.amber.shade300,
                                                      width: 3),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                        color: Colors.black12,
                                                        blurRadius: 4,
                                                        offset: Offset(0, 3)),
                                                  ],
                                                ),
                                                alignment: Alignment.center,
                                                child: Text('$num',
                                                    style: const TextStyle(
                                                        fontSize: 32,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0xFF4A148C))),
                                              ),
                                            ))
                                        .toList(),
                                  )
                                : Column(
                                    children: [
                                      const SizedBox.shrink(),
                                      Expanded(
                                        child: Center(
                                          child: Draggable<String>(
                                            data: 'candle',
                                            feedback: Material(
                                              color: Colors.transparent,
                                              child: Stack(
                                                alignment: Alignment.topCenter,
                                                children: const [
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                        bottom: 24.0),
                                                    child: Text('🔥',
                                                        style: TextStyle(
                                                            fontSize: 44)),
                                                  ),
                                                  Text('🕯️',
                                                      style: TextStyle(
                                                          fontSize: 48)),
                                                ],
                                              ),
                                            ),
                                            childWhenDragging: const Opacity(
                                              opacity: 0.3,
                                              child: Text('🕯️',
                                                  style:
                                                      TextStyle(fontSize: 36)),
                                            ),
                                            child: MouseRegion(
                                              cursor: SystemMouseCursors.grab,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 10),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: Border.all(
                                                      color:
                                                          Colors.amber.shade400,
                                                      width: 2.5),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                      color: Colors.black12,
                                                      blurRadius: 4,
                                                      offset: Offset(0, 2),
                                                    )
                                                  ],
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: const [
                                                    Text('🕯️',
                                                        style: TextStyle(
                                                            fontSize: 40)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClayLamp(int index) {
    final isLit = _lampsLit[index];
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) =>
          _stage == 3 && details.data == 'candle',
      onAcceptWithDetails: (details) {
        if (details.data == 'candle' && !isLit) {
          setState(() {
            _lampsLit[index] = true;
            final litCount = _lampsLit.where((l) => l).length;
            _lampsLitOrder[index] = litCount;
            _checkStage2Completion();
          });
          // Speak count as they light them
          final litCount = _lampsLit.where((l) => l).length;
          if (litCount == 1) {
            TtsHelper.speak('එකයි');
          } else if (litCount == 2) {
            TtsHelper.speak('දෙකයි');
          } else if (litCount == 3) {
            TtsHelper.speak('තුනයි! 🙏 සාධු! සාධු! ලස්සනයි! 🙏');
          }
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return AnimatedScale(
          scale: isHovering ? 1.25 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 75,
            height: 75,
            alignment: Alignment.bottomCenter,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Lit Badge (Only if Lit)
                if (isLit) ...[
                  Positioned(
                    top: -15,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A148C),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.purple.shade200, width: 1.5),
                      ),
                      child: Text(
                        '${_lampsLitOrder[index]}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
                // 1. Clay Lamp Bowl
                Container(
                  width: 55,
                  height: 25,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8D6E63), // Clay brown
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(6),
                    ),
                    border:
                        Border.all(color: const Color(0xFF5D4037), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 3,
                        offset: Offset(0, 2),
                      )
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Oil inside
                      Positioned(
                        top: 2,
                        left: 4,
                        right: 4,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3E2723), // Dark oil brown
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      // Cotton Wick
                      Positioned(
                        top: -3,
                        left: 24,
                        child: Container(
                          width: 4,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEEEEE), // Cream wick
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Flame and Glow (Only if Lit)
                if (isLit) ...[
                  // Glow
                  Positioned(
                    bottom: 22,
                    child: Container(
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withValues(alpha: 0.65),
                            blurRadius: 16,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Flame
                  Positioned(
                    bottom: 15,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.9, end: 1.15),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                      builder: (context, val, child) {
                        return Transform.scale(
                          scale: val,
                          child:
                              const Text('🔥', style: TextStyle(fontSize: 26)),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
