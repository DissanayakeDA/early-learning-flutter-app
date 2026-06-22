import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:early_learning_flutter_app/core/localization/tr.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../models/theme_module.dart';
import '../../widgets/christmas_decorations.dart';

class ChristmasGrandFinaleScreen extends StatefulWidget {
  final ThemeModule module;

  const ChristmasGrandFinaleScreen({super.key, required this.module});

  @override
  State<ChristmasGrandFinaleScreen> createState() =>
      _ChristmasGrandFinaleScreenState();
}

class _ChristmasGrandFinaleScreenState extends State<ChristmasGrandFinaleScreen>
    with TickerProviderStateMixin {
  static const _badges = [
    {'emoji': '🎁', 'label': 'තෑගි', 'color': Color(0xFFE63946)},
    {'emoji': '🎄', 'label': 'නත්තල් ගස', 'color': Color(0xFF2A9D8F)},
    {'emoji': '🔔', 'label': 'ශබ්දය', 'color': Color(0xFFFFD166)},
    {'emoji': '🧦', 'label': 'සෙවීම', 'color': Color(0xFFF4A261)},
    {'emoji': '🎨', 'label': 'චිත්‍රය', 'color': Color(0xFF8ECAE6)},
    {'emoji': '⭐', 'label': 'රටාව', 'color': Color(0xFFFFB703)},
    {'emoji': '👤', 'label': 'සෙවණැල්ල', 'color': Color(0xFF6D6875)},
    {'emoji': '🧠', 'label': 'මතකය', 'color': Color(0xFF9D4EDD)},
    {'emoji': '📏', 'label': 'ප්‍රමාණය', 'color': Color(0xFF48CAE4)},
    {'emoji': '💖', 'label': 'සතුට', 'color': Color(0xFFFF006E)},
  ];

  late AnimationController _trophyCtrl;
  late AnimationController _trophyBounceCtrl;
  late AnimationController _badgesCtrl;
  late AnimationController _titleCtrl;
  late AnimationController _buttonCtrl;
  late AnimationController _glowPulseCtrl;

  late Animation<double> _trophyScale;
  late Animation<double> _trophyBounce;
  late Animation<double> _trophyRotate;
  late Animation<double> _titleFade;
  late Animation<double> _titleSlide;
  late Animation<double> _buttonScale;
  late Animation<double> _glowPulse;

  late List<Animation<double>> _badgeAnims;

  @override
  void initState() {
    super.initState();

    ThemeSounds.play('audio/themes/christmas_completed.mp3');

    // Trophy pop-in
    _trophyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _trophyScale = CurvedAnimation(
      parent: _trophyCtrl,
      curve: Curves.elasticOut,
    );

    // Trophy slow bounce and rotate
    _trophyBounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _trophyBounce = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _trophyBounceCtrl, curve: Curves.easeInOut),
    );
    _trophyRotate = Tween<double>(begin: -0.04, end: 0.04).animate(
      CurvedAnimation(parent: _trophyBounceCtrl, curve: Curves.easeInOut),
    );

    // Badges stagger
    _badgesCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _badgeAnims = List.generate(_badges.length, (i) {
      final start = (i * 0.06).clamp(0.0, 0.8);
      final end = (start + 0.35).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _badgesCtrl,
        curve: Interval(start, end, curve: Curves.elasticOut),
      );
    });

    // Title
    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _titleFade = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut);
    _titleSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOutCubic),
    );

    // Button
    _buttonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _buttonScale = CurvedAnimation(
      parent: _buttonCtrl,
      curve: Curves.elasticOut,
    );

    // Glow pulse for interactive highlights
    _glowPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _glowPulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowPulseCtrl, curve: Curves.easeInOut),
    );

    // Delayed reveals
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _badgesCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _titleCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) _buttonCtrl.forward();
    });
  }

  @override
  void dispose() {
    _trophyCtrl.dispose();
    _trophyBounceCtrl.dispose();
    _badgesCtrl.dispose();
    _titleCtrl.dispose();
    _buttonCtrl.dispose();
    _glowPulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChristmasBackground(
        child: Stack(
          children: [
            // Snowy winter background hills at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 120,
              child: AnimatedBuilder(
                animation: _glowPulse,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _WinterLandscapePainter(
                      animationValue: _glowPulse.value,
                    ),
                  );
                },
              ),
            ),

            // Main Content Area
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Mascot Badge
                      AnimatedBuilder(
                        animation: Listenable.merge([_trophyBounce, _trophyRotate]),
                        builder: (_, child) => Transform.translate(
                          offset: Offset(0, _trophyBounce.value),
                          child: Transform.rotate(
                            angle: _trophyRotate.value,
                            child: child,
                          ),
                        ),
                        child: ScaleTransition(
                          scale: _trophyScale,
                          child: _buildMascotHero(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Certificate Card
                      AnimatedBuilder(
                        animation: _titleCtrl,
                        builder: (_, child) => Opacity(
                          opacity: _titleFade.value,
                          child: Transform.translate(
                            offset: Offset(0, _titleSlide.value),
                            child: child,
                          ),
                        ),
                        child: _buildCertificateCard(),
                      ),

                      const SizedBox(height: 20),

                      // Home Button
                      ScaleTransition(
                        scale: _buttonScale,
                        child: _buildHomeButton(context),
                      ),

                      const SizedBox(height: 80), // spacer for landscape painter
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMascotHero() {
    return AnimatedBuilder(
      animation: _glowPulse,
      builder: (_, child) => Stack(
        alignment: Alignment.center,
        children: [
          // Outer Glow
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD166).withValues(alpha: 0.18 * _glowPulse.value),
                  blurRadius: 50,
                  spreadRadius: 25,
                )
              ],
            ),
          ),
          // Ring Border
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFFD166).withValues(alpha: 0.4 + 0.4 * _glowPulse.value),
                width: 3.5,
              ),
            ),
          ),
          // Main circle
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE63946), width: 5),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
              ],
            ),
            child: child,
          ),
          // Label Badge
          Positioned(
            bottom: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE63946),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: Text(
                tr(context, 'පුංචි නත්තල් මිතුරා', ta: 'சிறிய கிறிஸ்துமஸ் நண்பன்', en: 'Little Christmas Friend'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      child: const Center(
        child: Text('🎅', style: TextStyle(fontSize: 85)),
      ),
    );
  }

  Widget _buildCertificateCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFFD166), width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            tr(context, '🎊 සුපිරි! 🎊', ta: '🎊 அற்புதம்! 🎊', en: '🎊 Great! 🎊'),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Color(0xFFE63946),
              shadows: [
                Shadow(color: Colors.white, blurRadius: 4, offset: Offset(0, 1.5)),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFBDE0FE).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFD166).withValues(alpha: 0.4), width: 1.5),
            ),
            child: Text(
              tr(context, 'ඔයා නත්තල් තරු ගමන\nසම්පූර්ණ කළා! 🎄⭐', ta: 'நீங்கள் கிறிஸ்துமஸ் நட்சத்திரப் பயணத்தை\nமுடித்துவிட்டீர்கள்! 🎄⭐', en: 'You completed the\nChristmas Star Journey! 🎄⭐'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF49111C),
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
    );
  }

  Widget _buildBadgesGrid() {
    return AnimatedBuilder(
      animation: _badgesCtrl,
      builder: (_, __) {
        return Wrap(
          spacing: 12,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: List.generate(_badges.length, (index) {
            final anim = _badgeAnims[index];
            final badge = _badges[index];
            final color = badge['color'] as Color;

            return ScaleTransition(
              scale: anim,
              child: Opacity(
                opacity: anim.value.clamp(0.0, 1.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Christmas Ornament Bauble Style
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // Hanger gold thread/cap
                        Container(
                          width: 2.5,
                          height: 8,
                          color: const Color(0xFFFFD166),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: AnimatedBuilder(
                            animation: _glowPulse,
                            builder: (context, child) {
                              return Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [
                                      color.withValues(alpha: 0.2),
                                      color.withValues(alpha: 0.05),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: color.withValues(alpha: 0.5 + 0.4 * _glowPulse.value),
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.3 * _glowPulse.value),
                                      blurRadius: 8,
                                    )
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: Center(
                              child: Text(
                                badge['emoji'] as String,
                                style: const TextStyle(fontSize: 26),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      switch (badge['label'] as String) {
                        'තෑගි' => tr(context, 'තෑගි', ta: 'பரிசுகள்', en: 'Gifts'),
                        'නත්තල් ගස' => tr(context, 'නත්තල් ගස', ta: 'கிறிஸ்துமஸ் மரம்', en: 'Christmas Tree'),
                        'ශබ්දය' => tr(context, 'ශබ්දය', ta: 'ஒலி', en: 'Sound'),
                        'සෙවීම' => tr(context, 'සෙවීම', ta: 'தேடுதல்', en: 'Finding'),
                        'චිත්‍රය' => tr(context, 'චිත්‍රය', ta: 'ஓவியம்', en: 'Drawing'),
                        'රටාව' => tr(context, 'රටාව', ta: 'வடிவமைப்பு', en: 'Pattern'),
                        'සෙවණැල්ල' => tr(context, 'සෙවණැල්ල', ta: 'நிழல்', en: 'Shadow'),
                        'මතකය' => tr(context, 'මතකය', ta: 'நினைவாற்றல்', en: 'Memory'),
                        'ප්‍රමාණය' => tr(context, 'ප්‍රමාණය', ta: 'அளவு', en: 'Size'),
                        'සතුට' => tr(context, 'සතුට', ta: 'மகிழ்ச்சி', en: 'Happiness'),
                        final other => other,
                      },
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF49111C),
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

  Widget _buildHomeButton(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowPulse,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD166).withValues(alpha: 0.4 * _glowPulse.value),
              blurRadius: 20,
              spreadRadius: 3,
            ),
          ],
        ),
        child: child,
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        icon: const Icon(Icons.star_rounded, color: Colors.white, size: 24),
        label: Text(
          tr(context, 'තවත් සෙල්ලම් කරමු', ta: 'மேலும் விளையாடுவோம்', en: "Let's play more"),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2A9D8F),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 6,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  WINTER LANDSCAPE PAINTER
// ═══════════════════════════════════════════════════════════
class _WinterLandscapePainter extends CustomPainter {
  final double animationValue;

  _WinterLandscapePainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw background hill
    final bgPath = Path();
    bgPath.moveTo(0, size.height);
    bgPath.quadraticBezierTo(size.width * 0.3, size.height - 40, size.width * 0.65, size.height - 18);
    bgPath.quadraticBezierTo(size.width * 0.85, size.height - 8, size.width, size.height - 28);
    bgPath.lineTo(size.width, size.height);
    bgPath.lineTo(0, size.height);
    bgPath.close();
    canvas.drawPath(bgPath, Paint()..color = const Color(0xFFCBD5E1).withValues(alpha: 0.55));

    // 2. Draw foreground hill
    final fgPath = Path();
    fgPath.moveTo(0, size.height);
    fgPath.quadraticBezierTo(size.width * 0.22, size.height - 15, size.width * 0.5, size.height - 35);
    fgPath.quadraticBezierTo(size.width * 0.78, size.height - 50, size.width, size.height - 20);
    fgPath.lineTo(size.width, size.height);
    fgPath.lineTo(0, size.height);
    fgPath.close();
    canvas.drawPath(fgPath, Paint()..color = const Color(0xFFF8FAFC).withValues(alpha: 0.92));

    // 3. Draw Pine trees silhouettes
    final treePaint = Paint()
      ..color = const Color(0xFF062319).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    _drawPineTree(canvas, Offset(size.width * 0.15, size.height - 15), 32, treePaint);
    _drawPineTree(canvas, Offset(size.width * 0.82, size.height - 25), 44, treePaint);
    _drawPineTree(canvas, Offset(size.width * 0.88, size.height - 18), 30, treePaint);

    // 4. Draw warm yellow glowing star lights in landscape
    final lightPaint = Paint()
      ..color = const Color(0xFFFFD166).withValues(alpha: 0.3 + 0.7 * (math.sin(animationValue * math.pi) * 0.5 + 0.5))
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final bulbPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.fill;

    // Draw little twinkling glowing points on the hills
    final List<Offset> points = [
      Offset(size.width * 0.35, size.height - 28),
      Offset(size.width * 0.55, size.height - 30),
      Offset(size.width * 0.65, size.height - 40),
      Offset(size.width * 0.15, size.height - 40), // top of tree 1
      Offset(size.width * 0.82, size.height - 62), // top of tree 2
    ];

    for (var p in points) {
      canvas.drawCircle(p, 8.0, lightPaint);
      canvas.drawCircle(p, 2.5, bulbPaint);
    }
  }

  void _drawPineTree(Canvas canvas, Offset bottomCenter, double height, Paint paint) {
    final path = Path();
    final width = height * 0.55;

    // Layer 3 (Bottom)
    path.moveTo(bottomCenter.dx, bottomCenter.dy - height);
    path.lineTo(bottomCenter.dx - width / 2, bottomCenter.dy);
    path.lineTo(bottomCenter.dx + width / 2, bottomCenter.dy);
    path.close();

    // Layer 2 (Middle)
    path.moveTo(bottomCenter.dx, bottomCenter.dy - height - height * 0.3);
    path.lineTo(bottomCenter.dx - width * 0.38, bottomCenter.dy - height * 0.45);
    path.lineTo(bottomCenter.dx + width * 0.38, bottomCenter.dy - height * 0.45);
    path.close();

    // Layer 1 (Top)
    path.moveTo(bottomCenter.dx, bottomCenter.dy - height - height * 0.55);
    path.lineTo(bottomCenter.dx - width * 0.24, bottomCenter.dy - height * 0.85);
    path.lineTo(bottomCenter.dx + width * 0.24, bottomCenter.dy - height * 0.85);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WinterLandscapePainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}
