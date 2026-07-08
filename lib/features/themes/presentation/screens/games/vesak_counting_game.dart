import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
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
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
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

  // To store random positions for lanterns
  List<Offset> _lanternPositions = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.48, -0.10),
        end: const Alignment(0.48, 0.22),
        targets: const [
          Alignment(-0.48, -0.10),
          Alignment(0.0, 0.05),
          Alignment(0.48, 0.22),
        ],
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
    final random = Random(42); // Seed for consistent layout

    // Spacing lanterns inside the stack width: size.width - 32
    final double stackWidth = size.width - 32;
    // We want centers to be between 45 and stackWidth - 45
    final double minX = 45;
    final double maxX = stackWidth - 45;
    final double step = (maxX - minX) / (targetCount - 1);

    for (int i = 0; i < targetCount; i++) {
      // Calculate center X with a small random jitter to make it look natural
      double centerX = minX + i * step + (random.nextDouble() * 16 - 8);
      double x = centerX - 40; // left position for 80px width
      
      // y is height from the top of the Stack (ceiling).
      // Vary y between 30 and 150 pixels.
      double y = 30 + random.nextDouble() * 120;
      _lanternPositions.add(Offset(x, y));
    }
  }

  String get _speechText {
    if (_countedLanterns.length == targetCount) {
      return 'සුපිරි! වෙසක් කූඩු ගණන් කළා.';
    }
    return 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු.';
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
    } else {
      // Remaining silent on intermediate taps to avoid robotic TTS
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
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AppAssets.image('assets/images/home_games/living_room_bg_new.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: Colors.black.withValues(alpha: 0.55), // Translucent dark overlay for cozy night room interior
          child: SafeArea(
            child: Column(
              children: [
                // --- Top Progress Bar ---
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(targetCount, (index) {
                          bool filled = index < _countedLanterns.length;
                          return Icon(
                            filled
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color:
                                filled ? const Color(0xFFFFD166) : Colors.white54,
                            size: 32,
                          );
                        }),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'කූඩු: ${_countedLanterns.length} / $targetCount',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

                // --- Instruction Card ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E7),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: const Color(0xFFFFD166), width: 3),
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
                          onTap: () => _playAudio('audio/themes/vesak_counting_prompt.mp3'),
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
                              color: Color(0xFF2B2D42),
                            ),
                          ),
                        ),
                      ],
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
                                        left: rand.nextDouble() * size.width,
                                        top:
                                            rand.nextDouble() * size.height * 0.4,
                                        child: Opacity(
                                          opacity:
                                              0.3 + (twinkle * 0.5 + 0.5) * 0.7,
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

                          // Hanging Threads
                          ...List.generate(_lanternPositions.length, (index) {
                            final pos = _lanternPositions[index];
                            return Positioned(
                              left: pos.dx + 40, // Center of the 80px lantern
                              top: 0,
                              child: Container(
                                width: 2,
                                height: pos.dy + 12, // Extends to top point of lantern
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),

                          // Vesak Lanterns
                          ...List.generate(_lanternPositions.length, (index) {
                            final pos = _lanternPositions[index];
                            final isCounted = _countedLanterns.contains(index);

                            return Positioned(
                              left: pos.dx,
                              top: pos.dy,
                              child: GestureDetector(
                                onTap: () => _tapLantern(index),
                                child: AnimatedScale(
                                  scale: isCounted ? 1.15 : 1.0,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.elasticOut,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    clipBehavior: Clip.none,
                                    children: [
                                      VesakLantern(isLit: isCounted, index: index),
                                      if (isCounted)
                                        Positioned(
                                          top: -15,
                                          child: TweenAnimationBuilder<double>(
                                            tween: Tween(begin: 0.0, end: 1.0),
                                            duration:
                                                const Duration(milliseconds: 500),
                                            curve: Curves.easeOutBack,
                                            builder: (context, value, child) {
                                              return Transform.translate(
                                                offset: Offset(0, -10 * value),
                                                child: Opacity(
                                                  opacity: value.clamp(0.0, 1.0), // Clamped to fix crash
                                                  child: child,
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFF77F00),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                '${_countedLanterns.toList().indexOf(index) + 1}',
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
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
                        ],
                      ),
                    ),
                  ),
                ),

                // --- Bottom Controls ---
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: isCompleted
                      ? Stack(
                          children: [
                            AutoNavigateOverlay(
                                activity: widget.activity, module: widget.module),
                            ScaleTransition(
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
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFD166),
                                    foregroundColor: const Color(0xFF1D3557),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20)),
                                    elevation: 8,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _playAudio('audio/themes/vesak_counting_prompt.mp3'),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const Text('නැවත අහන්න',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.9),
                                foregroundColor: const Color(0xFF1D3557),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ],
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

// --- Traditional Sri Lankan Vesak Lantern Widget ---
class VesakLantern extends StatelessWidget {
  final bool isLit;
  final int index;

  const VesakLantern({
    super.key,
    required this.isLit,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColors(index);
    final primaryColor = colors[0];
    final secondaryColor = colors[1];
    final frillColor = colors[2];

    return SizedBox(
      width: 80,
      height: 120,
      child: CustomPaint(
        painter: VesakLanternPainter(
          isLit: isLit,
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
          frillColor: frillColor,
        ),
      ),
    );
  }

  List<Color> _getColors(int index) {
    // Beautiful, bright traditional color sets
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

  VesakLanternPainter({
    required this.isLit,
    required this.primaryColor,
    required this.secondaryColor,
    required this.frillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Center of the main diamond body
    final Offset center = Offset(w / 2, 40);

    // 1. Glow effect behind the lantern if lit
    if (isLit) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.yellow.withValues(alpha: 0.7),
            Colors.yellow.withValues(alpha: 0.2),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 45))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(center, 40, glowPaint);
    }

    final borderPaint = Paint()
      ..color = isLit ? Colors.white.withValues(alpha: 0.9) : Colors.black87
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Outer & Core coordinates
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
      
      final fillPaint = Paint()
        ..color = isLit ? color.withValues(alpha: 0.9) : color.withValues(alpha: 0.65)
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, borderPaint);
    }

    // Outer triangular segments
    drawPanel(topPoint, topLeftOuter, leftPoint, secondaryColor);
    drawPanel(topPoint, topRightOuter, rightPoint, secondaryColor);
    drawPanel(bottomPoint, bottomLeftOuter, leftPoint, secondaryColor);
    drawPanel(bottomPoint, bottomRightOuter, rightPoint, secondaryColor);

    // Core central diamond divided into 4 faces for 3D look
    drawPanel(topPoint, leftPoint, center, primaryColor.withValues(alpha: 0.85));
    drawPanel(topPoint, rightPoint, center, primaryColor);
    drawPanel(bottomPoint, leftPoint, center, primaryColor.withValues(alpha: 0.85));
    drawPanel(bottomPoint, rightPoint, center, primaryColor);

    // 2. Frills/Tassels (රැලි) hanging down
    final frillPaint = Paint()
      ..color = isLit ? frillColor.withValues(alpha: 0.85) : frillColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final double frillStartY = bottomPoint.dy;
    final double frillEndY = h - 10;
    
    // Draw central hanging ribbon
    void drawRibbon(double startX, double width, double endY) {
      final path = Path()
        ..moveTo(startX, frillStartY)
        ..lineTo(startX + width, frillStartY)
        ..quadraticBezierTo(startX + width + 3, frillStartY + (endY - frillStartY) / 2, startX + width, endY)
        ..lineTo(startX, endY)
        ..quadraticBezierTo(startX - 3, frillStartY + (endY - frillStartY) / 2, startX, frillStartY)
        ..close();
      canvas.drawPath(path, frillPaint);
      canvas.drawPath(path, borderPaint);
    }

    drawRibbon(w / 2 - 6, 4, frillEndY - 5);
    drawRibbon(w / 2 - 1, 4, frillEndY);
    drawRibbon(w / 2 + 4, 4, frillEndY - 5);

    // Draw side hanging ribbons
    final double sideFrillEndY = frillStartY + 20;
    void drawSideRibbon(double startX, double startY, double width, double endY) {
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
        oldDelegate.frillColor != frillColor;
  }
}
