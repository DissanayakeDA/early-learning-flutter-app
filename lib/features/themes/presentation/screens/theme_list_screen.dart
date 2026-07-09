import 'dart:ui';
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
import '../widgets/reusable_theme_widgets.dart';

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
  static const Set<String> _alwaysUnlockedThemeIds = {};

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

  late final AnimationController _rotateCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  late final Animation<double> _pulseScale = Tween<double>(begin: 0.96, end: 1.08).animate(
    CurvedAnimation(parent: _pulseAnim, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _anim.dispose();
    _pulseAnim.dispose();
    _rotateCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _anim.reverse();
  void _onTapUp(TapUpDetails details) => _anim.forward();
  void _onTapCancel() => _anim.forward();

  void _openTheme() {
    final index = themesData.indexOf(widget.module);
    final isLocked = index > 0 &&
        !_alwaysUnlockedThemeIds.contains(widget.module.id) &&
        widget.module.id != 'eid' &&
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

    final index = themesData.indexOf(widget.module);
    final isLocked = index > 0 &&
      !_alwaysUnlockedThemeIds.contains(widget.module.id) &&
      widget.module.id != 'eid' &&
        themesData[index - 1].progress < 1.0;

    // Premium colorful borders matching the Math/Numeracy card system
    final Map<String, Color> themeColors = {
      'avurudu': const Color(0xFFFB8B24), // Vibrant Orange
      'eid': const Color(0xFF4361EE), // Cool Blue
      'THEME_VESAK': const Color(0xFFF72585), // Neon Pink/Rose
      'THEME_CHRISTMAS': const Color(0xFF2EC4B6), // Turquoise
      'THEME_DEEPAWALI': const Color(0xFFFFB703), // Sunny Gold
    };
    final activeColor = themeColors[widget.module.id] ?? const Color(0xFFE85D04);


    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: _openTheme,
      child: ScaleTransition(
        scale: _anim,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(38),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Stack(
              children: [
                // Card container with glass fill + dual shadow + border
                Container(
                  decoration: BoxDecoration(
                    color: isLocked
                        ? Colors.white.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.26),
                    borderRadius: BorderRadius.circular(38),
                    boxShadow: [
                      // Accent slab shadow (3D raise)
                      BoxShadow(
                        color: isLocked
                            ? const Color(0xFFC3C7DB)
                            : themeDeepen(activeColor),
                        blurRadius: 0,
                        offset: const Offset(0, 5),
                      ),
                      // Ambient glow
                      BoxShadow(
                        color: (isLocked
                                ? const Color(0xFFC3C7DB)
                                : activeColor)
                            .withValues(alpha: isLocked ? 0.20 : 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 9),
                      ),
                    ],
                    border: Border.all(
                      color: isLocked
                          ? const Color(0xFFC3C7DB)
                          : activeColor,
                      width: 5.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Cover Image (Top half)
                      Expanded(
                        flex: 11,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32)),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Theme image — greyscale + dim when locked
                              ColorFiltered(
                                colorFilter: isLocked
                                    ? const ColorFilter.mode(
                                        Colors.grey, BlendMode.saturation)
                                    : const ColorFilter.mode(
                                        Colors.transparent,
                                        BlendMode.multiply),
                                child: Opacity(
                                  opacity: isLocked ? 0.55 : 1.0,
                                  child: Image(
                                    image: AppAssets.image(widget.module.icon),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: isLocked
                                                ? [
                                                    Colors.grey.shade300,
                                                    Colors.grey.shade500
                                                  ]
                                                : [
                                                    const Color(0xFFFFBA08),
                                                    const Color(0xFFDC2F02)
                                                  ],
                                          ),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.festival_rounded,
                                            size: 48,
                                            color: Colors.white.withValues(
                                                alpha: isLocked ? 0.5 : 1.0),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              // Center lock overlay with animated sparkles
                              if (isLocked)
                                Center(
                                  child: ScaleTransition(
                                    scale: _pulseScale,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.center,
                                      children: [
                                        // Rotating sparkles & stars
                                        RotationTransition(
                                          turns: _rotateCtrl,
                                          child: const SizedBox(
                                            width: 100,
                                            height: 100,
                                            child: Stack(
                                              children: [
                                                Positioned(
                                                  top: 0,
                                                  right: 8,
                                                  child: Text('✨', style: TextStyle(fontSize: 22)),
                                                ),
                                                Positioned(
                                                  bottom: 0,
                                                  left: 4,
                                                  child: Text('⭐', style: TextStyle(fontSize: 18, color: Colors.amber)),
                                                ),
                                                Positioned(
                                                  top: 36,
                                                  left: -6,
                                                  child: Text('✨', style: TextStyle(fontSize: 16)),
                                                ),
                                                Positioned(
                                                  bottom: 24,
                                                  right: -6,
                                                  child: Text('⭐', style: TextStyle(fontSize: 15, color: Colors.amber)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        // Cute gold padlock container
                                        Container(
                                          width: 66,
                                          height: 66,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFFFFF9C4), // Soft cream-yellow
                                                Color(0xFFFFD54F), // Gold yellow
                                              ],
                                            ),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 3.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFF8F00).withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.lock_rounded,
                                            color: Color(0xFFFF8F00),
                                            size: 28,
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
                      // Title pill label (bottom)
                      Expanded(
                        flex: 9,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isLocked
                                  ? [
                                      Colors.white.withValues(alpha: 0.80),
                                      Colors.white.withValues(alpha: 0.60),
                                    ]
                                  : [
                                      Colors.white.withValues(alpha: 0.88),
                                      Colors.white.withValues(alpha: 0.70),
                                    ],
                            ),
                            borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(32)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              child: isLocked
                                  ? Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFF8A8F9E),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : ThemeHeaderPill(
                                      text: title,
                                      accentColor: activeColor,
                                      fontSize: 13,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 5),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Glossy top highlight strip over whole card
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 18,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(38)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.50),
                          Colors.white.withValues(alpha: 0.0),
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
}

