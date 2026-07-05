import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math';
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

class AvuruduKohaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduKohaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<AvuruduKohaGame> createState() => _AvuruduKohaGameState();
}

class _AvuruduKohaGameState extends State<AvuruduKohaGame>
    with TickerProviderStateMixin {
  bool _foundKoha = false;
  final Set<int> _foundFlowers = {};
  bool _isPlayingKohaAnim = false;
  // Becomes true once the one-time teacher guide overlay dismisses; from
  // then on a small persistent ring highlights only the next unfound target.
  bool _showNextHint = false;
  String? _activeVoiceHintTarget;

  // The single target the child must find next; the other two are locked
  // (not tappable) until this one is found, so only the blinking hint ring
  // is ever interactive.
  String get _currentRequiredTarget {
    if (!_foundKoha) return 'koha';
    if (!_foundFlowers.contains(1)) return 'flower1';
    if (!_foundFlowers.contains(2)) return 'flower2';
    return '';
  }

  String get _visibleHintTarget =>
      _activeVoiceHintTarget ?? _currentRequiredTarget;

  bool get _hintKoha => _showNextHint && _visibleHintTarget == 'koha';
  bool get _hintFlower1 => _showNextHint && _visibleHintTarget == 'flower1';
  bool get _hintFlower2 => _showNextHint && _visibleHintTarget == 'flower2';
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isTransitioning = false;

  // True while the intro prompt narration is still playing; interactions
  // are locked (via AvuruduNarrationLock) until it finishes.
  bool _isNarrating = true;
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

  Future<void> _playIntroPrompt(String path) async {
    await _playAudio(path);
    if (!ThemeSounds.isEnglish) {
      await _waitForAudioOrTimeout(fallbackSeconds: 10);
    }
    if (mounted) setState(() => _showNextHint = true);
  }

  Future<void> _playTargetVoice(String path, String target) async {
    if (mounted) setState(() => _activeVoiceHintTarget = target);
    await _playAudio(path);
    if (!ThemeSounds.isEnglish) {
      await _waitForAudioOrTimeout(fallbackSeconds: 10);
    }
    if (mounted && _activeVoiceHintTarget == target) {
      setState(() => _activeVoiceHintTarget = null);
    }
  }

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _kohaBounceCtrl;
  late AnimationController _environmentCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _kohaBounceAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    _playIntroPrompt('audio/themes/avurudu_koha_prompt.mp3');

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

    _kohaBounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _kohaBounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.9), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 1),
    ]).animate(
        CurvedAnimation(parent: _kohaBounceCtrl, curve: Curves.easeInOut));

    _environmentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _kohaBounceCtrl.dispose();
    _environmentCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _tapKoha() {
    if (!_foundKoha && _currentRequiredTarget != 'koha') return;
    if (_foundKoha && _isPlayingKohaAnim) return;
    setState(() {
      _foundKoha = true;
      _isPlayingKohaAnim = true;
    });
    if (_foundFlowers.length < 2) {
      _playTargetVoice('audio/themes/avurudu_koha_found.mp3', 'koha');
    }
    _kohaBounceCtrl.forward(from: 0).then((_) {
      if (mounted) {
        setState(() {
          _isPlayingKohaAnim = false;
        });
      }
    });
    _checkCompletion();
  }

  void _tapFlower(int id) {
    if (_foundFlowers.contains(id)) return;
    if (_currentRequiredTarget != 'flower$id') return;
    setState(() {
      _foundFlowers.add(id);
    });
    if (_foundFlowers.length == 1) {
      _playTargetVoice('audio/themes/avurudu_koha_one_left.mp3', 'flower$id');
    } else if (_foundFlowers.length == 2 && !_foundKoha) {
      _playTargetVoice(
          'audio/themes/avurudu_koha_flowers_found.mp3', 'flower$id');
    }
    _checkCompletion();
  }

  void _checkCompletion() {
    if (_foundKoha && _foundFlowers.length == 2 && !_isTransitioning) {
      setState(() {
        _isTransitioning = true;
      });
      widget.activity.isCompleted = true;
      _successCtrl.forward();
      _completeAndNavigate();
    }
  }

  Future<void> _completeAndNavigate() async {
    const path = 'audio/themes/avurudu_koha_completed.mp3';
    // English uses TTS — wait for the spoken line to finish (capped) so it
    // isn't cut off by navigation. Other languages keep the short delay tuned
    // for the recorded clip.
    if (ThemeSounds.isEnglish) {
      await _playAudio(path)
          .timeout(const Duration(seconds: 12), onTimeout: () {});
    } else {
      _playAudio(path);
      await Future.delayed(const Duration(milliseconds: 1000));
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

  String get _speechText {
    if (_foundKoha && _foundFlowers.length == 2) {
      return ThemeLocalizer.translate('koha_speech_all_done',
          '🎉 විශිෂ්ටයි! ඔයා සැඟවුණු කොහා කුරුල්ලාවයි, ලස්සන එරබදු මල් 2මයි හොයාගත්තා! දැන් ඊළඟ චාරිත්‍රයට යමු!');
    }
    if (_foundKoha && _foundFlowers.isNotEmpty) {
      return ThemeLocalizer.translate(
          'koha_speech_koha_one_flower', '🌸 හරි ෂෝක් බබෝ.. තව එක මලයි!');
    }
    if (_foundKoha) {
      return ThemeLocalizer.translate('koha_speech_koha_found',
          '🎶 "කෝ...හූ...!" 🐦 කොහා කුරුල්ලා සින්දු කියනවා ඇහුණා නේද! දැන් එරබදු මල් 2ත් හොයන්නකෝ!');
    }
    if (_foundFlowers.length == 2) {
      return ThemeLocalizer.translate('koha_speech_flowers_done',
          '🌺 නියමයි! මල් 2ම හම්බුණා! දැන් ගස් අතු අතර සැඟවිලා ඉන්න කොහා කුරුල්ලාවත් හොයමු!');
    }
    if (_foundFlowers.isNotEmpty) {
      return ThemeLocalizer.translate('koha_speech_one_flower',
          '✨ හරි ෂෝක් බබෝ.. තව එක මලයි! කොහා කුරුල්ලාවත් හොයන්නකෝ!');
    }
    return ThemeLocalizer.translate('koha_speech_intro',
        '🌿 පරිසරය පුරාම එරබදු මල් පිපිලා! ගස් අතු අතර සැඟවිලා ඉන්න කොහා කුරුල්ලාවයි, පිපුණු එරබදු මල් 2යි හොයාගමු!');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isCompleted = _foundKoha && _foundFlowers.length == 2;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF66BB6A),
        actions: [
          IconButton(
            onPressed: () => _playAudio('audio/themes/avurudu_koha_prompt.mp3'),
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
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE8F5E9), // Soft spring green
                  Color(0xFFC8E6C9), // Light pastel green
                  Color(0xFFFFF9C4), // Softer warm yellow
                ],
                stops: [0.0, 0.6, 1.0],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // ── Play Area (Mango Tree & Garden landscape) ──────────────
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF0288D1), // Rich Sky Blue
                              Color(0xFF26C6DA), // Soft Cyan/Teal
                              Color(0xFFFFB74D), // Sunny Peach/Orange
                              Color(0xFFFFF9C4), // Soft Gold horizon
                            ],
                            stops: [0.0, 0.45, 0.85, 1.0],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Colors.green.shade900.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.maxWidth;
                            final height = constraints.maxHeight;

                            return AnimatedBuilder(
                              animation: _environmentCtrl,
                              builder: (context, _) {
                                final progress = _environmentCtrl.value;

                                // Calculate cloud positions
                                final cloud1X =
                                    ((progress + 0.0) % 1.0) * (width + 100) -
                                        80;
                                final cloud2X =
                                    ((progress + 0.3) % 1.0) * (width + 100) -
                                        80;
                                final cloud3X =
                                    ((progress + 0.7) % 1.0) * (width + 100) -
                                        80;

                                // Calculate butterfly positions
                                final bf1X = width * 0.45 +
                                    sin(progress * 2 * pi * 4) * 35;
                                final bf1Y = height * 0.62 +
                                    cos(progress * 2 * pi * 2) * 20;

                                final bf2X = width * 0.78 +
                                    cos(progress * 2 * pi * 3) * 25;
                                final bf2Y = height * 0.58 +
                                    sin(progress * 2 * pi * 5) * 15;

                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Rolling hills/mountains background
                                    Positioned.fill(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(22),
                                        child: CustomPaint(
                                          painter: const AvuruduGardenPainter(
                                            showSun: true,
                                            showKohaBird: false,
                                            skyTopColor: Color(0xFF80DEEA),
                                            skyMidColor: Color(0xFFE0F7FA),
                                            skyBotColor: Color(0xFFFFF9C4),
                                            backHillTopColor: Color(0xFFC5E1A5),
                                            foreHillTopColor: Color(0xFF9CCC65),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Sun details (glowing sun)
                                    Positioned(
                                      top: 15,
                                      left: 20,
                                      child: AnimatedBuilder(
                                        animation: _brainBounce,
                                        builder: (context, _) {
                                          final glowScale =
                                              1.0 + (_brainBounce.value * 0.12);
                                          return Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Transform.scale(
                                                scale: glowScale,
                                                child: Container(
                                                  width: 50,
                                                  height: 50,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Colors.orange
                                                        .withValues(alpha: 0.2),
                                                  ),
                                                ),
                                              ),
                                              Transform.scale(
                                                scale: glowScale * 0.8,
                                                child: Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Colors.amber
                                                        .withValues(
                                                            alpha: 0.35),
                                                  ),
                                                ),
                                              ),
                                              const Icon(
                                                Icons.wb_sunny_rounded,
                                                size: 32,
                                                color: Colors.amber,
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),

                                    // Floating Clouds
                                    Positioned(
                                      top: 15,
                                      left: cloud1X,
                                      child: const Opacity(
                                        opacity: 0.85,
                                        child: Icon(Icons.cloud_rounded,
                                            size: 50, color: Colors.white),
                                      ),
                                    ),
                                    Positioned(
                                      top: 40,
                                      left: cloud2X,
                                      child: const Opacity(
                                        opacity: 0.65,
                                        child: Icon(Icons.cloud_rounded,
                                            size: 36, color: Colors.white),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      left: cloud3X,
                                      child: const Opacity(
                                        opacity: 0.75,
                                        child: Icon(Icons.cloud_rounded,
                                            size: 42, color: Colors.white),
                                      ),
                                    ),

                                    // Beautiful Background Coconut Tree
                                    Positioned(
                                      bottom: 0,
                                      left: width * 0.72,
                                      child: const SizedBox(
                                        width: 80,
                                        height: 110,
                                        child: CustomPaint(
                                          painter: _CoconutTreePainter(),
                                        ),
                                      ),
                                    ),

                                    // Second Tree (Erabadu / Red Blossom Tree) on the right
                                    // --- Erabadu Tree (Right Tree) ---
                                    // Foliage circles behind branches
                                    Positioned(
                                      bottom: height * 0.11,
                                      right: width * 0.15 - 33,
                                      child: Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.green.shade500,
                                              Colors.green.shade700
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: height * 0.14,
                                      right: width * 0.15 - 25,
                                      child: Container(
                                        width: 65,
                                        height: 65,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.green.shade400,
                                              Colors.green.shade600
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    // Erabadu Tree Trunk & Branches (Custom painted in front of foliage)
                                    Positioned(
                                      bottom: 0,
                                      right: width * 0.15 - 43,
                                      child: SizedBox(
                                        width: 100,
                                        height: height * 0.28,
                                        child: CustomPaint(
                                          painter: _TreeTrunkPainter(
                                            trunkColor: Colors.brown.shade600,
                                            isMangoTree: false,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Small blooming flowers scattered on Erabadu tree branches
                                    Positioned(
                                      bottom: height * 0.17,
                                      right: width * 0.15 - 12,
                                      child: const Text('🌺',
                                          style: TextStyle(fontSize: 8)),
                                    ),
                                    Positioned(
                                      bottom: height * 0.20,
                                      right: width * 0.15 + 16,
                                      child: const Text('🌺',
                                          style: TextStyle(fontSize: 6)),
                                    ),
                                    Positioned(
                                      bottom: height * 0.13,
                                      right: width * 0.15 + 4,
                                      child: const Text('🌺',
                                          style: TextStyle(fontSize: 7)),
                                    ),
                                    Positioned(
                                      bottom: height * 0.22,
                                      right: width * 0.15 - 20,
                                      child: const Text('🌺',
                                          style: TextStyle(fontSize: 5)),
                                    ),

                                    // --- Mango Tree (Left Tree) ---
                                    // Foliage circles behind branches
                                    Positioned(
                                      bottom: height * 0.16,
                                      left: width * 0.01,
                                      child: Container(
                                        width: 150,
                                        height: 130,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.green.shade500,
                                              Colors.green.shade700
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: height * 0.20,
                                      left: width * 0.12,
                                      child: Container(
                                        width: 120,
                                        height: 110,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.green.shade600,
                                              Colors.green.shade800
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: height * 0.22,
                                      left: width * 0.06,
                                      child: Container(
                                        width: 100,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.green.shade400,
                                              Colors.green.shade600
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    // Mango Tree Trunk & Branches (Custom painted in front of foliage)
                                    Positioned(
                                      bottom: 0,
                                      left: width * 0.1 - 54,
                                      child: SizedBox(
                                        width: 140,
                                        height: height * 0.32,
                                        child: CustomPaint(
                                          painter: _TreeTrunkPainter(
                                            trunkColor: Colors.brown.shade700,
                                            isMangoTree: true,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Hiding Koha Bird
                                    Positioned(
                                      bottom: height * 0.24,
                                      left: width * 0.14,
                                      child: GestureDetector(
                                        onTap: _tapKoha,
                                        child: ScaleTransition(
                                          scale: _isPlayingKohaAnim
                                              ? _kohaBounceAnim
                                              : const AlwaysStoppedAnimation(
                                                  1.0),
                                          child: Stack(
                                            clipBehavior: Clip.none,
                                            children: [
                                              const SizedBox(
                                                width: 52,
                                                height: 44,
                                                child: _BlackKohaBird(),
                                              ),
                                              if (_isPlayingKohaAnim)
                                                const Positioned(
                                                  top: -24,
                                                  left: 8,
                                                  child: Text(
                                                    '🎵\n 🎶',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.redAccent,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              if (_foundKoha &&
                                                  !_isPlayingKohaAnim)
                                                Positioned(
                                                  top: -20,
                                                  left: -10,
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                            color:
                                                                Colors.black12,
                                                            blurRadius: 2)
                                                      ],
                                                    ),
                                                    child: Text(
                                                      ThemeLocalizer.translate(
                                                          'koha_call',
                                                          'කෝ...හූ...!'),
                                                      style: const TextStyle(
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color:
                                                            Color(0xFF1B5E20),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Step-by-step "find me next" hint ring for the bird
                                    if (_hintKoha)
                                      Positioned(
                                        bottom: height * 0.24 - 8,
                                        left: width * 0.14 - 8,
                                        child: const AvuruduNextTargetHint(),
                                      ),

                                    // Erabadu Flowers (Bloom Targets)
                                    // Flower 1 (in the tree foliage)
                                    _buildErabaduFlowerNode(
                                      id: 1,
                                      bottom: height * 0.20,
                                      left: width * 0.03,
                                      bushEmoji: null,
                                    ),
                                    if (_hintFlower1)
                                      Positioned(
                                        bottom: height * 0.20,
                                        left: width * 0.03,
                                        child: const AvuruduNextTargetHint(),
                                      ),
                                    // Flower 2 (on the right tree foliage)
                                    _buildErabaduFlowerNode(
                                      id: 2,
                                      bottom: height * 0.12,
                                      right: width * 0.16,
                                      bushEmoji: null,
                                    ),
                                    if (_hintFlower2)
                                      Positioned(
                                        bottom: height * 0.12,
                                        right: width * 0.16,
                                        child: const AvuruduNextTargetHint(),
                                      ),
                                    // Flower 3 removed per request

                                    // Fluttering Butterflies (Animated)
                                    Positioned(
                                      top: bf1Y,
                                      left: bf1X,
                                      child: const Text('🦋',
                                          style: TextStyle(fontSize: 18)),
                                    ),
                                    Positioned(
                                      top: bf2Y,
                                      left: bf2X,
                                      child: const Text('🦋',
                                          style: TextStyle(fontSize: 16)),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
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
                                  if (!_foundKoha && _foundFlowers.isEmpty) {
                                    _playAudio(
                                        'audio/themes/avurudu_koha_prompt.mp3');
                                  } else if (_foundKoha &&
                                      _foundFlowers.isEmpty) {
                                    _playAudio(
                                        'audio/themes/avurudu_koha_found.mp3');
                                  } else if (_foundFlowers.length == 1) {
                                    _playAudio(
                                        'audio/themes/avurudu_koha_one_left.mp3');
                                  } else if (_foundFlowers.length == 2 &&
                                      !_foundKoha) {
                                    _playAudio(
                                        'audio/themes/avurudu_koha_flowers_found.mp3');
                                  } else if (_foundKoha &&
                                      _foundFlowers.length == 2) {
                                    _playAudio(
                                        'audio/themes/avurudu_koha_completed.mp3');
                                  } else {
                                    _playAudio(
                                        'audio/themes/avurudu_koha_prompt.mp3');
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
                                      horizontal: 16, vertical: 14),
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
                                          : Colors.green.shade200,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    _speechText,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isCompleted
                                          ? Colors.green[800]
                                          : const Color(0xFF1B5E20),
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

                  // ── Bottom Section (Score / Next Button) ─────────────────
                  if (AvuruduTeacherGuideConfig.showActivityText || isCompleted)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Container(
                        height: size.height * 0.10,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.6),
                              width: 1.5),
                        ),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: isCompleted
                            ? ScaleTransition(
                                scale: _successAnim,
                                child: SizedBox(
                                  width:
                                      AvuruduTeacherGuideConfig.showActivityText
                                          ? double.infinity
                                          : 72,
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      _audioPlayer.stop();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AvuruduCompletionScreen(
                                            completedActivity: widget.activity,
                                            module: widget.module,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber[500],
                                      foregroundColor: const Color(0xFF1B5E20),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 14),
                                      elevation: 6,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20)),
                                    ),
                                    child: AvuruduTeacherGuideConfig
                                            .showActivityText
                                        ? Text(
                                            ThemeLocalizer.translate(
                                                'great_next',
                                                'නියමයි! ඊළඟට යමු 🎉'),
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold),
                                          )
                                        : const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 28),
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildProgressCard(
                                      ThemeLocalizer.translate(
                                          'koha_item_koha', 'කොහා කුරුල්ලා 🐦'),
                                      _foundKoha),
                                  _buildProgressCard(
                                      ThemeLocalizer.translate(
                                          'koha_item_flower', 'එරබදු මල් 🌺'),
                                      _foundFlowers.length == 2,
                                      countText: '${_foundFlowers.length}/2'),
                                ],
                              ),
                      ),
                    ),
                ],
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

  Widget _buildProgressCard(String label, bool isDone, {String? countText}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isDone ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDone ? const Color(0xFF81C784) : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isDone
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_off_rounded,
              color: isDone ? Colors.green : Colors.grey,
              size: 18,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                countText != null ? '$label ($countText)' : label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color:
                      isDone ? const Color(0xFF1B5E20) : Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErabaduFlowerNode({
    required int id,
    double? top,
    double? bottom,
    double? left,
    double? right,
    String? bushEmoji,
  }) {
    final isBloomed = _foundFlowers.contains(id);

    final flowerWidget = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.8, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      builder: (context, val, child) => Transform.scale(
        scale: isBloomed ? val * 1.15 : 0.8,
        child: child,
      ),
      child: Opacity(
        opacity: isBloomed ? 1.0 : 0.65,
        child: Text(
          isBloomed ? '🌺' : '🌸',
          style: const TextStyle(
            fontSize: 28,
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(1, 2),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: GestureDetector(
        onTap: () => _tapFlower(id),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (bushEmoji != null && bushEmoji.isNotEmpty) ...[
              Text(bushEmoji, style: const TextStyle(fontSize: 48)),
              Positioned(
                top: 5,
                child: flowerWidget,
              ),
            ] else ...[
              const SizedBox(width: 60, height: 60),
              flowerWidget,
            ],
            if (isBloomed)
              Positioned(
                top: (bushEmoji != null && bushEmoji.isNotEmpty) ? -8 : -12,
                child: const Text('✨',
                    style: TextStyle(fontSize: 14, color: Colors.orangeAccent)),
              ),
          ],
        ),
      ),
    );
  }
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // 1. Distant Mountain Range (Blueish-Purple with misty look)
    final mountainPath = Path()
      ..moveTo(0, size.height * 0.65)
      ..lineTo(size.width * 0.2, size.height * 0.38) // first peak
      ..lineTo(size.width * 0.45, size.height * 0.55) // valley
      ..lineTo(size.width * 0.7, size.height * 0.32) // second peak
      ..lineTo(size.width * 0.88, size.height * 0.52) // valley
      ..lineTo(size.width, size.height * 0.45) // right edge
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final mountainPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF5C6BC0)
              .withValues(alpha: 0.85), // Indigo mountain top
          const Color(0xFF80DEEA).withValues(alpha: 0.7), // Misty teal bottom
        ],
      ).createShader(rect);
    canvas.drawPath(mountainPath, mountainPaint);

    // 2. Mid Hills (Soft Olive Green / Teal rolling hills)
    final midHillsPath = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.48,
          size.width * 0.65, size.height * 0.68)
      ..quadraticBezierTo(
          size.width * 0.85, size.height * 0.78, size.width, size.height * 0.58)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final midHillsPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF4DB6AC)
              .withValues(alpha: 0.9), // Soft teal-green hill top
          const Color(0xFF2E7D32).withValues(alpha: 0.8), // Forest green bottom
        ],
      ).createShader(rect);
    canvas.drawPath(midHillsPath, midHillsPaint);

    // 3. Foreground Grassy Slopes (Bright warm green)
    final foregroundPath = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.72,
          size.width * 0.85, size.height * 0.88)
      ..quadraticBezierTo(
          size.width * 0.95, size.height * 0.92, size.width, size.height * 0.88)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final foregroundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF81C784), // Light vibrant green
          const Color(0xFF388E3C), // Darker grass green
        ],
      ).createShader(rect);
    canvas.drawPath(foregroundPath, foregroundPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CoconutTreePainter extends CustomPainter {
  const _CoconutTreePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // ── Curved Trunk ──
    final trunkPath = Path()
      ..moveTo(cx - 4, h)
      ..quadraticBezierTo(cx - 8, h * 0.5, cx - 15, h * 0.3)
      ..lineTo(cx - 9, h * 0.3)
      ..quadraticBezierTo(cx - 3, h * 0.5, cx + 4, h)
      ..close();

    final trunkPaint = Paint()
      ..shader = LinearGradient(
        colors: const [Color(0xFF8D6E63), Color(0xFF5D4037)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(trunkPath, trunkPaint);

    // Trunk ring textures
    final ringPaint = Paint()
      ..color = const Color(0xFF4E342E).withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (double y = h * 0.9; y > h * 0.35; y -= h * 0.1) {
      canvas.drawLine(Offset(cx - 6, y), Offset(cx + 2, y), ringPaint);
    }

    // ── Green Fronds (Leaves) ──
    final leafPaint = Paint()
      ..shader = LinearGradient(
        colors: const [Color(0xFF4CAF50), Color(0xFF2E7D32)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final leafCenter = Offset(cx - 12, h * 0.3);

    // Draw 5 arched leaves radiating from the top
    final double leafLen = w * 0.42;
    final double leafHeight = h * 0.25;

    // Leaf 1: Arching left
    _drawFrond(canvas, leafCenter, -pi * 0.95, leafLen, leafHeight, leafPaint);
    // Leaf 2: Arching top-left
    _drawFrond(canvas, leafCenter, -pi * 0.75, leafLen * 0.9, leafHeight * 0.9,
        leafPaint);
    // Leaf 3: Arching top-right
    _drawFrond(canvas, leafCenter, -pi * 0.25, leafLen * 0.9, leafHeight * 0.9,
        leafPaint);
    // Leaf 4: Arching right
    _drawFrond(canvas, leafCenter, -pi * 0.05, leafLen, leafHeight, leafPaint);
    // Leaf 5: Arching slightly down-right
    _drawFrond(canvas, leafCenter, pi * 0.1, leafLen * 0.8, leafHeight * 0.8,
        leafPaint);

    // ── Coconuts (Golden-yellow/brown circles at the center) ──
    final cocoPaint = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(
        Offset(leafCenter.dx + 2, leafCenter.dy + 4), 5, cocoPaint);
    canvas.drawCircle(
        Offset(leafCenter.dx - 4, leafCenter.dy + 6), 6, cocoPaint);
  }

  void _drawFrond(Canvas canvas, Offset start, double angle, double len,
      double height, Paint paint) {
    canvas.save();
    canvas.translate(start.dx, start.dy);
    canvas.rotate(angle);

    final frondPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -height * 0.6, len, 0)
      ..quadraticBezierTo(len * 0.5, height * 0.4, 0, 0)
      ..close();
    canvas.drawPath(frondPath, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TreeTrunkPainter extends CustomPainter {
  final Color trunkColor;
  final bool isMangoTree;

  const _TreeTrunkPainter({
    required this.trunkColor,
    required this.isMangoTree,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Use a horizontal gradient to paint the trunk for a realistic rounded 3D look
    final trunkGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        trunkColor.withValues(alpha: 0.8),
        trunkColor,
        trunkColor.withValues(alpha: 0.95),
      ],
    );

    final branchPaint = Paint()
      ..color = trunkColor
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final barkTexturePaint = Paint()
      ..color = const Color(0xFF3E2723).withValues(alpha: 0.25)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (isMangoTree) {
      // Mango tree trunk path
      final path = Path()
        ..moveTo(cx - 20, h)
        ..quadraticBezierTo(cx - 15, h * 0.7, cx - 12, h * 0.5)
        ..lineTo(cx + 12, h * 0.5)
        ..quadraticBezierTo(cx + 15, h * 0.7, cx + 20, h)
        ..close();

      final trunkPaint = Paint()
        ..shader = trunkGradient.createShader(Rect.fromLTWH(cx - 20, 0, 40, h))
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, trunkPaint);

      // Bark lines for texture
      canvas.drawLine(
          Offset(cx - 5, h), Offset(cx - 3, h * 0.55), barkTexturePaint);
      canvas.drawLine(
          Offset(cx + 5, h), Offset(cx + 3, h * 0.55), barkTexturePaint);

      // Left branch: curves out to left foliage
      final leftBranchPath = Path()
        ..moveTo(cx - 8, h * 0.52)
        ..quadraticBezierTo(cx - 35, h * 0.45, w * 0.25, h * 0.3)
        ..quadraticBezierTo(w * 0.15, h * 0.25, w * 0.1, h * 0.25);
      canvas.drawPath(
        leftBranchPath,
        branchPaint..strokeWidth = 14,
      );

      // Twigs off the left branch
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.25, h * 0.3)
          ..quadraticBezierTo(w * 0.2, h * 0.2, w * 0.15, h * 0.18),
        branchPaint..strokeWidth = 8,
      );

      // Right branch: curves up-right supporting the bird and right side
      final rightBranchPath = Path()
        ..moveTo(cx + 8, h * 0.52)
        ..quadraticBezierTo(cx + 25, h * 0.45, w * 0.75, h * 0.32)
        ..quadraticBezierTo(w * 0.85, h * 0.28, w * 0.9, h * 0.28);
      canvas.drawPath(
        rightBranchPath,
        branchPaint..strokeWidth = 12,
      );

      // Twig for the bird
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.75, h * 0.32)
          ..quadraticBezierTo(w * 0.7, h * 0.22, w * 0.65, h * 0.2),
        branchPaint..strokeWidth = 8,
      );

      // Center branch: goes straight up-ish
      canvas.drawPath(
        Path()
          ..moveTo(cx, h * 0.5)
          ..quadraticBezierTo(cx + 5, h * 0.32, cx + 8, h * 0.2),
        branchPaint..strokeWidth = 10,
      );
    } else {
      // Erabadu tree trunk
      final path = Path()
        ..moveTo(cx - 12, h)
        ..quadraticBezierTo(cx - 9, h * 0.6, cx - 7, h * 0.45)
        ..lineTo(cx + 7, h * 0.45)
        ..quadraticBezierTo(cx + 9, h * 0.6, cx + 12, h)
        ..close();

      final trunkPaint = Paint()
        ..shader = trunkGradient.createShader(Rect.fromLTWH(cx - 12, 0, 24, h))
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, trunkPaint);

      // Bark lines
      canvas.drawLine(
          Offset(cx - 3, h), Offset(cx - 2, h * 0.5), barkTexturePaint);
      canvas.drawLine(
          Offset(cx + 3, h), Offset(cx + 2, h * 0.5), barkTexturePaint);

      // Left branch
      canvas.drawPath(
        Path()
          ..moveTo(cx - 4, h * 0.47)
          ..quadraticBezierTo(cx - 20, h * 0.35, w * 0.25, h * 0.25),
        branchPaint..strokeWidth = 8,
      );

      // Right branch
      canvas.drawPath(
        Path()
          ..moveTo(cx + 4, h * 0.47)
          ..quadraticBezierTo(cx + 20, h * 0.35, w * 0.75, h * 0.22),
        branchPaint..strokeWidth = 8,
      );

      // Twigs/branches for Erabadu flowers
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.75, h * 0.22)
          ..quadraticBezierTo(w * 0.85, h * 0.15, w * 0.9, h * 0.15),
        branchPaint..strokeWidth = 5,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.25, h * 0.25)
          ..quadraticBezierTo(w * 0.15, h * 0.18, w * 0.1, h * 0.18),
        branchPaint..strokeWidth = 5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BlackKohaBird extends StatelessWidget {
  const _BlackKohaBird();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BlackKohaBirdPainter(),
    );
  }
}

class _BlackKohaBirdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..color = const Color(0xFF151515)
      ..style = PaintingStyle.fill;
    final wingPaint = Paint()
      ..color = const Color(0xFF2B2B2B)
      ..style = PaintingStyle.fill;
    final beakPaint = Paint()
      ..color = const Color(0xFFFF8A00)
      ..style = PaintingStyle.fill;
    final eyePaint = Paint()
      ..color = const Color(0xFFFF7043)
      ..style = PaintingStyle.fill;
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final tail = Path()
      ..moveTo(w * 0.16, h * 0.58)
      ..lineTo(w * 0.02, h * 0.42)
      ..lineTo(w * 0.2, h * 0.38)
      ..lineTo(w * 0.31, h * 0.49)
      ..close();
    canvas.drawPath(tail, bodyPaint);

    final body = Path()
      ..moveTo(w * 0.23, h * 0.56)
      ..cubicTo(w * 0.22, h * 0.24, w * 0.48, h * 0.08, w * 0.72, h * 0.2)
      ..cubicTo(w * 0.94, h * 0.31, w * 0.9, h * 0.68, w * 0.62, h * 0.76)
      ..cubicTo(w * 0.42, h * 0.82, w * 0.25, h * 0.73, w * 0.23, h * 0.56)
      ..close();
    canvas.drawPath(body, bodyPaint);

    final wing = Path()
      ..moveTo(w * 0.36, h * 0.48)
      ..cubicTo(w * 0.48, h * 0.34, w * 0.69, h * 0.38, w * 0.74, h * 0.57)
      ..cubicTo(w * 0.6, h * 0.68, w * 0.42, h * 0.66, w * 0.36, h * 0.48)
      ..close();
    canvas.drawPath(wing, wingPaint);

    final beak = Path()
      ..moveTo(w * 0.83, h * 0.35)
      ..lineTo(w * 0.98, h * 0.42)
      ..lineTo(w * 0.84, h * 0.48)
      ..close();
    canvas.drawPath(beak, beakPaint);

    canvas.drawCircle(Offset(w * 0.71, h * 0.31), w * 0.06, eyePaint);
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.29),
      w * 0.025,
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.36, h * 0.21, w * 0.2, h * 0.08),
      shinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
