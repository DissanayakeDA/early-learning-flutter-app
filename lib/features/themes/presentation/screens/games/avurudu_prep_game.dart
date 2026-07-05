import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/assets/app_assets.dart';

class AvuruduPrepGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduPrepGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<AvuruduPrepGame> createState() => _AvuruduPrepGameState();
}

class _AvuruduPrepGameState extends State<AvuruduPrepGame>
    with TickerProviderStateMixin {
  static const Color _darkOrangePaint = Color(0xFFE06D00);

  int _stage =
      1; // 1: Cleaning, 3: Painting. Room arranging was removed from the flow.
  final Set<String> _cleanedItems = {};
  final AudioPlayer _audioPlayer = AudioPlayer();
  // Highlights only the next uncleaned dust item with a persistent ring
  // (the old full-screen alignment-based intro guide didn't line up with
  // these items' actual pixel positions inside the play-area box).
  final bool _showNextHint = true;
  late AnimationController _broomGuideCtrl;
  late Animation<Alignment> _broomGuideAlignment;
  bool _showBroomGuideDemo = true;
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
      final resolvedPath = ThemeSounds.getLocalizedPath(path);
      final actualPath =
          resolvedPath == 'audio/themes/avurudu_prep_wrong_color.mp3'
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

  Future<void> _playPrompt() async {
    await _playAudio('audio/themes/avurudu_prep_prompt.mp4');
  }

  // True while narration is playing; interactions are blocked so tapping the
  // game cannot interrupt the current voice clip.
  bool _isNarrating = true;

  Future<void> _playLockedAudio(String path, {int fallbackSeconds = 10}) async {
    await _playAudio(path);
  }

  Future<void> _playIntroPromptAndUnlock() async {
    await _playLockedAudio('audio/themes/avurudu_prep_prompt.mp4');
  }

  // Stage 2: Room Arranging State
  bool _leftChairPlaced = false;
  bool _rightChairPlaced = false;
  bool _vasePlaced = false;
  bool _flowersPlaced = false;
  String? _selectedRoomItemId;
  String? _wrongRoomTargetId;

  // Stage 2: House Painting State
  Color _roofColor = Colors.grey.shade400;
  Color _wallsColor = Colors.grey.shade300;
  Color _doorColor = Colors.grey.shade400;
  Color _windowColor = Colors.grey.shade400;

  bool _roofPainted = false;
  bool _wallsPainted = false;
  bool _doorPainted = false;
  bool _windowPainted = false;

  Color? _selectedColor;
  Color? _wrongPaintColor;
  bool _showStage3Error = false;

  // The one color swatch that's correct for the current paint step, so the
  // ring hint and dimming can match what onTap already checks against.
  Color? get _correctPaintColor {
    switch (_paintStep) {
      case 1:
        return Colors.redAccent;
      case 2:
        return Colors.amber;
      case 3:
        return _darkOrangePaint;
      case 4:
        return Colors.lightGreen;
      default:
        return null;
    }
  }

  // Stage 1 items to clean (inside the home)
  final List<Map<String, dynamic>> _dustItems = [
    {
      'id': 'web',
      'emoji': '🕸️',
      'label': 'මකුළු දැල',
      'top': 15.0,
      'left': 25.0
    },
    {
      'id': 'tissue',
      'emoji': '🧻',
      'label': 'ටිෂූ කඩදාසි',
      'bottom': 60.0,
      'right': 60.0
    },
    {
      'id': 'toffee',
      'emoji': '🍬',
      'label': 'ටොෆී කොළ',
      'bottom': 20.0,
      'left': 110.0
    },
  ];

  // Stage 2 paint colors
  final List<Map<String, dynamic>> _paintColors = [
    {'name': 'රතු 🔴', 'color': Colors.redAccent},
    {'name': 'කහ 🟡', 'color': Colors.amber},
    {'name': 'තැඹිලි 🟠', 'color': _darkOrangePaint},
    {'name': 'කොළ 🟢', 'color': Colors.lightGreen},
  ];

  int _paintStep = 1; // 1: Roof, 2: Walls, 3: Door, 4: Window
  bool _isBrushAnimating = false;
  Color _brushColor = Colors.transparent;

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;

  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  late AnimationController _brushAnimCtrl;
  late Animation<Alignment> _brushAlignmentAnim;
  late Animation<double> _brushRotationAnim;
  late Animation<double> _brushScaleAnim;

  @override
  void initState() {
    super.initState();
    _broomGuideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _broomGuideAlignment = AlignmentTween(
      begin: const Alignment(0.0, 0.82),
      end: const Alignment(-0.58, -0.52),
    ).animate(
      CurvedAnimation(parent: _broomGuideCtrl, curve: Curves.easeInOutCubic),
    );
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    _playIntroPromptAndUnlock();
    _runBroomGuideDemo();

    _brainBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _brainBounce, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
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

    _brushAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _brushAlignmentAnim = AlignmentTween(
      begin: const Alignment(0.0, 1.2),
      end: const Alignment(0.0, 0.0),
    ).animate(CurvedAnimation(
      parent: _brushAnimCtrl,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutQuad),
    ));

    _brushRotationAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 4),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.3, end: 0.3), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.3, end: -0.2), weight: 1.5),
      TweenSequenceItem(tween: Tween(begin: -0.2, end: 0.0), weight: 1.5),
    ]).animate(CurvedAnimation(
      parent: _brushAnimCtrl,
      curve: Curves.easeInOut,
    ));

    _brushScaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 4),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 2),
    ]).animate(CurvedAnimation(
      parent: _brushAnimCtrl,
      curve: Curves.easeInOut,
    ));
  }

  Future<void> _runBroomGuideDemo() async {
    for (int i = 0; i < 2; i++) {
      if (!mounted || _stage != 1 || _cleanedItems.isNotEmpty) return;
      await _broomGuideCtrl.forward(from: 0.0);
      if (!mounted || _stage != 1 || _cleanedItems.isNotEmpty) return;
      await _broomGuideCtrl.reverse();
    }
    if (mounted) {
      _broomGuideCtrl.stop();
      setState(() => _showBroomGuideDemo = false);
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _brushAnimCtrl.dispose();
    _broomGuideCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _cleanItem(String id) {
    if (_isNarrating) return;
    if (_cleanedItems.contains(id)) return;
    _audioPlayer.stop();
    setState(() {
      _cleanedItems.add(id);
    });
    if (_cleanedItems.length == _dustItems.length) {
      Future.delayed(const Duration(milliseconds: 700)).then((_) {
        if (mounted && _stage == 1) {
          _audioPlayer.stop();
          setState(() {
            _stage = 3;
            _paintStep = 1;
            _selectedColor = null;
          });
        }
      });
    } else {
      // Removed TTS speak to avoid robotic voice
    }
  }

  void _startBrushAnimation(
      Alignment targetAlignment, Color color, VoidCallback onComplete) {
    setState(() {
      _isBrushAnimating = true;
      _brushColor = color;

      _brushAlignmentAnim = AlignmentTween(
        begin: const Alignment(0.0, 1.2),
        end: targetAlignment,
      ).animate(CurvedAnimation(
        parent: _brushAnimCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutQuad),
      ));
    });

    _brushAnimCtrl.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _isBrushAnimating = false;
        });
        onComplete();
      }
    });
  }

  void _checkCompletion() {
    if (_roofPainted && _wallsPainted && _doorPainted && _windowPainted) {
      setState(() {
        widget.activity.isCompleted = true;
      });
      _successCtrl.forward();
      _completeAndNavigate();
    }
  }

  Future<void> _completeAndNavigate() async {
    const path = 'audio/themes/avurudu_prep_completed.mp3';
    // English uses TTS — wait for the spoken line to finish (capped) so it
    // isn't cut off by navigation. Other languages keep the recorded-clip delay.
    if (ThemeSounds.isEnglish) {
      await _playAudio(path)
          .timeout(const Duration(seconds: 12), onTimeout: () {});
    } else {
      await _playAudio(path);
      await _waitForAudioOrTimeout(fallbackSeconds: 12);
    }
    if (!mounted) return;
    _audioPlayer.stop();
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

  Set<Color> get _usedColors {
    final colors = <Color>{};
    if (_roofPainted) colors.add(_roofColor);
    if (_wallsPainted) colors.add(_wallsColor);
    if (_doorPainted) colors.add(_doorColor);
    if (_windowPainted) colors.add(_windowColor);
    return colors;
  }

  int get _roomStep {
    if (!_leftChairPlaced) return 1;
    if (!_rightChairPlaced) return 2;
    if (!_vasePlaced) return 3;
    if (!_flowersPlaced) return 4;
    return 5;
  }

  void _onRoomItemPlaced(String id) {
    final step = _roomStep;
    if (step == 1 && id != 'left_chair') {
      _playAudio('audio/themes/avurudu_prep_arrange_start.mp3');
      return;
    }
    if (step == 2 && id != 'right_chair') {
      // Removed TTS speak to avoid robotic voice
      return;
    }
    if (step == 3 && id != 'vase') {
      // Removed TTS speak to avoid robotic voice
      return;
    }
    if (step == 4 && id != 'flowers') {
      // Removed TTS speak to avoid robotic voice
      return;
    }

    setState(() {
      if (id == 'left_chair') _leftChairPlaced = true;
      if (id == 'right_chair') _rightChairPlaced = true;
      if (id == 'vase') _vasePlaced = true;
      if (id == 'flowers') _flowersPlaced = true;
      _selectedRoomItemId = null;
    });

    final nextStep = _roomStep;
    if (nextStep == 2) {
      _playAudio('audio/themes/avurudu_prep_left_chair_placed.mp3');
    } else if (nextStep == 3) {
      _playAudio('audio/themes/avurudu_prep_chairs_placed.mp3');
    } else if (nextStep == 4) {
      _playAudio('audio/themes/avurudu_prep_vase_placed.mp3');
    } else if (nextStep == 5) {
      Future.delayed(const Duration(milliseconds: 2800)).then((_) {
        if (mounted && _stage == 2) {
          setState(() {
            _stage = 3;
            _paintStep = 1;
            _selectedColor = null;
          });
        }
      });
    }
  }

  void _showWrongRoomTarget(String targetId) {
    if (_wrongRoomTargetId == targetId) return;
    HapticFeedback.mediumImpact();
    _playAudio('audio/themes/avurudu_prep_wrong_color.mp3');
    setState(() => _wrongRoomTargetId = targetId);
    _shakeCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 650)).then((_) {
      if (mounted && _wrongRoomTargetId == targetId) {
        setState(() => _wrongRoomTargetId = null);
      }
    });
  }

  bool _checkRoomDrop(String targetId, String itemId) {
    final isCorrect = targetId == itemId ||
        (targetId == 'vase' &&
            ((_vasePlaced && itemId == 'flowers') ||
                (!_vasePlaced && itemId == 'vase')));
    if (!isCorrect) {
      _showWrongRoomTarget(targetId);
    }
    return isCorrect;
  }

  Widget _buildDraggableRoomItem(String id, String emoji, String label) {
    final isSelected = _selectedRoomItemId == id;
    final childWidget = Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isSelected ? Colors.amber.shade200 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.amber.shade700 : Colors.orange.shade100,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 32)),
      ),
    );

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_selectedRoomItemId == id) {
            _selectedRoomItemId = null;
          } else {
            _selectedRoomItemId = id;
          }
        });
      },
      child: Draggable<String>(
        data: id,
        feedback: Material(
          color: Colors.transparent,
          child: Opacity(
            opacity: 0.8,
            child: childWidget,
          ),
        ),
        childWhenDragging: const Opacity(
          opacity: 0.2,
          child: SizedBox(width: 50, height: 50),
        ),
        child: childWidget,
      ),
    );
  }

  Widget _buildRoomArrangingStage(Size size) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // Room Backdrop without sofa
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              child: CustomPaint(
                painter: RoomInteriorPainter(showSofa: false),
              ),
            ),
          ),

          // Table
          Positioned(
            bottom: 60,
            left: size.width * 0.15,
            right: size.width * 0.15,
            height: 100,
            child: CustomPaint(
              painter: DiningTablePainter(),
            ),
          ),

          // Left Chair Target
          Positioned(
            bottom: 80,
            left: size.width * 0.18 - 55,
            width: 50,
            height: 80,
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  _checkRoomDrop('left_chair', details.data),
              onAcceptWithDetails: (details) => _onRoomItemPlaced('left_chair'),
              builder: (context, candidate, rejected) {
                final isWrong =
                    rejected.isNotEmpty || _wrongRoomTargetId == 'left_chair';
                return GestureDetector(
                  onTap: () {
                    if (_selectedRoomItemId == 'left_chair') {
                      _onRoomItemPlaced('left_chair');
                    } else if (_selectedRoomItemId != null) {
                      _showWrongRoomTarget('left_chair');
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(isWrong ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: _leftChairPlaced
                        ? const Center(
                            child: Text('🪑', style: TextStyle(fontSize: 48)),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isWrong
                                    ? Colors.redAccent
                                    : Colors.orange.shade300,
                                width: isWrong ? 3 : 2,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              color: isWrong
                                  ? Colors.redAccent.withValues(alpha: 0.18)
                                  : candidate.isNotEmpty
                                      ? Colors.orange.shade100
                                          .withValues(alpha: 0.5)
                                      : Colors.transparent,
                            ),
                            child: Center(
                              child: Text(
                                isWrong ? '✕' : '🪑',
                                style: TextStyle(
                                  fontSize: isWrong ? 34 : 48,
                                  color: isWrong
                                      ? Colors.redAccent
                                      : Colors.black26,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),

          if (_showNextHint && _roomStep == 1)
            Positioned(
              bottom: 80,
              left: size.width * 0.18 - 55,
              width: 50,
              height: 80,
              child: const Center(child: AvuruduNextTargetHint()),
            ),

          // Right Chair Target
          Positioned(
            bottom: 80,
            right: size.width * 0.18 - 55,
            width: 50,
            height: 80,
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  _checkRoomDrop('right_chair', details.data),
              onAcceptWithDetails: (details) =>
                  _onRoomItemPlaced('right_chair'),
              builder: (context, candidate, rejected) {
                final isWrong =
                    rejected.isNotEmpty || _wrongRoomTargetId == 'right_chair';
                return GestureDetector(
                  onTap: () {
                    if (_selectedRoomItemId == 'right_chair') {
                      _onRoomItemPlaced('right_chair');
                    } else if (_selectedRoomItemId != null) {
                      _showWrongRoomTarget('right_chair');
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(isWrong ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: _rightChairPlaced
                        ? const Center(
                            child: Text('🪑', style: TextStyle(fontSize: 48)),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isWrong
                                    ? Colors.redAccent
                                    : Colors.orange.shade300,
                                width: isWrong ? 3 : 2,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              color: isWrong
                                  ? Colors.redAccent.withValues(alpha: 0.18)
                                  : candidate.isNotEmpty
                                      ? Colors.orange.shade100
                                          .withValues(alpha: 0.5)
                                      : Colors.transparent,
                            ),
                            child: Center(
                              child: Text(
                                isWrong ? '✕' : '🪑',
                                style: TextStyle(
                                  fontSize: isWrong ? 34 : 48,
                                  color: isWrong
                                      ? Colors.redAccent
                                      : Colors.black26,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),

          if (_showNextHint && _roomStep == 2)
            Positioned(
              bottom: 80,
              right: size.width * 0.18 - 55,
              width: 50,
              height: 80,
              child: const Center(child: AvuruduNextTargetHint()),
            ),

          if (_showNextHint && (_roomStep == 3 || _roomStep == 4))
            Positioned(
              bottom: 155,
              left: size.width * 0.28,
              right: size.width * 0.28,
              height: 60,
              child: const Center(child: AvuruduNextTargetHint()),
            ),

          // Vase Target
          Positioned(
            bottom: 155,
            left: size.width * 0.28,
            right: size.width * 0.28,
            height: 60,
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  _checkRoomDrop('vase', details.data),
              onAcceptWithDetails: (details) => _onRoomItemPlaced(details.data),
              builder: (context, candidate, rejected) {
                final isWrong =
                    rejected.isNotEmpty || _wrongRoomTargetId == 'vase';
                return GestureDetector(
                  onTap: () {
                    if (!_vasePlaced && _selectedRoomItemId == 'vase') {
                      _onRoomItemPlaced('vase');
                    } else if (_vasePlaced &&
                        !_flowersPlaced &&
                        _selectedRoomItemId == 'flowers') {
                      _onRoomItemPlaced('flowers');
                    } else if (_selectedRoomItemId != null) {
                      _showWrongRoomTarget('vase');
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(isWrong ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: _vasePlaced
                        ? Center(
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                SizedBox(
                                  width: 50,
                                  height: 60,
                                  child: CustomPaint(
                                    painter: BeautifulVasePainter(),
                                  ),
                                ),
                                if (_flowersPlaced) ...[
                                  // Left flower (pink cherry blossom)
                                  Positioned(
                                    top: -28,
                                    left: -12,
                                    child: Transform.rotate(
                                      angle: -0.3,
                                      child: const Text('🌸',
                                          style: TextStyle(fontSize: 28)),
                                    ),
                                  ),
                                  // Right flower (tulip)
                                  Positioned(
                                    top: -26,
                                    right: -12,
                                    child: Transform.rotate(
                                      angle: 0.3,
                                      child: const Text('🌷',
                                          style: TextStyle(fontSize: 28)),
                                    ),
                                  ),
                                  // Center-back flower (sunflower)
                                  const Positioned(
                                    top: -40,
                                    child: Text('🌻',
                                        style: TextStyle(fontSize: 32)),
                                  ),
                                  // Center-front flower (rose)
                                  const Positioned(
                                    top: -18,
                                    child: Text('🌹',
                                        style: TextStyle(fontSize: 26)),
                                  ),
                                  // Little decorative blossoms/leaves/hibiscus
                                  Positioned(
                                    top: -20,
                                    left: -6,
                                    child: const Text('🌿',
                                        style: TextStyle(fontSize: 18)),
                                  ),
                                  Positioned(
                                    top: -20,
                                    right: -6,
                                    child: const Text('🌿',
                                        style: TextStyle(fontSize: 18)),
                                  ),
                                  Positioned(
                                    top: -10,
                                    left: 8,
                                    child: const Text('🌼',
                                        style: TextStyle(fontSize: 20)),
                                  ),
                                  Positioned(
                                    top: -10,
                                    right: 8,
                                    child: const Text('🌺',
                                        style: TextStyle(fontSize: 20)),
                                  ),
                                ],
                                if (!_flowersPlaced && candidate.isNotEmpty)
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isWrong
                                          ? Colors.redAccent
                                              .withValues(alpha: 0.18)
                                          : Colors.pink.shade100
                                              .withValues(alpha: 0.5),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isWrong
                                            ? Colors.redAccent
                                            : Colors.pink.shade300,
                                        width: isWrong ? 3 : 2,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isWrong
                                    ? Colors.redAccent
                                    : Colors.orange.shade300,
                                width: isWrong ? 3 : 2,
                              ),
                              shape: BoxShape.circle,
                              color: isWrong
                                  ? Colors.redAccent.withValues(alpha: 0.18)
                                  : candidate.isNotEmpty
                                      ? Colors.orange.shade100
                                          .withValues(alpha: 0.5)
                                      : Colors.transparent,
                            ),
                            child: Center(
                              child: isWrong
                                  ? const Text(
                                      '✕',
                                      style: TextStyle(
                                        fontSize: 34,
                                        color: Colors.redAccent,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    )
                                  : SizedBox(
                                      width: 40,
                                      height: 50,
                                      child: Opacity(
                                        opacity: 0.3,
                                        child: CustomPaint(
                                          painter: BeautifulVasePainter(),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String get _speechText {
    if (_stage == 1) {
      if (_cleanedItems.length == _dustItems.length) {
        return ThemeLocalizer.translate(
            'prep_speech_clean_done', '🧹 නියමයි! සාලය අතුගාලා ඉවරයි!');
      }
      return ThemeLocalizer.translate(
          'prep_speech_clean', '🧹 ටොෆී කොළ, ටිෂූ කඩදාසි, මකුළු දැල් අතුගාමු!');
    } else if (_stage == 2) {
      final step = _roomStep;
      if (step == 1) {
        return ThemeLocalizer.translate('prep_speech_room_step1',
            '🪑 සාලය ලස්සනට සකසමු! මුලින්ම වම් පැත්තේ තියෙන පුටුව මේසය ළඟින් තියමු!');
      } else if (step == 2) {
        return ThemeLocalizer.translate('prep_speech_room_step2',
            '🪑 දැන් දකුණු පැත්තේ තියෙන පුටුව මේසය ළඟින් තියමු!');
      } else if (step == 3) {
        return ThemeLocalizer.translate(
            'prep_speech_room_step3', '🏺 ඊළඟට මල් වාස් එක මේසය මැදින් තියමු!');
      } else if (step == 4) {
        return ThemeLocalizer.translate(
            'prep_speech_room_step4', '🌸 අන්තිමට මල් වාස් එකට මල් ටික දාමු!');
      }
      return ThemeLocalizer.translate(
          'prep_speech_room_done', '🎨 නියමයි! සාලය සකස් කරලා ඉවරයි!');
    } else {
      if (_paintStep == 1) {
        return ThemeLocalizer.translate('prep_speech_paint_roof',
            '🎨 වහලය පාට කරමු. වහලය ළඟ තියෙන එරබදු මල් දිහා බලලා, වහලයට රතු පාට තෝරාගන්න!');
      } else if (_paintStep == 2) {
        return ThemeLocalizer.translate('prep_speech_paint_walls',
            '🎨 දැන් බිත්ති පාට කරමු. බිත්තිවලට කහ පාට තෝරාගන්න!');
      } else if (_paintStep == 3) {
        return ThemeLocalizer.translate('prep_speech_paint_door',
            '🎨 දැන් දොර පාට කරමු. දොරට තැඹිලි පාට තෝරාගන්න!');
      } else if (_paintStep == 4) {
        return ThemeLocalizer.translate('prep_speech_paint_window',
            '🎨 අවසාන වශයෙන් ජනේලය පාට කරමු. ජනේලයට කොළ පාට තෝරාගන්න!');
      }
      return ThemeLocalizer.translate(
          'prep_speech_paint_done', '🏡 වාව්! දැන් අපේ ගෙදර ලස්සනයි! 🏡✨');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isCompleted = _stage == 3 &&
        _roofPainted &&
        _wallsPainted &&
        _doorPainted &&
        _windowPainted;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: _isNarrating
                ? null
                : () => _playLockedAudio(
                      'audio/themes/avurudu_prep_prompt.mp4',
                    ),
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
          const Positioned.fill(
            child: CustomPaint(
              painter: AvuruduGardenPainter(
                skyTopColor: Color(0xFFFFCC80),
                skyMidColor: Color(0xFFFFE0B2),
                skyBotColor: Color(0xFFFFF9C4),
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
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: _stage == 1
                            ? Colors.transparent
                            : Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.orange.shade200,
                          width: 2.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_stage == 1) ...[
                            // Room Backdrop (sweeping scene)
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(24)),
                                child: CustomPaint(
                                  painter: RoomInteriorPainter(),
                                ),
                              ),
                            ),
                            // Dusty items
                            ..._dustItems.map((item) {
                              final bool isCleaned =
                                  _cleanedItems.contains(item['id']);
                              if (isCleaned) {
                                return const Positioned(
                                  child: SizedBox.shrink(),
                                );
                              }

                              final bool isNextHint = _showNextHint &&
                                  item ==
                                      _dustItems.firstWhere((d) =>
                                          !_cleanedItems.contains(d['id']));

                              return Positioned(
                                top: item['top'],
                                bottom: item['bottom'],
                                left: item['left'],
                                right: item['right'],
                                child: DragTarget<String>(
                                  // Only the currently-hinted (next) item
                                  // accepts the broom; the rest are locked
                                  // until their turn.
                                  onWillAcceptWithDetails: (details) {
                                    if (details.data == 'broom' && isNextHint) {
                                      _cleanItem(item['id'] as String);
                                      return true;
                                    }
                                    return false;
                                  },
                                  onAcceptWithDetails: (details) {
                                    if (details.data == 'broom' && isNextHint) {
                                      _cleanItem(item['id'] as String);
                                    }
                                  },
                                  builder:
                                      (context, candidateData, rejectedData) {
                                    final isHovering = candidateData.isNotEmpty;
                                    final isDemoWeb = item['id'] == 'web' &&
                                        _cleanedItems.isEmpty;
                                    return AnimatedBuilder(
                                      animation: _broomGuideCtrl,
                                      builder: (context, child) {
                                        final demoProgress = isDemoWeb
                                            ? Curves.easeOut.transform(
                                                ((_broomGuideCtrl.value -
                                                            0.58) /
                                                        0.34)
                                                    .clamp(0.0, 1.0),
                                              )
                                            : 0.0;
                                        return AnimatedScale(
                                          scale: isHovering ? 1.3 : 1.0,
                                          duration:
                                              const Duration(milliseconds: 200),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            clipBehavior: Clip.none,
                                            children: [
                                              if (isNextHint)
                                                const AvuruduNextTargetHint(),
                                              if (isDemoWeb && demoProgress > 0)
                                                Positioned(
                                                  top: -18,
                                                  right: -18,
                                                  child: Opacity(
                                                    opacity: demoProgress,
                                                    child: const Text(
                                                      '✨',
                                                      style: TextStyle(
                                                          fontSize: 22),
                                                    ),
                                                  ),
                                                ),
                                              Opacity(
                                                opacity: isDemoWeb
                                                    ? (1.0 -
                                                        (demoProgress * 0.82))
                                                    : (isNextHint ? 1.0 : 0.4),
                                                child: Transform.scale(
                                                  scale: isDemoWeb
                                                      ? (1.0 -
                                                          (demoProgress * 0.28))
                                                      : 1.0,
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        item['emoji'] as String,
                                                        style: const TextStyle(
                                                            fontSize: 48),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              );
                            }),
                          ] else if (_stage == 2) ...[
                            _buildRoomArrangingStage(size),
                          ] else if (_stage == 3) ...[
                            // Paint House Backdrop
                            const Positioned(
                              top: 10,
                              child: Text(
                                '🎨',
                                style: TextStyle(fontSize: 32),
                              ),
                            ),
                            // Composed Vector House in the center
                            Positioned(
                              top: 50,
                              bottom: 10,
                              left: 20,
                              right: 20,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Roof
                                  GestureDetector(
                                    onTap: null,
                                    child: ClipPath(
                                      clipper: TriangleClipper(),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        width: 190,
                                        height: 70,
                                        color: _roofColor,
                                      ),
                                    ),
                                  ),
                                  // Walls, Door, and Window Stack
                                  SizedBox(
                                    width: 170,
                                    height: 120,
                                    child: Stack(
                                      children: [
                                        // Walls
                                        Positioned.fill(
                                          child: GestureDetector(
                                            onTap: null,
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              decoration: BoxDecoration(
                                                color: _wallsColor,
                                                borderRadius:
                                                    const BorderRadius.only(
                                                  bottomLeft:
                                                      Radius.circular(12),
                                                  bottomRight:
                                                      Radius.circular(12),
                                                ),
                                                border: Border.all(
                                                  color: Colors.brown.shade400,
                                                  width: 3,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Window
                                        Positioned(
                                          top: 25,
                                          left: 25,
                                          child: GestureDetector(
                                            onTap: null,
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: _windowColor,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: Colors.brown.shade700,
                                                  width: 2.5,
                                                ),
                                              ),
                                              child: Stack(
                                                children: [
                                                  // Grid lines for windowpane
                                                  Center(
                                                    child: Container(
                                                      width: 2.5,
                                                      color:
                                                          Colors.brown.shade700,
                                                    ),
                                                  ),
                                                  Center(
                                                    child: Container(
                                                      height: 2.5,
                                                      color:
                                                          Colors.brown.shade700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Door
                                        Positioned(
                                          bottom: 0,
                                          right: 25,
                                          child: GestureDetector(
                                            onTap: null,
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              width: 45,
                                              height: 75,
                                              decoration: BoxDecoration(
                                                color: _doorColor,
                                                borderRadius:
                                                    const BorderRadius.only(
                                                  topLeft: Radius.circular(8),
                                                  topRight: Radius.circular(8),
                                                ),
                                                border: Border.all(
                                                  color: Colors.brown.shade700,
                                                  width: 3,
                                                ),
                                              ),
                                              child: Stack(
                                                children: [
                                                  // Door handle
                                                  Positioned(
                                                    left: 8,
                                                    top: 32,
                                                    child: Container(
                                                      width: 7,
                                                      height: 7,
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: Colors.amber,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_isBrushAnimating)
                            AnimatedBuilder(
                              animation: _brushAnimCtrl,
                              builder: (context, child) {
                                return Align(
                                  alignment: _brushAlignmentAnim.value,
                                  child: Transform.scale(
                                    scale: _brushScaleAnim.value,
                                    child: Transform.rotate(
                                      angle: _brushRotationAnim.value,
                                      child: SizedBox(
                                        width: 60,
                                        height: 60,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  color: _brushColor.withValues(
                                                      alpha: 0.6),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                            const Text(
                                              '🖌️',
                                              style: TextStyle(fontSize: 48),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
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
                        offset:
                            Offset(_showStage3Error ? _shakeAnim.value : 0, 0),
                        child: child,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: GestureDetector(
                          onTap: () {
                            if (_stage == 1) {
                              _playPrompt();
                            } else if (_stage == 2) {
                              _playAudio(
                                  'audio/themes/avurudu_prep_arrange_start.mp3');
                            } else if (_stage == 3) {
                              if (_paintStep == 4) {
                                _playAudio(
                                    'audio/themes/avurudu_prep_window_prompt.mp3');
                              }
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                  color: Colors.orange.shade200, width: 1.5),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Image(
                                    image: AppAssets.image(
                                        'assets/images/items_and_objects/fairy_guide.png'),
                                    height: 65,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Text(
                                        '🧚',
                                        style: TextStyle(fontSize: 42))),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(4),
                                        topRight: Radius.circular(16),
                                        bottomRight: Radius.circular(16),
                                        bottomLeft: Radius.circular(16),
                                      ),
                                      border: Border.all(
                                        color: isCompleted
                                            ? Colors.green.shade300
                                            : Colors.orange.shade200,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      _speechText,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFFE65100),
                                        height: 1.4,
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

                // ── Bottom Panel (Draggables / Actions) ──────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.13,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 1.5),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(12),
                    child: isCompleted
                        ? ScaleTransition(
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
                                icon: const Icon(Icons.star_rounded, size: 24),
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
                                  foregroundColor: const Color(0xFFE65100),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ),
                          )
                        : _stage == 1
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Draggable<String>(
                                    data: 'broom',
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text('🧹',
                                          style: TextStyle(fontSize: 60)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text('🧹',
                                          style: TextStyle(fontSize: 48)),
                                    ),
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.grab,
                                      child: Text('🧹',
                                          style: TextStyle(fontSize: 48)),
                                    ),
                                  ),
                                ],
                              )
                            : _stage == 2
                                ? Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (!_leftChairPlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'left_chair',
                                                '🪑',
                                                'වම් පුටුව'),
                                            const SizedBox(height: 4),
                                            Text(
                                                ThemeLocalizer.translate(
                                                    'prep_label_left_chair',
                                                    'වම් පුටුව'),
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      if (!_rightChairPlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'right_chair',
                                                '🪑',
                                                'දකුණු පුටුව'),
                                            const SizedBox(height: 4),
                                            Text(
                                                ThemeLocalizer.translate(
                                                    'prep_label_right_chair',
                                                    'දකුණු පුටුව'),
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      if (!_vasePlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'vase', '🏺', 'මල් බඳුන'),
                                            const SizedBox(height: 4),
                                            Text(
                                                ThemeLocalizer.translate(
                                                    'prep_label_vase',
                                                    'මල් බඳුන'),
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      if (_vasePlaced && !_flowersPlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'flowers', '🌸', 'මල්'),
                                            const SizedBox(height: 4),
                                            Text(
                                                ThemeLocalizer.translate(
                                                    'prep_label_flowers',
                                                    'මල්'),
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: _paintColors.map((item) {
                                      final Color color =
                                          item['color'] as Color;
                                      final bool isUsed =
                                          _usedColors.contains(color);
                                      final bool isSelected =
                                          _selectedColor == color;
                                      final bool isWrong =
                                          _wrongPaintColor == color;
                                      final bool isNextHint = !isUsed &&
                                          color == _correctPaintColor;

                                      return GestureDetector(
                                        onTap: isUsed || _isBrushAnimating
                                            ? null
                                            : () {
                                                // Find correct color and target details for current step
                                                Color? correctColorForStep;
                                                Alignment? targetAlignment;
                                                VoidCallback? onComplete;

                                                if (_paintStep == 1) {
                                                  correctColorForStep =
                                                      Colors.redAccent;
                                                  targetAlignment =
                                                      const Alignment(
                                                          0.0, -0.45);
                                                  onComplete = () {
                                                    setState(() {
                                                      _roofColor =
                                                          Colors.redAccent;
                                                      _roofPainted = true;
                                                      _paintStep = 2;
                                                      _selectedColor = null;
                                                    });
                                                    _playAudio(
                                                        'audio/themes/avurudu_prep_roof_painted.mp3');
                                                  };
                                                } else if (_paintStep == 2) {
                                                  correctColorForStep =
                                                      Colors.amber;
                                                  targetAlignment =
                                                      const Alignment(
                                                          0.0, 0.25);
                                                  onComplete = () {
                                                    setState(() {
                                                      _wallsColor =
                                                          Colors.amber;
                                                      _wallsPainted = true;
                                                      _paintStep = 3;
                                                      _selectedColor = null;
                                                    });
                                                    _playAudio(
                                                        'audio/themes/avurudu_prep_walls_painted.mp3');
                                                  };
                                                } else if (_paintStep == 3) {
                                                  correctColorForStep =
                                                      _darkOrangePaint;
                                                  targetAlignment =
                                                      const Alignment(
                                                          0.22, 0.32);
                                                  onComplete = () async {
                                                    setState(() {
                                                      _doorColor =
                                                          _darkOrangePaint;
                                                      _doorPainted = true;
                                                      _paintStep = 4;
                                                      _selectedColor = null;
                                                    });
                                                    _playAudio(
                                                        'audio/themes/avurudu_prep_door_painted.mp3');
                                                    await _waitForAudioOrTimeout();
                                                    if (mounted &&
                                                        _paintStep == 4) {
                                                      _playAudio(
                                                          'audio/themes/avurudu_prep_window_prompt.mp3');
                                                    }
                                                  };
                                                } else if (_paintStep == 4) {
                                                  correctColorForStep =
                                                      Colors.lightGreen;
                                                  targetAlignment =
                                                      const Alignment(
                                                          -0.25, 0.15);
                                                  onComplete = () {
                                                    setState(() {
                                                      _windowColor =
                                                          Colors.lightGreen;
                                                      _windowPainted = true;
                                                      _paintStep = 5;
                                                      _selectedColor = null;
                                                    });
                                                    _checkCompletion();
                                                  };
                                                }

                                                if (correctColorForStep !=
                                                        null &&
                                                    color ==
                                                        correctColorForStep) {
                                                  setState(() {
                                                    _selectedColor = color;
                                                  });
                                                  _startBrushAnimation(
                                                    targetAlignment!,
                                                    color,
                                                    onComplete!,
                                                  );
                                                } else {
                                                  HapticFeedback.mediumImpact();
                                                  setState(() {
                                                    _wrongPaintColor = color;
                                                    _showStage3Error = true;
                                                  });
                                                  _shakeCtrl.forward(from: 0);
                                                  _playAudio(
                                                      'audio/themes/avurudu_prep_wrong_color.mp3');
                                                  Future.delayed(const Duration(
                                                          milliseconds: 650))
                                                      .then((_) {
                                                    if (mounted &&
                                                        _wrongPaintColor ==
                                                            color) {
                                                      setState(() {
                                                        _wrongPaintColor = null;
                                                        _showStage3Error =
                                                            false;
                                                      });
                                                    }
                                                  });
                                                }
                                              },
                                        child: Stack(
                                          alignment: Alignment.center,
                                          clipBehavior: Clip.none,
                                          children: [
                                            if (isNextHint)
                                              const AvuruduNextTargetHint(),
                                            AnimatedBuilder(
                                              animation: _shakeAnim,
                                              builder: (context, child) =>
                                                  Transform.translate(
                                                offset: Offset(
                                                    isWrong
                                                        ? _shakeAnim.value
                                                        : 0,
                                                    0),
                                                child: child,
                                              ),
                                              child: AnimatedScale(
                                                scale: isSelected || isWrong
                                                    ? 1.25
                                                    : 1.0,
                                                duration: const Duration(
                                                    milliseconds: 200),
                                                child: Opacity(
                                                  opacity: isUsed
                                                      ? 0.35
                                                      : (isNextHint
                                                          ? 1.0
                                                          : 0.5),
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 8),
                                                    decoration: BoxDecoration(
                                                      color: isWrong
                                                          ? Colors.redAccent
                                                              .withValues(
                                                                  alpha: 0.16)
                                                          : isSelected
                                                              ? color
                                                                  .withValues(
                                                                      alpha:
                                                                          0.2)
                                                              : (isUsed
                                                                  ? Colors.grey
                                                                      .shade200
                                                                  : Colors
                                                                      .white),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16),
                                                      border: Border.all(
                                                        color: isWrong
                                                            ? Colors.redAccent
                                                            : isSelected
                                                                ? color
                                                                : Colors.grey
                                                                    .shade300,
                                                        width:
                                                            isWrong ? 3.5 : 2.5,
                                                      ),
                                                      boxShadow: isSelected ||
                                                              isWrong
                                                          ? [
                                                              BoxShadow(
                                                                color: (isWrong
                                                                        ? Colors
                                                                            .redAccent
                                                                        : color)
                                                                    .withValues(
                                                                        alpha:
                                                                            0.25),
                                                                blurRadius: 5,
                                                                offset:
                                                                    const Offset(
                                                                        0, 2),
                                                              )
                                                            ]
                                                          : const [
                                                              BoxShadow(
                                                                color: Colors
                                                                    .black12,
                                                                blurRadius: 2,
                                                                offset: Offset(
                                                                    0, 1),
                                                              )
                                                            ],
                                                    ),
                                                    child: Container(
                                                      width: 32,
                                                      height: 32,
                                                      decoration: BoxDecoration(
                                                        color: isWrong
                                                            ? Colors.redAccent
                                                            : isUsed
                                                                ? Colors.grey
                                                                : color,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                            color: Colors.white,
                                                            width: 2.5),
                                                        boxShadow: const [
                                                          BoxShadow(
                                                            color:
                                                                Colors.black26,
                                                            blurRadius: 2,
                                                            offset:
                                                                Offset(0, 1),
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                  ),
                ),
              ],
            ),
          ),
          if (_showBroomGuideDemo && _stage == 1 && _cleanedItems.isEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _broomGuideCtrl,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(_broomGuideCtrl.value);
                    return Align(
                      alignment: _broomGuideAlignment.value,
                      child: Transform.rotate(
                        angle: -0.35 + (0.25 * t),
                        child: Transform.scale(
                          scale: 1.0 + (0.08 * t),
                          child: const Text(
                            '🧹',
                            style: TextStyle(
                              fontSize: 56,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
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

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class RoomInteriorPainter extends CustomPainter {
  final bool showSofa;

  RoomInteriorPainter({this.showSofa = true});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Back Wall
    final wallPaint = Paint()..color = const Color(0xFFFFF9C4); // Pale yellow
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.65), wallPaint);

    // 2. Floor
    final floorPaint = Paint()..color = const Color(0xFFD7CCC8); // Wooden brown
    canvas.drawRect(Rect.fromLTWH(0, h * 0.65, w, h * 0.35), floorPaint);

    // 3. Baseboard
    final baseboardPaint = Paint()..color = const Color(0xFF8D6E63);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.65 - 10, w, 10), baseboardPaint);

    // Floor lines for perspective (wooden planks)
    final linePaint = Paint()
      ..color = const Color(0xFFA1887F).withValues(alpha: 0.5)
      ..strokeWidth = 2;
    for (int i = 1; i < 6; i++) {
      double startX = (w / 6) * i;
      double endX = (w / 4) * i - (w / 8);
      canvas.drawLine(Offset(startX, h * 0.65), Offset(endX, h), linePaint);
    }

    // 4. Window
    final windowRect = Rect.fromLTWH(w * 0.15, h * 0.1, w * 0.3, h * 0.35);
    final windowFramePaint = Paint()..color = Colors.white;
    canvas.drawRect(windowRect, windowFramePaint);

    final glassPaint = Paint()..color = const Color(0xFF81D4FA);
    canvas.drawRect(windowRect.deflate(6), glassPaint);

    // Window panes
    final paneStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 4;
    canvas.drawLine(Offset(windowRect.left, windowRect.center.dy),
        Offset(windowRect.right, windowRect.center.dy), paneStroke);
    canvas.drawLine(Offset(windowRect.center.dx, windowRect.top),
        Offset(windowRect.center.dx, windowRect.bottom), paneStroke);

    // Curtains
    final curtainPaint = Paint()
      ..color = const Color(0xFFF06292); // Pink curtains
    canvas.drawRect(
        Rect.fromLTWH(w * 0.1, h * 0.08, w * 0.1, h * 0.4), curtainPaint);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.4, h * 0.08, w * 0.1, h * 0.4), curtainPaint);
    final curtainTop = Paint()..color = const Color(0xFFD81B60);
    canvas.drawRect(Rect.fromLTWH(w * 0.1, h * 0.08, w * 0.4, 15), curtainTop);

    // 5. Sofa
    if (showSofa) {
      final sofaColor = const Color(0xFF4DB6AC);
      final sofaPaint = Paint()..color = sofaColor;
      final sofaDark = Paint()..color = const Color(0xFF009688);

      // Sofa back
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.5, h * 0.35, w * 0.45, h * 0.25),
              const Radius.circular(16)),
          sofaDark);

      // Sofa seat
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.45, h * 0.55, w * 0.55, h * 0.12),
              const Radius.circular(12)),
          sofaPaint);

      // Sofa arms
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.45, h * 0.45, 30, h * 0.2),
              const Radius.circular(12)),
          sofaDark);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.95 - 15, h * 0.45, 30, h * 0.2),
              const Radius.circular(12)),
          sofaDark);
    }

    // 6. Mat on the floor
    final matPaint = Paint()..color = const Color(0xFFFFB74D);
    final matPath = Path()
      ..moveTo(w * 0.2, h * 0.75)
      ..lineTo(w * 0.8, h * 0.75)
      ..lineTo(w * 0.9, h * 0.9)
      ..lineTo(w * 0.1, h * 0.9)
      ..close();
    canvas.drawPath(matPath, matPaint);

    final matBorder = Paint()
      ..color = const Color(0xFFF57C00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(matPath, matBorder);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DiningTablePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final legPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.fill;

    // Legs
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.08, h * 0.7),
            const Radius.circular(4)),
        legPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.82, h * 0.3, w * 0.08, h * 0.7),
            const Radius.circular(4)),
        legPaint);

    // Inner legs for depth
    final darkLeg = Paint()..color = const Color(0xFF3E2723);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.2, h * 0.25, w * 0.06, h * 0.6),
            const Radius.circular(2)),
        darkLeg);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.74, h * 0.25, w * 0.06, h * 0.6),
            const Radius.circular(2)),
        darkLeg);

    // Table top
    final topPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.fill;
    final topBorder = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final topRect = Rect.fromLTWH(0, 0, w, h * 0.35);
    final topRRect =
        RRect.fromRectAndRadius(topRect, const Radius.circular(12));

    // Shadow under table top
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0, h * 0.1, w, h * 0.35), const Radius.circular(12)),
        Paint()..color = Colors.black26);

    canvas.drawRRect(topRRect, topPaint);
    canvas.drawRRect(topRRect, topBorder);

    // Table runner (cloth)
    final clothPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawRect(Rect.fromLTWH(w * 0.35, 0, w * 0.3, h * 0.4), clothPaint);
    // Cloth pattern
    final patternPaint = Paint()
      ..color = Colors.red.shade300
      ..strokeWidth = 2;
    canvas.drawLine(
        Offset(w * 0.35, h * 0.35), Offset(w * 0.65, h * 0.35), patternPaint);
    canvas.drawLine(
        Offset(w * 0.35, h * 0.38), Offset(w * 0.65, h * 0.38), patternPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BeautifulVasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final baseColor = const Color(0xFF0288D1); // Nice blue vase
    final vasePaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFF01579B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(w * 0.45, 0)
      ..lineTo(w * 0.55, 0) // top rim narrower
      ..quadraticBezierTo(w * 0.53, h * 0.2, w * 0.55, h * 0.3) // neck
      ..quadraticBezierTo(
          w * 0.85, h * 0.6, w * 0.65, h) // right belly narrower
      ..lineTo(w * 0.35, h) // bottom
      ..quadraticBezierTo(w * 0.15, h * 0.6, w * 0.45, h * 0.3) // left belly
      ..quadraticBezierTo(w * 0.47, h * 0.2, w * 0.45, 0) // neck back to top
      ..close();

    // Shadow
    canvas.drawPath(
        path.shift(const Offset(2, 3)), Paint()..color = Colors.black26);

    canvas.drawPath(path, vasePaint);
    canvas.drawPath(path, borderPaint);

    // Decorations
    final decoPaint = Paint()
      ..color = Colors.yellow.shade600
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final decoPath1 = Path()
      ..moveTo(w * 0.2, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.6, w * 0.8, h * 0.5);
    final decoPath2 = Path()
      ..moveTo(w * 0.25, h * 0.7)
      ..quadraticBezierTo(w * 0.5, h * 0.8, w * 0.75, h * 0.7);

    canvas.drawPath(decoPath1, decoPaint);
    canvas.drawPath(decoPath2, decoPaint);

    // Top hole
    final holeRect = Rect.fromLTWH(w * 0.3, 0, w * 0.4, h * 0.1);
    canvas.drawOval(holeRect, Paint()..color = const Color(0xFF01579B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
