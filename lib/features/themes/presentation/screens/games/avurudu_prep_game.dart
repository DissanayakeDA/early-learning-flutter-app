import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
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

  int _stage = 1; // 1: Cleaning, 2: Room Arranging, 3: Painting
  final Set<String> _cleanedItems = {};
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();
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
      await ThemeSounds.stop();

      final filename = path.split('/').last;
      final Set<String> physicalThemeSounds = {
        'avurudu_prep_door_painted.mp3',
        'avurudu_prep_roof_painted.mp3',
      };
      
      final bool isPhysical = physicalThemeSounds.contains(filename);

      if (!isPhysical || ThemeSounds.isEnglish) {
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

  Future<void> _playLockedAudio(String path) async {
    await _playAudio(path);
  }

  Future<void> _playIntroPromptAndUnlock() async {
    await _playLockedAudio('audio/themes/avurudu_prep_prompt.mp4');
  }

  // ── Stage 2: Room Arranging State ───────────────────────────────
  bool _leftChairPlaced = false;
  bool _rightChairPlaced = false;
  bool _vasePlaced = false;
  bool _flowersPlaced = false;

  String? _selectedRoomItemId;
  String? _wrongRoomTargetId;

  int get _roomStep {
    if (!_leftChairPlaced) return 1;
    if (!_rightChairPlaced) return 2;
    if (!_vasePlaced) return 3;
    if (!_flowersPlaced) return 4;
    return 5;
  }

  // ── Stage 3: House Painting State ───────────────────────────────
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

  // GlobalKeys for dynamic teacher guide alignments
  final GlobalKey _leftChairOptionKey = GlobalKey();
  final GlobalKey _rightChairOptionKey = GlobalKey();
  final GlobalKey _vaseOptionKey = GlobalKey();
  final GlobalKey _flowersOptionKey = GlobalKey();

  final GlobalKey _leftChairTargetKey = GlobalKey();
  final GlobalKey _rightChairTargetKey = GlobalKey();
  final GlobalKey _vaseTargetKey = GlobalKey();
  final GlobalKey _flowersTargetKey = GlobalKey();

  void _triggerGuideHandForCurrentStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted || _stage != 2) return;

        GlobalKey? activeOptionKey;
        GlobalKey? activeTargetKey;

        if (_roomStep == 1) {
          activeOptionKey = _leftChairOptionKey;
          activeTargetKey = _leftChairTargetKey;
        } else if (_roomStep == 2) {
          activeOptionKey = _rightChairOptionKey;
          activeTargetKey = _rightChairTargetKey;
        } else if (_roomStep == 3) {
          activeOptionKey = _vaseOptionKey;
          activeTargetKey = _vaseTargetKey;
        } else if (_roomStep == 4) {
          activeOptionKey = _flowersOptionKey;
          activeTargetKey = _flowersTargetKey;
        }

        final RenderBox? optionBox = activeOptionKey?.currentContext?.findRenderObject() as RenderBox?;
        final RenderBox? targetBox = activeTargetKey?.currentContext?.findRenderObject() as RenderBox?;

        if (optionBox != null && targetBox != null) {
          final optionPos = optionBox.localToGlobal(Offset.zero);
          final optionSize = optionBox.size;
          final optionCenter = optionPos + Offset(optionSize.width / 2, optionSize.height / 2);

          final targetPos = targetBox.localToGlobal(Offset.zero);
          final targetSize = targetBox.size;
          final targetCenter = targetPos + Offset(targetSize.width / 2, targetSize.height / 2);

          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;

          final startX = (optionCenter.dx / screenSize.width) * 2 - 1;
          final startY = (optionCenter.dy / screenSize.height) * 2 - 1;
          final startAlign = Alignment(startX, startY);

          final endX = (targetCenter.dx / screenSize.width) * 2 - 1;
          final endY = (targetCenter.dy / screenSize.height) * 2 - 1;
          final endAlign = Alignment(endX, endY);

          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            guideType: TeacherGuideType.hand,
            start: startAlign,
            end: endAlign,
            targets: [startAlign, endAlign],
          );
        } else {
          // Fallbacks
          Alignment start = const Alignment(-0.6, 0.85);
          Alignment end = const Alignment(-0.85, 0.15);
          if (_roomStep == 2) {
            start = const Alignment(-0.2, 0.85);
            end = const Alignment(0.85, 0.15);
          } else if (_roomStep == 3) {
            start = const Alignment(0.2, 0.85);
            end = const Alignment(0.0, 0.1);
          } else if (_roomStep == 4) {
            start = const Alignment(0.6, 0.85);
            end = const Alignment(0.0, 0.0);
          }
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            guideType: TeacherGuideType.hand,
            start: start,
            end: end,
            targets: [start, end],
          );
        }
      });
    });
  }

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
      Future.delayed(const Duration(milliseconds: 1800)).then((_) {
        if (mounted && _stage == 1) {
          _audioPlayer.stop();
          setState(() {
            _stage = 2;
          });
          _playAudio('audio/themes/avurudu_prep_arrange_start.mp3');
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted && _stage == 2) {
              _triggerGuideHandForCurrentStep();
            }
          });
        }
      });
    } else {
      // Items cleaned one by one — no feedback sound needed
    }
  }

  void _onRoomItemPlaced(String itemId, String targetId) {
    if (_isNarrating) return;
    final bool isCorrect = (itemId == 'left_chair' && targetId == 'target_left_chair') ||
        (itemId == 'right_chair' && targetId == 'target_right_chair') ||
        (itemId == 'vase' && targetId == 'target_vase') ||
        (itemId == 'flowers' && targetId == 'target_flowers');
    if (!isCorrect) {
      _showWrongRoomTarget(targetId);
      return;
    }
    setState(() {
      _selectedRoomItemId = null;
      if (itemId == 'left_chair') _leftChairPlaced = true;
      if (itemId == 'right_chair') _rightChairPlaced = true;
      if (itemId == 'vase') _vasePlaced = true;
      if (itemId == 'flowers') _flowersPlaced = true;
    });
    if (_leftChairPlaced && _rightChairPlaced && _vasePlaced && _flowersPlaced) {
      _playAudio('audio/themes/avurudu_prep_paint_start.mp3');
      Future.delayed(const Duration(seconds: 7), () {
        if (mounted && _stage == 2) {
          setState(() {
            _stage = 3;
            _paintStep = 1;
            _selectedColor = null;
          });
          _playAudio('audio/themes/avurudu_prep_roof_painted.mp3');
        }
      });
    } else {
      final nextAudios = {
        2: 'audio/themes/avurudu_prep_left_chair_placed.mp3',
        3: 'audio/themes/avurudu_prep_chairs_placed.mp3',
        4: 'audio/themes/avurudu_prep_vase_placed.mp3',
      };
      final nextAudio = nextAudios[_roomStep];
      if (nextAudio != null) {
        _playAudio(nextAudio);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && _stage == 2 && !(_leftChairPlaced && _rightChairPlaced && _vasePlaced && _flowersPlaced)) {
            _triggerGuideHandForCurrentStep();
          }
        });
      }
    }
  }

  void _showWrongRoomTarget(String targetId) {
    HapticFeedback.mediumImpact();
    setState(() => _wrongRoomTargetId = targetId);
    _shakeCtrl.forward(from: 0);
    _playAudio('audio/themes/avurudu_prep_wrong_color.mp3');
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _wrongRoomTargetId = null);
    });
  }

  Widget _buildDraggableRoomItem(String id, String emoji, bool isPlaced, int stepRequired, {Key? key}) {
    if (isPlaced) return const SizedBox.shrink();
    final bool isActive = _roomStep == stepRequired;
    return GestureDetector(
      key: key,
      onTap: () => setState(() {
        _selectedRoomItemId = isActive ? (_selectedRoomItemId == id ? null : id) : null;
      }),
      child: Draggable<String>(
        data: id,
        feedback: Material(
          color: Colors.transparent,
          child: Text(emoji, style: const TextStyle(fontSize: 56)),
        ),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: Text(emoji, style: const TextStyle(fontSize: 44)),
        ),
        child: AnimatedScale(
          scale: isActive ? 1.1 : 0.8,
          duration: const Duration(milliseconds: 200),
          child: Opacity(
            opacity: isActive ? 1.0 : 0.4,
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                if (isActive) const AvuruduNextTargetHint(),
                MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Text(emoji, style: const TextStyle(fontSize: 44)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

  Set<Color> get _usedColors {
    final colors = <Color>{};
    if (_roofPainted) colors.add(_roofColor);
    if (_wallsPainted) colors.add(_wallsColor);
    if (_doorPainted) colors.add(_doorColor);
    if (_windowPainted) colors.add(_windowColor);
    return colors;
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
      switch (_roomStep) {
        case 1:
          return ThemeLocalizer.translate('prep_speech_room_step1',
              '🪑 කාමරය සකස් කරමු! මේසයේ දෙපැත්තටම පුටු දොඩ්ඩ!');
        case 2:
          return ThemeLocalizer.translate('prep_speech_room_step2',
              '🪑 දැන් අනිත් පුටුව මේසය ළඟට දාමු!');
        case 3:
          return ThemeLocalizer.translate('prep_speech_room_step3',
              '🏺 දැන් මේසය උඩ මල් ජාරය තියමු!');
        case 4:
          return ThemeLocalizer.translate('prep_speech_room_step4',
              '🌺 ජාරය ලස්සන කරන්න මල් දාමු!');
        default:
          return ThemeLocalizer.translate('prep_speech_room_done',
              '🎉 නියමයි! කාමරය සකස් කරලා ඉවරයි!');
      }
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
    final bool isStage2Done = _stage == 2 &&
        _leftChairPlaced &&
        _rightChairPlaced &&
        _vasePlaced &&
        _flowersPlaced;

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
                            : _stage == 2
                                ? const Color(0xFFFFFDE7).withValues(alpha: 0.8)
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
                            Positioned.fill(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final parentHeight = constraints.maxHeight;
                                  final floorLine = parentHeight * 0.65;
                                  final tableHeight = 110.0;
                                  final tableTop = floorLine - tableHeight + 25.0;
                                  final shift = tableTop - 160.0;
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      // ── Room Interior Background ────────────────────
                                      Positioned.fill(
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.all(Radius.circular(24)),
                                          child: CustomPaint(
                                            painter: RoomInteriorPainter(showSofa: false),
                                          ),
                                        ),
                                      ),
                                      // ── Dining Table in the center ──────────────────
                                      Positioned(
                                        left: 40,
                                        right: 40,
                                        top: tableTop,
                                        height: 110,
                                        child: CustomPaint(painter: DiningTablePainter()),
                                      ),
                                      // ── Left Chair Drop Target ──────────────────────
                                      Positioned(
                                        left: 6,
                                        top: 170 + shift,
                                        child: DragTarget<String>(
                                          onWillAcceptWithDetails: (d) => d.data == 'left_chair' && !_leftChairPlaced,
                                          onAcceptWithDetails: (d) => _onRoomItemPlaced(d.data, 'target_left_chair'),
                                          builder: (context, candidateData, rejectedData) {
                                            final isActive = candidateData.isNotEmpty;
                                            return Container(
                                              key: _leftChairTargetKey,
                                              width: 100,
                                              height: 110,
                                              decoration: BoxDecoration(
                                                color: _leftChairPlaced
                                                    ? Colors.transparent
                                                    : (isActive
                                                        ? Colors.green.withValues(alpha: 0.3)
                                                        : Colors.blue.withValues(alpha: 0.1)),
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: _leftChairPlaced
                                                      ? Colors.transparent
                                                      : (isActive ? Colors.green : Colors.blue.withValues(alpha: 0.3)),
                                                  width: 2,
                                                  style: BorderStyle.solid,
                                                ),
                                              ),
                                              child: _leftChairPlaced
                                                  ? const Center(child: Text('🪑', style: TextStyle(fontSize: 55)))
                                                  : Center(
                                                      child: Text(
                                                        '🪑',
                                                        style: TextStyle(
                                                          fontSize: 38,
                                                          color: Colors.brown.withValues(alpha: 0.25),
                                                        ),
                                                      ),
                                                    ),
                                            );
                                          },
                                        ),
                                      ),
                                      // ── Right Chair Drop Target ─────────────────────
                                      Positioned(
                                        right: 6,
                                        top: 170 + shift,
                                        child: DragTarget<String>(
                                          onWillAcceptWithDetails: (d) => d.data == 'right_chair' && !_rightChairPlaced,
                                          onAcceptWithDetails: (d) => _onRoomItemPlaced(d.data, 'target_right_chair'),
                                          builder: (context, candidateData, rejectedData) {
                                            final isActive = candidateData.isNotEmpty;
                                            return Container(
                                              key: _rightChairTargetKey,
                                              width: 100,
                                              height: 110,
                                              decoration: BoxDecoration(
                                                color: _rightChairPlaced
                                                    ? Colors.transparent
                                                    : (isActive
                                                        ? Colors.green.withValues(alpha: 0.3)
                                                        : Colors.blue.withValues(alpha: 0.1)),
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: _rightChairPlaced
                                                      ? Colors.transparent
                                                      : (isActive ? Colors.green : Colors.blue.withValues(alpha: 0.3)),
                                                  width: 2,
                                                  style: BorderStyle.solid,
                                                ),
                                              ),
                                              child: _rightChairPlaced
                                                  ? const Center(child: Text('🪑', style: TextStyle(fontSize: 55)))
                                                  : Center(
                                                      child: Text(
                                                        '🪑',
                                                        style: TextStyle(
                                                          fontSize: 38,
                                                          color: Colors.brown.withValues(alpha: 0.25),
                                                        ),
                                                      ),
                                                    ),
                                            );
                                          },
                                        ),
                                      ),
                                      // ── Vase Drop Target ────────────────────────────
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        top: 132 + shift,
                                        child: Center(
                                          child: DragTarget<String>(
                                            onWillAcceptWithDetails: (d) => d.data == 'vase' && !_vasePlaced,
                                            onAcceptWithDetails: (d) => _onRoomItemPlaced(d.data, 'target_vase'),
                                            builder: (context, candidateData, rejectedData) {
                                              final isActive = candidateData.isNotEmpty;
                                              return Container(
                                                key: _vaseTargetKey,
                                                width: 60,
                                                height: 60,
                                                decoration: BoxDecoration(
                                                  color: _vasePlaced
                                                      ? Colors.transparent
                                                      : (isActive
                                                          ? Colors.green.withValues(alpha: 0.3)
                                                          : Colors.blue.withValues(alpha: 0.1)),
                                                  borderRadius: BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: _vasePlaced
                                                        ? Colors.transparent
                                                        : (isActive ? Colors.green : Colors.blue.withValues(alpha: 0.3)),
                                                    width: 2,
                                                  ),
                                                ),
                                                child: _vasePlaced
                                                    ? const Center(child: Text('🏺', style: TextStyle(fontSize: 34)))
                                                    : Center(
                                                        child: Text(
                                                          '🏺',
                                                          style: TextStyle(
                                                            fontSize: 26,
                                                            color: Colors.blue.withValues(alpha: 0.25),
                                                          ),
                                                        ),
                                                      ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      // ── Flowers Drop Target ─────────────────────────
                                      if (_vasePlaced)
                                        Positioned(
                                          left: 0,
                                          right: 0,
                                          top: 98 + shift,
                                          child: Center(
                                            child: DragTarget<String>(
                                              onWillAcceptWithDetails: (d) => d.data == 'flowers' && !_flowersPlaced,
                                              onAcceptWithDetails: (d) => _onRoomItemPlaced(d.data, 'target_flowers'),
                                              builder: (context, candidateData, rejectedData) {
                                                final isActive = candidateData.isNotEmpty;
                                                return Container(
                                                  key: _flowersTargetKey,
                                                  width: 50,
                                                  height: 50,
                                                  decoration: BoxDecoration(
                                                    color: _flowersPlaced
                                                        ? Colors.transparent
                                                        : (isActive
                                                            ? Colors.green.withValues(alpha: 0.3)
                                                            : Colors.blue.withValues(alpha: 0.1)),
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(
                                                      color: _flowersPlaced
                                                          ? Colors.transparent
                                                          : (isActive ? Colors.green : Colors.blue.withValues(alpha: 0.3)),
                                                      width: 2,
                                                    ),
                                                  ),
                                                  child: _flowersPlaced
                                                       ? const Center(
                                                           child: Stack(
                                                             alignment: Alignment.center,
                                                             clipBehavior: Clip.none,
                                                             children: [
                                                               Positioned(
                                                                 top: -12,
                                                                 left: -12,
                                                                 child: Text('🌸', style: TextStyle(fontSize: 22)),
                                                               ),
                                                               Positioned(
                                                                 top: -12,
                                                                 right: -12,
                                                                 child: Text('🌹', style: TextStyle(fontSize: 22)),
                                                               ),
                                                               Text('🌺', style: TextStyle(fontSize: 34)),
                                                             ],
                                                           ),
                                                         )
                                                      : Center(
                                                          child: Text(
                                                            '🌸',
                                                            style: TextStyle(
                                                              fontSize: 20,
                                                              color: Colors.pink.withValues(alpha: 0.25),
                                                            ),
                                                          ),
                                                        ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      // ── Success Confetti Effect ─────────────────────
                                      if (_leftChairPlaced && _rightChairPlaced && _vasePlaced && _flowersPlaced)
                                        const Positioned(
                                          top: 16,
                                          right: 16,
                                          child: Text('🎉', style: TextStyle(fontSize: 42)),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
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
                              final audios = {
                                1: 'audio/themes/avurudu_prep_room_step1.mp3',
                                2: 'audio/themes/avurudu_prep_room_step2.mp3',
                                3: 'audio/themes/avurudu_prep_room_step3.mp3',
                                4: 'audio/themes/avurudu_prep_room_step4.mp3',
                                5: 'audio/themes/avurudu_prep_room_done.mp3',
                              };
                              final a = audios[_roomStep];
                              if (a != null) _playAudio(a);
                            } else if (_stage == 3) {
                              if (_paintStep == 1) {
                                _playAudio(
                                    'audio/themes/avurudu_prep_roof_painted.mp3');
                              } else if (_paintStep == 2) {
                                _playAudio(
                                    'audio/themes/avurudu_prep_walls_painted.mp3');
                              } else if (_paintStep == 3) {
                                _playAudio(
                                    'audio/themes/avurudu_prep_door_painted.mp3');
                              } else if (_paintStep == 4) {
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
                if (!isCompleted && !(_stage == 2 && _leftChairPlaced && _rightChairPlaced && _vasePlaced && _flowersPlaced))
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
                      child: _stage == 1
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
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildDraggableRoomItem('left_chair', '🪑', _leftChairPlaced, 1, key: _leftChairOptionKey),
                                      _buildDraggableRoomItem('right_chair', '🪑', _rightChairPlaced, 2, key: _rightChairOptionKey),
                                      _buildDraggableRoomItem('vase', '🏺', _vasePlaced, 3, key: _vaseOptionKey),
                                      _buildDraggableRoomItem('flowers', '💐', _flowersPlaced, 4, key: _flowersOptionKey),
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
                                                        'audio/themes/avurudu_prep_door_painted.mp3');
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
                                                  onComplete = () {
                                                    setState(() {
                                                      _doorColor =
                                                          _darkOrangePaint;
                                                      _doorPainted = true;
                                                      _paintStep = 4;
                                                      _selectedColor = null;
                                                    });
                                                    _playAudio(
                                                        'audio/themes/avurudu_prep_window_prompt.mp3');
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

    // 7. Smiling Wall Clock on the wall (above table/sofa on the right)
    final clockCenter = Offset(w * 0.78, h * 0.18);
    final clockRadius = h * 0.055;

    // Clock outer frame (Gold/Orange)
    final clockFramePaint = Paint()
      ..color = const Color(0xFFFFB703) // Festive Gold
      ..style = PaintingStyle.fill;
    final clockBorderPaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(clockCenter, clockRadius, clockFramePaint);
    canvas.drawCircle(clockCenter, clockRadius, clockBorderPaint);

    // Clock face (White)
    final clockFacePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(clockCenter, clockRadius - 3.0, clockFacePaint);

    // Scale details according to clockRadius
    final eyeOffset = clockRadius * 0.35;
    final eyeHeight = clockRadius * 0.15;
    final blushOffset = clockRadius * 0.5;
    final blushRadius = clockRadius * 0.15;
    final mouthWidth = clockRadius * 0.25;
    final mouthHeight = clockRadius * 0.25;

    // Cute smiling face on clock face
    final smilePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final eyePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.fill;

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    // Eyes (Happy arcs ^ ^)
    final leftEyePath = Path()
      ..moveTo(clockCenter.dx - eyeOffset - 2.0, clockCenter.dy - eyeHeight)
      ..quadraticBezierTo(clockCenter.dx - eyeOffset, clockCenter.dy - eyeHeight - 3.0, clockCenter.dx - eyeOffset + 2.0, clockCenter.dy - eyeHeight);
    final rightEyePath = Path()
      ..moveTo(clockCenter.dx + eyeOffset - 2.0, clockCenter.dy - eyeHeight)
      ..quadraticBezierTo(clockCenter.dx + eyeOffset, clockCenter.dy - eyeHeight - 3.0, clockCenter.dx + eyeOffset + 2.0, clockCenter.dy - eyeHeight);
    canvas.drawPath(leftEyePath, smilePaint);
    canvas.drawPath(rightEyePath, smilePaint);

    // Blush
    canvas.drawCircle(Offset(clockCenter.dx - blushOffset, clockCenter.dy + eyeHeight), blushRadius, blushPaint);
    canvas.drawCircle(Offset(clockCenter.dx + blushOffset, clockCenter.dy + eyeHeight), blushRadius, blushPaint);

    // Smiling mouth
    final mouthPath = Path()
      ..moveTo(clockCenter.dx - mouthWidth, clockCenter.dy + eyeHeight * 0.5)
      ..quadraticBezierTo(clockCenter.dx, clockCenter.dy + eyeHeight * 0.5 + mouthHeight, clockCenter.dx + mouthWidth, clockCenter.dy + eyeHeight * 0.5);
    canvas.drawPath(mouthPath, smilePaint);

    // Clock Hands (Time is 10:10 - happy V-shape)
    final handPaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    // Hour hand
    canvas.drawLine(
      clockCenter,
      Offset(clockCenter.dx - clockRadius * 0.45, clockCenter.dy - clockRadius * 0.35),
      handPaint,
    );
    // Minute hand
    canvas.drawLine(
      clockCenter,
      Offset(clockCenter.dx + clockRadius * 0.55, clockCenter.dy - clockRadius * 0.45),
      handPaint,
    );

    // Center pin
    canvas.drawCircle(clockCenter, 2.0, eyePaint);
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

    // Beautiful Tablecloth that drapes down elegantly over the table
    // 1. Tablecloth base (Crimson Red for a warm festive feel)
    final clothPaint = Paint()
      ..color = const Color(0xFFD81B60) // Rich festive pink/red
      ..style = PaintingStyle.fill;

    final clothBorderPaint = Paint()
      ..color = const Color(0xFF880E4F) // Darker border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final clothPath = Path();
    // Start top left of the table top
    clothPath.moveTo(w * 0.05, h * 0.15);
    clothPath.lineTo(w * 0.95, h * 0.15);
    // Drape down right side
    clothPath.lineTo(w * 0.93, h * 0.62);

    // Draw wavy folds/ruffles at the bottom hem
    // We will do a series of quadratic curves to make a wavy cloth edge!
    double startX = w * 0.93;
    double endX = w * 0.07;
    double centerY = h * 0.62;
    int wavesCount = 6;
    double waveWidth = (startX - endX) / wavesCount;

    for (int i = 0; i < wavesCount; i++) {
      double currentX = startX - (i * waveWidth);
      double nextX = startX - ((i + 1) * waveWidth);
      clothPath.quadraticBezierTo(
        currentX - (waveWidth / 2),
        centerY + 10, // wave bulge downwards
        nextX,
        centerY
      );
    }

    // Drape up left side
    clothPath.lineTo(w * 0.07, h * 0.62);
    clothPath.close();

    // Draw shadow under the tablecloth
    canvas.drawPath(
      clothPath.shift(const Offset(0, 3)),
      Paint()..color = Colors.black12
    );

    // Draw the tablecloth base
    canvas.drawPath(clothPath, clothPaint);
    canvas.drawPath(clothPath, clothBorderPaint);

    // 2. Draw 3D shading folds (vertical shadows on the cloth to represent draping fabric)
    final foldPaint = Paint()
      ..color = const Color(0xFF880E4F).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    // Draw vertical curves inside the cloth to show creases/folds
    for (int i = 1; i < wavesCount; i++) {
      double waveX = startX - (i * waveWidth);
      final creasePath = Path()
        ..moveTo(waveX, h * 0.15)
        ..quadraticBezierTo(waveX - 3, h * 0.38, waveX - 5, centerY + 2);
      canvas.drawPath(creasePath, foldPaint);
    }

    // 3. Draw a beautiful golden lace/border pattern at the bottom of the tablecloth
    final goldLacePaint = Paint()
      ..color = const Color(0xFFFFD166) // Golden lace
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final lacePath = Path();
    lacePath.moveTo(w * 0.93, h * 0.60);
    for (int i = 0; i < wavesCount; i++) {
      double currentX = startX - (i * waveWidth);
      double nextX = startX - ((i + 1) * waveWidth);
      lacePath.quadraticBezierTo(
        currentX - (waveWidth / 2),
        centerY + 8,
        nextX,
        centerY - 2
      );
    }
    canvas.drawPath(lacePath, goldLacePaint);

    // 4. Draw tiny cute gold tassels hanging from the bottom of each fold/wave!
    final tasselPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.fill;

    for (int i = 0; i <= wavesCount; i++) {
      double waveX = startX - (i * waveWidth) - (i == 0 ? 0 : (i == wavesCount ? 0 : waveWidth / 2));
      double waveY = centerY + 8;
      // Golden bead/tassel
      canvas.drawCircle(Offset(waveX, waveY), 3.0, tasselPaint);
      canvas.drawLine(Offset(waveX, waveY), Offset(waveX, waveY + 4), goldLacePaint);
      canvas.drawCircle(Offset(waveX, waveY + 5), 1.8, tasselPaint);
    }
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
