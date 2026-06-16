import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';

class EidCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidCountingGame> createState() => _EidCountingGameState();
}

class _EidCountingGameState extends State<EidCountingGame>
    with TickerProviderStateMixin {
  final int targetCount = 5;
  final Set<int> _countedLanterns = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _starCtrl;
  late AnimationController _lanternSwayCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _moonCtrl;

  late Animation<double> _starAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _moonAnim;

  final List<Offset> _lanternPositions = [];
  final List<double> _lanternPhases = [];
  bool _positionsInitialized = false;
  final _rng = Random(15);

  // Stars
  late List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/eid_counting_prompt.mp3');

    _stars = List.generate(55, (_) => _Star(_rng));

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _starAnim = Tween<double>(begin: 0, end: 1).animate(_starCtrl);

    _lanternSwayCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _moonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _moonAnim = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _moonCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    _starCtrl.dispose();
    _lanternSwayCtrl.dispose();
    _glowCtrl.dispose();
    _moonCtrl.dispose();
    super.dispose();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;
    final rng = Random(15);
    // Spread 7 lanterns across the play area in a visually pleasing way
    final positions = [
      const Offset(0.15, 0.10),
      const Offset(0.55, 0.05),
      const Offset(0.78, 0.22),
      const Offset(0.30, 0.28),
      const Offset(0.65, 0.45),
      const Offset(0.12, 0.52),
      const Offset(0.48, 0.60),
    ];
    for (final p in positions) {
      _lanternPositions.add(p);
      _lanternPhases.add(rng.nextDouble() * pi * 2);
    }
  }

  String get _speechText {
    if (_countedLanterns.length == targetCount) {
      return 'සුපිරි! ඔයා ලන්තෑරුම් ඔක්කොම ගණන් කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _tapLantern(int index) {
    if (_countedLanterns.contains(index)) return;
    if (_countedLanterns.length >= targetCount) return;

    setState(() {
      _countedLanterns.add(index);
    });

    if (_countedLanterns.length == targetCount) {
      ThemeSounds.play('audio/themes/eid_counting_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      TtsHelper.speak('${_countedLanterns.length}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _countedLanterns.length == targetCount;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.activity.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: Colors.white,
            shadows: [Shadow(color: Color(0xFFFFD700), blurRadius: 8)],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // ── Deep Ramadan Night Sky ──
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF03001C), // cosmic black
                    Color(0xFF0A0532), // deep indigo
                    Color(0xFF1A0A4E), // rich navy
                    Color(0xFF0D2137), // dark teal-blue
                    Color(0xFF1C3A4A), // horizon
                  ],
                  stops: [0.0, 0.2, 0.5, 0.75, 1.0],
                ),
              ),
            ),
          ),

          // ── Twinkling Stars ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _starAnim,
              builder: (_, __) => CustomPaint(
                painter: _StarFieldPainter(stars: _stars, t: _starAnim.value, screenSize: size),
              ),
            ),
          ),

          // ── Crescent Moon ──
          Positioned(
            top: 80,
            right: 24,
            child: AnimatedBuilder(
              animation: _moonAnim,
              builder: (_, __) => Opacity(
                opacity: _moonAnim.value,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.35 * _moonAnim.value),
                        blurRadius: 32,
                        spreadRadius: 12,
                      ),
                    ],
                  ),
                  child: const Text('🌙', style: TextStyle(fontSize: 48)),
                ),
              ),
            ),
          ),

          // ── Silhouette Mosque skyline at bottom ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildMosqueSkyline(),
          ),

          // ── Main Content ──
          SafeArea(
            child: Column(
              children: [
                // Progress bar
                _buildProgressBar(),

                // Fairy Guide card
                _buildFairyGuide(isCompleted),

                // Game area
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                    child: LayoutBuilder(
                      builder: (ctx, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        return SizedBox(
                          width: w,
                          height: h,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Lanterns — all positioned inside a single LayoutBuilder
                              ...List.generate(_lanternPositions.length, (index) {
                                final pos = _lanternPositions[index];
                                final isCounted = _countedLanterns.contains(index);
                                final phase = _lanternPhases[index];
                                return Positioned(
                                  left: pos.dx * (w - 90).clamp(0.0, w),
                                  top: pos.dy * (h - 110).clamp(0.0, h),
                                  child: _buildLantern(index, isCounted, phase),
                                );
                              }),

                              // Success overlay
                              if (isCompleted)
                                AutoNavigateOverlay(
                                  activity: widget.activity,
                                  module: widget.module,
                                ),
                            ],
                          ),
                        );
                      },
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

  // ─────────────────────────────────────────────
  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Stars row
          Row(
            children: List.generate(targetCount, (i) {
              final filled = i < _countedLanterns.length;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  filled ? Icons.star_rounded : Icons.star_outline_rounded,
                  key: ValueKey(filled),
                  color: filled ? const Color(0xFFFFD700) : Colors.white30,
                  size: 30,
                  shadows: filled
                      ? [const Shadow(color: Color(0xFFFFD700), blurRadius: 10)]
                      : null,
                ),
              );
            }),
          ),

          // Counter badge
          AnimatedBuilder(
            animation: _glowAnim,
            builder: (_, child) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D1B69), Color(0xFF1A0A4E)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.6 * _glowAnim.value),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.25 * _glowAnim.value),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: child,
            ),
            child: Text(
              '🏮 ${_countedLanterns.length} / $targetCount',
              style: const TextStyle(
                color: Color(0xFFFFE082),
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFairyGuide(bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D1B3E).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.45),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.12),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                if (isCompleted) {
                  ThemeSounds.play('audio/themes/eid_counting_completed.mp3');
                } else {
                  ThemeSounds.play('audio/themes/eid_counting_prompt.mp3');
                }
              },
              child: Image.asset(
                'assets/images/fairy_guide.png',
                height: 60,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Text('🧚', style: TextStyle(fontSize: 40)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFF003320).withValues(alpha: 0.9)
                      : const Color(0xFF1A2040).withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                  border: Border.all(
                    color: isCompleted
                        ? const Color(0xFF00E676)
                        : const Color(0xFFFFD700).withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: HighlightedTtsText(
                  text: _speechText,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isCompleted
                        ? const Color(0xFF69F0AE)
                        : const Color(0xFFFFE082),
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLantern(int index, bool isCounted, double phase) {
    return AnimatedBuilder(
      animation: _lanternSwayCtrl,
      builder: (_, child) {
        final sway = sin(_lanternSwayCtrl.value * pi * 2 + phase) * 5;
        return Transform.translate(
          offset: Offset(sway, 0),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: () => _tapLantern(index),
        child: AnimatedBuilder(
          animation: _glowAnim,
          builder: (_, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Hanging string
              Container(
                width: 2,
                height: 14,
                color: const Color(0xFFFFD700).withValues(alpha: 0.5),
              ),
              // Number badge when counted
              if (isCounted)
                Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.7),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${_countedLanterns.toList().indexOf(index) + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              // Lantern with glow halo
              Stack(
                alignment: Alignment.center,
                children: [
                  if (isCounted)
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF6B00)
                                .withValues(alpha: 0.55 * _glowAnim.value),
                            blurRadius: 28,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  AnimatedScale(
                    scale: isCounted ? 1.18 : 1.0,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.elasticOut,
                    child: Text(
                      '🏮',
                      style: TextStyle(
                        fontSize: isCounted ? 58 : 50,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMosqueSkyline() {
    return SizedBox(
      height: 80,
      child: Stack(
        children: [
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF03001C).withValues(alpha: 0.9),
                    const Color(0xFF03001C),
                  ],
                ),
              ),
            ),
          ),
          // Silhouette row of mosque domes
          const Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('🕌', style: TextStyle(fontSize: 38)),
                Text('🌙', style: TextStyle(fontSize: 24)),
                Text('🕌', style: TextStyle(fontSize: 48)),
                Text('⭐', style: TextStyle(fontSize: 18)),
                Text('🕌', style: TextStyle(fontSize: 32)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  Star Field Painter
// ══════════════════════════════════════════════════════
class _Star {
  double x, y, size, speed, phase;
  _Star(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble() * 0.6,
        size = 0.8 + rng.nextDouble() * 2.2,
        speed = 0.3 + rng.nextDouble() * 1.2,
        phase = rng.nextDouble() * pi * 2;
}

class _StarFieldPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  final Size screenSize;

  _StarFieldPainter({required this.stars, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final star in stars) {
      final twinkle = (sin(t * pi * 2 * star.speed + star.phase) + 1) / 2;
      paint.color = Colors.white.withValues(alpha: 0.25 + 0.75 * twinkle);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size * (0.6 + 0.4 * twinkle),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
