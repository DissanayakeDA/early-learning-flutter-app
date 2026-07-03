import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:early_learning_flutter_app/core/localization/tr.dart';

class EidGrandFinaleScreen extends StatefulWidget {
  const EidGrandFinaleScreen({super.key});

  @override
  State<EidGrandFinaleScreen> createState() => _EidGrandFinaleScreenState();
}

class _EidGrandFinaleScreenState extends State<EidGrandFinaleScreen>
    with TickerProviderStateMixin {
  static const _badges = [
    {'emoji': '🕌', 'label': 'පිළිගැනීම', 'color': Color(0xFF1E3C72)},
    {'emoji': '🌙', 'label': 'සඳ බැලීම', 'color': Color(0xFFFF8F00)},
    {'emoji': '✨', 'label': 'සරසමු', 'color': Color(0xFF6A1B9A)},
    {'emoji': '🧺', 'label': 'සුහූර්', 'color': Color(0xFF00695C)},
    {'emoji': '🤲', 'label': 'හොඳ ක්‍රියා', 'color': Color(0xFF2E7D32)},
    {'emoji': '🍉', 'label': 'ඉෆ්තාර්', 'color': Color(0xFFC2185B)},
    {'emoji': '⭐', 'label': 'රාත්‍රී අහස', 'color': Color(0xFF1B5E20)},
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
      duration: const Duration(milliseconds: 1500),
    );
    _badgeAnims = List.generate(_badges.length, (i) {
      final start = i * 0.08;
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

    _confettiDots = List.generate(50, (i) => _ConfettiDot(_rng));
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
          // Dark Ramadan Night Background
          Positioned.fill(
            child: CustomPaint(
              painter: RamadanWelcomePainter(stars: const [], glowScale: 1.0),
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
                    const SizedBox(height: 8),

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
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: Colors.amber.shade300, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              tr(context, '🎊 සුබ රාමසාන් මුබාරක්! 🎊', ta: '🎊 இனிய ரமலான் முபாரக்! 🎊', en: '🎊 Happy Ramadan Mubarak! 🎊'),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E3C72),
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
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: Colors.amber.shade100, width: 1),
                              ),
                              child: Text(
                                tr(context, 'රාමසාන් චාරිත්‍ර 7ම\nසාර්ථකව අවසන් කළා! 🏆', ta: '7 ரமலான் சடங்குகளையும்\nவெற்றிகரமாக முடித்துவிட்டீர்கள்! 🏆', en: 'Successfully completed all 7\nRamadan rituals! 🏆'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF1E3C72),
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // 7 badges Grid
                            _buildBadgesGrid(),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Praise Panel
                    FadeTransition(
                      opacity: _titleFade,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber.shade300,
                              Colors.orange.shade400,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.amber.shade400, width: 2),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 3)),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              tr(context, '🌟 ඔයා හරිම දක්ෂයි! 🌟', ta: '🌟 நீங்கள் மிகவும் சமத்து! 🌟', en: '🌟 You are very smart! 🌟'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E3C72),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tr(context, 'රාමසාන් සිරිත් විරිත් ඉගෙන ගත්\nපුංචි ශූරයා ඔයායි! 🏆', ta: 'ரமலான் சடங்குகளைக் கற்றுக் கொண்ட\nசிறிய வெற்றியாளர் நீங்கள்தான்! 🏆', en: 'You are the little champion who learned\nthe Ramadan customs! 🏆'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E3C72),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.visible,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Back Home Button
                    ScaleTransition(
                      scale: _buttonScale,
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(context)
                              .popUntil((route) => route.isFirst),
                          icon: const Icon(Icons.home_rounded, size: 28),
                          label: Text(
                            tr(context, 'ප්‍රධාන සිතියමට (Home) 🏠', ta: 'முதன்மை வரைபடத்திற்கு 🏠', en: 'To Main Map 🏠'),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade600,
                            foregroundColor: const Color(0xFF1E3C72),
                            elevation: 6,
                            shadowColor: Colors.amber.withOpacity(0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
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
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const SweepGradient(
              colors: [
                Color(0xFFFFD54F),
                Color(0xFFFF6F00),
                Color(0xFF7C4DFF),
                Color(0xFF00E676),
                Color(0xFFFFD54F),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.amberAccent.withOpacity(0.4),
                blurRadius: 30,
                spreadRadius: 6,
              ),
            ],
          ),
        ),
        Container(
          width: 130,
          height: 130,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
        ),
        const Text('🏆', style: TextStyle(fontSize: 68)),
      ],
    );
  }

  Widget _buildBadgesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _badges.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.82,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, i) {
        final badge = _badges[i];
        final color = badge['color'] as Color;
        final emoji = badge['emoji'] as String;
        final label = badge['label'] as String;

        return ScaleTransition(
          scale: _badgeAnims[i],
          child: Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.4), width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Text(emoji, style: const TextStyle(fontSize: 26)),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                            color: Colors.green, shape: BoxShape.circle),
                        child: const Icon(Icons.check,
                            color: Colors.white, size: 9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  switch (label) {
                    'පිළිගැනීම' => tr(context, 'පිළිගැනීම', ta: 'வரவேற்பு', en: 'Welcome'),
                    'සඳ බැලීම' => tr(context, 'සඳ බැලීම', ta: 'பிறை பார்த்தல்', en: 'Moon Sight'),
                    'සරසමු' => tr(context, 'සරසමු', ta: 'அலங்கரிப்போம்', en: 'Decorating'),
                    'සුහූර්' => tr(context, 'සුහූර්', ta: 'சஹர்', en: 'Suhoor'),
                    'හොඳ ක්‍රියා' => tr(context, 'හොඳ ක්‍රියා', ta: 'நற்செயல்கள்', en: 'Good Deeds'),
                    'ඉෆ්තාර්' => tr(context, 'ඉෆ්තාර්', ta: 'இஃப்தார்', en: 'Iftar'),
                    'රාත්‍රී අහස' => tr(context, 'රාත්‍රී අහස', ta: 'இரவு வானம்', en: 'Night Sky'),
                    final other => other,
                  },
                  style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E3C72),
                      height: 1.1),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConfettiDot {
  final double x;
  final double yBase;
  final double radius;
  final Color color;
  final double speed;
  final double phase;
  final bool isCircle;

  _ConfettiDot(math.Random rng)
      : x = rng.nextDouble(),
        yBase = rng.nextDouble(),
        radius = 3 + rng.nextDouble() * 5,
        color = _confettiColors[rng.nextInt(_confettiColors.length)],
        speed = 0.4 + rng.nextDouble() * 0.6,
        phase = rng.nextDouble() * 2 * math.pi,
        isCircle = rng.nextBool();

  static const _confettiColors = [
    Color(0xFFFFD54F),
    Color(0xFFFF4081),
    Color(0xFF00E676),
    Color(0xFF40C4FF),
    Colors.white,
  ];
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiDot> dots;
  final double t;
  final Size screenSize;

  _ConfettiPainter(
      {required this.dots, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    for (final dot in dots) {
      final y = (dot.yBase +
              t * dot.speed * 0.15 +
              math.sin(dot.phase + t * 3) * 0.02) %
          1.0;
      final x = dot.x + math.cos(dot.phase + t * 2) * 0.015;
      final paint = Paint()
        ..color = dot.color.withOpacity(0.6)
        ..style = PaintingStyle.fill;

      final cx = x * size.width;
      final cy = y * size.height;

      if (dot.isCircle) {
        canvas.drawCircle(Offset(cx, cy), dot.radius, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
              center: Offset(cx, cy),
              width: dot.radius * 1.8,
              height: dot.radius * 0.9),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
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
          Color(0xFF0F2027),
          Color(0xFF203A43),
          Color(0xFF2C5364),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
