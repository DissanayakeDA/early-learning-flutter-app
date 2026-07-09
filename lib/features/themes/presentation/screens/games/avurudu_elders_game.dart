import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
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

// 🙏 Elders Blessing Game — Color betel leaf, offer to grandparents
class AvuruduEldersGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduEldersGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduEldersGame> createState() => _AvuruduEldersGameState();
}

class _AvuruduEldersGameState extends State<AvuruduEldersGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isNarrating = false;
  int _narrationToken = 0;

  final GlobalKey _colorButtonKey = GlobalKey();
  final GlobalKey _draggableLeafKey = GlobalKey();
  final GlobalKey _achchiKey = GlobalKey();
  final GlobalKey _siyaKey = GlobalKey();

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
      final actualPath =
          resolvedPath == 'audio/themes/avurudu_elders_wrong_grandma.mp3'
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

  int _currentStep = 1; // 1: Color betel leaf, 2: Offer to grandparents
  bool _isCompleted = false;

  // Step 1: Color Betel Leaf
  Color _leafColor = Colors.white;
  Color _veinColor = const Color(0xFFEEEEEE);
  bool _isColored = false;

  // Step 2: Offering state
  bool _offeredToAchchi = false;
  bool _offeredToSiya = false;
  String? _wrongGrandparentId;

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  void _triggerGuideHandForCurrentStep() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (_currentStep == 1) {
        // Step 1: tap color button
        final RenderBox? buttonBox = _colorButtonKey.currentContext?.findRenderObject() as RenderBox?;
        if (buttonBox != null && mounted) {
          final pos = buttonBox.localToGlobal(Offset.zero);
          final size = buttonBox.size;
          final center = pos + Offset(size.width / 2, size.height / 2);

          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;

          final startX = (center.dx / screenSize.width) * 2 - 1;
          final startY = (center.dy / screenSize.height) * 2 - 1;
          final align = Alignment(startX, startY);

          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.tap,
            guideType: TeacherGuideType.crayon,
            start: align,
            end: align,
            targets: [align],
          );
        } else {
          // Fallback
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.tap,
            guideType: TeacherGuideType.crayon,
            start: const Alignment(0, 0.62),
            end: const Alignment(0, 0.62),
            targets: const [Alignment(0, 0.62)],
          );
        }
      } else if (_currentStep == 2) {
        // Step 2: drag betel leaf to Achchi or Siya
        final RenderBox? leafBox = _draggableLeafKey.currentContext?.findRenderObject() as RenderBox?;
        final targetKey = !_offeredToAchchi ? _achchiKey : _siyaKey;
        final RenderBox? targetBox = targetKey.currentContext?.findRenderObject() as RenderBox?;

        if (leafBox != null && targetBox != null && mounted) {
          final leafPos = leafBox.localToGlobal(Offset.zero);
          final leafSize = leafBox.size;
          final leafCenter = leafPos + Offset(leafSize.width / 2, leafSize.height / 2);

          final targetPos = targetBox.localToGlobal(Offset.zero);
          final targetSize = targetBox.size;
          final targetCenter = targetPos + Offset(targetSize.width / 2, targetSize.height / 2);

          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;

          final startAlign = Alignment(
            (leafCenter.dx / screenSize.width) * 2 - 1,
            (leafCenter.dy / screenSize.height) * 2 - 1,
          );
          final endAlign = Alignment(
            (targetCenter.dx / screenSize.width) * 2 - 1,
            (targetCenter.dy / screenSize.height) * 2 - 1,
          );

          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            guideType: TeacherGuideType.hand,
            start: startAlign,
            end: endAlign,
            targets: [startAlign, endAlign],
          );
        } else {
          // Fallback
          final endAlign = !_offeredToAchchi ? const Alignment(-0.5, 0.0) : const Alignment(0.5, 0.0);
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            guideType: TeacherGuideType.hand,
            start: const Alignment(0.0, 0.62),
            end: endAlign,
            targets: [const Alignment(0.0, 0.62), endAlign],
          );
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _triggerGuideHandForCurrentStep();
      _playAudio('audio/themes/avurudu_elders_prompt.mp3');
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
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _audioPlayer.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _colorLeaf() {
    if (_isColored || _currentStep != 1) return;

    setState(() {
      _leafColor = const Color(0xFF2E7D32);
      _veinColor = const Color(0xFFC5E1A5);
      _isColored = true;
    });

    _successCtrl.forward(from: 0);
    
    // Slight pause to show the colored leaf, then transition and play audio
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && _currentStep == 1) {
        setState(() {
          _currentStep = 2;
        });
        _playAudio('audio/themes/avurudu_elders_give_grandma.mp3');
        _triggerGuideHandForCurrentStep();
      }
    });
  }

  void _offerLeaf(String grandparent) {
    if (_currentStep != 2) return;

    if (grandparent == 'achchi') {
      if (_offeredToAchchi) return;
      setState(() {
        _offeredToAchchi = true;
      });
      _playAudio('audio/themes/avurudu_elders_grandma_given.mp3');
      _successCtrl.forward(from: 0);
      _triggerGuideHandForCurrentStep();
    } else if (grandparent == 'siya') {
      if (!_offeredToAchchi) {
        HapticFeedback.mediumImpact();
        setState(() => _wrongGrandparentId = 'siya');
        _shakeCtrl.forward(from: 0);
        _playAudio('audio/themes/avurudu_elders_wrong_grandma.mp3');
        Future.delayed(const Duration(milliseconds: 800)).then((_) {
          if (mounted && _wrongGrandparentId == 'siya') {
            setState(() => _wrongGrandparentId = null);
          }
        });
        return;
      }
      if (_offeredToSiya) return;
      setState(() {
        _offeredToSiya = true;
      });

      _successCtrl.forward(from: 0);
      _playAudio('audio/themes/avurudu_elders_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
        if (mounted) {
          setState(() {
            _isCompleted = true;
            widget.activity.isCompleted = true;
          });

          // Automatically navigate to Completion Screen (Stage 3/Final UI)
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

  String get _speechText {
    if (_isCompleted) {
      return ThemeLocalizer.translate(
          'elders_done', '✨ සුබ අලුත් අවුරුද්දක් වේවා! බුදු සරණයි! 🙏');
    }
    if (_currentStep == 1) {
      return ThemeLocalizer.translate(
          'elders_paint', '🎨 වැඩිහිටියන්ට දෙන්න බුලත් අත ලස්සනට පාට කරමු!');
    } else {
      if (!_offeredToAchchi) {
        return ThemeLocalizer.translate('elders_offer_achchi',
            '🙏 දැන් පාට කළ බුලත් අත මුලින්ම ආච්චිට දීලා වඳින්න!');
      } else {
        return ThemeLocalizer.translate('elders_offer_siya',
            '🙏 හරිම ලස්සනයි! දැන් බුලත් අත සීයාට දීලා වඳින්න!');
      }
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
            onPressed: () {
              _triggerGuideHandForCurrentStep();
              _playAudio('audio/themes/avurudu_elders_prompt.mp3');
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
                  skyTopColor: Color(0xFFFFD54F),
                  skyMidColor: Color(0xFFFFF9C4),
                  skyBotColor: Color(0xFFFFFFFF),
                  backHillTopColor: Color(0xFFC5E1A5),
                  foreHillTopColor: Color(0xFFD4E157)),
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
                                  ? Colors.brown.shade400
                                  : Colors.brown.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                ),

                // ── Central Scene ─────────────────────────────────────
                Expanded(
                  flex: 5,
                  child: Center(
                    child: _currentStep == 1
                        ? _buildColoringStage()
                        : _buildOfferingStage(),
                  ),
                ),

                // ── Brain Speech Bubble ───────────────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  AnimatedBuilder(
                    animation: _brainAnim,
                    builder: (_, child) => Transform.translate(
                        offset: Offset(0, _brainAnim.value), child: child),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.brown.shade200, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(children: [
                          GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  _playAudio(
                                      'audio/themes/avurudu_elders_completed.mp3');
                                } else if (_currentStep == 1) {
                                  _playAudio(
                                      'audio/themes/avurudu_elders_prompt.mp3');
                                } else {
                                  if (!_offeredToAchchi) {
                                    _playAudio(
                                        'audio/themes/avurudu_elders_give_grandma.mp3');
                                  } else {
                                    _playAudio(
                                        'audio/themes/avurudu_elders_grandma_given.mp3');
                                  }
                                }
                              },
                              child: Image(
                                  image: AppAssets.image(
                                      'assets/images/items_and_objects/fairy_guide.png'),
                                  height: 62,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧚',
                                      style: TextStyle(fontSize: 40)))),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: _isCompleted
                                    ? const Color(0xFFE8F5E9)
                                    : Colors.white,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                                border: Border.all(
                                  color: _isCompleted
                                      ? Colors.green.shade300
                                      : Colors.brown.shade200,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                _speechText,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: _isCompleted
                                      ? Colors.green[800]
                                      : const Color(0xFF3E2723),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),

                // ── Interaction Panel ─────────────────────────────────
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 1.5),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: _currentStep == 1
                        ? _buildColoringTools()
                        : _buildOfferingTools(),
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

  Widget _buildColoringStage() {
    return GestureDetector(
      onTap: _colorLeaf,
      child: Container(
        width: 200,
        height: 250,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.brown.shade200, width: 2),
        ),
        padding: const EdgeInsets.all(16),
        child: CustomPaint(
          painter: BetelLeafPainter(
            leafColor: _leafColor,
            veinColor: _veinColor,
          ),
        ),
      ),
    );
  }

  Widget _buildOfferingStage() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildGrandparentTarget(
              id: 'achchi',
              asset: 'mother.png',
              label: ThemeLocalizer.translate('elders_label_achchi', 'ආච්චි'),
              isOffered: _offeredToAchchi,
              isActive: !_offeredToAchchi,
            ),
            _buildGrandparentTarget(
              id: 'siya',
              asset: 'grandfather.png',
              label: ThemeLocalizer.translate('elders_label_siya', 'සීයා'),
              isOffered: _offeredToSiya,
              isActive: _offeredToAchchi && !_offeredToSiya,
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_isCompleted)
          ScaleTransition(
            scale: _successAnim,
            child: const Text('🙏', style: TextStyle(fontSize: 60)),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              !_offeredToAchchi
                  ? ThemeLocalizer.translate(
                      'elders_drag_achchi', '👈 බුලත් අත ආච්චි වෙතට අදින්න')
                  : ThemeLocalizer.translate(
                      'elders_drag_siya', '👉 බුලත් අත සීයා වෙතට අදින්න'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.brown[700],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGrandparentTarget({
    required String id,
    required String asset,
    required String label,
    required bool isOffered,
    required bool isActive,
  }) {
    return DragTarget<String>(
      key: id == 'achchi' ? _achchiKey : _siyaKey,
      onWillAcceptWithDetails: (details) => details.data == 'leaf',
      onAcceptWithDetails: (details) {
        if (details.data == 'leaf') {
          _offerLeaf(id);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final isWrong = _wrongGrandparentId == id ||
            (isHovering && id == 'siya' && !_offeredToAchchi);
        return AnimatedScale(
          scale: isHovering ? 1.15 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedBuilder(
            animation: _shakeAnim,
            builder: (context, child) => Transform.translate(
              offset: Offset(isWrong ? _shakeAnim.value : 0, 0),
              child: child,
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    if (isActive && !isOffered)
                      const Positioned.fill(
                        child: Center(child: AvuruduNextTargetHint(size: 130)),
                      ),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.8),
                        border: Border.all(
                          color: isHovering
                              ? (isWrong ? Colors.redAccent : Colors.green)
                              : isActive
                                  ? Colors.amber.shade600
                                  : isWrong
                                      ? Colors.redAccent
                                      : Colors.brown.shade300,
                          width: isHovering || isActive || isWrong ? 4 : 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isHovering
                                ? (isWrong
                                    ? Colors.redAccent.withValues(alpha: 0.3)
                                    : Colors.green.withValues(alpha: 0.3))
                                : Colors.black12,
                            blurRadius: isHovering ? 12 : 4,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Opacity(
                          opacity: (isActive || isOffered) ? 1.0 : 0.6,
                          child: Image(
                            image: AppAssets.image('assets/images/$asset'),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    if (isOffered)
                      Positioned(
                        bottom: -10,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.green, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 3,
                                  offset: Offset(0, 2)),
                            ],
                          ),
                          padding: const EdgeInsets.all(4),
                          child: CustomPaint(
                            painter: BetelLeafPainter(
                              leafColor: const Color(0xFF2E7D32),
                              veinColor: const Color(0xFFC5E1A5),
                            ),
                          ),
                        ),
                      )
                    else if (isActive)
                      Positioned(
                        bottom: -12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade600,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 2,
                                  offset: Offset(0, 1)),
                            ],
                          ),
                          child: Text(
                            ThemeLocalizer.translate('elders_give', 'දෙන්න 👆'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xFF3E2723),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    decoration: isOffered ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrandparent(String asset, String label) {
    return Column(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.8),
            border: Border.all(color: Colors.brown.shade300, width: 3),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 4, offset: Offset(0, 3)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(55),
            child: Image(
              image: AppAssets.image('assets/images/$asset'),
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF3E2723),
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildColoringTools() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          ThemeLocalizer.translate('elders_tap_color', 'ඔබන්න (Tap to Color)'),
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown),
        ),
        const SizedBox(height: 15),
        GestureDetector(
          onTap: _colorLeaf,
          child: Container(
            key: _colorButtonKey,
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
              ],
            ),
            child: const Icon(Icons.format_paint_rounded,
                color: Colors.white, size: 40),
          ),
        ),
      ],
    );
  }

  Widget _buildOfferingTools() {
    if (_isCompleted) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => AvuruduCompletionScreen(
                        completedActivity: widget.activity,
                        module: widget.module)));
          },
          icon: const Icon(Icons.star_rounded, size: 22),
          label: AvuruduTeacherGuideConfig.showActivityText
              ? Text(
                  ThemeLocalizer.translate('great_next', 'නියමයි! ඊළඟට යමු 🎉'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                )
              : const SizedBox.shrink(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber[500],
            foregroundColor: const Color(0xFF4A148C),
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 30),
            elevation: 8,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      );
    }

    return Center(
      child: Draggable<String>(
        key: _draggableLeafKey,
        data: 'leaf',
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 120,
            height: 150,
            child: CustomPaint(
              painter: BetelLeafPainter(
                leafColor: const Color(0xFF2E7D32),
                veinColor: const Color(0xFFC5E1A5),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: SizedBox(
            width: 100,
            height: 120,
            child: CustomPaint(
              painter: BetelLeafPainter(
                leafColor: const Color(0xFF2E7D32),
                veinColor: const Color(0xFFC5E1A5),
              ),
            ),
          ),
        ),
        child: SizedBox(
          width: 100,
          height: 120,
          child: CustomPaint(
            painter: BetelLeafPainter(
              leafColor: const Color(0xFF2E7D32),
              veinColor: const Color(0xFFC5E1A5),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Betel Leaf Painter (බුලත් කොළය) ────────────────────────────────────────────────
class BetelLeafPainter extends CustomPainter {
  final Color leafColor;
  final Color veinColor;

  BetelLeafPainter({required this.leafColor, required this.veinColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw shadow
    final shadowPaint = Paint()
      ..color = Colors.black12
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final shadowPath = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..cubicTo(w * 0.85, h * 0.1, w * 0.95, h * 0.5, w * 0.5, h * 0.9)
      ..cubicTo(w * 0.05, h * 0.5, w * 0.15, h * 0.1, w * 0.5, h * 0.1)
      ..close();
    canvas.drawPath(shadowPath.shift(const Offset(0, 3)), shadowPaint);

    // Draw leaf body
    final leafPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(shadowPath, leafPaint);

    // Draw leaf outline
    final borderPaint = Paint()
      ..color = Colors.green.shade800.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(shadowPath, borderPaint);

    // Draw veins
    final veinPaint = Paint()
      ..color = veinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Main center vein (නාරටිය)
    canvas.drawLine(
        Offset(w * 0.5, h * 0.15), Offset(w * 0.5, h * 0.82), veinPaint);

    // Branch veins
    canvas.drawLine(
        Offset(w * 0.5, h * 0.35), Offset(w * 0.72, h * 0.45), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.35), Offset(w * 0.28, h * 0.45), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.52), Offset(w * 0.76, h * 0.62), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.52), Offset(w * 0.24, h * 0.62), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.68), Offset(w * 0.68, h * 0.75), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.68), Offset(w * 0.32, h * 0.75), veinPaint);
  }

  @override
  bool shouldRepaint(covariant BetelLeafPainter oldDelegate) {
    return oldDelegate.leafColor != leafColor ||
        oldDelegate.veinColor != veinColor;
  }
}
