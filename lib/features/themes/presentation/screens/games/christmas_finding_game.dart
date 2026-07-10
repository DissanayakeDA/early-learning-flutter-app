import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/christmas_game_kit.dart';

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

class ChristmasFindingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasFindingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasFindingGame> createState() => _ChristmasFindingGameState();
}

class _ChristmasFindingGameState extends State<ChristmasFindingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.magnifyingGlass,
        start: const Alignment(-0.50, -0.22),
        end: const Alignment(0.55, 0.42),
        targets: const [
          Alignment(-0.50, -0.22),
          Alignment(0.35, -0.02),
          Alignment(-0.15, 0.35),
          Alignment(0.55, 0.42),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_finding_prompt.mp3');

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

    // Hardcode scattered positions
    _items = [
      HiddenItem(emoji: '🎁', name: 'තෑග්ග', position: const Offset(0.2, 0.45)),
      HiddenItem(emoji: '⭐', name: 'තරුව', position: const Offset(0.78, 0.22)),
      HiddenItem(emoji: '🔔', name: 'සීනුව', position: const Offset(0.35, 0.72)),
      HiddenItem(emoji: '🧦', name: 'මේස්', position: const Offset(0.72, 0.62)),
    ];
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    super.dispose();
  }

  void _onItemTap(HiddenItem item) {
    if (item.isFound) return;

    setState(() {
      item.isFound = true;
    });

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      ThemeSounds.play('audio/themes/christmas_finding_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.playCorrectVoice();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _items.every((i) => i.isFound);
    final foundCount = _items.where((i) => i.isFound).length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: ChristmasBackground(
          child: SafeArea(
            child: Column(
              children: [
                // ── Progress indicator / Target items ────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: christmasGlassCard(
                    borderColor: kChristmasGold,
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _items.map((item) {
                        return AnimatedScale(
                          scale: item.isFound ? 1.2 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.elasticOut,
                          child: Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    item.isFound ? kChristmasTeal : Colors.white24,
                                width: 3,
                              ),
                              color: item.isFound
                                  ? kChristmasTeal.withOpacity(0.2)
                                  : Colors.white10,
                              boxShadow: item.isFound
                                  ? [
                                      BoxShadow(
                                        color: kChristmasTeal.withOpacity(0.5),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      )
                                    ]
                                  : [],
                            ),
                            child: Center(
                              child: Opacity(
                                opacity: item.isFound ? 1.0 : 0.35,
                                child: Text(item.emoji,
                                    style: const TextStyle(fontSize: 34)),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // ── Game Area ──────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: christmasGlassCard(
                      borderColor: kChristmasGreen,
                      padding: EdgeInsets.zero,
                      child: SizedBox.expand(
                        child: Stack(
                          children: [
                            // Background Deco Elements
                            Positioned(
                              left: -10,
                              bottom: 20,
                              child: Opacity(
                                opacity: 0.22,
                                child: const Text('🛋️',
                                    style: TextStyle(fontSize: 120)),
                              ),
                            ),
                            Positioned(
                              right: -10,
                              bottom: 80,
                              child: Opacity(
                                opacity: 0.22,
                                child: const Text('🎄',
                                    style: TextStyle(fontSize: 150)),
                              ),
                            ),
                            Positioned(
                              left: 50,
                              top: 20,
                              child: Opacity(
                                opacity: 0.22,
                                child: const Text('🖼️',
                                    style: TextStyle(fontSize: 80)),
                               ),
                            ),

                            // Hidden Items
                            ..._items.map((item) {
                              return Positioned(
                                left: item.position.dx * (size.width - 120),
                                top: item.position.dy * (size.height * 0.45),
                                child: GestureDetector(
                                  onTap: () => _onItemTap(item),
                                  child: item.isFound
                                      ? TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          duration: const Duration(
                                              milliseconds: 400),
                                          curve: Curves.elasticOut,
                                          builder: (context, value, child) {
                                            return Transform.scale(
                                              scale: value,
                                              child: child,
                                            );
                                          },
                                          child: ChristmasPulseGlow(
                                            active: true,
                                            color: kChristmasTeal,
                                            borderRadius: 20,
                                            child: Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: kChristmasTeal
                                                    .withOpacity(0.25),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                    color: kChristmasTeal,
                                                    width: 3),
                                              ),
                                              child: Text(item.emoji,
                                                  style: const TextStyle(
                                                      fontSize: 48)),
                                            ),
                                          ),
                                        )
                                      : ChristmasHoverFloat(
                                          amplitude: 5,
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              color:
                                                  Colors.black.withOpacity(0.3),
                                              border: Border.all(
                                                  color: Colors.white24,
                                                  width: 2),
                                            ),
                                            child: Opacity(
                                              opacity: 0.6,
                                              child: Text(item.emoji,
                                                  style: const TextStyle(
                                                      fontSize: 42)),
                                            ),
                                          ),
                                        ),
                                ),
                              );
                            }).toList(),

                            // Success Overlay Burst
                            if (isCompleted)
                              const Positioned.fill(
                                child: ChristmasCompletionBurst(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Bottom action controls ─────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: isCompleted
                      ? Stack(
                          children: [
                            AutoNavigateOverlay(
                              activity: widget.activity,
                              module: widget.module,
                            ),
                            ScaleTransition(
                              scale: _successAnim,
                              child: ChristmasNextButton(
                                onTap: () {
                                  final nav = Navigator.of(context);
                                  Future.delayed(const Duration(seconds: 4),
                                      () {
                                    if (mounted) {
                                      nav.pushReplacement(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AvuruduCompletionScreen(
                                            completedActivity: widget.activity,
                                            module: widget.module,
                                          ),
                                        ),
                                      );
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: GestureDetector(
                            onTap: () => ThemeSounds.play(
                                'audio/themes/christmas_finding_prompt.mp3'),
                            child: ChristmasHoverFloat(
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: kChristmasGreen,
                                  border: Border.all(
                                      color: Colors.white, width: 3),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: kChristmasGreenDeep,
                                        blurRadius: 0,
                                        offset: Offset(0, 4))
                                  ],
                                ),
                                child: const Icon(
                                  Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 28,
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
      ),
    );
  }
}
