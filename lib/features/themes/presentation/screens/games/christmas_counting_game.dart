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
import 'dart:math' as math;
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/christmas_game_kit.dart';

class ChristmasCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasCountingGame> createState() => _ChristmasCountingGameState();
}

class _ChristmasCountingGameState extends State<ChristmasCountingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final int targetCount = 6;
  final Set<int> _countedGifts = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // To store random positions for gifts
  final List<Offset> _giftPositions = [];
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
        guideType: TeacherGuideType.pointer,
        start: const Alignment(-0.45, -0.12),
        end: const Alignment(0.45, 0.32),
        targets: const [
          Alignment(-0.45, -0.12),
          Alignment(0.0, 0.10),
          Alignment(0.45, 0.32),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_counting_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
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

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Hand-picked non-overlapping positions to distribute the 6 gifts nicely
    _giftPositions.addAll(const [
      Offset(0.12, 0.15),
      Offset(0.68, 0.15),
      Offset(0.40, 0.30),
      Offset(0.12, 0.50),
      Offset(0.68, 0.50),
      Offset(0.40, 0.65),
    ]);
  }

  void _tapGift(int index) {
    if (_countedGifts.contains(index)) return;
    if (_countedGifts.length >= targetCount) return;

    setState(() {
      _countedGifts.add(index);
    });

    if (_countedGifts.length == targetCount) {
      ThemeSounds.play('audio/themes/christmas_counting_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/christmas_counting_correct.mp3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _countedGifts.length == targetCount;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: "", // Removed text for cleaner kids UI
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: ChristmasBackground(
          child: SafeArea(
            child: Column(
              children: [
                // ── Cute Progress Bar ──────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 10.0),
                  child: ChristmasProgressBar(
                    total: targetCount,
                    filled: _countedGifts.length,
                  ),
                ),

                // ── Game Area ──────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox.expand(
                      child: Stack(
                        children: [
                          Positioned.fill(child: const SizedBox()),

                          // Gifts
                          ...List.generate(_giftPositions.length, (index) {
                            final pos = _giftPositions[index];
                            final isCounted = _countedGifts.contains(index);

                            return Positioned(
                              left: pos.dx * (size.width - 100),
                              top: pos.dy * (size.height * 0.5),
                              child: ChristmasHoverFloat(
                                amplitude: 4.0,
                                delay: Duration(milliseconds: index * 200),
                                child: AnimatedScale(
                                  scale: isCounted ? 1.15 : 1.0,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.elasticOut,
                                  child: ChristmasPulseGlow(
                                    active: isCounted,
                                    color: kChristmasTeal,
                                    borderRadius: 40,
                                    child: ChristmasGlassOption(
                                      accent: isCounted
                                          ? kChristmasGreen
                                          : kChristmasRed,
                                      radius: 40, // Perfect circle shape
                                      onTap: () => _tapGift(index),
                                      padding: EdgeInsets.zero,
                                      child: SizedBox(
                                        width: 80,
                                        height: 80,
                                        child: Center(
                                          child: Stack(
                                            alignment: Alignment.center,
                                            clipBehavior: Clip.none,
                                            children: [
                                              Opacity(
                                                opacity: isCounted ? 0.4 : 1.0,
                                                child: const Text('🎁',
                                                    style: TextStyle(
                                                        fontSize: 44)),
                                              ),
                                              if (isCounted)
                                                Positioned(
                                                  top: -15,
                                                  child:
                                                      TweenAnimationBuilder<
                                                          double>(
                                                    tween: Tween(
                                                        begin: 0.0, end: 1.0),
                                                    duration: const Duration(
                                                        milliseconds: 500),
                                                    curve: Curves.easeOutBack,
                                                    builder: (context, value,
                                                        child) {
                                                      return Transform
                                                          .translate(
                                                        offset: Offset(
                                                            0, -10 * value),
                                                        child: Opacity(
                                                          opacity: value
                                                              .clamp(0.0, 1.0),
                                                          child: child,
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      width: 32,
                                                      height: 32,
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: kChristmasGold,
                                                        shape: BoxShape.circle,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color:
                                                                kChristmasGoldDeep,
                                                            blurRadius: 0,
                                                            offset:
                                                                Offset(0, 3),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          '${_countedGifts.toList().indexOf(index) + 1}',
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                kChristmasDarkText,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            fontSize: 14,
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
                                  ),
                                ),
                              ),
                            );
                          }),

                          // Success Burst
                          if (isCompleted)
                            const Positioned.fill(
                              child: ChristmasCompletionBurst(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Bottom Controls ────────────────────────────────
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
                                'audio/themes/christmas_counting_prompt.mp3'),
                            child: ChristmasHoverFloat(
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: kChristmasGreen,
                                  border: Border.all(
                                      color: Colors.white, width: 3),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: kChristmasGreenDeep,
                                      blurRadius: 0,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 30,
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
