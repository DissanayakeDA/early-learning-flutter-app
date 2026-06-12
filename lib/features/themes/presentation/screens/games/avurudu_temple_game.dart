import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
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
  int _stage = 1; // 1: Prepare Flower Tray, 2: Light Clay Lamps

  // Stage 1: Flower Tray preparation counts
  int _placedJasmine = 0;
  int _placedLotus = 0;
  int _placedAraliya = 0;

  // Stage 2: Clay Lamps lighting state
  final List<bool> _lampsLit = [false, false, false];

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
    TtsHelper.speak(widget.activity.voicePrompt);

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
    super.dispose();
  }

  void _placeFlower(String id) {
    setState(() {
      if (id == 'jasmine') {
        _placedJasmine = (_placedJasmine + 1).clamp(0, 3);
      } else if (id == 'lotus') {
        _placedLotus = (_placedLotus + 1).clamp(0, 3);
      } else if (id == 'araliya') {
        _placedAraliya = (_placedAraliya + 1).clamp(0, 3);
      }

      TtsHelper.speak('ලස්සන මලක්!');

      // Check if Stage 1 is complete
      if (_placedJasmine == 3 && _placedLotus == 3 && _placedAraliya == 3) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            setState(() {
              _stage = 2;
              TtsHelper.speak(_speechText);
            });
          }
        });
      }
    });
  }

  void _showWrongFlowerPrompt(String dragged, String target) {
    setState(() {
      _errorMsg = '❌ ආයෙත් බලලා දාමු!';
      TtsHelper.speak('ආයෙත් බලලා දාමු!');
    });
    _shakeCtrl.forward(from: 0);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showError = false;
        });
      }
    });
  }

  void _checkStage2Completion() {
    if (_lampsLit[0] && _lampsLit[1] && _lampsLit[2]) {
      setState(() {
        _isCompleted = true;
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        TtsHelper.speak(_speechText);
      });
    }
  }

  String _getFlowerEmoji(String id) {
    if (id == 'jasmine') return '💮';
    if (id == 'lotus') return '🪷';
    return '🌼';
  }

  int _getPlacedCount(String id) {
    if (id == 'jasmine') return _placedJasmine;
    if (id == 'lotus') return _placedLotus;
    return _placedAraliya;
  }

  String get _speechText {
    if (_isCompleted) {
      return '🙏 සාධු! සාධු! ලස්සනයි! 🙏';
    }
    if (_showError) {
      return _errorMsg;
    }
    if (_stage == 1) {
      return '🪷 මල් වට්ටියට දාමු!';
    } else {
      return '🪔 පහන් පත්තු කරමු!';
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
                                    colors: [Color(0xFFF5F5F5), Color(0xFFE0D4C3), Color(0xFFD2B48C)],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFF8D6E63), width: 6.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.15),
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
                                            color: const Color(0xFF8D6E63).withValues(alpha: 0.25),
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
                                            color: const Color(0xFF8D6E63).withValues(alpha: 0.15),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Three designated flower bowls inside the tray arranged in a triangle
                                    Positioned.fill(
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Top Center: Jasmine
                                          Positioned(
                                            top: 20,
                                            child: _buildFlowerZone('jasmine', 'jasmine',
                                                _placedJasmine, Colors.white),
                                          ),
                                          // Bottom Left: Lotus
                                          Positioned(
                                            bottom: 25,
                                            left: 25,
                                            child: _buildFlowerZone('lotus', 'lotus',
                                                _placedLotus, const Color(0xFFFFF1F1)),
                                          ),
                                          // Bottom Right: Araliya
                                          Positioned(
                                            bottom: 25,
                                            right: 25,
                                            child: _buildFlowerZone('araliya', 'araliya',
                                                _placedAraliya, const Color(0xFFFFFDE7)),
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
                                    colors: [Color(0xFFF5F5F5), Color(0xFFE0D4C3), Color(0xFFD2B48C)],
                                  ),
                                  border: Border.all(
                                      color: const Color(0xFF8D6E63), width: 3.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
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
                                      child: Text('💮', style: const TextStyle(fontSize: 20)),
                                    ),
                                    Positioned(
                                      bottom: 15,
                                      left: 15,
                                      child: Text('🪷', style: const TextStyle(fontSize: 20)),
                                    ),
                                    Positioned(
                                      bottom: 15,
                                      right: 15,
                                      child: Text('🌼', style: const TextStyle(fontSize: 20)),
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
                            GestureDetector(
                              onTap: () => TtsHelper.speak(_speechText),
                              child: Image.asset('assets/images/brain_guide.png',
                                  height: 60,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧠',
                                      style: TextStyle(fontSize: 38))),
                            ),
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
                                child: Text(
                                  _speechText,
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
                                  icon: const Icon(Icons.star_rounded, size: 22),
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
                                        borderRadius: BorderRadius.circular(20)),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : _stage == 1
                            ? Column(
                                children: [
                                  const SizedBox.shrink(),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _buildDraggableFlower('jasmine'),
                                        _buildDraggableFlower('lotus'),
                                        _buildDraggableFlower('araliya'),
                                      ],
                                    ),
                                  ),
                                ],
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
                                                  style:
                                                      TextStyle(fontSize: 48)),
                                            ],
                                          ),
                                        ),
                                        childWhenDragging: const Opacity(
                                          opacity: 0.3,
                                          child: Text('🕯️',
                                              style: TextStyle(fontSize: 36)),
                                        ),
                                        child: MouseRegion(
                                          cursor: SystemMouseCursors.grab,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 10),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                  color: Colors.amber.shade400,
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
                                              mainAxisSize: MainAxisSize.min,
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

  Widget _buildFlowerCluster(String flowerId, int count) {
    final emoji = _getFlowerEmoji(flowerId);
    if (count == 0) {
      return Opacity(
        opacity: 0.3,
        child: Text(emoji, style: const TextStyle(fontSize: 34)),
      );
    }
    if (count == 1) {
      return Text(emoji, style: const TextStyle(fontSize: 34));
    }
    if (count == 2) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 2),
          Text(emoji, style: const TextStyle(fontSize: 26)),
        ],
      );
    }
    // count == 3
    return SizedBox(
      width: 60,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          Positioned(
            bottom: 0,
            left: 4,
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          Positioned(
            bottom: 0,
            right: 4,
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowerZone(
      String flowerId, String label, int placedCount, Color bgColor) {
    return DragTarget<String>(
      onAcceptWithDetails: (details) {
        if (details.data == flowerId) {
          _placeFlower(flowerId);
        } else {
          _showWrongFlowerPrompt(details.data, flowerId);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        Color activeBorderColor;
        Color activeBgColor;
        if (flowerId == 'jasmine') {
          activeBorderColor = Colors.blue.shade300;
          activeBgColor = Colors.blue.shade50;
        } else if (flowerId == 'lotus') {
          activeBorderColor = Colors.pink.shade300;
          activeBgColor = Colors.pink.shade50;
        } else {
          activeBorderColor = Colors.amber.shade400;
          activeBgColor = Colors.yellow.shade50;
        }

        return AnimatedScale(
          scale: isHovering ? 1.15 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: isHovering ? activeBgColor : bgColor.withValues(alpha: 0.6),
              shape: BoxShape.circle,
              border: Border.all(
                color: isHovering
                    ? activeBorderColor
                    : const Color(0xFF8D6E63).withValues(alpha: 0.4),
                width: 3.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFlowerCluster(flowerId, placedCount),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (idx) {
                    final isFilled = idx < placedCount;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFilled
                            ? activeBorderColor
                            : Colors.grey.shade300,
                      ),
                    );
                  }),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDraggableFlower(String id) {
    final isDone = _getPlacedCount(id) >= 3;
    if (isDone) {
      return SizedBox(width: MediaQuery.of(context).size.width * 0.23);
    }
    final emoji = _getFlowerEmoji(id);

    Color bgColor;
    Color borderColor;
    if (id == 'jasmine') {
      bgColor = Colors.white;
      borderColor = Colors.blue.shade100;
    } else if (id == 'lotus') {
      bgColor = const Color(0xFFFFF1F1);
      borderColor = Colors.pink.shade100;
    } else {
      bgColor = const Color(0xFFFFFDE7);
      borderColor = Colors.amber.shade200;
    }

    return Draggable<String>(
      data: id,
      feedback: Material(
        color: Colors.transparent,
        child: Text(emoji, style: const TextStyle(fontSize: 55)),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: Text(emoji, style: const TextStyle(fontSize: 40)),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.23,
          height: MediaQuery.of(context).size.width * 0.23,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.shade900.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
            ],
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 38)),
        ),
      ),
    );
  }

  Widget _buildClayLamp(int index) {
    final isLit = _lampsLit[index];
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => details.data == 'candle',
      onAcceptWithDetails: (details) {
        if (details.data == 'candle') {
          setState(() {
            _lampsLit[index] = true;
            TtsHelper.speak('ලස්සනයි! 🙏');
            _checkStage2Completion();
          });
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
                    border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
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
                          child: const Text('🔥', style: TextStyle(fontSize: 26)),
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
