import 'dart:math';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/assets/app_assets.dart';

// Eid Color Palette
const _kGold   = Color(0xFFFFB703); // Crescent Gold
const _kGreen  = Color(0xFF2F9E44); // Mosque Green
const _kPurple = Color(0xFF4361EE); // Night Purple
const _kCream  = Color(0xFFFFFBF0); // Cream fill

class EidMoonGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidMoonGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidMoonGame> createState() => _EidMoonGameState();
}

class _EidMoonGameState extends State<EidMoonGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  bool _foundMoon = false;
  bool _showError = false;
  String _errorMsg = '';
  String _wrongDistractorId = '';
  bool _moonPressed = false;

  late AnimationController _glowCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _brainBounce;
  late AnimationController _successCtrl;

  late Animation<double> _glowAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;

  // Position of moon and other distractors in percentages
  final Map<String, dynamic> _moonPos = {
    'x': 0.52,
    'y': 0.22,
    'label': '🌙 අඩ හඳ'
  };

  final List<Map<String, dynamic>> _distractors = [
    {'x': 0.15, 'y': 0.18, 'emoji': '🎈', 'label': 'බැලූනය'},
    {'x': 0.82, 'y': 0.14, 'emoji': '🦅', 'label': 'කුරුල්ලා'},
    {'x': 0.78, 'y': 0.38, 'emoji': '✈️', 'label': 'ගුවන් යානය'},
    {'x': 0.22, 'y': 0.42, 'emoji': '☁️', 'label': 'වලාකුළ'},
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.magnifyingGlass,
        start: const Alignment(0.04, -0.56),
        targets: const [
          Alignment(0.04, -0.56),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_moon_prompt.mp3').then((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && _isNarrating) setState(() => _isNarrating = false);
    });

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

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
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _glowCtrl.dispose();
    _shakeCtrl.dispose();
    _brainBounce.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  void _onMoonTap() {
    if (_foundMoon) return;
    setState(() {
      _foundMoon = true;
      _showError = false;
    });
    ThemeSounds.play('audio/themes/eid_moon_completed.mp3');
    _successCtrl.forward();
  }

  void _onDistractorTap(Map<String, dynamic> item) {
    if (_foundMoon) return;
    setState(() {
      _showError = true;
      _wrongDistractorId = item['id'];
      _errorMsg = '❌ අයියෝ! ඒ "${item['label']}" නෙවෙයි! අඩ හඳ හොයමු!';
    });
    ThemeSounds.play('audio/themes/eid_moon_wrong.mp3');
    _shakeCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          _showError = false;
          _wrongDistractorId = '';
        });
      }
    });
  }

  String get _speechText {
    if (_foundMoon) {
      return '🎉 වාව්! නියමයි! ඔයා අහසේ තියෙන අඩ හඳ හොයාගත්තා! රාමසාන් මාසය ආරම්භ වෙන්නෙ මේ අඩ සඳ බැලීමෙන්!';
    }
    if (_showError) return _errorMsg;
    return '🌙 රාමසාන් මාසය ආරම්භ වෙන්නේ අඩ හඳ දැකීමෙන්. අහසේ තියෙන අඩ හඳ හොයාගමු!';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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
          // Starry dark evening background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0A0A2E), // Deep midnight
                    Color(0xFF1A0A4E), // Indigo night
                    Color(0xFF2D1B69), // Rich purple
                    Color(0xFF4A2080), // Violet
                    Color(0xFF7B3F20), // Warm dusk horizon
                    Color(0xFFB5601A), // Golden horizon
                  ],
                  stops: [0.0, 0.25, 0.45, 0.60, 0.80, 1.0],
                ),
              ),
            ),
          ),

          // Custom Painted starry overlay
          Positioned.fill(
            child: CustomPaint(
              painter: RamadanWelcomePainter(stars: const [], glowScale: 1.0),
            ),
          ),

          // Distractor Items
          ..._distractors.map((item) {
            return Positioned(
              left: size.width * item['x'] - 25,
              top: size.height * item['y'] - 25,
              child: GestureDetector(
                onTap: () => _onDistractorTap(item),
                child: Opacity(
                  opacity: _foundMoon ? 0.3 : 1.0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _wrongDistractorId == item['id']
                          ? Colors.red.withValues(alpha: 0.5)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      boxShadow: _wrongDistractorId == item['id']
                          ? [
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.8),
                                blurRadius: 15,
                                spreadRadius: 5,
                              )
                            ]
                          : [],
                    ),
                    child: Text(
                      item['emoji'] as String,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ),
              ),
            );
          }),

          // The Crescent Moon Target – 3D card style with AnimatedScale
          Positioned(
            left: size.width * _moonPos['x'] - 50,
            top: size.height * _moonPos['y'] - 50,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _moonPressed = true),
              onTapUp: (_) {
                setState(() => _moonPressed = false);
                _onMoonTap();
              },
              onTapCancel: () => setState(() => _moonPressed = false),
              child: AnimatedScale(
                scale: _moonPressed ? 0.93 : 1.0,
                duration: const Duration(milliseconds: 120),
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (context, _) {
                    return Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Glow backing
                        Container(
                          width: 90 * _glowAnim.value,
                          height: 90 * _glowAnim.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amberAccent
                                    .withValues(alpha: _foundMoon ? 0.7 : 0.35),
                                blurRadius: _foundMoon ? 45 : 25,
                                spreadRadius: _foundMoon ? 15 : 5,
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          width: _foundMoon ? 110 : 90,
                          height: _foundMoon ? 110 : 90,
                          child: CustomPaint(
                            painter: CuteMoonPainter(isFound: _foundMoon),
                          ),
                        ),
                        if (!_foundMoon)
                          Positioned(
                            right: -15,
                            bottom: -15,
                            child: SizedBox(
                              width: 80,
                              height: 60,
                              child: CustomPaint(
                                painter: CartoonCloudPainter(),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // Content Layout
          SafeArea(
            child: Column(
              children: [
                const Spacer(),

                // Mascot Bubble
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  AnimatedBuilder(
                    animation: _brainAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _brainAnim.value),
                      child: child,
                    ),
                    child: AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(_showError ? _shakeAnim.value : 0, 0),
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
                                  if (_foundMoon) {
                                    ThemeSounds.play(
                                        'audio/themes/eid_moon_completed.mp3');
                                  } else if (_showError) {
                                    ThemeSounds.play(
                                        'audio/themes/eid_moon_wrong.mp3');
                                  } else {
                                    ThemeSounds.play(
                                        'audio/themes/eid_moon_prompt.mp3');
                                  }
                                },
                                child: Image(
                                  image: AppAssets.image(
                                      'assets/images/items_and_objects/fairy_guide.png'),
                                  height: 65,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧚',
                                      style: TextStyle(fontSize: 42)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _showError
                                        ? const Color(0xFFFFEBEE)
                                        : _foundMoon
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
                                          : _foundMoon
                                              ? Colors.green.shade300
                                              : Colors.amber.shade200,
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
                                          : _foundMoon
                                              ? Colors.green[800]
                                              : const Color(0xFF1E3C72),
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
                  ),

                // Bottom Panel / Next Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    height: size.height * 0.14,
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: _foundMoon
                        ? Stack(
                            children: [
                              AutoNavigateOverlay(
                                  activity: widget.activity,
                                  module: widget.module),
                              ScaleTransition(
                                scale: _successAnim,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: _Next3DButton(
                                    onPressed: () {
                                      Future.delayed(const Duration(seconds: 4), () {
                                        if (mounted) {
                                          Navigator.pushReplacement(
                                            context,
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
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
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

/// Reusable 3D next-step button with Eid palette and press animation.
class _Next3DButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _Next3DButton({required this.onPressed});

  @override
  State<_Next3DButton> createState() => _Next3DButtonState();
}

class _Next3DButtonState extends State<_Next3DButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: _kGold,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _kGreen, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 0,
                offset: Offset(0, 5),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_rounded, size: 24, color: Color(0xFF1E3C72)),
              SizedBox(width: 8),
              Text(
                'නියමයි! ඊළඟට යමු 🎉',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3C72),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RamadanWelcomePainter extends CustomPainter {
  final List<dynamic> stars;
  final double glowScale;

  RamadanWelcomePainter({required this.stars, required this.glowScale});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw elegant dark gradient background (sky)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0A0A2E), // Deep midnight
          Color(0xFF1A0A4E), // Indigo night
          Color(0xFF2D1B69), // Rich purple
          Color(0xFF4A2080), // Violet
          Color(0xFF7B3F20), // Warm dusk horizon
          Color(0xFFB5601A), // Golden horizon
        ],
        stops: [0.0, 0.25, 0.45, 0.60, 0.80, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Draw cute fluffly clouds
    _drawCuteCloud(canvas, Offset(w * 0.2, h * 0.15), 1.2, true);
    _drawCuteCloud(canvas, Offset(w * 0.8, h * 0.25), 0.9, false);
    _drawCuteCloud(canvas, Offset(w * 0.35, h * 0.55), 1.5, true);
    _drawCuteCloud(canvas, Offset(w * 0.7, h * 0.65), 1.1, false);
    _drawCuteCloud(canvas, Offset(w * 0.1, h * 0.75), 0.8, true);

    // Draw smiling stars
    _drawCuteStar(canvas, Offset(w * 0.4, h * 0.1), 18);
    _drawCuteStar(canvas, Offset(w * 0.85, h * 0.08), 14);
    _drawCuteStar(canvas, Offset(w * 0.15, h * 0.3), 16);
    _drawCuteStar(canvas, Offset(w * 0.65, h * 0.35), 20);
    _drawCuteStar(canvas, Offset(w * 0.9, h * 0.5), 15);
    _drawCuteStar(canvas, Offset(w * 0.2, h * 0.6), 12);
  }

  void _drawCuteCloud(
      Canvas canvas, Offset center, double scale, bool flipFace) {
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // Cloud bubbles
    canvas.drawCircle(const Offset(0, 0), 30, cloudPaint);
    canvas.drawCircle(const Offset(-25, 5), 20, cloudPaint);
    canvas.drawCircle(const Offset(25, 5), 22, cloudPaint);
    canvas.drawCircle(const Offset(-12, -15), 25, cloudPaint);
    canvas.drawCircle(const Offset(15, -12), 24, cloudPaint);

    canvas.drawCircle(const Offset(0, -5), 25, highlightPaint);

    // Cloud face
    final facePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    double faceDir = flipFace ? -1 : 1;

    // Blush
    canvas.drawCircle(Offset(-12 * faceDir, 8), 4, blushPaint);
    canvas.drawCircle(Offset(12 * faceDir, 8), 4, blushPaint);

    // Eyes (Closed cute arches)
    final path = Path();
    path.moveTo(-15 * faceDir, 2);
    path.quadraticBezierTo(-12 * faceDir, -2, -9 * faceDir, 2);
    canvas.drawPath(path, facePaint);

    final path2 = Path();
    path2.moveTo(9 * faceDir, 2);
    path2.quadraticBezierTo(12 * faceDir, -2, 15 * faceDir, 2);
    canvas.drawPath(path2, facePaint);

    // Smile
    final smilePath = Path();
    smilePath.moveTo(-3, 6);
    smilePath.quadraticBezierTo(0, 10, 3, 6);
    canvas.drawPath(smilePath, facePaint);

    canvas.restore();
  }

  void _drawCuteStar(Canvas canvas, Offset center, double size) {
    final starPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = const Color(0xFFFFD166).withValues(alpha: 0.4)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Standard star algorithm
    final starPath = Path();
    for (int i = 0; i < 10; i++) {
      final double r = (i.isEven) ? size : size * 0.45;
      final double angle = i * pi / 5 - pi / 2;
      final x = r * cos(angle);
      final y = r * sin(angle);
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();

    canvas.drawPath(starPath, glowPaint);
    canvas.drawPath(starPath, starPaint);

    // Kawaii face
    final facePaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final eyePaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.fill;

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    // Blush
    canvas.drawCircle(Offset(-size * 0.4, size * 0.1), size * 0.15, blushPaint);
    canvas.drawCircle(Offset(size * 0.4, size * 0.1), size * 0.15, blushPaint);

    // Eyes
    canvas.drawCircle(Offset(-size * 0.2, -size * 0.1), size * 0.08, eyePaint);
    canvas.drawCircle(Offset(size * 0.2, -size * 0.1), size * 0.08, eyePaint);

    // Smile
    final smilePath = Path();
    smilePath.moveTo(-size * 0.1, size * 0.1);
    smilePath.quadraticBezierTo(0, size * 0.25, size * 0.1, size * 0.1);
    canvas.drawPath(smilePath, facePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CuteMoonPainter extends CustomPainter {
  final bool isFound;

  CuteMoonPainter({required this.isFound});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    // Rotate the moon a bit
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-0.2);
    canvas.translate(-w / 2, -h / 2);

    final moonPaint = Paint()
      ..color = const Color(0xFFFFE066)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = const Color(0xFFFFF3B0).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Create a crescent shape using two circles
    final path = Path();
    path.addOval(Rect.fromLTWH(w * 0.1, h * 0.1, w * 0.8, h * 0.8));

    final cutout = Path();
    cutout.addOval(Rect.fromLTWH(w * 0.3, h * 0.05, w * 0.8, h * 0.8));

    final crescent = Path.combine(PathOperation.difference, path, cutout);

    canvas.drawPath(crescent, glowPaint);
    canvas.drawPath(crescent, moonPaint);

    // Face details
    final facePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final eyePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.fill;

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    // Blush
    canvas.drawCircle(Offset(w * 0.3, h * 0.58), w * 0.08, blushPaint);
    canvas.drawCircle(Offset(w * 0.55, h * 0.58), w * 0.08, blushPaint);

    if (isFound) {
      // Big happy open eyes
      canvas.drawCircle(Offset(w * 0.35, h * 0.45), w * 0.05, eyePaint);
      canvas.drawCircle(Offset(w * 0.5, h * 0.45), w * 0.05, eyePaint);

      // Starry reflections in eyes
      final shinePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(w * 0.33, h * 0.43), w * 0.015, shinePaint);
      canvas.drawCircle(Offset(w * 0.48, h * 0.43), w * 0.015, shinePaint);

      // Big open smile
      final smile = Path();
      smile.moveTo(w * 0.38, h * 0.52);
      smile.quadraticBezierTo(w * 0.42, h * 0.65, w * 0.48, h * 0.52);

      final mouthPaint = Paint()
        ..color = Colors.redAccent.withValues(alpha: 0.8)
        ..style = PaintingStyle.fill;
      canvas.drawPath(smile, mouthPaint);
      canvas.drawPath(smile, facePaint);
    } else {
      // Sleepy/Hidden eyes (closed curves)
      final leftEye = Path();
      leftEye.moveTo(w * 0.3, h * 0.45);
      leftEye.quadraticBezierTo(w * 0.35, h * 0.42, w * 0.4, h * 0.45);
      canvas.drawPath(leftEye, facePaint);

      final rightEye = Path();
      rightEye.moveTo(w * 0.45, h * 0.45);
      rightEye.quadraticBezierTo(w * 0.5, h * 0.42, w * 0.55, h * 0.45);
      canvas.drawPath(rightEye, facePaint);

      // Small cute smile
      final smile = Path();
      smile.moveTo(w * 0.4, h * 0.55);
      smile.quadraticBezierTo(w * 0.42, h * 0.58, w * 0.45, h * 0.55);
      canvas.drawPath(smile, facePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CuteMoonPainter oldDelegate) =>
      oldDelegate.isFound != isFound;
}

class CartoonCloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Unify all ovals to form a clean outer outline of the cloud, preventing internal overlapping lines
    Path path = Path();
    path = Path.combine(
      PathOperation.union,
      path,
      Path()..addOval(Rect.fromLTWH(w * 0.2, h * 0.2, w * 0.6, h * 0.6)),
    );
    path = Path.combine(
      PathOperation.union,
      path,
      Path()..addOval(Rect.fromLTWH(w * 0.05, h * 0.35, w * 0.45, h * 0.45)),
    );
    path = Path.combine(
      PathOperation.union,
      path,
      Path()..addOval(Rect.fromLTWH(w * 0.5, h * 0.35, w * 0.45, h * 0.45)),
    );
    path = Path.combine(
      PathOperation.union,
      path,
      Path()..addOval(Rect.fromLTWH(w * 0.15, h * 0.1, w * 0.5, h * 0.5)),
    );
    path = Path.combine(
      PathOperation.union,
      path,
      Path()..addOval(Rect.fromLTWH(w * 0.4, h * 0.15, w * 0.5, h * 0.5)),
    );

    canvas.drawPath(path, cloudPaint);
    canvas.drawPath(path, borderPaint);

    final facePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(w * 0.35, h * 0.55), w * 0.05, blushPaint);
    canvas.drawCircle(Offset(w * 0.65, h * 0.55), w * 0.05, blushPaint);

    final leftEye = Path();
    leftEye.moveTo(w * 0.32, h * 0.48);
    leftEye.quadraticBezierTo(w * 0.36, h * 0.45, w * 0.4, h * 0.48);
    canvas.drawPath(leftEye, facePaint);

    final rightEye = Path();
    rightEye.moveTo(w * 0.6, h * 0.48);
    rightEye.quadraticBezierTo(w * 0.64, h * 0.45, w * 0.68, h * 0.48);
    canvas.drawPath(rightEye, facePaint);

    final smile = Path();
    smile.moveTo(w * 0.46, h * 0.54);
    smile.quadraticBezierTo(w * 0.5, h * 0.58, w * 0.54, h * 0.54);
    canvas.drawPath(smile, facePaint);
  }

  @override
  bool shouldRepaint(covariant CartoonCloudPainter oldDelegate) => false;
}
