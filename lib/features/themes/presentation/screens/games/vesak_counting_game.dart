import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../../../../core/assets/app_assets.dart';

class VesakCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakCountingGame> createState() => _VesakCountingGameState();
}

class _VesakCountingGameState extends State<VesakCountingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
      if (ThemeSounds.isEnglish) {
        await ThemeSounds.play(path);
        return;
      }
      await _audioPlayer.play(AppAssets.audioSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
  }

  final int targetCount = 5;
  Set<int> _countedLanterns = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _sparkleCtrl;

  List<Offset> _lanternPositions = [];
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
      for (var pos in _lanternPositions) {
        double cx = pos.dx + 40;
        double cy = pos.dy + 60;
        double ax = (cx - (size.width / 2)) / (size.width / 2);
        double ay = (cy - (size.height / 2)) / (size.height / 2);
        alignments.add(Alignment(ax, ay));
      }

      showAvuruduTeacherGuide(
        context,
        start: alignments.isNotEmpty ? alignments[0] : Alignment.center,
        end: alignments.isNotEmpty ? alignments.last : Alignment.center,
        targets: alignments,
      );
    });
    _playAudio('audio/themes/vesak_counting_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _sparkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;
    final random = Random(42);
    final double stackWidth = size.width - 32;
    final double minX = 45;
    final double maxX = stackWidth - 45;
    final double step = (maxX - minX) / (targetCount - 1);

    for (int i = 0; i < targetCount; i++) {
      double centerX = minX + i * step + (random.nextDouble() * 16 - 8);
      double x = centerX - 40;
      double y = 30 + random.nextDouble() * 120;
      _lanternPositions.add(Offset(x, y));
    }
  }

  void _tapLantern(int index) {
    if (_countedLanterns.contains(index)) return;
    if (_countedLanterns.length >= targetCount) return;

    setState(() {
      _countedLanterns.add(index);
    });

    if (_countedLanterns.length == targetCount) {
      _playAudio('audio/themes/vesak_counting_complete.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _countedLanterns.length == targetCount;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: Stack(
          children: [
            const Positioned.fill(child: VesakMagicalBackground()),
            SafeArea(
              child: Column(
                children: [
                  // ── Cute Progress Bar ──────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 10.0),
                    child: VesakProgressBar(
                      total: targetCount,
                      filled: _countedLanterns.length,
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
                            // Background sparkles
                            AnimatedBuilder(
                              animation: _sparkleCtrl,
                              builder: (context, _) {
                                return SizedBox.expand(
                                  child: Stack(
                                    children: [
                                      Positioned.fill(child: const SizedBox()),
                                      ...List.generate(10, (index) {
                                        final rand = Random(index);
                                        final twinkle = sin(
                                            _sparkleCtrl.value * 2 * pi +
                                                rand.nextDouble() * 2 * pi);
                                        return Positioned(
                                          left:
                                              rand.nextDouble() * size.width,
                                          top: rand.nextDouble() *
                                              size.height *
                                              0.4,
                                          child: Opacity(
                                            opacity: 0.3 +
                                                (twinkle * 0.5 + 0.5) * 0.7,
                                            child: const Text('✨',
                                                style: TextStyle(fontSize: 12)),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                );
                              },
                            ),

                            // Swaying Lanterns
                            ...List.generate(_lanternPositions.length,
                                (index) {
                              final pos = _lanternPositions[index];
                              final isCounted =
                                  _countedLanterns.contains(index);

                              return Positioned(
                                left: pos.dx,
                                top: 0,
                                width: 80,
                                height: pos.dy + 125,
                                child: AnimatedBuilder(
                                  animation: _sparkleCtrl,
                                  builder: (context, child) {
                                    final sway = 0.04 *
                                        sin(_sparkleCtrl.value * 2 * pi +
                                            index * 1.6);
                                    final pulseValue = 1.0 +
                                        0.15 *
                                            sin(_sparkleCtrl.value * 2 * pi +
                                                index * 2.0);

                                    return Transform.rotate(
                                      angle: sway,
                                      origin: const Offset(40, 0),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          // Thread
                                          Positioned(
                                            left: 39,
                                            top: 0,
                                            width: 2,
                                            height: pos.dy + 12,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withValues(alpha: 0.35),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 1,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          // Lantern
                                          Positioned(
                                            left: 0,
                                            top: pos.dy,
                                            width: 80,
                                            height: 120,
                                            child: GestureDetector(
                                              onTap: () => _tapLantern(index),
                                              child: AnimatedScale(
                                                scale: isCounted ? 1.18 : 1.0,
                                                duration: const Duration(
                                                    milliseconds: 350),
                                                curve: Curves.elasticOut,
                                                child: Stack(
                                                  alignment: Alignment.center,
                                                  clipBehavior: Clip.none,
                                                  children: [
                                                    // Glow ring when counted
                                                    if (isCounted)
                                                      Positioned.fill(
                                                        child: DecoratedBox(
                                                          decoration: BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: kVesakGold.withValues(alpha: 0.6),
                                                                blurRadius: 24,
                                                                spreadRadius: 8,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    VesakLantern(
                                                      isLit: isCounted,
                                                      index: index,
                                                      glowPulse: pulseValue,
                                                    ),
                                                    // Count badge
                                                    if (isCounted)
                                                      Positioned(
                                                        top: -18,
                                                        child:
                                                            TweenAnimationBuilder<
                                                                double>(
                                                          tween: Tween(
                                                              begin: 0.0,
                                                              end: 1.0),
                                                          duration:
                                                              const Duration(
                                                                  milliseconds:
                                                                      500),
                                                          curve: Curves
                                                              .easeOutBack,
                                                          builder: (context,
                                                              value, child) {
                                                            return Transform
                                                                .translate(
                                                              offset: Offset(
                                                                  0,
                                                                  -10 * value),
                                                              child: Opacity(
                                                                opacity: value
                                                                    .clamp(0.0,
                                                                        1.0),
                                                                child: child,
                                                              ),
                                                            );
                                                          },
                                                          child: Container(
                                                            width: 32,
                                                            height: 32,
                                                            decoration:
                                                                const BoxDecoration(
                                                              color: kVesakGold,
                                                              shape: BoxShape
                                                                  .circle,
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: kVesakGoldDeep,
                                                                  blurRadius: 0,
                                                                  offset:
                                                                      Offset(
                                                                          0, 3),
                                                                ),
                                                              ],
                                                            ),
                                                            child: Center(
                                                              child: Text(
                                                                '${_countedLanterns.toList().indexOf(index) + 1}',
                                                                style:
                                                                    const TextStyle(
                                                                  color: kVesakDeepBlue,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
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
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              );
                            }),

                            // Completion burst overlay
                            if (isCompleted)
                              const Positioned.fill(
                                  child: VesakCompletionBurst()),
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
                                  module: widget.module),
                              ScaleTransition(
                                scale: _successAnim,
                                child: VesakNextButton(
                                  onTap: () {
                                    final nav = Navigator.of(context);
                                    Future.delayed(
                                        const Duration(seconds: 4), () {
                                      if (mounted) {
                                        nav.pushReplacement(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AvuruduCompletionScreen(
                                              completedActivity:
                                                  widget.activity,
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
                              onTap: () => _playAudio(
                                  'audio/themes/vesak_counting_prompt.mp3'),
                              child: VesakHoverFloat(
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: kVesakTeal,
                                    border: Border.all(
                                        color: Colors.white, width: 3),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: kVesakTealDeep,
                                          blurRadius: 0,
                                          offset: Offset(0, 4))
                                    ],
                                  ),
                                  child: const Icon(Icons.volume_up_rounded,
                                      color: Colors.white, size: 30),
                                ),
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
    );
  }
}

// ── VesakLantern (CustomPaint — unchanged, already excellent) ────────────────
class VesakLantern extends StatelessWidget {
  final bool isLit;
  final int index;
  final double glowPulse;

  const VesakLantern({
    super.key,
    required this.isLit,
    required this.index,
    this.glowPulse = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColors(index);
    return SizedBox(
      width: 80,
      height: 120,
      child: CustomPaint(
        painter: VesakLanternPainter(
          isLit: isLit,
          primaryColor: colors[0],
          secondaryColor: colors[1],
          frillColor: colors[2],
          glowPulse: glowPulse,
        ),
      ),
    );
  }

  List<Color> _getColors(int index) {
    switch (index % 5) {
      case 0:
        return [Colors.pinkAccent, Colors.yellow, Colors.pink.shade300];
      case 1:
        return [Colors.cyan, Colors.yellowAccent, Colors.cyan.shade300];
      case 2:
        return [Colors.orange, Colors.yellowAccent, Colors.orangeAccent];
      case 3:
        return [Colors.purpleAccent, Colors.pinkAccent, Colors.purple.shade300];
      case 4:
      default:
        return [Colors.lightGreen, Colors.amber, Colors.greenAccent];
    }
  }
}

class VesakLanternPainter extends CustomPainter {
  final bool isLit;
  final Color primaryColor;
  final Color secondaryColor;
  final Color frillColor;
  final double glowPulse;

  VesakLanternPainter({
    required this.isLit,
    required this.primaryColor,
    required this.secondaryColor,
    required this.frillColor,
    required this.glowPulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, 40);

    if (isLit) {
      final double radius = 48.0 * glowPulse;
      final double opacity = (0.75 * (2.0 - glowPulse)).clamp(0.2, 0.9);
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.yellow.withValues(alpha: opacity),
            Colors.yellow.withValues(alpha: opacity * 0.3),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(center, radius * 0.9, glowPaint);

      final flamePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            Colors.yellowAccent.withValues(alpha: 0.9),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 9))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(center, 9, flamePaint);
    }

    final borderPaint = Paint()
      ..color =
          isLit ? Colors.white.withValues(alpha: 0.9) : Colors.black87
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final topPoint = Offset(w / 2, 12);
    final bottomPoint = Offset(w / 2, 68);
    final leftPoint = Offset(15, 40);
    final rightPoint = Offset(w - 15, 40);
    final topLeftOuter = Offset(10, 20);
    final topRightOuter = Offset(w - 10, 20);
    final bottomLeftOuter = Offset(10, 60);
    final bottomRightOuter = Offset(w - 10, 60);

    void drawPanel(Offset p1, Offset p2, Offset p3, Color color) {
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();
      canvas.drawPath(
          path,
          Paint()
            ..color = isLit
                ? color.withValues(alpha: 0.9)
                : color.withValues(alpha: 0.65)
            ..style = PaintingStyle.fill);
      canvas.drawPath(path, borderPaint);
    }

    drawPanel(topPoint, topLeftOuter, leftPoint, secondaryColor);
    drawPanel(topPoint, topRightOuter, rightPoint, secondaryColor);
    drawPanel(bottomPoint, bottomLeftOuter, leftPoint, secondaryColor);
    drawPanel(bottomPoint, bottomRightOuter, rightPoint, secondaryColor);
    drawPanel(topPoint, leftPoint, center, primaryColor.withValues(alpha: 0.85));
    drawPanel(topPoint, rightPoint, center, primaryColor);
    drawPanel(bottomPoint, leftPoint, center, primaryColor.withValues(alpha: 0.85));
    drawPanel(bottomPoint, rightPoint, center, primaryColor);

    final frillPaint = Paint()
      ..color = isLit
          ? frillColor.withValues(alpha: 0.85)
          : frillColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final double frillStartY = bottomPoint.dy;
    final double frillEndY = h - 10;

    void drawRibbon(double startX, double width, double endY) {
      final path = Path()
        ..moveTo(startX, frillStartY)
        ..lineTo(startX + width, frillStartY)
        ..quadraticBezierTo(startX + width + 3,
            frillStartY + (endY - frillStartY) / 2, startX + width, endY)
        ..lineTo(startX, endY)
        ..quadraticBezierTo(
            startX - 3, frillStartY + (endY - frillStartY) / 2, startX, frillStartY)
        ..close();
      canvas.drawPath(path, frillPaint);
      canvas.drawPath(path, borderPaint);
    }

    drawRibbon(w / 2 - 6, 4, frillEndY - 5);
    drawRibbon(w / 2 - 1, 4, frillEndY);
    drawRibbon(w / 2 + 4, 4, frillEndY - 5);

    final double sideFrillEndY = frillStartY + 20;

    void drawSideRibbon(
        double startX, double startY, double width, double endY) {
      final path = Path()
        ..moveTo(startX, startY)
        ..lineTo(startX + width, startY)
        ..lineTo(startX + width, endY)
        ..lineTo(startX, endY)
        ..close();
      canvas.drawPath(path, frillPaint);
      canvas.drawPath(path, borderPaint);
    }

    drawSideRibbon(leftPoint.dx - 2, leftPoint.dy, 3, sideFrillEndY);
    drawSideRibbon(leftPoint.dx + 2, leftPoint.dy, 3, sideFrillEndY - 4);
    drawSideRibbon(rightPoint.dx - 4, rightPoint.dy, 3, sideFrillEndY - 4);
    drawSideRibbon(rightPoint.dx, rightPoint.dy, 3, sideFrillEndY);
  }

  @override
  bool shouldRepaint(covariant VesakLanternPainter oldDelegate) {
    return oldDelegate.isLit != isLit ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.frillColor != frillColor ||
        oldDelegate.glowPulse != glowPulse;
  }
}
