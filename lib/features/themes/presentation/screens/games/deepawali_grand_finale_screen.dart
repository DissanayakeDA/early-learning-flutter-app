import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:early_learning_flutter_app/core/localization/tr.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';

// ═══════════════════════════════════════════════════════════
//  DEEPAWALI GRAND FINALE SCREEN
// ═══════════════════════════════════════════════════════════
class DeepawaliGrandFinaleScreen extends StatefulWidget {
  final ThemeModule module;

  const DeepawaliGrandFinaleScreen({super.key, required this.module});

  @override
  State<DeepawaliGrandFinaleScreen> createState() =>
      _DeepawaliGrandFinaleScreenState();
}

class _DeepawaliGrandFinaleScreenState
    extends State<DeepawaliGrandFinaleScreen>
    with TickerProviderStateMixin {
  // ── Badge data ─────────────────────────────────────────
  static const _badges = [
    {'emoji': '🪔', 'label': 'පහන්',     'color': Color(0xFFFFB703)},
    {'emoji': '🌺', 'label': 'මල්',       'color': Color(0xFFF72585)},
    {'emoji': '🏵️', 'label': 'රංගෝලි',   'color': Color(0xFF38B000)},
    {'emoji': '🥮', 'label': 'රසකැවිලි', 'color': Color(0xFFFB5607)},
    {'emoji': '🔔', 'label': 'ශබ්දය',    'color': Color(0xFFFFBE0B)},
    {'emoji': '✨', 'label': 'තරු',       'color': Color(0xFF4CC9F0)},
    {'emoji': '🎨', 'label': 'රටාව',     'color': Color(0xFF8338EC)},
    {'emoji': '👤', 'label': 'සෙවණැල්ල', 'color': Color(0xFF9D4EDD)},
    {'emoji': '🧠', 'label': 'මතකය',     'color': Color(0xFF3A0CA3)},
    {'emoji': '📏', 'label': 'ප්‍රමාණය', 'color': Color(0xFF0077B6)},
    {'emoji': '🖍️', 'label': 'චිත්‍රය', 'color': Color(0xFFE63946)},
    {'emoji': '💖', 'label': 'සතුට',     'color': Color(0xFFFF006E)},
  ];

  // ── Controllers ────────────────────────────────────────
  late AnimationController _trophyCtrl;
  late AnimationController _trophyBounceCtrl;
  late AnimationController _confettiCtrl;
  late AnimationController _badgesCtrl;
  late AnimationController _titleCtrl;
  late AnimationController _buttonCtrl;
  late AnimationController _glowPulseCtrl;
  late AnimationController _fireworkCtrl;
  late AnimationController _rangolicCtrl;
  late AnimationController _flameCtrl;

  // ── Animations ─────────────────────────────────────────
  late Animation<double> _trophyScale;
  late Animation<double> _trophyBounce;
  late Animation<double> _trophyRotate;
  late Animation<double> _confettiT;
  late Animation<double> _titleFade;
  late Animation<double> _titleSlide;
  late Animation<double> _buttonScale;
  late Animation<double> _glowPulse;
  late Animation<double> _fireworkT;
  late Animation<double> _rangolicT;
  late Animation<double> _flameT;
  late List<Animation<double>> _badgeAnims;

  // ── Particle data ──────────────────────────────────────
  final _rng = math.Random(777);
  late List<_ConfettiParticle> _confettiDots;
  late List<_FireworkBurst> _fireworks;
  late List<_DiamondSparkle> _sparkles;

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/deepawali_completed.mp3');

    _confettiDots   = List.generate(90, (_) => _ConfettiParticle(_rng));
    _fireworks      = List.generate(12, (_) => _FireworkBurst(_rng));
    _sparkles       = List.generate(30, (_) => _DiamondSparkle(_rng));

    // Trophy pop-in
    _trophyCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..forward();
    _trophyScale = CurvedAnimation(
        parent: _trophyCtrl, curve: Curves.elasticOut);

    // Trophy slow spin
    _trophyBounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _trophyBounce = Tween<double>(begin: -10, end: 10).animate(
        CurvedAnimation(parent: _trophyBounceCtrl, curve: Curves.easeInOut));
    _trophyRotate = Tween<double>(begin: -0.04, end: 0.04).animate(
        CurvedAnimation(parent: _trophyBounceCtrl, curve: Curves.easeInOut));

    // Confetti loop
    _confettiCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat();
    _confettiT = Tween<double>(begin: 0, end: 1).animate(_confettiCtrl);

    // Badges stagger
    _badgesCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200));
    _badgeAnims = List.generate(_badges.length, (i) {
      final start = (i * 0.06).clamp(0.0, 0.8);
      final end   = (start + 0.35).clamp(0.0, 1.0);
      return CurvedAnimation(
          parent: _badgesCtrl,
          curve: Interval(start, end, curve: Curves.elasticOut));
    });

    // Title
    _titleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _titleFade  = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOut);
    _titleSlide = Tween<double>(begin: 40, end: 0).animate(
        CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOutCubic));

    // Button
    _buttonCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _buttonScale = CurvedAnimation(
        parent: _buttonCtrl, curve: Curves.elasticOut);

    // Glow pulse
    _glowPulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
    _glowPulse = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: _glowPulseCtrl, curve: Curves.easeInOut));

    // Firework loop
    _fireworkCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 5))
      ..repeat();
    _fireworkT = Tween<double>(begin: 0, end: 1).animate(_fireworkCtrl);

    // Rangoli spin
    _rangolicCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 20))
      ..repeat();
    _rangolicT = Tween<double>(begin: 0, end: 1).animate(_rangolicCtrl);

    // Flame flicker
    _flameCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _flameT = Tween<double>(begin: 0.85, end: 1.15).animate(
        CurvedAnimation(parent: _flameCtrl, curve: Curves.easeInOut));

    // Delayed reveals
    Future.delayed(const Duration(milliseconds: 300),
        () { if (mounted) _badgesCtrl.forward(); });
    Future.delayed(const Duration(milliseconds: 900),
        () { if (mounted) _titleCtrl.forward(); });
    Future.delayed(const Duration(milliseconds: 1600),
        () { if (mounted) _buttonCtrl.forward(); });
  }

  @override
  void dispose() {
    _trophyCtrl.dispose();
    _trophyBounceCtrl.dispose();
    _confettiCtrl.dispose();
    _badgesCtrl.dispose();
    _titleCtrl.dispose();
    _buttonCtrl.dispose();
    _glowPulseCtrl.dispose();
    _fireworkCtrl.dispose();
    _rangolicCtrl.dispose();
    _flameCtrl.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── 1. Deep night background ──
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF06001A), // cosmic black
                    Color(0xFF1A0040), // deep purple
                    Color(0xFF3A0070), // violet
                    Color(0xFF6B0080), // magenta-violet
                    Color(0xFFAB2A00), // ember orange at bottom
                  ],
                  stops: [0.0, 0.25, 0.5, 0.72, 1.0],
                ),
              ),
            ),
          ),

          // ── 2. Rangoli mandala background ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _rangolicT,
              builder: (_, __) => CustomPaint(
                painter: _RangoliMandalaBackgroundPainter(t: _rangolicT.value),
              ),
            ),
          ),

          // ── 3. Firework bursts ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _fireworkT,
              builder: (_, __) => CustomPaint(
                painter: _FireworksPainter(
                    bursts: _fireworks,
                    t: _fireworkT.value,
                    size: size),
              ),
            ),
          ),

          // ── 4. Confetti rain ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _confettiT,
              builder: (_, __) => CustomPaint(
                painter: _ConfettiPainter(
                    dots: _confettiDots,
                    t: _confettiT.value,
                    size: size),
              ),
            ),
          ),

          // ── 5. Diamond sparkles ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowPulse,
              builder: (_, __) => CustomPaint(
                painter: _SparklePainter(
                    sparkles: _sparkles,
                    t: _glowPulse.value,
                    size: size),
              ),
            ),
          ),

          // ── 6. Diya row at bottom ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildDiyaRow(),
          ),

          // ── 7. Scrollable content ──
          SafeArea(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  // Trophy Hero
                  AnimatedBuilder(
                    animation: Listenable.merge(
                        [_trophyBounce, _trophyRotate]),
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _trophyBounce.value),
                      child: Transform.rotate(
                        angle: _trophyRotate.value,
                        child: child,
                      ),
                    ),
                    child: ScaleTransition(
                      scale: _trophyScale,
                      child: _buildTrophyHero(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title Card
                  AnimatedBuilder(
                    animation: _titleCtrl,
                    builder: (_, child) => Opacity(
                      opacity: _titleFade.value,
                      child: Transform.translate(
                        offset: Offset(0, _titleSlide.value),
                        child: child,
                      ),
                    ),
                    child: _buildTitleCard(),
                  ),

                  const SizedBox(height: 20),

                  // Badges Grid
                  _buildBadgesGrid(),

                  const SizedBox(height: 24),

                  // Home button
                  ScaleTransition(
                    scale: _buttonScale,
                    child: _buildHomeButton(context),
                  ),

                  const SizedBox(height: 80), // space for diya row
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────
  //  Trophy Hero Widget
  // ──────────────────────────────────────────────────────
  Widget _buildTrophyHero() {
    return AnimatedBuilder(
      animation: _glowPulse,
      builder: (_, child) => Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring 3
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFB703)
                      .withValues(alpha: 0.15 * _glowPulse.value),
                  blurRadius: 60,
                  spreadRadius: 30,
                ),
              ],
            ),
          ),
          // Outer glow ring 2
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFFB703)
                    .withValues(alpha: 0.25 * _glowPulse.value),
                width: 2,
              ),
            ),
          ),
          // Outer glow ring 1
          Container(
            width: 195,
            height: 195,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF72585)
                    .withValues(alpha: 0.35 * _glowPulse.value),
                width: 2,
              ),
            ),
          ),
          // Main trophy circle
          Container(
            width: 174,
            height: 174,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [
                  Color(0xFFFFD700),
                  Color(0xFFFF8C00),
                  Color(0xFFF72585),
                  Color(0xFF8338EC),
                  Color(0xFFFFD700),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700)
                      .withValues(alpha: 0.7 * _glowPulse.value),
                  blurRadius: 35,
                  spreadRadius: 8,
                ),
                const BoxShadow(
                  color: Color(0xFFF72585),
                  blurRadius: 20,
                  spreadRadius: 0,
                ),
              ],
            ),
            padding: const EdgeInsets.all(4),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFFFF8C00), Color(0xFFB8001F)],
                ),
              ),
              child: child,
            ),
          ),
        ],
      ),
      child: const Center(
        child: Text('🏆', style: TextStyle(fontSize: 90)),
      ),
    );
  }

  // ──────────────────────────────────────────────────────
  //  Title / Certificate Card
  // ──────────────────────────────────────────────────────
  Widget _buildTitleCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF0D6),
            Color(0xFFFFE4A0),
            Color(0xFFFFF8F0),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFFB703), width: 3.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB703).withValues(alpha: 0.4),
            blurRadius: 24,
            spreadRadius: 4,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: Color(0xFFF72585),
            blurRadius: 12,
            spreadRadius: -2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Decorative top border accent
          Container(
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFFB703),
                  Color(0xFFF72585),
                  Color(0xFF8338EC),
                  Color(0xFF4CC9F0),
                  Color(0xFFFFB703),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Main congratulation text
          Text(
            tr(context, '🎊 දීපාවලිය ජය ගත්තා! 🎊', ta: '🎊 தீபாவளி வென்றது! 🎊', en: '🎊 Won Deepawali! 🎊'),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFFB8001F),
              letterSpacing: 0.5,
              shadows: [
                Shadow(
                  color: Color(0xFFFFB703),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Sub-message box
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE5D9), Color(0xFFFFEEC4)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: const Color(0xFFFFB703).withValues(alpha: 0.5),
                  width: 1.5),
            ),
            child: Column(
              children: [
                Text(
                  tr(context, 'ඔයා දීපාවලි එළිය ගමන', ta: 'நீங்கள் தீபாவளி ஒளிப் பயணத்தை', en: 'You completed the'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  tr(context, 'සම්පූර්ණ කළා! 🪔✨', ta: 'முடித்துவிட்டீர்கள்! 🪔✨', en: 'Deepawali Light Journey! 🪔✨'),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFAB0000),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _statChip('🎮', '${_badges.length}', tr(context, 'ක්‍රීඩා', ta: 'செயல்கள்', en: 'Games')),
                    const SizedBox(width: 10),
                    _statChip('⭐', '100%', tr(context, 'ලකුණු', ta: 'மதிப்பெண்', en: 'Score')),
                    const SizedBox(width: 10),
                    _statChip('🏆', '1', tr(context, 'ශූරතාව', ta: 'வெற்றி', en: 'Champion')),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Badges Grid
          _buildBadgesGrid(),
        ],
      ),
    );
  }

  Widget _statChip(String icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFB703).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: const Color(0xFFFFB703).withValues(alpha: 0.4), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Color(0xFF7A1F2B),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF9E3A00),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────
  //  Badges Grid
  // ──────────────────────────────────────────────────────
  Widget _buildBadgesGrid() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: List.generate(_badges.length, (i) {
        final badge = _badges[i];
        final color = badge['color'] as Color;
        return ScaleTransition(
          scale: _badgeAnims[i],
          child: AnimatedBuilder(
            animation: _glowPulse,
            builder: (_, child) => Container(
              width: 62,
              height: 74,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.18),
                    color.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: color.withValues(alpha: 0.6 + 0.4 * _glowPulse.value),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35 * _glowPulse.value),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: child,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(badge['emoji'] as String,
                    style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 3),
                Text(
                  switch (badge['label'] as String) {
                    'පහන්' => tr(context, 'පහන්', ta: 'விளக்குகள்', en: 'Lamps'),
                    'මල්' => tr(context, 'මල්', ta: 'பூக்கள்', en: 'Flowers'),
                    'රංගෝලි' => tr(context, 'රංගෝලි', ta: 'கோலம்', en: 'Rangoli'),
                    'රසකැවිලි' => tr(context, 'රසකැවිලි', ta: 'இனிப்புகள்', en: 'Sweets'),
                    'ශබ්දය' => tr(context, 'ශබ්දය', ta: 'ஒலி', en: 'Sound'),
                    'තරු' => tr(context, 'තරු', ta: 'நட்சத்திரங்கள்', en: 'Stars'),
                    'රටාව' => tr(context, 'රටාව', ta: 'வடிவமைப்பு', en: 'Pattern'),
                    'සෙවණැල්ල' => tr(context, 'සෙවණැල්ල', ta: 'நிழல்', en: 'Shadow'),
                    'මතකය' => tr(context, 'මතකය', ta: 'நினைவாற்றல்', en: 'Memory'),
                    'ප්‍රමාණය' => tr(context, 'ප්‍රමාණය', ta: 'அளவு', en: 'Size'),
                    'චිත්‍රය' => tr(context, 'චිත්‍රය', ta: 'ஓவியம்', en: 'Drawing'),
                    'සතුට' => tr(context, 'සතුට', ta: 'மகிழ்ச்சி', en: 'Happiness'),
                    final other => other,
                  },
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 4),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ──────────────────────────────────────────────────────
  //  Home button
  // ──────────────────────────────────────────────────────
  Widget _buildHomeButton(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowPulse,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFB703)
                  .withValues(alpha: 0.6 * _glowPulse.value),
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
        ),
        child: child,
      ),
      child: ElevatedButton.icon(
        onPressed: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
        icon: const Icon(Icons.home_rounded, color: Colors.white, size: 24),
        label: Text(
          tr(context, 'ප්‍රධාන මෙනුවට', ta: 'முதன்மை மெனுவிற்கு', en: 'To Main Menu'),
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          padding:
              const EdgeInsets.symmetric(horizontal: 44, vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24)),
          elevation: 0,
        ).copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          foregroundColor: WidgetStateProperty.all(Colors.white),
        ),
      ),
    );
  }

  // Wraps button in gradient container
  Widget _buildHomeButton2(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB703), Color(0xFFF72585), Color(0xFF8338EC)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB703).withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 3,
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
        icon: const Icon(Icons.home_rounded, size: 24),
        label: Text(
          tr(context, 'ප්‍රධාන මෙනුවට', ta: 'முதன்மை மெனுவிற்கு', en: 'To Main Menu'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          padding:
              const EdgeInsets.symmetric(horizontal: 44, vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24)),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────
  //  Diya row at bottom
  // ──────────────────────────────────────────────────────
  Widget _buildDiyaRow() {
    return AnimatedBuilder(
      animation: _flameT,
      builder: (_, __) => Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              const Color(0xFF6B0080).withValues(alpha: 0.8),
              const Color(0xFF1A0040),
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (i) {
            final flicker = (i.isEven ? _flameT.value : 2.0 - _flameT.value)
                .clamp(0.8, 1.2);
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Transform.scale(
                  scaleY: flicker,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 6,
                    height: 14,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFAA), Color(0xFFFF6600)],
                      ),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFAA00)
                              .withValues(alpha: 0.8),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                const Text('🪔', style: TextStyle(fontSize: 28)),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  RANGOLI MANDALA BACKGROUND PAINTER
// ═══════════════════════════════════════════════════════════
class _RangoliMandalaBackgroundPainter extends CustomPainter {
  final double t;
  _RangoliMandalaBackgroundPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.38;

    // Faint outer petals (slow rotation)
    final angle = t * math.pi * 2;
    for (int petal = 0; petal < 12; petal++) {
      final a = angle + petal * math.pi / 6;
      final r = size.width * 0.42;
      final paint = Paint()
        ..color = [
          const Color(0xFFFFB703),
          const Color(0xFFF72585),
          const Color(0xFF8338EC),
          const Color(0xFF4CC9F0),
        ][petal % 4]
            .withValues(alpha: 0.06)
        ..style = PaintingStyle.fill;

      final path = Path();
      path.moveTo(cx, cy);
      path.cubicTo(
        cx + r * 0.4 * math.cos(a - 0.3),
        cy + r * 0.4 * math.sin(a - 0.3),
        cx + r * math.cos(a),
        cy + r * math.sin(a),
        cx + r * 0.4 * math.cos(a + 0.3),
        cy + r * 0.4 * math.sin(a + 0.3),
      );
      path.close();
      canvas.drawPath(path, paint);
    }

    // Concentric glowing rings
    for (int ring = 1; ring <= 4; ring++) {
      final rr = size.width * 0.12 * ring;
      final ringPaint = Paint()
        ..color = const Color(0xFFFFB703).withValues(alpha: 0.04 * (5 - ring))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(Offset(cx, cy), rr, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RangoliMandalaBackgroundPainter old) =>
      old.t != t;
}

// ═══════════════════════════════════════════════════════════
//  FIREWORKS PAINTER
// ═══════════════════════════════════════════════════════════
class _FireworkBurst {
  double x, y;
  double startT;
  Color color;
  double size;
  int sparks;

  _FireworkBurst(math.Random rng)
      : x = 0.1 + rng.nextDouble() * 0.8,
        y = 0.05 + rng.nextDouble() * 0.5,
        startT = rng.nextDouble(),
        size = 0.06 + rng.nextDouble() * 0.08,
        sparks = 8 + rng.nextInt(8),
        color = [
          const Color(0xFFFFD700),
          const Color(0xFFF72585),
          const Color(0xFF4CC9F0),
          const Color(0xFF8338EC),
          const Color(0xFFFF6600),
          const Color(0xFF00FF88),
        ][rng.nextInt(6)];
}

class _FireworksPainter extends CustomPainter {
  final List<_FireworkBurst> bursts;
  final double t;
  final Size size;

  _FireworksPainter({required this.bursts, required this.t, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()..strokeCap = StrokeCap.round;

    for (final burst in bursts) {
      final phase = (t - burst.startT + 1.0) % 1.0;
      if (phase > 0.6) continue; // only show active part

      final progress = (phase / 0.6).clamp(0.0, 1.0);
      final alpha = (1.0 - progress) * (progress < 0.3 ? progress / 0.3 : 1.0);
      if (alpha <= 0) continue;

      final cx = burst.x * canvasSize.width;
      final cy = burst.y * canvasSize.height;
      final radius = burst.size * canvasSize.width * progress;

      for (int s = 0; s < burst.sparks; s++) {
        final angle = s * math.pi * 2 / burst.sparks;
        final ex = cx + radius * math.cos(angle);
        final ey = cy + radius * math.sin(angle);

        paint
          ..color = burst.color.withValues(alpha: alpha.clamp(0.0, 1.0))
          ..strokeWidth = (2.5 * (1.0 - progress)).clamp(0.5, 3.0)
          ..style = PaintingStyle.stroke;

        canvas.drawLine(
          Offset(cx + (radius * 0.3) * math.cos(angle),
                 cy + (radius * 0.3) * math.sin(angle)),
          Offset(ex, ey),
          paint,
        );

        // Sparkle dot at tip
        paint
          ..style = PaintingStyle.fill
          ..color = Colors.white.withValues(alpha: (alpha * 0.9).clamp(0.0, 1.0));
        canvas.drawCircle(Offset(ex, ey), 2.0 * (1.0 - progress), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

// ═══════════════════════════════════════════════════════════
//  CONFETTI PAINTER
// ═══════════════════════════════════════════════════════════
class _ConfettiParticle {
  double x, y, speedY, speedX, size, wobble, angle;
  Color color;

  _ConfettiParticle(math.Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        speedY = 0.08 + rng.nextDouble() * 0.14,
        speedX = -0.04 + rng.nextDouble() * 0.08,
        size = 3.5 + rng.nextDouble() * 6,
        wobble = rng.nextDouble() * math.pi * 2,
        angle = rng.nextDouble() * math.pi,
        color = [
          Colors.yellowAccent,
          Colors.pinkAccent,
          const Color(0xFF4CC9F0),
          Colors.purpleAccent,
          Colors.orangeAccent,
          const Color(0xFF38B000),
          Colors.redAccent,
        ][rng.nextInt(7)];
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> dots;
  final double t;
  final Size size;

  _ConfettiPainter({required this.dots, required this.t, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final dot in dots) {
      final cy = (dot.y + t * dot.speedY) % 1.0;
      final cx = (dot.x + t * dot.speedX +
              0.02 * math.sin(t * math.pi * 2 * 3 + dot.wobble)) %
          1.0;
      final rotation = dot.angle + t * math.pi * 2 * dot.speedY * 2;

      paint.color = dot.color.withValues(alpha: 0.75);

      canvas.save();
      canvas.translate(cx * canvasSize.width, cy * canvasSize.height);
      canvas.rotate(rotation);

      // Rectangular confetti piece
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset.zero,
            width: dot.size * 1.8,
            height: dot.size * 0.7),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

// ═══════════════════════════════════════════════════════════
//  DIAMOND SPARKLE PAINTER
// ═══════════════════════════════════════════════════════════
class _DiamondSparkle {
  double x, y, size, phase;
  _DiamondSparkle(math.Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        size = 3 + rng.nextDouble() * 7,
        phase = rng.nextDouble() * math.pi * 2;
}

class _SparklePainter extends CustomPainter {
  final List<_DiamondSparkle> sparkles;
  final double t;
  final Size size;

  _SparklePainter({required this.sparkles, required this.t, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final sp in sparkles) {
      final alpha = (math.sin(t * math.pi * 2 + sp.phase) + 1) / 2;
      if (alpha < 0.15) continue;
      paint.color = Colors.white.withValues(alpha: alpha * 0.7);
      final x = sp.x * canvasSize.width;
      final y = sp.y * canvasSize.height;
      final s = sp.size * (0.5 + 0.5 * alpha);
      // Draw 4-point star
      final path = Path()
        ..moveTo(x, y - s)
        ..lineTo(x + s * 0.25, y - s * 0.25)
        ..lineTo(x + s, y)
        ..lineTo(x + s * 0.25, y + s * 0.25)
        ..lineTo(x, y + s)
        ..lineTo(x - s * 0.25, y + s * 0.25)
        ..lineTo(x - s, y)
        ..lineTo(x - s * 0.25, y - s * 0.25)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
