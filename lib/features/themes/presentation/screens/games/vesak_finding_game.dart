import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';

import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../../../../core/assets/app_assets.dart';

class HiddenItem {
  final String emoji;
  final String name;
  final Offset position; // 0.0 to 1.0 for x and y
  bool isFound;

  HiddenItem({
    required this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class VesakFindingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakFindingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakFindingGame> createState() => _VesakFindingGameState();
}

class _VesakFindingGameState extends State<VesakFindingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
      await _audioPlayer.play(AppAssets.audioSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
  }
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<HiddenItem> _items = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      final size = MediaQuery.of(context).size;
      _initPositions(size);
      
      List<Alignment> alignments = [];
      for(var item in _items) {
          // left: dx * (size.width - 100)
          // top: dy * (size.height * 0.5)
          double px = item.position.dx * (size.width - 100) + 20; // + padding/offset
          double py = item.position.dy * (size.height * 0.5) + 20; 
          double ax = (px - (size.width/2)) / (size.width/2);
          double ay = (py - (size.height/2)) / (size.height/2);
          alignments.add(Alignment(ax, ay));
      }

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.magnifyingGlass,
        start: alignments.isNotEmpty ? alignments[0] : Alignment.center,
        end: alignments.isNotEmpty ? alignments.last : Alignment.center,
        targets: alignments,
      );
    });
    _playAudio('audio/themes/vesak_finding_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Hardcode some decent scattered positions so they don't overlap too much
    _items = [
      HiddenItem(emoji: '🌸', name: 'මල්', position: const Offset(0.2, 0.3)),
      HiddenItem(emoji: '🕯️', name: 'පහන', position: const Offset(0.7, 0.4)),
      HiddenItem(
          emoji: '📿', name: 'නවගුණවැල', position: const Offset(0.3, 0.7)),
      HiddenItem(
          emoji: '📖', name: 'පිරිත් පොත', position: const Offset(0.8, 0.8)),
    ];
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      return 'සුපිරි! ඔයා හැම දෙයක්ම හොයාගත්තා.';
    }
    return 'වෙසක් රාත්‍රියේ හැංගිලා තියෙන දේවල් හොයමු.';
  }

  void _onItemTap(HiddenItem item) {
    if (item.isFound) return;

    setState(() {
      item.isFound = true;
    });

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      _playAudio('audio/themes/vesak_finding_correct.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      _playAudio('audio/themes/vesak_finding_correct.mp3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _items.every((i) => i.isFound);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: "", // Textless
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: Stack(
        children: [
          const Positioned.fill(
            child: VesakMagicalBackground(),
          ),
          SafeArea(
          child: Column(
            children: [
              // --- Instruction Card Removed ---

              // --- Progress indicator / Target items ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFFB703),
                      width: 5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFFD49702),
                        offset: Offset(0, 5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _items.map((item) {
                      return Opacity(
                        opacity: item.isFound ? 1.0 : 0.3,
                        child: Text(item.emoji,
                            style: const TextStyle(fontSize: 32)),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // --- Game Area ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox.expand(
                    child: Stack(
                      children: [
                        Positioned.fill(child: const SizedBox()),
                        // Draw some decorative background elements (stars)
                        ...List.generate(20, (index) {
                          final random = Random(index);
                          return Positioned(
                            left: random.nextDouble() * size.width,
                            top: random.nextDouble() * size.height * 0.6,
                            child: Opacity(
                              opacity: random.nextDouble() * 0.5 + 0.1,
                              child: const Text('✨',
                                  style: TextStyle(fontSize: 10)),
                            ),
                          );
                        }),

                        // Draw big trees or silhouettes so things can "hide"
                        Positioned(
                          left: -20,
                          bottom: 0,
                          child: Opacity(
                            opacity: 0.2,
                            child: Text('🌳',
                                style: TextStyle(
                                    fontSize: 150, color: Colors.black)),
                          ),
                        ),
                        Positioned(
                          right: -30,
                          bottom: 50,
                          child: Opacity(
                            opacity: 0.2,
                            child: Text('🌲',
                                style: TextStyle(
                                    fontSize: 120, color: Colors.black)),
                          ),
                        ),

                        // Hidden Items
                        ..._items.map((item) {
                          return Positioned(
                            left: item.position.dx *
                                (size.width - 100), // padding
                            top: item.position.dy *
                                (size.height * 0.5), // safe bounds
                            child: GestureDetector(
                              onTap: () => _onItemTap(item),
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 500),
                                opacity: item.isFound
                                    ? 1.0
                                    : 0.8, // Slightly dim when hidden
                                child: AnimatedScale(
                                  scale: item.isFound ? 1.3 : 1.0,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.elasticOut,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: item.isFound
                                        ? BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFFD166)
                                                    .withValues(alpha: 0.8),
                                                blurRadius: 20,
                                                spreadRadius: 5,
                                              )
                                            ],
                                          )
                                        : null, // No background when hiding
                                    child: Text(item.emoji,
                                        style: const TextStyle(fontSize: 45)),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ),

              // --- Bottom Action ---
              if (isCompleted)
                Stack(
                  children: [
                    AutoNavigateOverlay(
                        activity: widget.activity, module: widget.module),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ScaleTransition(
                        scale: _successAnim,
                        child: SizedBox(
                          width: double.infinity,
                          child: _Vesak3DButton(
                            onTap: () {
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
                            },
                            backgroundColor: const Color(0xFFFFB703),
                            borderColor: const Color(0xFF2EC4B6),
                            shadowColor: const Color(0xFF1B8278),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.star_rounded, size: 24, color: Color(0xFF1E1B4B)),
                                  SizedBox(width: 8),
                                  Text('ඊළඟට',
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E1B4B))),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
              if (!isCompleted)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: IconButton(
                    onPressed: () => _playAudio('audio/themes/vesak_finding_prompt.mp3'),
                    icon: const Icon(Icons.replay_rounded, size: 40,),
                    color: Colors.white,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black45,
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
      )),
    );
  }
}

class _Vesak3DButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;

  const _Vesak3DButton({
    required this.child,
    required this.onTap,
    this.backgroundColor = const Color(0xFFFFB703),
    this.borderColor = const Color(0xFF2EC4B6),
    this.shadowColor = const Color(0xFF1B8278),
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyThemeOptionCard(
      accentColor: borderColor,
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }
}


