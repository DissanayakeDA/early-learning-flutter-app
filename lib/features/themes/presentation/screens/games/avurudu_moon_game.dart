import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:ui' show lerpDouble;
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/assets/app_assets.dart';

class AvuruduMoonGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule? module;

  const AvuruduMoonGame({super.key, required this.activity, this.module});

  @override
  State<AvuruduMoonGame> createState() => _AvuruduMoonGameState();
}

class _AvuruduMoonGameState extends State<AvuruduMoonGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isNarrating = false;
  int _narrationToken = 0;
  int _stage = 1; // 1: Search, 2: Completion / Explanation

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
      final actualPath = resolvedPath == 'audio/themes/avurudu_moon_wrong.mp3'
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

  final List<Map<String, dynamic>> _allItems = [
    {'emoji': '🌙', 'name': 'හඳ', 'label': 'හඳ', 'isSky': true},
    {'emoji': '🚗', 'name': 'කාර් එක', 'label': 'කාර්', 'isSky': false},
    {'emoji': '⭐', 'name': 'තරු', 'label': 'තරු', 'isSky': true},
    {'emoji': '🌳', 'name': 'ගහ', 'label': 'ගහ', 'isSky': false},
    {'emoji': '☁️', 'name': 'වලාකුළු', 'label': 'වලාකුළු', 'isSky': true},
    {'emoji': '🐟', 'name': 'මාළුවා', 'label': 'මාළු', 'isSky': false},
  ];

  final Set<String> _foundSkyItems = {};
  bool _showError = false;
  bool _showInfoPanel = false;
  String _lastErrorItem = '';

  // Target GlobalKeys for flight animation targets
  final GlobalKey _starsKey = GlobalKey();
  final GlobalKey _moonKey = GlobalKey();
  final GlobalKey _cloudsKey = GlobalKey();
  final GlobalKey _starsCardKey = GlobalKey();

  late final Map<String, GlobalKey> _targetKeys = {
    'තරු': _starsKey,
    'හඳ': _moonKey,
    'වලාකුළු': _cloudsKey,
  };

  late AnimationController _flightController;
  late Animation<double> _flightAnim;
  _FlyingItem? _activeFlight;
  String? _activeWrongItem;

  int get _totalSkyItems => _allItems.where((item) => item['isSky']).length;
  bool get _isCompleted => _stage == 2;

  // The single sky item the child must find next, in fixed order.
  String get _currentSkyTarget {
    if (!_foundSkyItems.contains('තරු')) return 'තරු';
    if (!_foundSkyItems.contains('හඳ')) return 'හඳ';
    return 'වලාකුළු';
  }

  late AnimationController _starController;
  late AnimationController _moonGlowController;
  late AnimationController _infoPanelController;
  late AnimationController _brainBounceController;
  late AnimationController _successController;

  late Animation<double> _moonGlowAnim;
  late Animation<double> _infoPanelAnimation;
  late Animation<double> _brainBounceAnim;
  late Animation<double> _successAnim;

  final List<_StarParticle> _stars = [];
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      final RenderBox? box = _starsCardKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final position = box.localToGlobal(Offset.zero);
        final size = box.size;
        final center = position + Offset(size.width / 2, size.height / 2);
        
        final mediaQuery = MediaQuery.of(context);
        final screenSize = mediaQuery.size;
        
        final px = (center.dx / screenSize.width) * 2 - 1;
        final py = (center.dy / screenSize.height) * 2 - 1;
        final align = Alignment(px, py);
        
        showAvuruduTeacherGuide(
          context,
          start: align,
          end: align,
          targets: [align],
        );
      } else {
        const fallbackAlign = Alignment(0.55, 0.65);
        showAvuruduTeacherGuide(
          context,
          start: fallbackAlign,
          end: fallbackAlign,
          targets: const [fallbackAlign],
        );
      }
    });
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAudio('audio/themes/avurudu_moon_prompt.mp3');
    });

    _flightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _flightAnim = CurvedAnimation(
      parent: _flightController,
      curve: Curves.easeInOutCubic,
    );
    _flightController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_activeFlight != null) {
          final item = _activeFlight!.item;
          setState(() {
            _foundSkyItems.add(item['name']);
            _activeFlight = null;
          });
          _handlePostFlight(item);
        }
      }
    });

    // Generate random stars
    for (int i = 0; i < 30; i++) {
      _stars.add(_StarParticle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble() * 0.7,
        size: 2.0 + _rng.nextDouble() * 4,
        opacity: 0.4 + _rng.nextDouble() * 0.6,
        phase: _rng.nextDouble() * pi * 2,
      ));
    }

    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _moonGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _moonGlowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _moonGlowController, curve: Curves.easeInOut),
    );

    _infoPanelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _infoPanelAnimation = CurvedAnimation(
      parent: _infoPanelController,
      curve: Curves.easeOutCubic,
    );

    _brainBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _brainBounceAnim = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _brainBounceController, curve: Curves.easeInOut),
    );

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim =
        CurvedAnimation(parent: _successController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _starController.dispose();
    _moonGlowController.dispose();
    _infoPanelController.dispose();
    _brainBounceController.dispose();
    _successController.dispose();
    _flightController.dispose();
    _audioPlayer.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _handleItemTap(Map<String, dynamic> item, BuildContext itemContext) {
    if (_stage == 2 || _foundSkyItems.length == _totalSkyItems || _activeFlight != null) return;

    final currentTarget = _currentSkyTarget;

    if (item['name'] == currentTarget) {
      final RenderBox? itemBox = itemContext.findRenderObject() as RenderBox?;
      final itemPos = itemBox?.localToGlobal(Offset.zero);
      final itemSize = itemBox?.size;

      Offset startOffset = Offset.zero;
      if (itemPos != null && itemSize != null) {
        startOffset = itemPos + Offset(itemSize.width / 2, itemSize.height / 2);
      }

      final targetKey = _targetKeys[item['name']];
      final RenderBox? targetBox = targetKey?.currentContext?.findRenderObject() as RenderBox?;
      final targetPos = targetBox?.localToGlobal(Offset.zero);
      final targetSize = targetBox?.size;

      Offset endOffset = Offset.zero;
      if (targetPos != null && targetSize != null) {
        endOffset = targetPos + Offset(targetSize.width / 2, targetSize.height / 2);
      } else {
        if (item['name'] == 'තරු') {
          endOffset = Offset(MediaQuery.of(context).size.width * 0.64, MediaQuery.of(context).size.height * 0.25);
        } else if (item['name'] == 'හඳ') {
          endOffset = Offset(MediaQuery.of(context).size.width * 0.65, MediaQuery.of(context).size.height * 0.22);
        } else {
          endOffset = Offset(MediaQuery.of(context).size.width * 0.35, MediaQuery.of(context).size.height * 0.40);
        }
      }

      setState(() {
        _activeFlight = _FlyingItem(
          item: item,
          startOffset: startOffset,
          endOffset: endOffset,
        );
        _showError = false;
      });

      _flightController.forward(from: 0.0);
    } else {
      setState(() {
        _activeWrongItem = item['name'];
        _showError = true;
        _lastErrorItem = item['label'];
      });
      _playAudio('audio/themes/avurudu_moon_wrong.mp3');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _showError = false;
            if (_activeWrongItem == item['name']) {
              _activeWrongItem = null;
            }
          });
        }
      });
    }
  }

  void _handlePostFlight(Map<String, dynamic> item) {
    if (_foundSkyItems.length == _totalSkyItems) {
      _playAudio('audio/themes/avurudu_moon_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 15).then((_) {
        if (mounted) {
          setState(() {
            _stage = 2;
            widget.activity.isCompleted = true;
            _showInfoPanel = false;
          });
          _successController.forward(from: 0.0);

          Future.delayed(const Duration(milliseconds: 2500), () {
            if (mounted) {
              _goToCompletion();
            }
          });
        }
      });
    } else {
      if (item['name'] == 'තරු') {
        _playAudio('audio/themes/avurudu_moon_choose_moon.mp3');
      } else if (item['name'] == 'හඳ') {
        _playAudio('audio/themes/avurudu_moon_choose_clouds.mp3');
      }
    }
  }

  void _toggleInfoPanel() {
    setState(() => _showInfoPanel = !_showInfoPanel);
    if (_showInfoPanel) {
      _infoPanelController.forward();
    } else {
      _infoPanelController.reverse();
    }
  }

  void _goToCompletion() {
    if (widget.module != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AvuruduCompletionScreen(
            completedActivity: widget.activity,
            module: widget.module!,
            builtSkyItems: Set<String>.from(_foundSkyItems),
          ),
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  String _localizedLabel(String label) {
    switch (label) {
      case 'හඳ':
        return ThemeLocalizer.translate('moon_label_moon', label);
      case 'කාර්':
        return ThemeLocalizer.translate('moon_label_car', label);
      case 'තරු':
        return ThemeLocalizer.translate('moon_label_stars', label);
      case 'ගහ':
        return ThemeLocalizer.translate('moon_label_tree', label);
      case 'වලාකුළු':
        return ThemeLocalizer.translate('moon_label_clouds', label);
      case 'මාළු':
        return ThemeLocalizer.translate('moon_label_fish', label);
    }
    return label;
  }

  String get _speechText {
    if (_foundSkyItems.length == _totalSkyItems) {
      return ThemeLocalizer.translate('moon_speech_all_done',
          '🌟 ජය! අහසේ ඔක්කොම දේවල් හොයා ගත්තා! ඊළඟට යමු!');
    }
    if (_showError) {
      if (_lastErrorItem == 'හඳ' ||
          _lastErrorItem == 'තරු' ||
          _lastErrorItem == 'වලාකුළු') {
        if (!_foundSkyItems.contains('තරු')) {
          return ThemeLocalizer.translate(
              'moon_err_find_stars', '😅 මුලින්ම තාරකාව (තරුව) හොයමු!');
        } else if (!_foundSkyItems.contains('හඳ')) {
          return ThemeLocalizer.translate(
              'moon_err_find_moon', '😅 ඊළඟට හඳ හොයමු!');
        } else {
          return ThemeLocalizer.translate(
              'moon_err_find_clouds', '😅 ඊළඟට වලාකුළ හොයමු!');
        }
      }
      return ThemeLocalizer.translate(
              'moon_err_not_sky', '😅 "{item}" අහසේ නෑ! ආයෙත් බලමු!')
          .replaceFirst('{item}', _localizedLabel(_lastErrorItem));
    }
    final found = _foundSkyItems.length;
    if (found == 0) {
      return ThemeLocalizer.translate('moon_speech_find_stars',
          '⭐ හෙයි! අහසේ තියෙන දේවල් හොයමු!\nමුලින්ම තාරකාව (තරුව) තෝරන්නකෝ!');
    }
    if (found == 1) {
      return ThemeLocalizer.translate(
          'moon_speech_find_moon', '🌙 නියමයි! දැන් අහසේ තියෙන හඳ තෝරන්නකෝ!');
    }
    if (found == 2) {
      return ThemeLocalizer.translate('moon_speech_find_clouds',
          '☁️ ඉතා හොඳයි! අවසාන වශයෙන් අහසේ තියෙන වලාකුළ තෝරන්නකෝ!');
    }
    return ThemeLocalizer.translate('moon_speech_good', '🎉 හොඳ කළා!');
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
            onPressed: () => _playAudio('audio/themes/avurudu_moon_prompt.mp3'),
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
                showSun: false,
                showMoon: false,
                showStars: false,
                showClouds: false,
                skyTopColor: Color(0xFF060B27),
                skyMidColor: Color(0xFF0D1B5C),
                skyBotColor: Color(0xFF1A237E),
                backHillTopColor: Color(0xFF1B5E20),
                foreHillTopColor: Color(0xFF2E7D32),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Animated Sky Scene / Moon Phase selection ───────────────
                Expanded(
                  flex: 4,
                  child: AnimatedBuilder(
                    animation: Listenable.merge(
                        [_starController, _moonGlowController]),
                    builder: (context, _) {
                      return Stack(
                        children: [
                          // Background twinkling stars (always visible)
                          ..._stars.map((star) {
                            final twinkle = (sin(
                                        _starController.value * pi * 2 +
                                            star.phase) +
                                    1) /
                                2;
                            return Positioned(
                              left: star.x * size.width,
                              top: star.y * (size.height * 0.4),
                              child: Opacity(
                                opacity: star.opacity * (0.5 + twinkle * 0.5),
                                child: Container(
                                  width: star.size,
                                  height: star.size,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.white.withValues(alpha: 0.5),
                                        blurRadius: star.size,
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          // Discovered stars (big sparkle stars in sky) - if found in Stage 1
                          if (_foundSkyItems.contains('තරු')) ...[
                            Positioned(
                                key: _starsKey,
                                top: 60, left: 30, child: _buildSparkle(30)),
                            Positioned(
                                top: 30, left: 120, child: _buildSparkle(20)),
                            Positioned(
                                top: 80, left: 200, child: _buildSparkle(25)),
                            Positioned(
                                top: 25, right: 60, child: _buildSparkle(22)),
                          ],

                          // Clouds (appear when found in Stage 1)
                          if (_foundSkyItems.contains('වලාකුළු')) ...[
                            Positioned(
                              key: _cloudsKey,
                              top: 110,
                              left: 10,
                              child: AnimatedOpacity(
                                opacity: 1.0,
                                duration: Duration(milliseconds: 600),
                                child:
                                    Text('☁️', style: TextStyle(fontSize: 65)),
                              ),
                            ),
                            const Positioned(
                              top: 55,
                              left: 140,
                              child: Text('☁️', style: TextStyle(fontSize: 40)),
                            ),
                          ],

                          ...[
                            // Stage 1 widgets
                            // Moon (center-right, large, glowing)
                            Positioned(
                              key: _moonKey,
                              top: 20,
                              right: 30,
                              child: GestureDetector(
                                onTap: _toggleInfoPanel,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Outer glow ring
                                    Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.amber.withValues(
                                                alpha: 0.08 +
                                                    _moonGlowAnim.value * 0.2),
                                            blurRadius:
                                                40 + _moonGlowAnim.value * 20,
                                            spreadRadius:
                                                15 + _moonGlowAnim.value * 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Moon emoji
                                    Text(
                                      _foundSkyItems.contains('හඳ')
                                          ? '🌙'
                                          : '🌑',
                                      style: const TextStyle(fontSize: 90),
                                    ),
                                    // Tap hint badge
                                    if (!_showInfoPanel)
                                      Positioned(
                                        bottom: -18,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.amber
                                                .withValues(alpha: 0.9),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.amber
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 6,
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            ThemeLocalizer.translate(
                                                'moon_tap', 'තට්ටු කරන්න'),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1A237E),
                                            ),
                                          ),
                                        ),
                                      ),
                                    // Sparkle decoration
                                    Positioned(
                                      top: -15,
                                      right: -8,
                                      child: Opacity(
                                        opacity:
                                            0.7 + _moonGlowAnim.value * 0.3,
                                        child: const Text('✨',
                                            style: TextStyle(fontSize: 18)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Progress chips (top-left) showing found items
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Text('🌙 ',
                                            style: TextStyle(fontSize: 13)),
                                        Text(
                                          '${_foundSkyItems.length} / $_totalSkyItems',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Moon info panel (slides up)
                            AnimatedBuilder(
                              animation: _infoPanelAnimation,
                              builder: (context, child) {
                                return Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 1),
                                      end: Offset.zero,
                                    ).animate(_infoPanelAnimation),
                                    child: FadeTransition(
                                      opacity: _infoPanelAnimation,
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                              child: GestureDetector(
                                onTap: _toggleInfoPanel,
                                child: Container(
                                  margin:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF1A237E)
                                            .withValues(alpha: 0.97),
                                        const Color(0xFF283593)
                                            .withValues(alpha: 0.97),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color:
                                          Colors.amber.withValues(alpha: 0.6),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 20,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.amber
                                              .withValues(alpha: 0.15),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.amber
                                                  .withValues(alpha: 0.5),
                                              width: 1.5),
                                        ),
                                        child: const Text('🌙',
                                            style: TextStyle(fontSize: 30)),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              ThemeLocalizer.translate(
                                                  'moon_info_title',
                                                  'නව සඳ බැලීම 🌙'),
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.amber,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              ThemeLocalizer.translate(
                                                  'moon_info_desc',
                                                  'නව වසරේ ශුභ ආරම්භය සිහිකිරීම සඳහා සඳ නැරඹීම සිදු කරනවා. අලුත් අවුරුදු උදාවේදී සඳ නැරඹීම ශ්‍රී ලාංකේය ජනප්‍රිය සිරිතකි.'),
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.white,
                                                height: 1.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.close_rounded,
                                          color: Colors.white54, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),

                // ── Brain Mascot + Speech Bubble ─────────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  AnimatedBuilder(
                    animation: _brainBounceAnim,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _brainBounceAnim.value),
                        child: child,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: GestureDetector(
                        onTap: () {
                          if (_stage == 2) {
                            _playAudio(
                                'audio/themes/avurudu_moon_completed.mp3');
                          } else {
                            if (!_foundSkyItems.contains('තරු')) {
                              _playAudio(
                                  'audio/themes/avurudu_moon_next_star.mp3');
                            } else if (!_foundSkyItems.contains('හඳ')) {
                              _playAudio(
                                  'audio/themes/avurudu_moon_next_moon.mp3');
                            } else {
                              _playAudio(
                                  'audio/themes/avurudu_moon_next_cloud.mp3');
                            }
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                              width: 1.5,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Brain mascot
                              // Brain mascot
                              Image(
                                image: AppAssets.image(
                                    'assets/images/items_and_objects/fairy_guide.png'),
                                height: 72,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text('🧚',
                                    style: TextStyle(fontSize: 45)),
                              ),
                              const SizedBox(width: 10),
                              // Speech bubble pointing left
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 11),
                                  decoration: BoxDecoration(
                                    color: _showError
                                        ? const Color(0xFFFFEBEE)
                                        : _isCompleted
                                            ? const Color(0xFFE8F5E9)
                                            : Colors.white,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(4),
                                      topRight: Radius.circular(18),
                                      bottomRight: Radius.circular(18),
                                      bottomLeft: Radius.circular(18),
                                    ),
                                    border: Border.all(
                                      color: _showError
                                          ? Colors.red.shade200
                                          : _isCompleted
                                              ? Colors.green.shade300
                                              : Colors.amber.shade200,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.12),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    _speechText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: _showError
                                          ? Colors.red[800]
                                          : _isCompleted
                                              ? Colors.green[800]
                                              : const Color(0xFF1A237E),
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

                // ── Items Selection Panel ─────────────────────────────────
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        // Panel title
// Panel title removed
                        // Items Grid
                        Expanded(
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _allItems.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.9,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemBuilder: (context, index) {
                              final item = _allItems[index];
                              final isFound =
                                  _foundSkyItems.contains(item['name']);
                              final isCurrentTarget =
                                  !isFound && item['name'] == _currentSkyTarget;

                              return Builder(
                                builder: (innerContext) {
                                  final bool isBlocked = _isNarrating && !isCurrentTarget && !isFound;
                                  return IgnorePointer(
                                    ignoring: isBlocked,
                                    child: Opacity(
                                      opacity: isBlocked ? 0.35 : 1.0,
                                      child: GestureDetector(
                                        onTap: () => _handleItemTap(item, innerContext),
                                        child: AnimatedContainer(
                                      key: item['name'] == 'තරු' ? _starsCardKey : null,
                                      duration: const Duration(milliseconds: 350),
                                      curve: Curves.easeOut,
                                      decoration: BoxDecoration(
                                        color: isFound
                                            ? Colors.white.withValues(alpha: 0.15)
                                            : ((item['name'] == _activeWrongItem)
                                                ? const Color(0xFFFFEBEE)
                                                : Colors.white),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: isFound
                                              ? Colors.greenAccent
                                                  .withValues(alpha: 0.6)
                                              : ((item['name'] == _activeWrongItem)
                                                  ? Colors.red
                                                  : Colors.amber.shade200),
                                          width: 2.5,
                                        ),
                                    boxShadow: isFound
                                        ? []
                                        : [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.15),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (isCurrentTarget)
                                        const AvuruduNextTargetHint(size: 74),
                                      Opacity(
                                        opacity: isFound
                                            ? 1.0
                                            : (isCurrentTarget ? 1.0 : 0.5),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            AnimatedScale(
                                              scale: isFound ? 0.65 : 1.0,
                                              duration: const Duration(
                                                  milliseconds: 350),
                                              curve: Curves.easeOut,
                                              child: Opacity(
                                                opacity: isFound ? 0.35 : 1.0,
                                                child: Text(
                                                  item['emoji'],
                                                  style: const TextStyle(
                                                      fontSize: 50),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              _localizedLabel(item['label']),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: isFound
                                                    ? Colors.white54
                                                    : Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Checkmark overlay for found items
                                      if (isFound)
                                        const Positioned(
                                          top: 6,
                                          right: 6,
                                          child: Icon(
                                            Icons.check_circle_rounded,
                                            color: Colors.greenAccent,
                                            size: 22,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                                },
                              );
                            },
                          ),
                        ),

                        // Next button on completion
                        if (_isCompleted) ...[
                          const SizedBox(height: 8),
                          ScaleTransition(
                            scale: _successAnim,
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _goToCompletion,
                                icon: const Icon(Icons.star_rounded, size: 22),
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
                                  foregroundColor: const Color(0xFF1A237E),
                                  elevation: 8,
                                  shadowColor:
                                      Colors.amber.withValues(alpha: 0.5),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Flying animation overlay item
          if (_activeFlight != null)
            AnimatedBuilder(
              animation: _flightAnim,
              builder: (context, child) {
                final double t = _flightAnim.value;
                final double currentX = lerpDouble(_activeFlight!.startOffset.dx, _activeFlight!.endOffset.dx, t)!;
                final double curveOffset = -80.0 * sin(t * pi);
                final double currentY = lerpDouble(_activeFlight!.startOffset.dy, _activeFlight!.endOffset.dy, t)! + curveOffset;
                
                final double scale = 1.0 + (1.2 - 1.0) * sin(t * pi);
                final double opacity = t < 0.1 ? (t / 0.1) : (t > 0.9 ? (1.0 - t) / 0.1 : 1.0);

                return Positioned(
                  left: currentX - 35,
                  top: currentY - 35,
                  child: Opacity(
                    opacity: opacity.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.amber.shade200,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _activeFlight!.item['emoji'],
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

          Positioned.fill(
            child: IgnorePointer(ignoring: true, child: AvuruduNarrationLock(locked: _isNarrating)),
          ),
        ],
      ),
    );
  }

  Widget _buildSparkle(double size) {
    return AnimatedBuilder(
      animation: _starController,
      builder: (_, __) {
        final scale = 0.8 + sin(_starController.value * pi * 2) * 0.2;
        return Transform.scale(
          scale: scale,
          child: Text('⭐', style: TextStyle(fontSize: size)),
        );
      },
    );
  }
}

class _StarParticle {
  final double x, y, size, opacity, phase;
  const _StarParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.phase,
  });
}


class _FlyingItem {
  final Map<String, dynamic> item;
  final Offset startOffset;
  final Offset endOffset;

  _FlyingItem({
    required this.item,
    required this.startOffset,
    required this.endOffset,
  });
}
