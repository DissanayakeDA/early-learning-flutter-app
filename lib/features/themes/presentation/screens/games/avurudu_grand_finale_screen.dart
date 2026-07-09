import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:early_learning_flutter_app/core/localization/tr.dart';
import 'package:flutter/services.dart';
import '../avurudu_node_painters.dart';

// 🎆 Grand Finale — shown when ALL 13 Avurudu activities are completed
class AvuruduGrandFinaleScreen extends StatefulWidget {
  const AvuruduGrandFinaleScreen({super.key});

  @override
  State<AvuruduGrandFinaleScreen> createState() =>
      _AvuruduGrandFinaleScreenState();
}

class _AvuruduGrandFinaleScreenState extends State<AvuruduGrandFinaleScreen>
    with TickerProviderStateMixin {
  // All 13 Avurudu activity badges
  static const _badges = [
    {'emoji': '🐦', 'label': 'කොහා', 'color': Color(0xFF2E7D32)},
    {'emoji': '🧹', 'label': 'සූදානම', 'color': Color(0xFFE65100)},
    {'emoji': '🌙', 'label': 'අලුත් අවුරුදු\nඋදාව', 'color': Color(0xFF1A237E)},
    {'emoji': '🛁', 'label': 'නෑම', 'color': Color(0xFF006064)},
    {'emoji': '☀️', 'label': 'නැගීම', 'color': Color(0xFFFF8F00)},
    {'emoji': '🌸', 'label': 'පන්සල', 'color': Color(0xFF6A1B9A)},
    {'emoji': '🔥', 'label': 'ලිප හැදීම', 'color': Color(0xFFB71C1C)},
    {'emoji': '🍬', 'label': 'කවිලි', 'color': Color(0xFFC2185B)},
    {'emoji': '🍽️', 'label': 'ආහාර\nඅනුභව', 'color': Color(0xFF5D4037)},
    {'emoji': '🙏', 'label': 'වැඩිහිටි\nගෞරව', 'color': Color(0xFF4E342E)},
    {'emoji': '🌿', 'label': 'තෙල් ගෑම', 'color': Color(0xFF00695C)},
    {'emoji': '🌱', 'label': 'ශාක\nරෝපණය', 'color': Color(0xFF1B5E20)},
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

  // Staggered badge animations
  late List<Animation<double>> _badgeAnims;

  // Confetti positions (randomized once)
  final _rng = math.Random(42);
  late List<_ConfettiDot> _confettiDots;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

    // Trophy entrance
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

    // Confetti float
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _confettiFloat = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _confettiCtrl, curve: Curves.easeInOut),
    );

    // Staggered badges — each badge flies in 80ms after previous
    _badgesCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _badgeAnims = List.generate(_badges.length, (i) {
      final start = i * 0.055;
      final end = (start + 0.3).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _badgesCtrl,
        curve: Interval(start, end, curve: Curves.elasticOut),
      );
    });

    // Title
    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _titleFade = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut);

    // Button
    _buttonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _buttonScale =
        CurvedAnimation(parent: _buttonCtrl, curve: Curves.elasticOut);

    // Sequence
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _badgesCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _titleCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) _buttonCtrl.forward();
    });

    // Generate confetti
    _confettiDots = List.generate(60, (i) => _ConfettiDot(_rng));
  }

  @override
  void dispose() {
    _trophyCtrl.dispose();
    _confettiCtrl.dispose();
    _badgesCtrl.dispose();
    _titleCtrl.dispose();
    _buttonCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Garden Background (Cohesive theme) ──────────────────────
          Positioned.fill(
            child: const CustomPaint(
              painter: AvuruduGardenPainter(
                showSun: true,
                showMoon: false,
                showStars: false,
                skyTopColor: Color(0xFFB3E5FC),
                skyMidColor: Color(0xFFE1F5FE),
                skyBotColor: Color(0xFFFFF9C4),
                backHillTopColor: Color(0xFFAED581),
                foreHillTopColor: Color(0xFFC5E1A5),
              ),
            ),
          ),

          // ── Confetti ───────────────────────────────────────────────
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

          // ── Main scrollable content ────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),

                    // ── Trophy hero ──────────────────────────────────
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

                    // ── Main Content Card ───────────────────────────
                    FadeTransition(
                      opacity: _titleFade,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: Colors.amber.shade200, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              tr(context, '🎊 ජය! ජය! ජය! 🎊', ta: '🎊 வெற்றி! வெற்றி! வெற்றி! 🎊', en: '🎊 Victory! Victory! Victory! 🎊'),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF5D4037),
                                shadows: [
                                  Shadow(
                                    color: Colors.white70,
                                    blurRadius: 4,
                                    offset: Offset(0, 1.5),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.visible,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.amber.shade100,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                tr(context, 'සියලු අලුත් අවුරුදු චාරිත්‍ර 12ම\nසාර්ථකව අවසන් කළා! 🏆', ta: 'அனைத்து 12 புத்தாண்டு சடங்குகளையும்\nவெற்றிகரமாக முடித்துவிட்டீர்கள்! 🏆', en: 'Successfully completed all 12\nNew Year rituals! 🏆'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF5D4037),
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // ── 13 Activity badges ────────────────────────────
                            _buildBadgesGrid(),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Praise message ────────────────────────────────
                    FadeTransition(
                      opacity: _titleFade,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFFE082),
                              Color(0xFFFFD54F),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.amber.shade300, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withValues(alpha: 0.15),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              tr(context, '🌟 ඔයා හරිම දක්ෂයි! 🌟', ta: '🌟 நீங்கள் மிகவும் சமத்து! 🌟', en: '🌟 You are very smart! 🌟'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF5D4037),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tr(context, 'අලුත් අවුරුද්ද සම්පූර්ණයෙන්ම\nජය ගත් පුංචි ශූරයා ඔයායි! 🏆', ta: 'புத்தாண்டை முழுமையாக\nவென்ற சிறிய வெற்றியாளர் நீங்கள்தான்! 🏆', en: 'You are the little champion who\nfully won the New Year! 🏆'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF5D4037),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Home button ───────────────────────────────────
                    ScaleTransition(
                      scale: _buttonScale,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(context)
                              .popUntil((route) => route.isFirst),
                          icon: const Icon(Icons.home_rounded, size: 28),
                          label: Text(
                            tr(context, 'ගෙදරට යමු! 🏠', ta: 'வீட்டிற்குச் செல்வோம்! 🏠', en: 'Let\'s go home! 🏠'),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 6,
                            shadowColor: Colors.green.withValues(alpha: 0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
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
        // Outer glow ring
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const SweepGradient(
              colors: [
                Color(0xFFFFD54F),
                Color(0xFFFF6F00),
                Color(0xFFFF4081),
                Color(0xFF7C4DFF),
                Color(0xFF00B0FF),
                Color(0xFF00E676),
                Color(0xFFFFD54F),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
                blurRadius: 30,
                spreadRadius: 6,
              ),
            ],
          ),
        ),
        // Inner white circle
        Container(
          width: 140,
          height: 140,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
        ),
        // Trophy emoji
        const Text('🏆', style: TextStyle(fontSize: 72)),

        // Star burst small particles
        ...List.generate(8, (i) {
          final angle = (i / 8) * 2 * math.pi;
          return Positioned(
            left: 80 + 78 * math.cos(angle) - 8,
            top: 80 + 78 * math.sin(angle) - 8,
            child: const Text('⭐', style: TextStyle(fontSize: 14)),
          );
        }),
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
        childAspectRatio: 0.85,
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
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Checkmark badge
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
                          color: Color(0xFF2E7D32),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check,
                            color: Colors.white, size: 9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  switch (label) {
                    'කොහා' => tr(context, 'කොහා', ta: 'குயில்', en: 'Koha Bird'),
                    'සූදානම' => tr(context, 'සූදානම', ta: 'ஆயத்தம்', en: 'Preparation'),
                    'අලුත් අවුරුදු\nඋදාව' => tr(context, 'අලුත් අවුරුදු\nඋදාව', ta: 'புத்தாண்டு\nபிறப்பு', en: 'New Year\nDawn'),
                    'නෑම' => tr(context, 'නෑම', ta: 'நீராடல்', en: 'Bathing'),
                    'නැගීම' => tr(context, 'නැගීම', ta: 'சூரியன்', en: 'Sunrise'),
                    'පන්සල' => tr(context, 'පන්සල', ta: 'கோவில்', en: 'Temple'),
                    'ලිප හැදීම' => tr(context, 'ලිප හැදීම', ta: 'அடுப்பு மூட்டல்', en: 'Lighting Hearth'),
                    'කවිලි' => tr(context, 'කවිලි', ta: 'இனிப்புகள்', en: 'Sweets'),
                    'ආහාර\nඅනුභව' => tr(context, 'ආහාර\nඅනුභව', ta: 'உணவு\nஉண்ணல்', en: 'Eating'),
                    'වැඩිහිටි\nගෞරව' => tr(context, 'වැඩිහිටි\nගෞරව', ta: 'பெரியோர்\nவணக்கம்', en: 'Respecting\nElders'),
                    'තෙල් ගෑම' => tr(context, 'තෙල් ගෑම', ta: 'எண்ணெய்\nதேய்த்தல்', en: 'Anointing Oil'),
                    'ශාක\nරෝපණය' => tr(context, 'ශාක\nරෝපණය', ta: 'மரக்கன்று\nநடுதல்', en: 'Planting'),
                    final other => other,
                  },
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF5D4037),
                    height: 1.1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Confetti painter ───────────────────────────────────────────────────────────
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
    Color(0xFFB388FF),
    Color(0xFFFF6E40),
    Color(0xFFEEFF41),
    Color(0xFFFF80AB),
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
              t * dot.speed * 0.12 +
              math.sin(dot.phase + t * 3) * 0.02) %
          1.0;
      final x = dot.x + math.cos(dot.phase + t * 2) * 0.015;
      final paint = Paint()
        ..color = dot.color.withValues(alpha: 0.5)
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
