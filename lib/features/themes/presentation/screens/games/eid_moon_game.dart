import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/assets/app_assets.dart';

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
  bool _foundMoon = false;
  bool _showError = false;
  String _errorMsg = '';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(0.05, -0.55),
        targets: const [
          Alignment(0.05, -0.55),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_moon_prompt.mp3');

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
      _errorMsg = '❌ අයියෝ! ඒ "${item['label']}" නෙවෙයි! අඩ හඳ හොයමු!';
    });
    ThemeSounds.play('audio/themes/eid_moon_wrong.mp3');
    _shakeCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _showError = false);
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
      body: Stack(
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
                  child: Text(
                    item['emoji'] as String,
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
              ),
            );
          }),

          // The Crescent Moon Target
          Positioned(
            left: size.width * _moonPos['x'] - 50,
            top: size.height * _moonPos['y'] - 50,
            child: GestureDetector(
              onTap: _onMoonTap,
              child: AnimatedBuilder(
                animation: _glowAnim,
                builder: (context, _) {
                  return Stack(
                    alignment: Alignment.center,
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
                                  .withOpacity(_foundMoon ? 0.7 : 0.35),
                              blurRadius: _foundMoon ? 45 : 25,
                              spreadRadius: _foundMoon ? 15 : 5,
                            )
                          ],
                        ),
                      ),
                      Text(
                        '🌙',
                        style: TextStyle(
                          fontSize: _foundMoon ? 90 : 70,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Content Layout
          SafeArea(
            child: Column(
              children: [
                const Spacer(),

                // Mascot Bubble
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) AnimatedBuilder(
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
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_foundMoon) {
                                  ThemeSounds.play('audio/themes/eid_moon_completed.mp3');
                                } else if (_showError) {
                                  ThemeSounds.play('audio/themes/eid_moon_wrong.mp3');
                                } else {
                                  ThemeSounds.play('audio/themes/eid_moon_prompt.mp3');
                                }
                              },
                              child: Image(image: AppAssets.image(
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
                                  activity: widget.activity, module: widget.module),
                              ScaleTransition(
                                scale: _successAnim,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AvuruduCompletionScreen(
                                            completedActivity: widget.activity,
                                            module: widget.module,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.star_rounded, size: 24),
                                    label: const Text(
                                      'නියමයි! ඊළඟට යමු 🎉',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber.shade500,
                                      foregroundColor: const Color(0xFF1E3C72),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              '🔍 අහස පිරික්සා අඩ හඳ සොයමු!',
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold),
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
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
