import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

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
  final int targetCount = 6;
  Set<int> _countedGifts = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // To store random positions for gifts
  List<Offset> _giftPositions = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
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
    _successCtrl.dispose();
    super.dispose();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;
    final random = Random(123);

    // Distribute gifts around the screen
    for (int i = 0; i < targetCount; i++) {
      double x = 0.1 + random.nextDouble() * 0.7;
      double y = 0.15 + random.nextDouble() * 0.6;
      _giftPositions.add(Offset(x, y));
    }
  }

  String get _speechText {
    if (_countedGifts.length == targetCount) {
      return 'සුපිරි! තෑගි ඔක්කොම ගණන් කළා.';
    }
    return widget.activity.voicePrompt;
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
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Top Progress Bar ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(targetCount, (index) {
                        bool filled = index < _countedGifts.length;
                        return Icon(
                          filled ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: filled ? const Color(0xFFFFD166) : Colors.white38,
                          size: 34,
                        );
                      }),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24, width: 1.5),
                      ),
                      child: Text(
                        '🎁 ${_countedGifts.length} / $targetCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_counting_prompt.mp3'),
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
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

                        // Gifts
                        ...List.generate(_giftPositions.length, (index) {
                          final pos = _giftPositions[index];
                          final isCounted = _countedGifts.contains(index);

                          return Positioned(
                            left: pos.dx * (size.width - 100),
                            top: pos.dy * (size.height * 0.5),
                            child: GestureDetector(
                              onTap: () => _tapGift(index),
                              child: AnimatedScale(
                                scale: isCounted ? 1.25 : 1.0,
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.elasticOut,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Premium frosted glass ornament card around gift
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: isCounted
                                            ? Colors.white.withValues(alpha: 0.12)
                                            : Colors.white.withValues(alpha: 0.2),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isCounted
                                              ? const Color(0xFFFFD166).withValues(alpha: 0.4)
                                              : Colors.white.withValues(alpha: 0.4),
                                          width: 3.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: isCounted
                                                ? Colors.transparent
                                                : const Color(0xFFFFD166).withValues(alpha: 0.2),
                                            blurRadius: 12,
                                            spreadRadius: 1,
                                          )
                                        ],
                                      ),
                                      child: Center(
                                        child: Opacity(
                                          opacity: isCounted ? 0.4 : 1.0,
                                          child: const Text('🎁', style: TextStyle(fontSize: 46)),
                                        ),
                                      ),
                                    ),
                                    if (isCounted)
                                      Positioned(
                                        top: -6,
                                        right: -6,
                                        child: Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFD166),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 2),
                                            boxShadow: const [
                                              BoxShadow(color: Colors.black26, blurRadius: 4)
                                            ],
                                          ),
                                          child: Text(
                                            '${_countedGifts.toList().indexOf(index) + 1}',
                                            style: const TextStyle(
                                              color: Color(0xFF49111C),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // Success Overlay
                        if (isCompleted)
                          AutoNavigateOverlay(
                            activity: widget.activity,
                            module: widget.module,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
