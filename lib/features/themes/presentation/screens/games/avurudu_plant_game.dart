import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/assets/app_assets.dart';

// 🌱 Plant Game (පැල සිටුවීම) — Redesigned 4-stage game
class AvuruduPlantGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduPlantGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduPlantGame> createState() => _AvuruduPlantGameState();
}

class _AvuruduPlantGameState extends State<AvuruduPlantGame>
    with TickerProviderStateMixin {
  int _currentStep =
      1; // 1: Select Pot, 2: Select Plant, 3: Select Tool, 4: Celebration

  final List<GlobalKey> _cardKeys = List.generate(4, (_) => GlobalKey());

  Map<String, dynamic>? _selectedPot;
  Map<String, dynamic>? _selectedPlant;
  bool _showError = false;
  String _errorMsg = '';
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();
  bool _isCompleted = false;
  bool _isTransitioning = false;
  bool _isNarrating = false;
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
      await _audioPlayer.play(AppAssets.audioSource(path));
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

  // Pots list
  final List<Map<String, dynamic>> _pots = [
    {
      'id': 'clay',
      'emoji': '🏺',
      'label': 'මැටි පෝච්චිය',
      'desc': 'මැටිවලින් නිමවූ'
    },
    {
      'id': 'green',
      'emoji': '🪴',
      'label': 'කොළ පෝච්චිය',
      'desc': 'සරුසාර පෝච්චිය'
    },
    {
      'id': 'wood',
      'emoji': '🪵',
      'label': 'ලී පෝච්චිය',
      'desc': 'ස්වභාවික ලීයෙන්'
    },
    {
      'id': 'basket',
      'emoji': '🪹',
      'label': 'කූඩ පෝච්චිය',
      'desc': 'හැඩැති කූඩයක්'
    },
  ];

  // Plants list
  final List<Map<String, dynamic>> _plants = [
    {
      'id': 'rose',
      'emoji': '🌱',
      'label': 'රෝස පැළය',
      'desc': 'ලස්සන මල් පිපෙන'
    },
    {'id': 'tea', 'emoji': '🌿', 'label': 'තේ පැළය', 'desc': 'සුවඳවත් තේ කොළ'},
    {'id': 'flower', 'emoji': '🌸', 'label': 'මල් පැළය', 'desc': 'පාට පාට මල්'},
    {
      'id': 'clover',
      'emoji': '🍀',
      'label': 'වාසනා පැළය',
      'desc': 'වාසනාව ගෙනෙන'
    },
  ];

  // Tools list
  final List<Map<String, dynamic>> _tools = [
    {'id': 'axe', 'emoji': '🪓', 'label': 'පොරව', 'isCorrect': false},
    {
      'id': 'hoe',
      'image': 'assets/images/items_and_objects/udalla.png',
      'label': 'උදැල්ල',
      'isCorrect': true
    },
    {'id': 'hammer', 'emoji': '🔨', 'label': 'මිටිය', 'isCorrect': false},
    {'id': 'saw', 'emoji': '🪚', 'label': 'කියත', 'isCorrect': false},
  ];

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _growCtrl;
  late AnimationController _waterCtrl;

  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _growAnim;
  late Animation<double> _waterAnim;

  void _triggerGuideForCurrentStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;

        GlobalKey? targetKey;
        if (_currentStep == 1) {
          targetKey = _cardKeys[0];
        } else if (_currentStep == 2) {
          targetKey = _cardKeys[0];
        } else if (_currentStep == 3) {
          final hoeIndex = _tools.indexWhere((t) => t['id'] == 'hoe');
          if (hoeIndex != -1) {
            targetKey = _cardKeys[hoeIndex];
          }
        }

        if (targetKey != null) {
          final RenderBox? box =
              targetKey.currentContext?.findRenderObject() as RenderBox?;
          if (box != null) {
            final pos = box.localToGlobal(Offset.zero);
            final size = box.size;
            final center = pos + Offset(size.width / 2, size.height / 2);

            final mediaQuery = MediaQuery.of(context);
            final screenSize = mediaQuery.size;

            final x = (center.dx / screenSize.width) * 2 - 1;
            final y = (center.dy / screenSize.height) * 2 - 1;
            final align = Alignment(x, y);

            showAvuruduTeacherGuide(
              context,
              action: AvuruduGuideAction.drag,
              start: align,
              end: const Alignment(0.0, -0.15),
              targets: [align, const Alignment(0.0, -0.15)],
            );
            return;
          }
        }

        // Fallbacks
        if (_currentStep == 1 || _currentStep == 2) {
          const fallback = Alignment(-0.6, 0.66);
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            start: fallback,
            end: const Alignment(0.0, -0.15),
            targets: const [fallback, Alignment(0.0, -0.15)],
          );
        } else if (_currentStep == 3) {
          const fallback = Alignment(0.0, 0.66);
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            start: fallback,
            end: const Alignment(0.0, -0.15),
            targets: const [fallback, Alignment(0.0, -0.15)],
          );
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _pots.shuffle();
    _plants.shuffle();
    _tools.shuffle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _triggerGuideForCurrentStep();
      _playAudio('audio/themes/avurudu_plant_prompt.mp3');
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

    _growCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _growAnim = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _growCtrl, curve: Curves.bounceOut));

    _waterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat();
    _waterAnim = Tween<double>(begin: 0.0, end: 100.0)
        .animate(CurvedAnimation(parent: _waterCtrl, curve: Curves.linear));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    _growCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  void _onPotSelected(Map<String, dynamic> pot) {
    if (_currentStep != 1 || _isTransitioning || _isCompleted) return;
    setState(() {
      _isTransitioning = true;
    });
    _playAudio('audio/themes/avurudu_plant_choose_plant.mp3');
    _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
      if (mounted) {
        setState(() {
          _selectedPot = pot;
          _currentStep = 2;
          _isTransitioning = false;
        });
        _triggerGuideForCurrentStep();
      }
    });
  }

  void _onPlantSelected(Map<String, dynamic> plant) {
    if (_currentStep != 2 || _isTransitioning || _isCompleted) return;
    setState(() {
      _isTransitioning = true;
    });
    _playAudio('audio/themes/avurudu_plant_choose_tool.mp3');
    _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
      if (mounted) {
        setState(() {
          _selectedPlant = plant;
          _currentStep = 3;
          _isTransitioning = false;
        });
        _triggerGuideForCurrentStep();
      }
    });
  }

  void _onToolSelected(Map<String, dynamic> tool) {
    if (_currentStep != 3 || _isTransitioning || _isCompleted) return;

    if (tool['isCorrect'] as bool) {
      setState(() {
        _isTransitioning = true;
        _currentStep = 4;
      });
      _growCtrl.forward(from: 0);
      _successCtrl.forward();

      _playAudio('audio/themes/avurudu_plant_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 12).then((_) {
        if (mounted) {
          setState(() {
            _isCompleted = true;
            widget.activity.isCompleted = true;
            _isTransitioning = false;
          });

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
    } else {
      setState(() {
        _showError = true;
        _errorMsg =
            ThemeLocalizer.translate('plant_err', '❌ ආයෙත් බලලා උදැල්ල තෝරමු!');
      });
      _playAudio('audio/wrong.mp3');
      _shakeCtrl.forward(from: 0);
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
    switch (_currentStep) {
      case 1:
        return ThemeLocalizer.translate('plant_step1', '🏺 පෝච්චියක් තෝරමු!');
      case 2:
        return ThemeLocalizer.translate('plant_step2', '🌱 පැළයක් තෝරමු!');
      case 3:
        return ThemeLocalizer.translate('plant_step3', '⛏️ උදැල්ල තෝරමු!');
      case 4:
        return ThemeLocalizer.translate(
            'plant_step4', '🎉 නියමයි! ලස්සන පැළය සිටෙව්වා! 💧🌱');
      default:
        return '';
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
              if (_currentStep == 1) {
                _playAudio('audio/themes/avurudu_plant_prompt.mp3');
              } else if (_currentStep == 2) {
                _playAudio('audio/themes/avurudu_plant_choose_plant.mp3');
              } else if (_currentStep == 3) {
                _playAudio('audio/themes/avurudu_plant_choose_tool.mp3');
              } else if (_currentStep == 4) {
                _playAudio('audio/themes/avurudu_plant_completed.mp3');
              }
              _triggerGuideForCurrentStep();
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
          // ── Beautiful Custom Garden Background ──
          Positioned.fill(
            child: const CustomPaint(
              painter: const AvuruduGardenPainter(
                  skyTopColor: Color(0xFF80CBC4),
                  skyMidColor: Color(0xFFE8F5E9),
                  skyBotColor: Color(0xFFFFF9C4)),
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
                    children: List.generate(3, (idx) {
                      final isCurrent = idx == _currentStep - 1;
                      final isPassed = idx < _currentStep - 1;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: isCurrent ? 24 : 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isPassed
                              ? Colors.green.shade500
                              : isCurrent
                                  ? Colors.green.shade400
                                  : Colors.green.shade100,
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

                // ── Mascot Speech Bubble ─────────────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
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
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(children: [
                            GestureDetector(
                              onTap: () {
                                if (_isTransitioning) return;
                                if (_isCompleted || _currentStep == 4) {
                                  _playAudio(
                                      'audio/themes/avurudu_plant_completed.mp3');
                                } else if (_currentStep == 1) {
                                  _playAudio(
                                      'audio/themes/avurudu_plant_prompt.mp3');
                                } else if (_currentStep == 2) {
                                  _playAudio(
                                      'audio/themes/avurudu_plant_choose_plant.mp3');
                                } else if (_currentStep == 3) {
                                  _playAudio(
                                      'audio/themes/avurudu_plant_choose_tool.mp3');
                                }
                              },
                              child: Image(
                                  image: AppAssets.image(
                                      'assets/images/items_and_objects/fairy_guide.png'),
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
                                      : (_currentStep == 4 || _isCompleted)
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
                                        : (_currentStep == 4 || _isCompleted)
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
                                    color: _showError
                                        ? Colors.red[800]
                                        : (_currentStep == 4 || _isCompleted)
                                            ? Colors.green[800]
                                            : const Color(0xFF1B5E20),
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
                      color: Colors.white.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.65),
                          width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade900.withValues(alpha: 0.03),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: _buildInteractionPanel(size),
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

  Widget _buildCentralScene(Size size) {
    return DragTarget<Map<String, dynamic>>(
      onWillAcceptWithDetails: (details) {
        if (_isTransitioning || _isCompleted) return false;
        final item = details.data;
        if (_currentStep == 1) {
          return _pots.any((p) => p['id'] == item['id']);
        } else if (_currentStep == 2) {
          return _plants.any((p) => p['id'] == item['id']);
        } else if (_currentStep == 3) {
          return _tools.any((t) => t['id'] == item['id']);
        }
        return false;
      },
      onAcceptWithDetails: (details) {
        final item = details.data;
        if (_currentStep == 1) {
          _onPotSelected(item);
        } else if (_currentStep == 2) {
          _onPlantSelected(item);
        } else if (_currentStep == 3) {
          _onToolSelected(item);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        return AnimatedBuilder(
          animation: _glowAnim,
          builder: (_, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // Soft background glow
                Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.greenAccent
                            .withValues(alpha: isHovered ? 0.25 : 0.08 + _glowAnim.value * 0.12),
                        blurRadius: 40 + _glowAnim.value * 20,
                        spreadRadius: isHovered ? 12 : 6,
                      ),
                    ],
                  ),
                ),

            if (_currentStep == 1) ...[
              // Silhouette of pot/plant
              const Opacity(
                opacity: 0.25,
                child: Text('🏺', style: TextStyle(fontSize: 100)),
              ),
            ] else if (_currentStep == 2 && _selectedPot != null) ...[
              // Chosen Pot
              Text(
                _selectedPot!['emoji'] as String,
                style: const TextStyle(fontSize: 90),
              ),
            ] else if (_currentStep == 3 &&
                _selectedPot != null &&
                _selectedPlant != null) ...[
              // Chosen Pot + Plant waiting above
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _selectedPlant!['emoji'] as String,
                    style: const TextStyle(fontSize: 55),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _selectedPot!['emoji'] as String,
                    style: const TextStyle(fontSize: 80),
                  ),
                ],
              ),
            ] else if (_currentStep == 4 &&
                _selectedPot != null &&
                _selectedPlant != null) ...[
              // Planting celebration! Plant nested inside pot
              ScaleTransition(
                scale: _growAnim,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.none,
                    children: [
                      // Plant growing out of the pot (placed behind the pot so it appears to be inside)
                      Positioned(
                        bottom: 85,
                        child: Text(
                          _selectedPlant!['emoji'] as String,
                          style: const TextStyle(fontSize: 75),
                        ),
                      ),
                      // Pot (placed in front of the plant)
                      Positioned(
                        bottom: 20,
                        child: Text(
                          _selectedPot!['emoji'] as String,
                          style: const TextStyle(fontSize: 95),
                        ),
                      ),
                      // Falling water droplets animation
                      Positioned(
                        top: 20 + _waterAnim.value,
                        left: 45,
                        child: Opacity(
                          opacity:
                              ((100 - _waterAnim.value) / 100).clamp(0.0, 1.0),
                          child:
                              const Text('💧', style: TextStyle(fontSize: 22)),
                        ),
                      ),
                      Positioned(
                        top: -10 + _waterAnim.value * 0.9,
                        right: 40,
                        child: Opacity(
                          opacity:
                              ((100 - _waterAnim.value) / 100).clamp(0.0, 1.0),
                          child:
                              const Text('💧', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                      const Positioned(
                        top: -30,
                        child: Text('☀️', style: TextStyle(fontSize: 32)),
                      ),
                    ],
                  ),
                ),
              ),
            ]
          ],
        );
      },
    );
  }
);
}

  Widget _buildInteractionPanel(Size size) {
    if (_currentStep == 1) {
      return Column(
        children: [
          if (AvuruduTeacherGuideConfig.showActivityText) ...[
            Text(
                ThemeLocalizer.translate(
                    'plant_choose_pot', '🏺 මල් පෝච්චියක් තෝරන්න:'),
                style: const TextStyle(
                    color: Color(0xFF1B5E20),
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _pots.asMap().entries.map((entry) {
                final idx = entry.key;
                final pot = entry.value;
                return _buildSelectionCard(
                    pot, () => _onPotSelected(pot), size, key: _cardKeys[idx]);
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_currentStep == 2) {
      return Column(
        children: [
          if (AvuruduTeacherGuideConfig.showActivityText) ...[
            Text(
                ThemeLocalizer.translate(
                    'plant_choose_plant', '🌱 පැළයක් තෝරන්න:'),
                style: const TextStyle(
                    color: Color(0xFF1B5E20),
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _plants.asMap().entries.map((entry) {
                final idx = entry.key;
                final plant = entry.value;
                return _buildSelectionCard(
                    plant, () => _onPlantSelected(plant), size, key: _cardKeys[idx]);
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_currentStep == 3) {
      return Column(
        children: [
          if (AvuruduTeacherGuideConfig.showActivityText) ...[
            Text(
                ThemeLocalizer.translate(
                    'plant_choose_tool', '⛏️ වළ හාරන්න උදැල්ල තෝරන්න:'),
                style: const TextStyle(
                    color: Color(0xFF1B5E20),
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _tools.asMap().entries.map((entry) {
                final idx = entry.key;
                final tool = entry.value;
                final bool isCorrect = tool['isCorrect'] as bool;
                final bool isBlocked = _isNarrating && !isCorrect;
                return IgnorePointer(
                  ignoring: isBlocked,
                  child: Opacity(
                    opacity: isBlocked ? 0.35 : 1.0,
                    child: _buildSelectionCard(
                        tool, () => _onToolSelected(tool), size, key: _cardKeys[idx]),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else {
      // Step 4: Celebration proceed button
      if (!_isCompleted) {
        return AvuruduTeacherGuideConfig.showActivityText
            ? Center(
                child: Text(
                  ThemeLocalizer.translate(
                      'plant_done_label', '🎉 පැළය සිටුවා අවසන්!'),
                  style: const TextStyle(
                    color: Color(0xFF1B5E20),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : const SizedBox.shrink();
      }
      return Center(
        child: ScaleTransition(
          scale: _successAnim,
          child: SizedBox(
            width: AvuruduTeacherGuideConfig.showActivityText
                ? double.infinity
                : 72,
            height: 56,
            child: ElevatedButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AvuruduCompletionScreen(
                    completedActivity: widget.activity,
                    module: widget.module,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[500],
                foregroundColor: const Color(0xFF1B5E20),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                elevation: 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: AvuruduTeacherGuideConfig.showActivityText
                  ? Text(
                      ThemeLocalizer.translate(
                          'great_next', 'නියමයි! ඊළඟට යමු 🎉'),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    )
                  : const Icon(Icons.arrow_forward_rounded, size: 28),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildSelectionCard(
      Map<String, dynamic> item, VoidCallback onTap, Size size, {Key? key}) {
    final cardContent = Container(
      width: size.width * 0.21,
      height: size.width * 0.21,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.green.shade200,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade900.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      alignment: Alignment.center,
      child: item.containsKey('image')
          ? Image(
              image: AppAssets.image(item['image'] as String),
              width: size.width * 0.14,
              fit: BoxFit.contain)
          : Text(
              item['emoji'] as String,
              style: const TextStyle(fontSize: 48),
            ),
    );

    return Draggable<Map<String, dynamic>>(
      data: item,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: 0.8,
          child: SizedBox(
            width: size.width * 0.21,
            height: size.width * 0.21,
            child: cardContent,
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: cardContent,
      ),
      child: GestureDetector(
        key: key,
        onTap: onTap,
        child: cardContent,
      ),
    );
  }
}
