import 'package:flutter/material.dart';

import '../../data/themes_data.dart';
import '../../models/theme_module.dart';
import 'theme_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/language_controller.dart';
import '../../../../core/models/mission_model.dart';
import '../../../missions/screens/mission_screen.dart';
import '../widgets/theme_header_bar.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/assets/app_assets.dart';

class ThemeListScreen extends StatelessWidget {
  const ThemeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Elegant gradient background
          Positioned.fill(
            child: Image(image: AppAssets.image(
              'assets/images/background/main_bg.jpg'),
              fit: BoxFit.cover,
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
      child: ThemeHeaderBar(
        title: tr(context, 'අපේ සංස්කෘතිය', ta: 'எங்கள் கலாச்சாரம்', en: 'Our Culture'),
        themeColor: const Color(0xFFE85D04),
        onBack: () => Navigator.of(context).maybePop(),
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
    with TickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    lowerBound: 0.94,
    upperBound: 1.0,
    value: 1.0,
  );

  late final AnimationController _pulseAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  late final Animation<double> _pulseScale = Tween<double>(begin: 1.0, end: 1.15).animate(
    CurvedAnimation(parent: _pulseAnim, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _anim.dispose();
    _pulseAnim.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _anim.reverse();
  void _onTapUp(TapUpDetails details) => _anim.forward();
  void _onTapCancel() => _anim.forward();

  void _openTheme() {
    final index = themesData.indexOf(widget.module);
    final isLocked = index > 0 &&
        widget.module.id != 'eid' &&
        widget.module.id != 'THEME_VESAK' &&
        themesData[index - 1].progress < 1.0;

    if (isLocked) {
      final msg = tr(
        context,
        'කරුණාකර කලින් තේමාව සම්පූර්ණ කරන්න!',
        ta: 'முந்தைய கருப்பொருளை முதலில் முடிக்கவும்!',
        en: 'Please complete the previous theme first!',
      );
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      );
      return;
    }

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

    final index = themesData.indexOf(widget.module);
    final isLocked = index > 0 &&
        widget.module.id != 'eid' &&
        widget.module.id != 'THEME_VESAK' &&
        themesData[index - 1].progress < 1.0;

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
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: isLocked
                    ? Colors.black.withOpacity(0.06)
                    : const Color(0xFFF48C06).withOpacity(0.18),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: Colors.white,
              width: 4.0,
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
                      const BorderRadius.vertical(top: Radius.circular(36)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColorFiltered(
                        colorFilter: isLocked
                            ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                            : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                        child: Opacity(
                          opacity: isLocked ? 0.65 : 1.0,
                          child: Image(
                            image: AppAssets.image(widget.module.icon),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: isLocked
                                        ? [Colors.grey.shade400, Colors.grey.shade600]
                                        : [const Color(0xFFFFBA08), const Color(0xFFDC2F02)],
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(Icons.festival_rounded,
                                      size: 48, color: Colors.white),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      // Play / Lock Button overlay
                      Center(
                        child: isLocked
                            ? Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.8),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.lock_rounded,
                                  color: Colors.grey,
                                  size: 32,
                                ),
                              )
                            : ScaleTransition(
                                scale: _pulseScale,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFDC2F02).withOpacity(0.4),
                                        blurRadius: 16,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    color: Color(0xFFDC2F02),
                                    size: 32,
                                  ),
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
                        bottom: Radius.circular(36)),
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
                          style: TextStyle(
                            color: isLocked ? Colors.grey : const Color(0xFF370617),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                          maxLines: 2,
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

