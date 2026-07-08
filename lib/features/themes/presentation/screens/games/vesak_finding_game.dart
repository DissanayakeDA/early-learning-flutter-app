import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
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
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.55, -0.20),
        end: const Alignment(0.60, 0.48),
        targets: const [
          Alignment(-0.55, -0.20),
          Alignment(0.35, -0.05),
          Alignment(-0.25, 0.38),
          Alignment(0.60, 0.48),
        ],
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
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F172A), // Very dark blue/black for night
              Color(0xFF1E1B4B),
              Color(0xFF312E81),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _playAudio('audio/themes/vesak_finding_prompt.mp3'),
                        child: Image(image: AppAssets.image('assets/images/items_and_objects/fairy_guide.png'),
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
_speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1B4B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Progress indicator / Target items ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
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
                          child: ElevatedButton.icon(
                            onPressed: () {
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
                            icon: const Icon(Icons.star_rounded, size: 24),
                            label: const Text('ඊළඟට',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD166),
                              foregroundColor: const Color(0xFF1E1B4B),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              elevation: 8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
