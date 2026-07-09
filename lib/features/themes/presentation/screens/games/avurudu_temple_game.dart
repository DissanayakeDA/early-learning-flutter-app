import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/assets/app_assets.dart';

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
  bool _isNarrating = false;
  int _narrationToken = 0;
  int _stage = 2; // 2: Light Clay Lamps

  // GlobalKeys for dynamic drag-and-drop teacher guide in Stage 3
  final GlobalKey _candleKey = GlobalKey();
  final GlobalKey _firstLampKey = GlobalKey();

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
      final resolvedPath = ThemeSounds.getLocalizedPath(path);
      final actualPath = resolvedPath == 'audio/themes/avurudu_temple_wrong.mp3'
          ? 'audio/wrong.mp3'
          : resolvedPath;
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

  // Stage 2: Clay Lamps lighting state
  final List<bool> _lampsLit = [false, false, false];
  final List<int> _lampsLitOrder = [0, 0, 0];
  List<int> _lampNumberOptions = [];

  bool _showError = false;
  String _errorMsg = '';
  bool _isCompleted = false;
  int? _wrongLampNumber;

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.hand,
        start: const Alignment(-0.42, 0.62),
        end: const Alignment(0.42, 0.62),
        targets: const [
          Alignment(-0.42, 0.62),
          Alignment(0.0, 0.62),
          Alignment(0.42, 0.62),
        ],
      );
    });
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    final random = math.Random();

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
      _playAudio('audio/themes/avurudu_temple_prompt.mp3');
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
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _audioPlayer.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onNumberSelected(int number) {
    // Disabled during auto-transition to Stage 2 after voice prompt
  }

  void _onLampNumberSelected(int number) {
    if (_stage != 2) return;

    if (number == 3) {
      _successCtrl.forward(from: 0);
      
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (!mounted) return;
        setState(() {
          _stage = 3;
          _showError = false;
          _wrongLampNumber = null;
        });
        _playAudio('audio/themes/avurudu_temple_stage3_prompt.mp3');

        // Trigger the drag guide hand for lighting the lamps
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Future.delayed(const Duration(milliseconds: 600), () {
            if (!mounted) return;
            final RenderBox? candleBox = _candleKey.currentContext?.findRenderObject() as RenderBox?;
            final RenderBox? lampBox = _firstLampKey.currentContext?.findRenderObject() as RenderBox?;

            if (candleBox != null && lampBox != null) {
              final candlePos = candleBox.localToGlobal(Offset.zero);
              final candleSize = candleBox.size;
              final candleCenter = candlePos + Offset(candleSize.width / 2, candleSize.height / 2);

              final lampPos = lampBox.localToGlobal(Offset.zero);
              final lampSize = lampBox.size;
              final lampCenter = lampPos + Offset(lampSize.width / 2, lampSize.height / 2);

              final mediaQuery = MediaQuery.of(context);
              final screenSize = mediaQuery.size;

              final startX = (candleCenter.dx / screenSize.width) * 2 - 1;
              final startY = (candleCenter.dy / screenSize.height) * 2 - 1;
              final startAlign = Alignment(startX, startY);

              final endX = (lampCenter.dx / screenSize.width) * 2 - 1;
              final endY = (lampCenter.dy / screenSize.height) * 2 - 1;
              final endAlign = Alignment(endX, endY);

              showAvuruduTeacherGuide(
                context,
                action: AvuruduGuideAction.drag,
                guideType: TeacherGuideType.wand,
                start: startAlign,
                end: endAlign,
                targets: [startAlign, endAlign],
              );
            } else {
              // Keep a reasonable fallback align if render boxes aren't laid out yet
              const fallbackStart = Alignment(0.0, 0.72);
              const fallbackEnd = Alignment(-0.62, 0.15);
              showAvuruduTeacherGuide(
                context,
                action: AvuruduGuideAction.drag,
                guideType: TeacherGuideType.wand,
                start: fallbackStart,
                end: fallbackEnd,
                targets: const [fallbackStart, fallbackEnd],
              );
            }
          });
        });
      });
    } else {
      setState(() {
        _showError = true;
        _wrongLampNumber = number;
        _errorMsg = ThemeLocalizer.translate('temple_error',
            '❌ අයියෝ වැරදියි! පහන් කීයක් තියෙනවද කියලා ආයෙත් බලමු!');
      });
      HapticFeedback.mediumImpact();
      _shakeCtrl.forward(from: 0);
      _playAudio('audio/themes/avurudu_temple_wrong.mp3');
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showError = false;
            _wrongLampNumber = null;
          });
        }
      });
    }
  }

  void _checkStage2Completion() {
    if (_lampsLit[0] && _lampsLit[1] && _lampsLit[2]) {
      _playAudio('audio/themes/avurudu_temple_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 8).then((_) {
        if (mounted) {
          setState(() {
            _isCompleted = true;
            widget.activity.isCompleted = true;
          });
          _successCtrl.forward();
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
  }

  String _getFlowerEmoji(String id) {
    if (id == 'jasmine') return '💮';
    if (id == 'lotus') return '🪷';
    return '🌼';
  }

  String get _speechText {
    if (_isCompleted) {
      return ThemeLocalizer.translate(
          'temple_completed', '🙏 සාධු! සාධු! ලස්සනයි! 🙏');
    }
    if (_showError) {
      return _errorMsg;
    }
    if (_stage == 2) {
      return ThemeLocalizer.translate('temple_count_lamps',
          '🪔 මේසය උඩ පහන් කීයක් තියෙනවද කියලා ගණන් කරලා, නිවැරදි අංකය තෝරන්න!');
    } else {
      return ThemeLocalizer.translate('temple_light_lamps',
          '🪔 නියමයි! පහන් තුනයි! දැන් ඉටිපන්දමෙන් පහන් පත්තු කරමු!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: () =>
                _playAudio('audio/themes/avurudu_temple_prompt.mp3'),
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


                        ],
                      ),
                    ),
                  ),
                ),

                // ── Brain Mascot + Speech Bubble ────────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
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
                              _playAudio(
                                  'audio/themes/avurudu_temple_completed.mp3');
                            } else {
                              _playAudio(
                                  'audio/themes/avurudu_temple_prompt.mp3');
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
                                Image(
                                    image: AppAssets.image(
                                        'assets/images/items_and_objects/fairy_guide.png'),
                                    height: 60,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Text(
                                        '🧚',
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
                                  label:
                                      AvuruduTeacherGuideConfig.showActivityText
                                          ? Text(
                                              ThemeLocalizer.translate(
                                                  'great_next',
                                                  'නියමයි! ඊළඟට යමු 🎉'),
                                              style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )
                                          : const SizedBox.shrink(),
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
                        : _stage == 2
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: _lampNumberOptions.map((num) {
                                  final isWrong = _wrongLampNumber == num;
                                  final bool isCorrect = num == 3;
                                  final bool isBlocked = _isNarrating && !isCorrect;
                                  return IgnorePointer(
                                    ignoring: isBlocked,
                                    child: Opacity(
                                      opacity: isBlocked ? 0.35 : 1.0,
                                      child: GestureDetector(
                                    onTap: () => _onLampNumberSelected(num),
                                    child: AnimatedBuilder(
                                      animation: _shakeAnim,
                                      builder: (context, child) =>
                                          Transform.translate(
                                        offset: Offset(
                                            isWrong ? _shakeAnim.value : 0, 0),
                                        child: child,
                                      ),
                                      child: Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: isWrong
                                              ? Colors.redAccent
                                                  .withValues(alpha: 0.16)
                                              : Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: isWrong
                                                  ? Colors.redAccent
                                                  : Colors.amber.shade300,
                                              width: isWrong ? 4 : 3),
                                          boxShadow: const [
                                            BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 4,
                                                offset: Offset(0, 3)),
                                          ],
                                        ),
                                        alignment: Alignment.center,
                                        child: Text('$num',
                                            style: TextStyle(
                                                fontSize: 32,
                                                fontWeight: FontWeight.bold,
                                                color: isWrong
                                                    ? Colors.redAccent
                                                    : const Color(0xFF4A148C))),
                                      ),
                                    ),
                                  ),
                                 ),
                                );
                              }).toList(),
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
          Positioned.fill(
            child: AvuruduNarrationLock(locked: _isNarrating),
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
          // Count speech removed to avoid robotic voice
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return AnimatedScale(
          key: index == 0 ? _firstLampKey : null,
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
