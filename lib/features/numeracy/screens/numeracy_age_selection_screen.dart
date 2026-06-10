import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF8FD0F0),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Illustrated nature background (orientation-aware)
          SvgPicture.asset(
            isLandscape
                ? 'assets/images/math-func/agesel-bg-lands.svg'
                : 'assets/images/math-func/agesel-bg.svg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            placeholderBuilder: (_) =>
                const ColoredBox(color: Color(0xFF8FD0F0)),
          ),

          // 2. Soft scrim so text stays readable over the artwork
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.06),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.10),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),

          // 3. Gentle floating decorations
          ..._buildFloatingDecorations(),

          // 4. Content
          SafeArea(
            child: isLandscape
                ? _buildLandscapeContent()
                : _buildPortraitContent(),
          ),
        ],
      ),
    );
  }

  // ── Layouts ─────────────────────────────────────────────────────────────

  Widget _buildPortraitContent() {
    return Column(
      children: [
        const SizedBox(height: 14),
        _buildHeader(),
        const SizedBox(height: 18),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                Expanded(child: _animatedCard(first: true)),
                const SizedBox(height: 18),
                Expanded(child: _animatedCard(first: false)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildMascotWelcome(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildLandscapeContent() {
    return Column(
      children: [
        const SizedBox(height: 10),
        _buildHeader(),
        const SizedBox(height: 12),
        // Cards side by side so they get enough height in landscape
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _animatedCard(first: true)),
                const SizedBox(width: 16),
                Expanded(child: _animatedCard(first: false)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildMascotWelcome(compact: true),
        const SizedBox(height: 12),
      ],
    );
  }

  // Slide+fade wrapped age card. [first] picks the 3-4 (slide from left)
  // or 4-5 (slide from right) card.
  Widget _animatedCard({required bool first}) {
    final card = first
        ? _buildAgeCard(
            title: 'අවුරුදු 3-4',
            subtitle: 'පුංචි ඉගෙනුම් ක්‍රීඩා',
            emoji: '🧒',
            primary: const Color(0xFFFF9A3D),
            accent: const Color(0xFFFFC861),
            decorEmojis: const ['🌸', '🦋', '🌈'],
            onTap: () => _navigateTo(const NumeracyLevelListScreen()),
          )
        : _buildAgeCard(
            title: 'අවුරුදු 4-5',
            subtitle: 'තවත් අභියෝගාත්මක ක්‍රීඩා',
            emoji: '🏆',
            primary: const Color(0xFF7C6FE8),
            accent: const Color(0xFF67B0EC),
            decorEmojis: const ['⭐', '🚀', '🎯'],
            onTap: () => _navigateTo(const Age45ZoneListScreen()),
          );

    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset(first ? -1 : 1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _entranceCtrl,
        curve: Interval(first ? 0.2 : 0.35, first ? 0.7 : 0.85,
            curve: Curves.easeOutBack),
      )),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _entranceCtrl,
          curve: Interval(first ? 0.2 : 0.35, first ? 0.6 : 0.7),
        ),
        child: card,
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          // Round back button
          Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF558B2F).withValues(alpha: 0.45),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Green title banner
          Expanded(
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF9CCC65), Color(0xFF7CB342)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFFFE082), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF558B2F).withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '🌼  වයස තෝරන්න  🌼',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.3,
                      shadows: [
                        Shadow(
                            color: Color(0x55000000),
                            blurRadius: 4,
                            offset: Offset(0, 2)),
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
    required Color primary,
    required Color accent,
    required List<String> decorEmojis,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: accent, width: 3),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: Stack(
              children: [
                // Soft colored corner wash
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.18),
                    ),
                  ),
                ),

                // Decorative floating emojis
                ...decorEmojis.asMap().entries.map((entry) {
                  final i = entry.key;
                  final e = entry.value;
                  return Positioned(
                    right: 14 + (i * 34).toDouble(),
                    top: 10 + (i * 16).toDouble(),
                    child: AnimatedBuilder(
                      animation: _floatCtrl,
                      builder: (context, child) {
                        final offset = math.sin(
                                _floatCtrl.value * math.pi * 2 + i * 1.5) *
                            6;
                        return Transform.translate(
                          offset: Offset(0, offset),
                          child: child,
                        );
                      },
                      child: Text(e,
                          style: TextStyle(
                              fontSize: 24 - (i * 3).toDouble(),
                              color: primary.withValues(alpha: 0.5))),
                    ),
                  );
                }),

                // Main content (vertically centered so it sits nicely in
                // both the short portrait cards and taller landscape cards)
                Positioned.fill(
                  child: Center(
                    child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      // Big emoji circle
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [accent, primary],
                          ),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                            child: Text(emoji,
                                style: const TextStyle(fontSize: 38))),
                      ),
                      const SizedBox(width: 18),
                      // Text content
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                color: primary,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6D6D6D),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Go button
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 9),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [accent, primary],
                                ),
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: primary.withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'ආරම්භ කරමු',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded,
                                      size: 17, color: Colors.white),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Teddy mascot welcome ───────────────────────────────────────────────

  Widget _buildMascotWelcome({bool compact = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Bouncing teddy mascot
          AnimatedBuilder(
            animation: _floatCtrl,
            builder: (context, child) {
              final offset = math.sin(_floatCtrl.value * math.pi * 2) * 5;
              return Transform.translate(
                offset: Offset(0, offset),
                child: child,
              );
            },
            child: SizedBox(
              width: compact ? 64 : 88,
              height: compact ? 70 : 96,
              child: Image.asset(
                'assets/images/math-func/big-teddy.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Center(
                    child: Text('🧸',
                        style: TextStyle(fontSize: compact ? 40 : 56))),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Speech bubble
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: 18, vertical: compact ? 10 : 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFFFE082), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'ආයුබෝවන්! අපි එකට ගණිත චාරිකාවක් යමුද? 🎉',
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 13 : 14,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: const Color(0xFF4E342E),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Floating decorations ───────────────────────────────────────────────

  List<Widget> _buildFloatingDecorations() {
    final decorations = <Widget>[];
    const items = [
      (0.10, 0.08, '✨', 20.0),
      (0.16, 0.86, '⭐', 18.0),
      (0.30, 0.06, '🌟', 20.0),
      (0.40, 0.90, '💫', 16.0),
      (0.58, 0.07, '🎀', 18.0),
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
                  math.sin(_floatCtrl.value * math.pi * 2 + i * 0.8) * 10;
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
                    color: Colors.white.withValues(alpha: 0.7))),
          ),
        ),
      );
    }
    return decorations;
  }
}
