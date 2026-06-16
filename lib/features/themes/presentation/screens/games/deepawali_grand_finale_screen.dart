import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';

class DeepawaliGrandFinaleScreen extends StatefulWidget {
  final ThemeModule module;

  const DeepawaliGrandFinaleScreen({super.key, required this.module});

  @override
  State<DeepawaliGrandFinaleScreen> createState() =>
      _DeepawaliGrandFinaleScreenState();
}

class _DeepawaliGrandFinaleScreenState extends State<DeepawaliGrandFinaleScreen>
    with TickerProviderStateMixin {
  static const _badges = [
    {'emoji': '🪔', 'label': 'පහන්', 'color': Color(0xFFFFB703)},
    {'emoji': '🌺', 'label': 'මල්', 'color': Color(0xFFF72585)},
    {'emoji': '🏵️', 'label': 'රංගෝලි', 'color': Color(0xFF38B000)},
    {'emoji': '🥮', 'label': 'රසකැවිලි', 'color': Color(0xFFFB5607)},
    {'emoji': '🔔', 'label': 'ශබ්දය', 'color': Color(0xFFFFBE0B)},
    {'emoji': '✨', 'label': 'තරු', 'color': Color(0xFF4CC9F0)},
    {'emoji': '🎨', 'label': 'රටාව', 'color': Color(0xFF8338EC)},
    {'emoji': '👤', 'label': 'සෙවණැල්ල', 'color': Color(0xFF9D4EDD)},
    {'emoji': '🧠', 'label': 'මතකය', 'color': Color(0xFF3A0CA3)},
    {'emoji': '📏', 'label': 'ප්‍රමාණය', 'color': Color(0xFF0077B6)},
    {'emoji': '🖍️', 'label': 'චිත්‍රය', 'color': Color(0xFFE63946)},
    {'emoji': '💖', 'label': 'සතුට', 'color': Color(0xFFFF006E)},
  ];

  late AnimationController _trophyCtrl;
  late AnimationController _confettiCtrl;
  late AnimationController _badgesCtrl;
  late AnimationController _titleCtrl;
  late AnimationController _buttonCtrl;

  late Animation<double> _trophyScale;
  late Animation<double> _trophyBounce;
  late Animation<double> _confettiFloat;
  late Animation<double> _titleFade;
  late Animation<double> _buttonScale;

  late List<Animation<double>> _badgeAnims;
  final _rng = math.Random(100);
  late List<_ConfettiDot> _confettiDots;

  @override
  void initState() {
    super.initState();

    ThemeSounds.play('audio/deepawali_completed.mp3');

    _trophyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _trophyScale = CurvedAnimation(
      parent: _trophyCtrl,
      curve: Curves.elasticOut,
    );
    _trophyBounce = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(
        parent: AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1800),
        )..repeat(reverse: true),
        curve: Curves.easeInOut,
      ),
    );

    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _confettiFloat = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _confettiCtrl, curve: Curves.easeInOut),
    );

    _badgesCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _badgeAnims = List.generate(_badges.length, (i) {
      final start = i * 0.05;
      final end = (start + 0.35).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _badgesCtrl,
        curve: Interval(start, end, curve: Curves.elasticOut),
      );
    });

    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _titleFade = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut);

    _buttonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _buttonScale =
        CurvedAnimation(parent: _buttonCtrl, curve: Curves.elasticOut);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _badgesCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) _titleCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _buttonCtrl.forward();
    });

    _confettiDots = List.generate(80, (i) => _ConfettiDot(_rng));
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _trophyCtrl.dispose();
    _confettiCtrl.dispose();
    _badgesCtrl.dispose();
    _titleCtrl.dispose();
    _buttonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF3A0CA3), // Deep Night Blue
                    Color(0xFFF72585), // Bright Pink
                  ],
                ),
              ),
            ),
          ),

          // Floating Confetti
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _confettiFloat,
              builder: (_, __) => CustomPaint(
                painter: _ConfettiPainter(
                  dots: _confettiDots,
                  t: _confettiFloat.value,
                  screenSize: size,
                ),
              ),
            ),
          ),

          // Scrollable Reward Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Trophy Hero Badge
                    AnimatedBuilder(
                      animation: _trophyBounce,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(0, _trophyBounce.value),
                        child: child,
                      ),
                      child: ScaleTransition(
                        scale: _trophyScale,
                        child: _buildTrophyHero(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Certificate Card
                    FadeTransition(
                      opacity: _titleFade,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8F0),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: const Color(0xFFFFB703), width: 4),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              '🎊 සුපිරි! 🎊',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFF72585),
                                shadows: [
                                  Shadow(
                                      color: Colors.white,
                                      blurRadius: 4,
                                      offset: Offset(0, 1.5)),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE5D9),
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Text(
                                'ඔයා දීපාවලි එළිය ගමන\nසම්පූර්ණ කළා!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF7A1F2B),
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Badges Grid
                            _buildBadgesGrid(),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Button
                    ScaleTransition(
                      scale: _buttonScale,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home, color: Colors.white),
                        label: const Text('ප්‍රධාන මෙනුවට',
                            style: TextStyle(fontSize: 20)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFB703),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          elevation: 8,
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
  }

  Widget _buildTrophyHero() {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFFFFB703),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 6),
        boxShadow: const [
          BoxShadow(
            color: Colors.yellowAccent,
            blurRadius: 30,
            spreadRadius: 10,
          ),
        ],
      ),
      child: const Center(
        child: Text('🏆', style: TextStyle(fontSize: 100)),
      ),
    );
  }

  Widget _buildBadgesGrid() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: List.generate(_badges.length, (i) {
        final badge = _badges[i];
        final color = badge['color'] as Color;
        return ScaleTransition(
          scale: _badgeAnims[i],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 3),
                ),
                child: Center(
                  child: Text(badge['emoji'] as String,
                      style: const TextStyle(fontSize: 30)),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                badge['label'] as String,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ConfettiDot {
  double x, y;
  double speedY;
  double speedX;
  Color color;
  double size;

  _ConfettiDot(math.Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        speedY = 0.2 + rng.nextDouble() * 0.5,
        speedX = -0.2 + rng.nextDouble() * 0.4,
        size = 4 + rng.nextDouble() * 6,
        color = [
          Colors.yellowAccent,
          Colors.pinkAccent,
          Colors.lightBlueAccent,
          Colors.purpleAccent,
          Colors.orangeAccent,
        ][rng.nextInt(5)];
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiDot> dots;
  final double t;
  final Size screenSize;

  _ConfettiPainter(
      {required this.dots, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var dot in dots) {
      final currentY = (dot.y + t * dot.speedY) % 1.0;
      final currentX = (dot.x + t * dot.speedX) % 1.0;

      paint.color = dot.color.withValues(alpha: 0.8);
      canvas.drawCircle(
        Offset(currentX * screenSize.width, currentY * screenSize.height),
        dot.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
