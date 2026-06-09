import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

import 'numeracy_level_list_screen.dart';
import 'age_45_zone_list_screen.dart';

class NumeracyAgeSelectionScreen extends StatefulWidget {
  const NumeracyAgeSelectionScreen({super.key});

  @override
  State<NumeracyAgeSelectionScreen> createState() =>
      _NumeracyAgeSelectionScreenState();
}

class _NumeracyAgeSelectionScreenState extends State<NumeracyAgeSelectionScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  void _navigateTo(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Rich gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF667eea),
                    Color(0xFF764ba2),
                    Color(0xFFf093fb),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // 2. Animated floating decorations
          ..._buildFloatingDecorations(),

          // 3. Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Back button + Title header
                _buildHeader(),

                const SizedBox(height: 12),

                // Bunny welcome
                _buildBunnyWelcome(),

                const SizedBox(height: 20),

                // Age cards
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Expanded(
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(-1, 0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: _entranceCtrl,
                              curve: const Interval(0.2, 0.7,
                                  curve: Curves.easeOutCubic),
                            )),
                            child: FadeTransition(
                              opacity: CurvedAnimation(
                                parent: _entranceCtrl,
                                curve: const Interval(0.2, 0.6),
                              ),
                              child: _buildAgeCard(
                                title: 'අවුරුදු 3-4',
                                subtitle: 'පුංචි ඉගෙනුම් ක්‍රීඩා',
                                emoji: '🧒',
                                gradientColors: const [
                                  Color(0xFFFF6B6B),
                                  Color(0xFFee5a24),
                                ],
                                decorEmojis: const ['🌸', '🦋', '🌈'],
                                onTap: () => _navigateTo(
                                    const NumeracyLevelListScreen()),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: _entranceCtrl,
                              curve: const Interval(0.35, 0.85,
                                  curve: Curves.easeOutCubic),
                            )),
                            child: FadeTransition(
                              opacity: CurvedAnimation(
                                parent: _entranceCtrl,
                                curve: const Interval(0.35, 0.7),
                              ),
                              child: _buildAgeCard(
                                title: 'අවුරුදු 4-5',
                                subtitle: 'තවත් අභියෝගාත්මක ක්‍රීඩා',
                                emoji: '🏆',
                                gradientColors: const [
                                  Color(0xFF6C5CE7),
                                  Color(0xFF0984e3),
                                ],
                                decorEmojis: const ['⭐', '🚀', '🎯'],
                                onTap: () =>
                                    _navigateTo(const Age45ZoneListScreen()),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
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

  // ── Header ──────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Row(
              children: [
                // Back button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Text(
                  '🌟  වයස තෝරන්න  🌟',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                    shadows: [
                      Shadow(
                          color: Color(0x55000000),
                          blurRadius: 8,
                          offset: Offset(0, 2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Bunny welcome ──────────────────────────────────────────────────────

  Widget _buildBunnyWelcome() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Bunny avatar with glow
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFF6B6B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
                    blurRadius: 16,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: ClipOval(
              child: Container(
                color: Colors.white,
                child: Image.asset(
                  'assets/images/math-func/bunny-smile.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('🐰', style: TextStyle(fontSize: 28))),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Speech bubble
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3), width: 1),
                  ),
                  child: const Text(
                    'ආයුබෝවන්! අපි එකට ගණිත චාරිකාවක් යමුද? 🎉',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                            color: Color(0x44000000),
                            blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Age card ───────────────────────────────────────────────────────────

  Widget _buildAgeCard({
    required String title,
    required String subtitle,
    required String emoji,
    required List<Color> gradientColors,
    required List<String> decorEmojis,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                // Decorative floating emojis
                ...decorEmojis.asMap().entries.map((entry) {
                  final i = entry.key;
                  final e = entry.value;
                  return Positioned(
                    right: 10 + (i * 40).toDouble(),
                    top: 10 + (i * 20).toDouble(),
                    child: AnimatedBuilder(
                      animation: _floatCtrl,
                      builder: (context, child) {
                        final offset = math.sin(
                                _floatCtrl.value * math.pi * 2 + i * 1.5) *
                            8;
                        return Transform.translate(
                          offset: Offset(0, offset),
                          child: child,
                        );
                      },
                      child: Text(e,
                          style: TextStyle(
                              fontSize: 28 - (i * 3).toDouble(),
                              color: Colors.white.withValues(alpha: 0.6))),
                    ),
                  );
                }),

                // Frosted glass inner panel
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),

                // Main content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      // Big emoji circle
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child:
                            Center(child: Text(emoji, style: const TextStyle(fontSize: 40))),
                      ),
                      const SizedBox(width: 20),
                      // Text content
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                      color: Color(0x44000000), blurRadius: 6),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Go button
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 9),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    width: 1.5),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'ආරම්භ කරමු',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded,
                                      size: 16, color: Colors.white),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Floating decorations ───────────────────────────────────────────────

  List<Widget> _buildFloatingDecorations() {
    final decorations = <Widget>[];
    const items = [
      (0.08, 0.1, '✨', 20.0),
      (0.15, 0.85, '⭐', 18.0),
      (0.35, 0.05, '🌟', 22.0),
      (0.5, 0.92, '💫', 16.0),
      (0.65, 0.08, '🎀', 20.0),
      (0.8, 0.88, '🌸', 18.0),
      (0.92, 0.15, '🦋', 16.0),
    ];

    for (int i = 0; i < items.length; i++) {
      final (top, left, emoji, size) = items[i];
      decorations.add(
        Positioned(
          top: MediaQuery.of(context).size.height * top,
          left: MediaQuery.of(context).size.width * left,
          child: AnimatedBuilder(
            animation: _floatCtrl,
            builder: (context, child) {
              final offset =
                  math.sin(_floatCtrl.value * math.pi * 2 + i * 0.8) * 12;
              final rotation =
                  math.sin(_floatCtrl.value * math.pi * 2 + i * 1.2) * 0.15;
              return Transform.translate(
                offset: Offset(0, offset),
                child: Transform.rotate(
                  angle: rotation,
                  child: child,
                ),
              );
            },
            child: Text(emoji,
                style: TextStyle(
                    fontSize: size,
                    color: Colors.white.withValues(alpha: 0.5))),
          ),
        ),
      );
    }
    return decorations;
  }
}
