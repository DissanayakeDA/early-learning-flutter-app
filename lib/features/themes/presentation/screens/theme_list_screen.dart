import 'package:flutter/material.dart';

import '../../data/themes_data.dart';
import '../../models/theme_module.dart';
import 'theme_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/language_controller.dart';
import '../../../../core/models/mission_model.dart';
import '../../../missions/screens/mission_screen.dart';

class ThemeListScreen extends StatelessWidget {
  const ThemeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Elegant gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF8F0),
                    Color(0xFFFFF0D6),
                    Color(0xFFFFE7D1),
                  ],
                ),
              ),
            ),
          ),
          // Subtle sparkles overlay
          Positioned.fill(
            child: CustomPaint(
              painter: SparklesPainter(),
            ),
          ),
          Column(
            children: [
              const _ThemesHeader(),
              Expanded(
                child: _ThemeGrid(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ThemesHeader extends StatelessWidget {
  const _ThemesHeader();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.45),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF48C06).withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Back button
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: const Color(0xFF1A1A1A),
              iconSize: 24,
            ),
            const Icon(
              Icons.festival_rounded,
              color: Color(0xFFE85D04),
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'අපේ සංස්කෘතිය',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF370617),
                    ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF48C06).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.apps_rounded,
                      size: 16, color: Color(0xFFDC2F02)),
                  const SizedBox(width: 4),
                  Text(
                    '${themesData.length}',
                    style: const TextStyle(
                      color: Color(0xFFDC2F02),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Grid ─────────────────────────────────────────────────────────────────────

class _ThemeGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    double childAspectRatio = 0.85;

    if (width > 900) {
      crossAxisCount = 4;
      childAspectRatio = 0.90;
    } else if (width > 600) {
      crossAxisCount = 3;
      childAspectRatio = 0.88;
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: themesData.length,
      itemBuilder: (context, i) => _ThemeCard(module: themesData[i]),
    );
  }
}

// ─── Theme Card ───────────────────────────────────────────────────────────────

class _ThemeCard extends ConsumerStatefulWidget {
  const _ThemeCard({required this.module});

  final ThemeModule module;

  @override
  ConsumerState<_ThemeCard> createState() => _ThemeCardState();
}

class _ThemeCardState extends ConsumerState<_ThemeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    lowerBound: 0.94,
    upperBound: 1.0,
    value: 1.0,
  );

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _anim.reverse();
  void _onTapUp(TapUpDetails details) => _anim.forward();
  void _onTapCancel() => _anim.forward();

  void _openTheme() {
    Navigator.of(context).push(
      PageRouteBuilder(
        settings: const RouteSettings(name: '/map'),
        pageBuilder: (_, __, ___) {
          if (widget.module.activities.isEmpty) {
            return MissionScreen(
              mission: MissionModel()
                ..themeId = widget.module.id
                ..activityType = 'counting_game',
            );
          }
          return ThemeDetailScreen(module: widget.module);
        },
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.90, end: 1.0).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageControllerProvider);
    final isTamil = currentLanguage.languageCode == AppLanguage.tamil.code;
    final isEnglish = currentLanguage.languageCode == AppLanguage.english.code;
    final title = isEnglish
        ? widget.module.title
        : isTamil && widget.module.tamilTitle != null
            ? widget.module.tamilTitle!
            : widget.module.sinhalaTitle;
    final description = isEnglish && widget.module.englishDescription != null
        ? widget.module.englishDescription!
        : isTamil && widget.module.tamilDescription != null
            ? widget.module.tamilDescription!
            : widget.module.description;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: _openTheme,
      child: ScaleTransition(
        scale: _anim,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF48C06).withOpacity(0.18),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: Colors.white,
              width: 2.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover Image (Top half)
              Expanded(
                flex: 11,
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        widget.module.icon,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFFBA08), Color(0xFFDC2F02)],
                              ),
                            ),
                            child: const Center(
                              child: Icon(Icons.festival_rounded,
                                  size: 48, color: Colors.white),
                            ),
                          );
                        },
                      ),
                      // Play Button overlay
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFDC2F02).withOpacity(0.3),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFFDC2F02),
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Text Content (Bottom half)
              Expanded(
                flex: 9,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white,
                        Color(0xFFFFFBF7),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(30)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12.0, vertical: 8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF370617),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF6A040F),
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
    );
  }
}

// ─── SparklesPainter ───────────────────────────────────────────────────────────

class SparklesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFBA08).withOpacity(0.18)
      ..style = PaintingStyle.fill;

    void drawStar(double cx, double cy, double radius) {
      final path = Path();
      path.moveTo(cx, cy - radius);
      path.quadraticBezierTo(cx, cy, cx + radius, cy);
      path.quadraticBezierTo(cx, cy, cx, cy + radius);
      path.quadraticBezierTo(cx, cy, cx - radius, cy);
      path.quadraticBezierTo(cx, cy, cx, cy - radius);
      path.close();
      canvas.drawPath(path, paint);
    }

    drawStar(size.width * 0.15, size.height * 0.2, 12);
    drawStar(size.width * 0.85, size.height * 0.15, 16);
    drawStar(size.width * 0.75, size.height * 0.45, 10);
    drawStar(size.width * 0.25, size.height * 0.75, 14);
    drawStar(size.width * 0.08, size.height * 0.55, 8);
    drawStar(size.width * 0.90, size.height * 0.82, 12);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

