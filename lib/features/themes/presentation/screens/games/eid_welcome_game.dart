import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

class EidWelcomeGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidWelcomeGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidWelcomeGame> createState() => _EidWelcomeGameState();
}

class _EidWelcomeGameState extends State<EidWelcomeGame>
    with TickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _buttonCtrl;

  late Animation<double> _glowAnim;
  late Animation<double> _floatAnim;
  late Animation<double> _buttonScale;

  final List<math.Point<double>> _stars = [];
  final _rng = math.Random(10);

  @override
  void initState() {
    super.initState();
    TtsHelper.speak(
        'රාමසාන් උත්සවයට සාදරයෙන් පිළිගනිමු! අපි ක්‍රීඩාව ආරම්භ කරමු!');

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );

    _buttonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _buttonScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonCtrl, curve: Curves.easeInOut),
    );

    // Generate random stars for the background
    for (int i = 0; i < 40; i++) {
      _stars.add(math.Point(_rng.nextDouble(), _rng.nextDouble() * 0.7));
    }
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _glowCtrl.dispose();
    _floatCtrl.dispose();
    _buttonCtrl.dispose();
    super.dispose();
  }

  void _onStartTap() {
    widget.activity.isCompleted = true;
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Starry Night Sky and Mosque Background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowAnim,
              builder: (context, _) {
                return CustomPaint(
                  painter: RamadanWelcomePainter(
                    stars: _stars,
                    glowScale: _glowAnim.value,
                  ),
                );
              },
            ),
          ),

          // 2. Main Welcome Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 30),
                // Glowing Crescent Moon Widget
                Expanded(
                  flex: 4,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _floatAnim,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _floatAnim.value),
                          child: child,
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: size.width * 0.5,
                            height: size.width * 0.5,
                            alignment: Alignment.center,
                            child: AnimatedBuilder(
                              animation: _glowAnim,
                              builder: (context, _) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Soft outer glow behind moon
                                    Container(
                                      width: 140 * _glowAnim.value,
                                      height: 140 * _glowAnim.value,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.amber.withOpacity(0.35),
                                            blurRadius: 40,
                                            spreadRadius: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    const Text(
                                      '🌙',
                                      style: TextStyle(fontSize: 120),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '✨ 🕌 ✨',
                            style: TextStyle(fontSize: 24, letterSpacing: 6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Greeting Text & Speech Bubble
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Text(
                        'Welcome to Ramadan',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.amberAccent,
                          shadows: [
                            Shadow(
                                color: Colors.black54,
                                blurRadius: 6,
                                offset: Offset(0, 3)),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'රාමසාන් සහ අල්-ෆිතර් උත්සවය',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade100,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Mascot helper speech text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.2), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/fairy_guide.png',
                          height: 52,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Text('🧚', style: TextStyle(fontSize: 36)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const HighlightedTtsText(
                              text:
                                  'රාමසාන් උත්සවයට සාදරයෙන් පිළිගනිමු! අපි ක්‍රීඩාව ආරම්භ කරමු! 🚀',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3C72),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // 4. Start Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
                  child: ScaleTransition(
                    scale: _buttonScale,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _onStartTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade600,
                          foregroundColor: const Color(0xFF1E3C72),
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          shadowColor: Colors.amber.withOpacity(0.4),
                        ),
                        child: const Text(
                          'ආරම්භ කරමු! (Start) 🚀',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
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
    );
  }
}

class RamadanWelcomePainter extends CustomPainter {
  final List<math.Point<double>> stars;
  final double glowScale;

  RamadanWelcomePainter({required this.stars, required this.glowScale});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Draw elegant dark gradient background (sky)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0F2027),
          Color(0xFF203A43),
          Color(0xFF2C5364),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // 2. Draw stars with variable twinkle/glow
    final starPaint = Paint()..color = Colors.white.withOpacity(0.6);
    for (final star in stars) {
      final cx = star.x * w;
      final cy = star.y * h;
      final radius = 1.0 + math.sin(glowScale * 2.0 * math.pi + cx) * 0.8;
      canvas.drawCircle(Offset(cx, cy), radius, starPaint);
    }

    // 3. Draw silhouette of hills/ground at the bottom
    final groundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0F1E24),
          Color(0xFF0B1519),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.78, w, h * 0.22));

    final groundPath = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.3, h * 0.79, w * 0.65, h * 0.83)
      ..quadraticBezierTo(w * 0.85, h * 0.85, w, h * 0.81)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(groundPath, groundPaint);

    // 4. Draw distant silhouette of Mosque Dome and Minarets
    final mosquePaint = Paint()
      ..color = const Color(0xFF0A1C22).withOpacity(0.85);

    // Left Minaret
    canvas.drawRect(
        Rect.fromLTWH(w * 0.15, h * 0.62, w * 0.05, h * 0.2), mosquePaint);
    final minaretDomePathLeft = Path()
      ..moveTo(w * 0.15, h * 0.62)
      ..quadraticBezierTo(w * 0.175, h * 0.58, w * 0.20, h * 0.62)
      ..close();
    canvas.drawPath(minaretDomePathLeft, mosquePaint);

    // Main Mosque Dome in center
    final domeRect = Rect.fromLTWH(w * 0.35, h * 0.60, w * 0.30, w * 0.30);
    final domePath = Path()
      ..moveTo(w * 0.35, h * 0.75)
      ..arcTo(domeRect, math.pi, math.pi, false)
      ..close();
    canvas.drawPath(domePath, mosquePaint);

    // Mosque spire
    canvas.drawLine(
      Offset(w * 0.5, h * 0.60),
      Offset(w * 0.5, h * 0.55),
      Paint()
        ..color = const Color(0xFF0A1C22)
        ..strokeWidth = 3,
    );

    // Right Minaret
    canvas.drawRect(
        Rect.fromLTWH(w * 0.8, h * 0.62, w * 0.05, h * 0.2), mosquePaint);
    final minaretDomePathRight = Path()
      ..moveTo(w * 0.8, h * 0.62)
      ..quadraticBezierTo(w * 0.825, h * 0.58, w * 0.85, h * 0.62)
      ..close();
    canvas.drawPath(minaretDomePathRight, mosquePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
