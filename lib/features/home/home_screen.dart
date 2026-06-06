import 'package:flutter/material.dart';

import '../stories/screens/story_library_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4EA),
      body: SafeArea(
        child: Row(
          children: [
            // ── Left: branding ───────────────────────────────────────────
            Expanded(
              flex: 38,
              child: _Branding(),
            ),

            // Divider
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(vertical: 32),
              color: Colors.black.withValues(alpha: 0.07),
            ),

            // ── Right: feature cards ─────────────────────────────────────
            Expanded(
              flex: 62,
              child: _FeatureArea(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Branding panel ───────────────────────────────────────────────────────────

class _Branding extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D8B6F), Color(0xFF059669)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D8B6F).withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.school_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          // App name
          const Text(
            'Early\nLearning',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1A1A1A),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),

          // Tagline
          Text(
            'Sinhala · Age 2 – 5',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 24),

          // Decorative dots
          Row(
            children: [
              for (final c in [
                const Color(0xFF0D8B6F),
                const Color(0xFFFFB300),
                const Color(0xFFE53935),
                const Color(0xFF1565C0),
              ])
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Feature area ─────────────────────────────────────────────────────────────

class _FeatureArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Main: කතා පොත
          _FeatureCard(
            imagePath: 'assets/icons/story.jpg',
            sinhala: 'කතා පොත',
            subtitle: 'Sinhala stories for little learners',
            color: const Color(0xFF0D8B6F),
            onTap: () => Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const StoryLibraryScreen(),
                transitionsBuilder: (_, anim, __, child) => FadeTransition(
                  opacity: anim,
                  child: child,
                ),
                transitionDuration: const Duration(milliseconds: 280),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Placeholder row for future features
          const Row(
            children: [
              Expanded(
                child: _PlaceholderCard(
                  icon: Icons.music_note_rounded,
                  label: 'ගී',
                  color: Color(0xFFE65100),
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: _PlaceholderCard(
                  icon: Icons.brush_rounded,
                  label: 'ක්‍රියා',
                  color: Color(0xFF1565C0),
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: _PlaceholderCard(
                  icon: Icons.calculate_rounded,
                  label: 'ගණිත',
                  color: Color(0xFF6A1B9A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Feature card ─────────────────────────────────────────────────────────────

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.imagePath,
    required this.sinhala,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String imagePath;
  final String sinhala;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 106,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, Colors.black, 0.18)!],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Row(
            children: [
              // Image — fills left side edge-to-edge
              SizedBox(
                width: 140,
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.white.withValues(alpha: 0.15),
                    child: const Icon(Icons.menu_book_rounded,
                        size: 40, color: Colors.white),
                  ),
                ),
              ),

              // Text + arrow
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 22, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              sinhala,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.80),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Placeholder card ─────────────────────────────────────────────────────────

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color.withValues(alpha: 0.5), size: 26),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.55),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'soon',
            style: TextStyle(
              color: color.withValues(alpha: 0.35),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
