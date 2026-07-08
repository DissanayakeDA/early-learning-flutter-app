import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/assets/app_assets.dart';

class AvuruduDawnGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduDawnGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<AvuruduDawnGame> createState() => _AvuruduDawnGameState();
}

class _AvuruduDawnGameState extends State<AvuruduDawnGame>
    with TickerProviderStateMixin {
  // GlobalKeys for dynamic guide pointer coordinates
  final GlobalKey _hearthKey = GlobalKey();
  final GlobalKey _potTrayItemKey = GlobalKey();
  final GlobalKey _woodTrayItemKey = GlobalKey();
  final GlobalKey _milkTrayItemKey = GlobalKey();

  final Set<String> _droppedItems = {};
  bool _showError = false;
  String _errorMsg = '';
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();
  bool _isCompleted = false;
  bool _isTransitioning = false;
  bool _isNarrating = false;
  int _narrationToken = 0;
  int _currentStep = 1;

  // The single tray item the child must drag next, matching _currentStep.
  String get _nextTrayItemId {
    switch (_currentStep) {
      case 1:
        return 'pot';
      case 2:
        return 'wood';
      default:
        return 'milk';
    }
  }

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
      await _audioPlayer.play(AppAssets.audioSource(resolvedPath));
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

  // Game items
  final List<Map<String, dynamic>> _gameItems = [
    {
      'id': 'pot',
      'label': 'මැටි මුට්ටිය',
      'isCorrect': true,
      'color': const Color(0xFF8D6E63),
    },
    {
      'id': 'milk',
      'label': 'නැවුම් කිරි',
      'isCorrect': true,
      'color': const Color(0xFF90CAF9),
    },
    {
      'id': 'wood',
      'label': 'දර ලී',
      'isCorrect': true,
      'color': const Color(0xFF795548),
    },
    {
      'id': 'broom',
      'label': 'කොස්ස',
      'isCorrect': false,
      'color': Colors.orange,
    },
    {
      'id': 'plate',
      'label': 'පිඟාන',
      'isCorrect': false,
      'color': Colors.blueGrey,
    },
  ];

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _bubbleCtrl;
  late AnimationController _flameCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _bubbleAnim;
  late Animation<double> _flameAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _triggerGuideHandForCurrentStep();
    });
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    _gameItems.shuffle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAudio('audio/themes/avurudu_dawn_prompt.mp3');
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

    _bubbleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _bubbleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bubbleCtrl, curve: Curves.easeOut),
    );

    _flameCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _flameAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _flameCtrl, curve: Curves.easeInOut),
    );
  }

  void _triggerGuideHandForCurrentStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;

        final RenderBox? hearthBox = _hearthKey.currentContext?.findRenderObject() as RenderBox?;

        GlobalKey? activeItemKey;
        if (_currentStep == 1) {
          activeItemKey = _potTrayItemKey;
        } else if (_currentStep == 2) {
          activeItemKey = _woodTrayItemKey;
        } else if (_currentStep == 3) {
          activeItemKey = _milkTrayItemKey;
        }

        final RenderBox? itemBox = activeItemKey?.currentContext?.findRenderObject() as RenderBox?;

        if (hearthBox != null && itemBox != null) {
          final itemPos = itemBox.localToGlobal(Offset.zero);
          final itemSize = itemBox.size;
          final itemCenter = itemPos + Offset(itemSize.width / 2, itemSize.height / 2);

          final hearthPos = hearthBox.localToGlobal(Offset.zero);
          final hearthSize = hearthBox.size;
          final hearthCenter = hearthPos + Offset(hearthSize.width / 2, hearthSize.height / 2);

          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;

          final startX = (itemCenter.dx / screenSize.width) * 2 - 1;
          final startY = (itemCenter.dy / screenSize.height) * 2 - 1;
          final startAlign = Alignment(startX, startY);

          final endX = (hearthCenter.dx / screenSize.width) * 2 - 1;
          final endY = (hearthCenter.dy / screenSize.height) * 2 - 1;
          final endAlign = Alignment(endX, endY);

          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            start: startAlign,
            end: endAlign,
            targets: [startAlign, endAlign],
          );
        } else {
          // Fallback alignment points if render boxes are not yet laid out
          const fallbackStart = Alignment(0.0, 0.72);
          const fallbackEnd = Alignment(0.0, -0.25);
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            start: fallbackStart,
            end: fallbackEnd,
            targets: const [fallbackStart, fallbackEnd],
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _bubbleCtrl.dispose();
    _flameCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onItemDropped(Map<String, dynamic> item) {
    if (_isTransitioning || _isCompleted) return;

    final String id = item['id'] as String;
    final int step = _currentStep;

    if (id == 'broom' || id == 'plate') {
      setState(() {
        _showError = true;
        _errorMsg = ThemeLocalizer.translate('dawn_err_not_needed',
                'අනේ! "{item}" කිරි උතුරවන්න ලිප ළඟට ගන්න අවශ්‍ය නැහැ! ❌')
            .replaceFirst('{item}', _localizedLabel(item['label'] as String));
      });
      _playAudio('audio/wrong.mp3');
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _showError = false);
      });
      return;
    }

    if (step == 1 && id != 'pot') {
      final msg = ThemeLocalizer.translate(
          'dawn_err_step1', 'මුලින්ම මැටි මුට්ටිය ලිප උඩින් තියමු!');
      setState(() {
        _showError = true;
        _errorMsg = '❌ $msg';
      });
      _playAudio('audio/wrong.mp3');
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _showError = false);
      });
      return;
    }

    if (step == 2 && id != 'wood') {
      final msg =
          ThemeLocalizer.translate('dawn_err_step2', 'දැන් ලිපට දර ටික දාමු!');
      setState(() {
        _showError = true;
        _errorMsg = '❌ $msg';
      });
      _playAudio('audio/wrong.mp3');
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _showError = false);
      });
      return;
    }

    if (step == 3 && id != 'milk') {
      final msg = ThemeLocalizer.translate(
          'dawn_err_step3', 'දැන් මැටි මුට්ටියට නැවුම් කිරි ටික වත් කරමු!');
      setState(() {
        _showError = true;
        _errorMsg = '❌ $msg';
      });
      _playAudio('audio/wrong.mp3');
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _showError = false);
      });
      return;
    }

    if (_droppedItems.contains(id)) return;
    setState(() {
      _droppedItems.add(id);
      _showError = false;
      _isTransitioning = true;
    });

    if (id == 'pot') {
      _playAudio('audio/themes/avurudu_dawn_pot_placed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
        if (mounted) {
          setState(() {
            _currentStep = 2;
            _isTransitioning = false;
          });
          _triggerGuideHandForCurrentStep();
        }
      });
    } else if (id == 'wood') {
      _playAudio('audio/themes/avurudu_dawn_wood_placed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
        if (mounted) {
          setState(() {
            _currentStep = 3;
            _isTransitioning = false;
          });
          _triggerGuideHandForCurrentStep();
        }
      });
    } else if (id == 'milk') {
      // Trigger flame and boiling animations immediately
      _bubbleCtrl.repeat();
      _flameCtrl.repeat(reverse: true);

      _playAudio('audio/themes/avurudu_dawn_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 12).then((_) {
        if (mounted) {
          setState(() {
            _currentStep = 4;
            _isCompleted = true;
            widget.activity.isCompleted = true;
            _isTransitioning = false;
          });
          _successCtrl.forward();

          // Automatically transition to Stage 2 UI (Completion Screen)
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

  String _localizedLabel(String label) {
    switch (label) {
      case 'මැටි මුට්ටිය':
        return ThemeLocalizer.translate('dawn_label_pot', label);
      case 'නැවුම් කිරි':
        return ThemeLocalizer.translate('dawn_label_milk', label);
      case 'දර ලී':
        return ThemeLocalizer.translate('dawn_label_wood', label);
      case 'කොස්ස':
        return ThemeLocalizer.translate('dawn_label_broom', label);
      case 'පිඟාන':
        return ThemeLocalizer.translate('dawn_label_plate', label);
    }
    return label;
  }

  String get _speechText {
    if (_isCompleted || _droppedItems.length == 3) {
      return ThemeLocalizer.translate('dawn_speech_done',
          '🎉 වාව්! නියමයි! නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවා ගත්තා! සුභ අලුත් අවුරුද්දක් වේවා! 🏡✨🥛');
    }
    if (_showError) return _errorMsg;

    final step = _currentStep;
    if (step == 1) {
      return ThemeLocalizer.translate('dawn_speech_step1',
          '🔥 නැකත් වෙලාවට අපි ලිප ගිනි මෙලවලා කිරි උතුරවනවා. මුලින්ම මැටි මුට්ටිය ලිප උඩින් තියමු!');
    } else if (step == 2) {
      return ThemeLocalizer.translate(
          'dawn_speech_step2', '🪵 දැන් ලිපට දර ටික දාමු!');
    } else {
      return ThemeLocalizer.translate('dawn_speech_step3',
          '🥛 දැන් මැටි මුට්ටියට නැවුම් කිරි ටික වත් කරමු!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool showFlameAndBoiling = _droppedItems.length == 3;

    final bool hasWood = _droppedItems.contains('wood');
    final bool hasPot = _droppedItems.contains('pot');
    final bool hasMilk = _droppedItems.contains('milk');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: () => _playAudio('audio/themes/avurudu_dawn_prompt.mp3'),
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
                  skyTopColor: Color(0xFFFFAB91),
                  skyMidColor: Color(0xFFFFCC80),
                  skyBotColor: Color(0xFFFFF9C4),
                  backHillTopColor: Color(0xFFD4E157),
                  foreHillTopColor: Color(0xFFC5E1A5)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Play Area ──────────────────────────────────────
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DragTarget<Map<String, dynamic>>(
                        onWillAcceptWithDetails: (details) =>
                            _droppedItems.length < 3 && !_isTransitioning,
                        onAcceptWithDetails: (details) =>
                            _onItemDropped(details.data),
                        builder: (context, candidateData, rejectedData) {
                          final isHovering = candidateData.isNotEmpty;
                          return AnimatedBuilder(
                            animation: _shakeAnim,
                            builder: (context, child) => Transform.translate(
                              offset:
                                  Offset(_showError ? _shakeAnim.value : 0, 0),
                              child: child,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: _showError
                                    ? Colors.redAccent.withValues(alpha: 0.16)
                                    : isHovering
                                        ? Colors.orange.withValues(alpha: 0.08)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                                border: _showError
                                    ? Border.all(
                                        color: Colors.redAccent, width: 3)
                                    : isHovering
                                        ? Border.all(
                                            color: Colors.orange.shade400,
                                            width: 3)
                                        : null,
                              ),
                              child: _buildHearthScene(
                                hasWood: hasWood,
                                hasPot: hasPot,
                                hasMilk: hasMilk,
                                isCompleted: showFlameAndBoiling,
                                isEmpty: _droppedItems.isEmpty,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // ── Brain Mascot + Speech Bubble ──────────────────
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
                            horizontal: 14, vertical: 6),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (_isTransitioning) return;
                                  if (_isCompleted ||
                                      _droppedItems.length == 3) {
                                    _playAudio(
                                        'audio/themes/avurudu_dawn_completed.mp3');
                                  } else if (_currentStep == 1) {
                                    _playAudio(
                                        'audio/themes/avurudu_dawn_prompt.mp3');
                                  } else if (_currentStep == 2) {
                                    _playAudio(
                                        'audio/themes/avurudu_dawn_pot_placed.mp3');
                                  } else if (_currentStep == 3) {
                                    _playAudio(
                                        'audio/themes/avurudu_dawn_wood_placed.mp3');
                                  }
                                },
                                child: Image(
                                    image: AppAssets.image(
                                        'assets/images/items_and_objects/fairy_guide.png'),
                                    height: 65,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Text(
                                        '🧚',
                                        style: TextStyle(fontSize: 42))),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _showError
                                        ? const Color(0xFFFFEBEE)
                                        : showFlameAndBoiling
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
                                          : showFlameAndBoiling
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
                                      color: _showError
                                          ? Colors.red[800]
                                          : showFlameAndBoiling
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

                // ── Bottom Panel (Draggables Tray) ────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.185,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 1.5),
                    ),
                    alignment: Alignment.center,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: _isCompleted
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
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: _gameItems.map((item) {
                                final String id = item['id'] as String;
                                final bool isPlaced =
                                    _droppedItems.contains(id);

                                if (isPlaced) {
                                  return const SizedBox(width: 90);
                                }

                                final bool isCorrect = (_currentStep == 1 && id == 'pot') ||
                                    (_currentStep == 2 && id == 'wood') ||
                                    (_currentStep == 3 && id == 'milk');
                                final bool isBlocked = _isNarrating && !isCorrect;

                                final Widget childWidget = Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Draggable<Map<String, dynamic>>(
                                    data: item,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: _buildTrayItem(item, withKey: false),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: _buildTrayItem(item, withKey: false),
                                    ),
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.grab,
                                      child: _buildTrayItem(item, withKey: true),
                                    ),
                                  ),
                                );

                                if (isBlocked) {
                                  return IgnorePointer(
                                    ignoring: true,
                                    child: Opacity(
                                      opacity: 0.35,
                                      child: childWidget,
                                    ),
                                  );
                                }
                                return childWidget;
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

  Widget _buildTrayItem(Map<String, dynamic> item, {required bool withKey}) {
    final String id = item['id'] as String;
    final bool isNextHint = id == _nextTrayItemId;

    Key? itemKey;
    if (id == 'pot') {
      itemKey = _potTrayItemKey;
    } else if (id == 'wood') {
      itemKey = _woodTrayItemKey;
    } else if (id == 'milk') {
      itemKey = _milkTrayItemKey;
    }

    return Container(
      key: withKey ? itemKey : null,
      width: 95,
      height: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.orange.shade200,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade900.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (isNextHint) const AvuruduNextTargetHint(),
          Opacity(
            opacity: isNextHint ? 1.0 : 0.5,
            child: SizedBox(
              width: 78,
              height: 78,
              child: Center(
                child: _buildTrayItemPainter(id, scale: 1.1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrayItemPainter(String id, {double scale = 1.0}) {
    switch (id) {
      case 'pot':
        return CustomPaint(
            painter: ClayPotTrayPainter(), size: Size(78 * scale, 78 * scale));
      case 'milk':
        return CustomPaint(
            painter: MilkJugTrayPainter(), size: Size(78 * scale, 78 * scale));
      case 'wood':
        return CustomPaint(
            painter: FirewoodTrayPainter(), size: Size(78 * scale, 78 * scale));
      case 'broom':
        return Center(
            child: Text('🧹', style: TextStyle(fontSize: 44 * scale)));
      case 'plate':
        return Center(
            child: Text('🍽️', style: TextStyle(fontSize: 44 * scale)));
      default:
        return const SizedBox();
    }
  }

  Widget _buildHearthScene({
    required bool hasWood,
    required bool hasPot,
    required bool hasMilk,
    required bool isCompleted,
    required bool isEmpty,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Drop-here indicator
            if (isEmpty)
              Center(
                child: Icon(Icons.arrow_downward_rounded,
                    size: 36, color: Colors.orange.shade400),
              ),

            // Clay hearth - always visible
            Positioned(
              bottom: h * 0.08,
              left: w * 0.5 - 90,
              child: CustomPaint(
                key: _hearthKey,
                painter:
                    ClayHearthPainter(hasWood: hasWood, isLit: isCompleted),
                size: const Size(180, 110),
              ),
            ),

            // Firewood - appears when wood is placed
            if (hasWood)
              Positioned(
                bottom: h * 0.08 + 18,
                left: w * 0.5 - 55,
                child: CustomPaint(
                  painter: FirewoodScenePainter(),
                  size: const Size(110, 38),
                ),
              ),

            // Animated flame - appears when completed
            if (isCompleted)
              Positioned(
                bottom: h * 0.08 + 52,
                left: w * 0.5 - 30,
                child: AnimatedBuilder(
                  animation: _flameAnim,
                  builder: (ctx, child) => Transform.scale(
                    scaleY: _flameAnim.value,
                    alignment: Alignment.bottomCenter,
                    child: CustomPaint(
                      painter: FlamePainter(),
                      size: const Size(60, 60),
                    ),
                  ),
                ),
              ),

            // Clay pot - appears when pot is placed
            if (hasPot)
              Positioned(
                bottom: h * 0.08 + 72,
                left: w * 0.5 - 47,
                child: CustomPaint(
                  painter: ClayPotScenePainter(
                    isBoiling: isCompleted,
                    hasMilk: hasMilk,
                  ),
                  size: const Size(94, 80),
                ),
              ),

            // Boiling milk overflow + rising bubbles
            if (isCompleted && hasPot) ...[
              Positioned(
                bottom: h * 0.08 + 145,
                left: w * 0.5 - 32,
                child: AnimatedBuilder(
                  animation: _bubbleAnim,
                  builder: (ctx, child) {
                    return CustomPaint(
                      painter: MilkFoamPainter(progress: _bubbleAnim.value),
                      size: const Size(64, 40),
                    );
                  },
                ),
              ),
              // Rising bubbles
              AnimatedBuilder(
                animation: _bubbleAnim,
                builder: (ctx, child) {
                  return Stack(
                    children: List.generate(5, (i) {
                      final double progress =
                          (_bubbleAnim.value + (i * 0.2)) % 1.0;
                      final double opacity = 1.0 - progress;
                      final double yBottom = h * 0.08 + 148 + (progress * 60);
                      final double xOffset = sin(progress * pi * 3) * 18.0;
                      return Positioned(
                        bottom: yBottom,
                        left: w * 0.5 + xOffset - 5,
                        child: Opacity(
                          opacity: opacity.clamp(0.0, 1.0),
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.blueGrey.shade100, width: 1),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],

            // Milk jug visual next to hearth
            if (hasMilk && !isCompleted)
              Positioned(
                bottom: h * 0.08 + 12,
                right: w * 0.18,
                child: CustomPaint(
                  painter: MilkJugScenePainter(),
                  size: const Size(44, 56),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CUSTOM PAINTERS
// ─────────────────────────────────────────────────────────────────────────────

/// Draws the clay hearth (ළිප) - traditional 3-stone stove
class ClayHearthPainter extends CustomPainter {
  final bool hasWood;
  final bool isLit;

  ClayHearthPainter({this.hasWood = false, this.isLit = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Ground shadow
    final shadowPaint = Paint()
      ..color = Colors.brown.shade900.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h - 4), width: w * 0.85, height: 18),
      shadowPaint,
    );

    // Left stone
    _drawStone(canvas, Offset(w * 0.10, h * 0.25), w * 0.22, h * 0.72);
    // Right stone
    _drawStone(canvas, Offset(w * 0.68, h * 0.25), w * 0.22, h * 0.72);

    // Center back arc (clay bridge at back of hearth)
    final bridgePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFA1887F),
          const Color(0xFF6D4C41),
        ],
      ).createShader(Rect.fromLTWH(w * 0.2, 0, w * 0.6, h * 0.5));
    final bridgePath = Path()
      ..moveTo(w * 0.20, h * 0.95)
      ..lineTo(w * 0.20, h * 0.35)
      ..quadraticBezierTo(w * 0.5, h * 0.0, w * 0.80, h * 0.35)
      ..lineTo(w * 0.80, h * 0.95)
      ..close();
    canvas.drawPath(bridgePath, bridgePaint);

    // Hearth opening / dark inside
    final insidePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        colors: isLit
            ? [const Color(0xFFFF8F00), const Color(0xFF3E2723)]
            : [const Color(0xFF4E342E), const Color(0xFF1A0A05)],
      ).createShader(Rect.fromLTWH(w * 0.28, h * 0.30, w * 0.44, h * 0.50));
    final insidePath = Path()
      ..moveTo(w * 0.28, h * 0.95)
      ..lineTo(w * 0.28, h * 0.42)
      ..quadraticBezierTo(w * 0.5, h * 0.24, w * 0.72, h * 0.42)
      ..lineTo(w * 0.72, h * 0.95)
      ..close();
    canvas.drawPath(insidePath, insidePaint);

    // Ash/ember glow at bottom of opening
    if (isLit) {
      final emberPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.orange.withValues(alpha: 0.8),
            Colors.red.withValues(alpha: 0.3),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.88), width: w * 0.4, height: 20));
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.90), width: w * 0.38, height: 16),
        emberPaint,
      );
    }
  }

  void _drawStone(Canvas canvas, Offset topLeft, double stoneW, double stoneH) {
    final rect = Rect.fromLTWH(topLeft.dx, topLeft.dy, stoneW, stoneH);
    final rRect = RRect.fromRectAndCorners(
      rect,
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
      bottomLeft: const Radius.circular(5),
      bottomRight: const Radius.circular(5),
    );

    // Stone gradient
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF9E9E9E),
          const Color(0xFF616161),
          const Color(0xFF424242),
        ],
      ).createShader(rect);
    canvas.drawRRect(rRect, paint);

    // Stone highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rRect, highlightPaint);

    // Texture crack lines on stone
    final crackPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(topLeft.dx + stoneW * 0.3, topLeft.dy + stoneH * 0.2),
      Offset(topLeft.dx + stoneW * 0.7, topLeft.dy + stoneH * 0.5),
      crackPaint,
    );
  }

  @override
  bool shouldRepaint(ClayHearthPainter old) =>
      old.isLit != isLit || old.hasWood != hasWood;
}

/// Draws firewood logs scene on the hearth
class FirewoodScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw 3 logs in an X pattern
    _drawLog(canvas, Offset(w * 0.05, h * 0.2), Offset(w * 0.70, h * 0.85), 12);
    _drawLog(
        canvas, Offset(w * 0.30, h * 0.15), Offset(w * 0.95, h * 0.80), 12);
    _drawLog(
        canvas, Offset(w * 0.10, h * 0.60), Offset(w * 0.90, h * 0.60), 10);
  }

  void _drawLog(Canvas canvas, Offset start, Offset end, double radius) {
    final logPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF8D6E63),
          const Color(0xFF5D4037),
          const Color(0xFF3E2723),
        ],
      ).createShader(Rect.fromPoints(start, end))
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, end, logPaint);

    // Wood grain highlight
    final grainPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 0.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(start.dx + 2, start.dy - 2),
      Offset(end.dx + 2, end.dy - 2),
      grainPaint,
    );

    // End circles (cut wood rings)
    final endPaint = Paint()..color = const Color(0xFF4E342E);
    canvas.drawCircle(end, radius, endPaint);
    final ringPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(end, radius * 0.6, ringPaint);
    canvas.drawCircle(end, radius * 0.3, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws a beautiful vector flame
class FlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer flame (orange/red)
    final outerFlame = Path()
      ..moveTo(w * 0.5, h * 1.0)
      ..cubicTo(w * 0.15, h * 0.8, w * 0.0, h * 0.5, w * 0.25, h * 0.2)
      ..cubicTo(w * 0.35, h * 0.4, w * 0.4, h * 0.3, w * 0.5, h * 0.0)
      ..cubicTo(w * 0.6, h * 0.3, w * 0.65, h * 0.4, w * 0.75, h * 0.2)
      ..cubicTo(w * 1.0, h * 0.5, w * 0.85, h * 0.8, w * 0.5, h * 1.0)
      ..close();
    final outerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFFE65100),
          const Color(0xFFFF8F00),
          const Color(0xFFFFCC02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(outerFlame, outerPaint);

    // Inner flame (bright yellow)
    final innerFlame = Path()
      ..moveTo(w * 0.5, h * 0.95)
      ..cubicTo(w * 0.28, h * 0.78, w * 0.22, h * 0.56, w * 0.38, h * 0.38)
      ..cubicTo(w * 0.43, h * 0.50, w * 0.47, h * 0.42, w * 0.5, h * 0.22)
      ..cubicTo(w * 0.53, h * 0.42, w * 0.57, h * 0.50, w * 0.62, h * 0.38)
      ..cubicTo(w * 0.78, h * 0.56, w * 0.72, h * 0.78, w * 0.5, h * 0.95)
      ..close();
    final innerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFFFFD600),
          const Color(0xFFFFFDE7),
        ],
      ).createShader(Rect.fromLTWH(w * 0.2, h * 0.2, w * 0.6, h * 0.8));
    canvas.drawPath(innerFlame, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws the clay pot scene (in the hearth)
class ClayPotScenePainter extends CustomPainter {
  final bool isBoiling;
  final bool hasMilk;

  ClayPotScenePainter({this.isBoiling = false, this.hasMilk = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Pot body - round bottom clay pot
    final bodyPath = Path()
      ..moveTo(w * 0.25, h * 0.25) // Left neck
      ..lineTo(w * 0.10, h * 0.45) // Widen at top body
      ..quadraticBezierTo(w * 0.05, h * 0.80, w * 0.50, h * 0.98) // Left curve
      ..quadraticBezierTo(w * 0.95, h * 0.80, w * 0.90, h * 0.45) // Right curve
      ..lineTo(w * 0.75, h * 0.25) // Right neck
      ..close();

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.2),
        radius: 0.8,
        colors: [
          const Color(0xFFBCAAA4), // Highlight (lighter clay)
          const Color(0xFF8D6E63), // Mid clay
          const Color(0xFF5D4037), // Shadow side
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(bodyPath, bodyPaint);

    // Pot rim / neck
    final rimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.10, w * 0.56, h * 0.18),
      const Radius.circular(8),
    );
    final rimPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF6D4C41),
          const Color(0xFF8D6E63),
          const Color(0xFF6D4C41),
        ],
      ).createShader(Rect.fromLTWH(w * 0.22, h * 0.10, w * 0.56, h * 0.18));
    canvas.drawRRect(rimRect, rimPaint);

    // Specular highlight on pot body (glossy shine)
    final shinePath = Path()
      ..moveTo(w * 0.20, h * 0.35)
      ..quadraticBezierTo(w * 0.22, h * 0.55, w * 0.30, h * 0.70)
      ..quadraticBezierTo(w * 0.18, h * 0.55, w * 0.20, h * 0.35);
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..style = PaintingStyle.fill;
    canvas.drawPath(shinePath, shinePaint);

    // Decorative stripe on pot
    final stripePaint = Paint()
      ..color = const Color(0xFF4E342E).withValues(alpha: 0.40)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.08, h * 0.44, w * 0.84, h * 0.22),
      0,
      pi,
      false,
      stripePaint,
    );

    // Milk content visible at rim if hasMilk
    if (hasMilk || isBoiling) {
      final milkPaint = Paint()..color = const Color(0xFFF5F5F5);
      final milkPath = Path()
        ..moveTo(w * 0.24, h * 0.18)
        ..lineTo(w * 0.76, h * 0.18)
        ..lineTo(w * 0.76, h * 0.22)
        ..quadraticBezierTo(w * 0.5, h * 0.30, w * 0.24, h * 0.22)
        ..close();
      canvas.drawPath(milkPath, milkPaint);
    }

    // Boiling overflow drips
    if (isBoiling) {
      final drip1Path = Path()
        ..moveTo(w * 0.30, h * 0.16)
        ..quadraticBezierTo(w * 0.25, h * 0.08, w * 0.28, h * 0.02);
      final drip2Path = Path()
        ..moveTo(w * 0.55, h * 0.14)
        ..quadraticBezierTo(w * 0.52, h * 0.05, w * 0.54, 0);
      final drip3Path = Path()
        ..moveTo(w * 0.70, h * 0.18)
        ..quadraticBezierTo(w * 0.72, h * 0.09, w * 0.75, h * 0.03);
      final dripPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.92)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(drip1Path, dripPaint);
      canvas.drawPath(drip2Path, dripPaint);
      canvas.drawPath(drip3Path, dripPaint);
    }
  }

  @override
  bool shouldRepaint(ClayPotScenePainter old) =>
      old.isBoiling != isBoiling || old.hasMilk != hasMilk;
}

/// Draws milk foam overflowing the pot rim
class MilkFoamPainter extends CustomPainter {
  final double progress;

  MilkFoamPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.95);

    // Foam blobs - 5 overlapping circles
    final offsets = [
      Offset(w * 0.10, h * 0.5),
      Offset(w * 0.27, h * 0.3),
      Offset(w * 0.50, h * 0.2),
      Offset(w * 0.73, h * 0.3),
      Offset(w * 0.90, h * 0.5),
    ];
    for (final o in offsets) {
      canvas.drawCircle(o, h * 0.38, paint);
    }

    // Overflow drip streams on sides
    final dripPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final dripHeight = h * 0.6 * progress;
    canvas.drawLine(Offset(w * 0.08, h * 0.5),
        Offset(w * 0.05, h * 0.5 + dripHeight), dripPaint);
    canvas.drawLine(Offset(w * 0.92, h * 0.5),
        Offset(w * 0.95, h * 0.5 + dripHeight), dripPaint);
  }

  @override
  bool shouldRepaint(MilkFoamPainter old) => old.progress != progress;
}

// ─── Tray item painters (small icons in the item tray) ────────────────────────

class ClayPotTrayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyPath = Path()
      ..moveTo(w * 0.30, h * 0.28)
      ..lineTo(w * 0.12, h * 0.48)
      ..quadraticBezierTo(w * 0.08, h * 0.82, w * 0.50, h * 0.96)
      ..quadraticBezierTo(w * 0.92, h * 0.82, w * 0.88, h * 0.48)
      ..lineTo(w * 0.70, h * 0.28)
      ..close();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.2),
          colors: [
            const Color(0xFFBCAAA4),
            const Color(0xFF8D6E63),
            const Color(0xFF5D4037),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.12, w * 0.48, h * 0.18),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF6D4C41),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MilkJugTrayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.18, w * 0.55, h * 0.72),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFE3F2FD),
            const Color(0xFF90CAF9)
          ],
        ).createShader(Rect.fromLTWH(w * 0.20, h * 0.18, w * 0.55, h * 0.72)),
    );
    // Handle
    canvas.drawArc(
      Rect.fromLTWH(w * 0.62, h * 0.30, w * 0.22, h * 0.35),
      -pi / 3,
      pi * 0.9,
      false,
      Paint()
        ..color = const Color(0xFF90CAF9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    // Spout
    final spoutPath = Path()
      ..moveTo(w * 0.20, h * 0.20)
      ..lineTo(w * 0.05, h * 0.10)
      ..lineTo(w * 0.20, h * 0.32);
    canvas.drawPath(
      spoutPath,
      Paint()
        ..color = const Color(0xFFBBDEFB)
        ..style = PaintingStyle.fill,
    );
    // Lid
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.10, w * 0.51, h * 0.12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF64B5F6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MilkJugScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.20, w * 0.58, h * 0.72),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFE3F2FD),
            const Color(0xFF90CAF9)
          ],
        ).createShader(Rect.fromLTWH(w * 0.18, h * 0.20, w * 0.58, h * 0.72)),
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.64, h * 0.30, w * 0.28, h * 0.38),
      -pi / 3,
      pi * 0.9,
      false,
      Paint()
        ..color = const Color(0xFF90CAF9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    final spoutPath = Path()
      ..moveTo(w * 0.18, h * 0.22)
      ..lineTo(w * 0.02, h * 0.12)
      ..lineTo(w * 0.18, h * 0.34);
    canvas.drawPath(
        spoutPath,
        Paint()
          ..color = const Color(0xFFBBDEFB)
          ..style = PaintingStyle.fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.10, w * 0.54, h * 0.14),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF64B5F6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FirewoodTrayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final logPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;

    // Log 1
    logPaint.shader = LinearGradient(
      colors: [const Color(0xFF8D6E63), const Color(0xFF4E342E)],
    ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawLine(
        Offset(w * 0.08, h * 0.75), Offset(w * 0.85, h * 0.32), logPaint);

    // Log 2
    logPaint.shader = LinearGradient(
      colors: [const Color(0xFF795548), const Color(0xFF3E2723)],
    ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawLine(
        Offset(w * 0.15, h * 0.28), Offset(w * 0.92, h * 0.72), logPaint);

    // End cap circles
    canvas.drawCircle(Offset(w * 0.85, h * 0.32), 7,
        Paint()..color = const Color(0xFF4E342E));
    canvas.drawCircle(Offset(w * 0.92, h * 0.72), 7,
        Paint()..color = const Color(0xFF3E2723));

    // Grain rings
    final ringPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(w * 0.85, h * 0.32), 4, ringPaint);
    canvas.drawCircle(Offset(w * 0.92, h * 0.72), 4, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MatchboxTrayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    
    // Outer box
    final outerRect = RRect.fromRectAndRadius(Rect.fromLTWH(w*0.1, h*0.25, w*0.8, h*0.5), const Radius.circular(4));
    canvas.drawRRect(outerRect, Paint()..color = const Color(0xFFD32F2F)); // Red
    
    // Inner box sticking out slightly to the right
    final innerRect = Rect.fromLTWH(w*0.7, h*0.27, w*0.2, h*0.46);
    canvas.drawRect(innerRect, Paint()..color = const Color(0xFFFFCC80)); // Wood
    
    // label area
    final labelRect = Rect.fromLTWH(w*0.2, h*0.35, w*0.5, h*0.3);
    canvas.drawRect(labelRect, Paint()..color = const Color(0xFFFFF9C4)); // Yellow label
    
    // strike side (dark brown dots)
    final strikePaint = Paint()..color = const Color(0xFF5D4037)..strokeWidth=2;
    canvas.drawLine(Offset(w*0.1, h*0.3), Offset(w*0.1, h*0.7), strikePaint);
    
    // A couple yellow matchsticks sitting on top
    final stickPaint = Paint()..color = const Color(0xFFFFCC80)..strokeWidth=3..strokeCap=StrokeCap.round;
    final headPaint = Paint()..color = const Color(0xFFC62828)..strokeWidth=5..strokeCap=StrokeCap.round;
    
    // Matchstick 1
    canvas.drawLine(Offset(w*0.15, h*0.15), Offset(w*0.6, h*0.2), stickPaint);
    canvas.drawPoints(PointMode.points, [Offset(w*0.15, h*0.15)], headPaint);
    
    // Matchstick 2
    canvas.drawLine(Offset(w*0.4, h*0.1), Offset(w*0.7, h*0.15), stickPaint);
    canvas.drawPoints(PointMode.points, [Offset(w*0.7, h*0.15)], headPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
