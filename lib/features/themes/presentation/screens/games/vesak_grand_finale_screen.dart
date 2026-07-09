import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/localization/tr.dart';


class VesakGrandFinaleScreen extends StatefulWidget {
  final ThemeModule module;

  const VesakGrandFinaleScreen({super.key, required this.module});

  @override
  State<VesakGrandFinaleScreen> createState() => _VesakGrandFinaleScreenState();
}

class _VesakGrandFinaleScreenState extends State<VesakGrandFinaleScreen>
    with TickerProviderStateMixin {
  static final _badges = [
    {'emoji': '🪔', 'label': 'පහන්', 'color': Color(0xFFE63946)},
    {'emoji': '🪷', 'label': 'මල්', 'color': Color(0xFF2A9D8F)},
    {'emoji': '🎶', 'label': 'ගීත', 'color': Color(0xFFFFD166)},
    {'emoji': '🔍', 'label': 'සෙවීම', 'color': Color(0xFFF4A261)},
    {'emoji': '🎨', 'label': 'චිත්‍රය', 'color': Color(0xFF8ECAE6)},
    {'emoji': '⭐', 'label': 'රටාව', 'color': Color(0xFFFFB703)},
    {'emoji': '👤', 'label': 'සෙවණැල්ල', 'color': Color(0xFF6D6875)},
    {'emoji': '🧠', 'label': 'මතකය', 'color': Color(0xFF9D4EDD)},
    {'emoji': '📏', 'label': 'ප්‍රමාණය', 'color': Color(0xFF48CAE4)},
    {'emoji': '🍚', 'label': 'දන්සැල', 'color': Color(0xFFFF006E)},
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

    ThemeSounds.play('audio/themes/vesak_completed.mp3');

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
                    Color(0xFF1D3557), // Night Blue
                    Color(0xFF457B9D), // Medium Blue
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
                              color: const Color(0xFFFFD166), width: 4),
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
                            Text(
                              tr(context, '🎊 සුපිරි! 🎊', ta: '🎊 அற்புதம்! 🎊', en: '🎊 Great! 🎊'),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFE63946),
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
                                color: const Color(0xFFBDE0FE),
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              child: Text(
                                tr(context, 'ඔයා වෙසක් තරු ගමන\nසම්පූර්ණ කළා!', ta: 'நீங்கள் விசாக நட்சத்திரப் பயணத்தை\nமுடித்துவிட்டீர்கள்!', en: 'You completed the\nVesak Star Journey!'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1D3557),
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
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        icon: const Icon(Icons.star, color: Colors.white),
                        label: Text(
                          tr(context, 'තවත් සෙල්ලම් කරමු', ta: 'மேலும் விளையாடுவோம்', en: "Let's play more"),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2A9D8F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                          elevation: 8,
                          shadowColor: Colors.black45,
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
    return Stack(
      alignment: Alignment.center,
      children: [
        // Glow behind trophy
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD166).withValues(alpha: 0.6),
                blurRadius: 40,
                spreadRadius: 20,
              ),
            ],
          ),
        ),
        // Trophy Icon / Mascot
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFFD166), width: 5),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
            ],
          ),
          child: const Center(
            child: const Text('🏮', style: TextStyle(fontSize: 70)),
          ),
        ),
        // Badge Label
        Positioned(
          bottom: -5,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE63946),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: Text(
              tr(context, 'පුංචි වෙසක් මිතුරා', ta: 'சிறிய விசாக நண்பன்', en: 'Little Vesak Friend'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBadgesGrid() {
    return AnimatedBuilder(
      animation: _badgesCtrl,
      builder: (_, __) {
        return Wrap(
          spacing: 12,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: List.generate(_badges.length, (index) {
            final anim = _badgeAnims[index];
            final badge = _badges[index];

            return ScaleTransition(
              scale: anim,
              child: Opacity(
                opacity: anim.value.clamp(0.0, 1.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: badge['color'] as Color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2)),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          badge['emoji'] as String,
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      switch (badge['label'] as String) {
                        'පහන්' => tr(context, 'පහන්', ta: 'விளக்குகள்', en: 'Lamps'),
                        'මල්' => tr(context, 'මල්', ta: 'பூக்கள்', en: 'Flowers'),
                        'ගීත' => tr(context, 'ගීත', ta: 'பாடல்கள்', en: 'Songs'),
                        'සෙවීම' => tr(context, 'සෙවීම', ta: 'தேடுதல்', en: 'Finding'),
                        'චිත්‍රය' => tr(context, 'චිත්‍රය', ta: 'ஓவியம்', en: 'Drawing'),
                        'රටාව' => tr(context, 'රටාව', ta: 'வடிவமைப்பு', en: 'Pattern'),
                        'සෙවණැල්ල' => tr(context, 'සෙවණැල්ල', ta: 'நிழல்', en: 'Shadow'),
                        'මතකය' => tr(context, 'මතකය', ta: 'நினைவாற்றல்', en: 'Memory'),
                        'ප්‍රමාණය' => tr(context, 'ප්‍රමාණය', ta: 'அளவு', en: 'Size'),
                        'දන්සැල' => tr(context, 'දන්සැල', ta: 'அன்னதானம்', en: 'Alms-giving'),
                        final other => other,
                      },
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D3557),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ConfettiDot {
  final double x;
  final double startY;
  final double speed;
  final double size;
  final Color color;
  final double drift;

  _ConfettiDot(math.Random rng)
      : x = rng.nextDouble(),
        startY = rng.nextDouble() * -1.0, // start above screen
        speed = rng.nextDouble() * 0.5 + 0.5,
        size = rng.nextDouble() * 8 + 4,
        color = [
          const Color(0xFFE63946),
          const Color(0xFF2A9D8F),
          const Color(0xFFFFD166),
          Colors.white,
        ][rng.nextInt(4)],
        drift = (rng.nextDouble() - 0.5) * 0.5;
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiDot> dots;
  final double t; // 0 to 1
  final Size screenSize;

  _ConfettiPainter(
      {required this.dots, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // t oscillates 0..1..0 over 4 seconds, giving a continuous floating effect
    // We use time indirectly. Actually, since t oscillates, the snow will go up and down.
    // Let's modify logic to just drift using t as a phase.

    for (var dot in dots) {
      paint.color = dot.color;
      // create a continuous falling effect using mod
      double currentY = (dot.startY +
              (DateTime.now().millisecondsSinceEpoch / 2000.0 * dot.speed)) %
          1.5;

      // Calculate actual screen coordinates
      final dx = dot.x * size.width +
          math.sin(t * math.pi * 2 + dot.speed) * dot.drift * size.width;
      final dy = currentY * size.height;

      if (dy > -50 && dy < size.height + 50) {
        canvas.drawCircle(Offset(dx, dy), dot.size, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      true; // Constant repaint for smooth snow
}
