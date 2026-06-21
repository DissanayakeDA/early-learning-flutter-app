import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/language_controller.dart';
import '../../models/theme_module.dart';
import '../../models/theme_activity.dart';
import 'theme_story_screen.dart';
import 'theme_game_screen.dart';
import 'avurudu_node_painters.dart';
import 'games/avurudu_game_resolver.dart';
import 'fairy_guide.dart';

class ThemeDetailScreen extends ConsumerStatefulWidget {
  final ThemeModule module;

  const ThemeDetailScreen({super.key, required this.module});

  @override
  ConsumerState<ThemeDetailScreen> createState() => _ThemeDetailScreenState();
}

class _ThemeDetailScreenState extends ConsumerState<ThemeDetailScreen> {
  ThemeColors _getThemeColors() {
    final themeId = widget.module.id;
    if (themeId == 'THEME_VESAK') {
      return const ThemeColors(
        appBarBg: Color(0xFF1D3557), // Deep navy
        appBarFg: Color(0xFFFFD166), // Gold
        scaffoldBg: Color(0xFF101B2B),
        progressCardBg: Color(0xFFFFF8E7), // Warm cream
        progressCardBorder: Color(0xFFFFD166),
        progressText: Color(0xFF1D3557),
        progressVal: Color(0xFFFFB703),
        pathArrowColor: Color(0xFFFFB703),
      );
    } else if (themeId == 'THEME_DEEPAWALI') {
      return const ThemeColors(
        appBarBg: Color(0xFF3A0CA3), // Deep purple
        appBarFg: Color(0xFFFFB703), // Gold
        scaffoldBg: Color(0xFF1A0B36),
        progressCardBg: Color(0xFFFFF0D6),
        progressCardBorder: Color(0xFFFFB703),
        progressText: Color(0xFF3A0CA3),
        progressVal: Color(0xFFF72585), // Festive pink
        pathArrowColor: Color(0xFFFB5607),
      );
    } else if (themeId == 'THEME_CHRISTMAS') {
      return const ThemeColors(
        appBarBg: Color(0xFF0F3627), // Deep spruce green
        appBarFg: Color(0xFFFFD166), // Gold
        scaffoldBg: Color(0xFF0A1F16),
        progressCardBg: Color(0xFFFFF5F5), // Crimson/white tint
        progressCardBorder: Color(0xFFE63946),
        progressText: Color(0xFF0F3627),
        progressVal: Color(0xFFE63946), // Red
        pathArrowColor: Color(0xFFE63946),
      );
    } else if (themeId == 'eid') {
      return const ThemeColors(
        appBarBg: Color(0xFF0F2027), // Dark teal/emerald
        appBarFg: Color(0xFFFFD166), // Gold
        scaffoldBg: Color(0xFF071115),
        progressCardBg: Color(0xFFFFFBF0),
        progressCardBorder: Color(0xFFFFB703),
        progressText: Color(0xFF0F2027),
        progressVal: Color(0xFFFFB703),
        pathArrowColor: Color(0xFFFFB703),
      );
    } else {
      // Default / Avurudu
      return const ThemeColors(
        appBarBg: Color(0xFFE76F51), // Orange/terracotta
        appBarFg: Colors.white,
        scaffoldBg: Color(0xFFE8F5E9),
        progressCardBg: Color(0xFFFFF8F0),
        progressCardBorder: Color(0xFFF4A261),
        progressText: Color(0xFF264653),
        progressVal: Color(0xFF2A9D8F),
        pathArrowColor: Color(0xFFE76F51),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getThemeColors();
    int completedCount =
        widget.module.activities.where((a) => a.isCompleted).length;
    double progress = widget.module.activities.isEmpty
        ? 0
        : completedCount / widget.module.activities.length;
    final firstIncompleteIndex =
        widget.module.activities.indexWhere((a) => !a.isCompleted);

    final currentLanguage = ref.watch(languageControllerProvider);
    final isTamil = currentLanguage.languageCode == AppLanguage.tamil.code;
    final isEnglish = currentLanguage.languageCode == AppLanguage.english.code;
    final appBarTitle = isEnglish
        ? widget.module.title
        : isTamil && widget.module.tamilTitle != null
            ? widget.module.tamilTitle!
            : widget.module.sinhalaTitle;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        title: Text(
          appBarTitle,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: colors.appBarFg,
            letterSpacing: 0.5,
            shadows: const [
              Shadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        centerTitle: true,
        backgroundColor: colors.appBarBg,
        foregroundColor: colors.appBarFg,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: colors.progressCardBorder.withOpacity(0.4),
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              widget.module.background ?? 'assets/images/avurudu_map_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: colors.scaffoldBg);
              },
            ),
          ),
          // Dark overlay for readability
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.15)),
          ),

          // Center the map constraints on wide screens (responsiveness)
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16.0, 95.0, 16.0, 40.0),
                itemCount: widget.module.activities.length,
                itemBuilder: (context, index) {
                  final baseActivity = widget.module.activities[index];
                  final appLang = AppLanguage.fromCode(currentLanguage.languageCode);
                  final activity = baseActivity.copyWithLocalizedStrings(appLang);
                  final isLeft = index % 2 == 0;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment:
                            isLeft ? Alignment.centerLeft : Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: isLeft ? 16.0 : 0.0,
                            right: !isLeft ? 16.0 : 0.0,
                          ),
                          child: GestureDetector(
                            onTap: () => _showLanguageSelectionDialog(context, activity),
                            child: SizedBox(
                              width: 140,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PulsingNodeWrapper(
                                    isPulsing: index == firstIncompleteIndex,
                                    glowColor: colors.progressVal,
                                    child: Container(
                                      width: 140,
                                      height: 140,
                                      decoration: BoxDecoration(
                                        gradient: RadialGradient(
                                          colors: [
                                            colors.progressCardBg.withOpacity(0.98),
                                            colors.progressCardBg.withOpacity(0.90),
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.progressCardBorder,
                                          width: 3.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: colors.progressVal.withOpacity(0.45),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                            offset: const Offset(0, 4),
                                          ),
                                          const BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      clipBehavior: Clip.hardEdge,
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: RadialGradient(
                                                  colors: [
                                                    colors.progressCardBorder.withOpacity(0.15),
                                                    Colors.transparent,
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned.fill(
                                            child: activity.id.startsWith('avurudu_')
                                                ? AvuruduNodeIcon(
                                                    activityId: activity.id)
                                                : _getImagePathForActivity(activity.id).isNotEmpty
                                                    ? Image.asset(
                                                        _getImagePathForActivity(
                                                            activity.id),
                                                        fit: BoxFit.cover,
                                                        width: 140,
                                                        height: 140,
                                                        errorBuilder: (context, error,
                                                                stackTrace) =>
                                                            Center(
                                                          child: Text(
                                                            _getEmojiForActivity(
                                                                activity.id),
                                                            style: const TextStyle(
                                                                fontSize: 60,
                                                                fontFamily: 'Roboto'),
                                                          ),
                                                        ),
                                                      )
                                                    : Center(
                                                        child: Text(
                                                          _getEmojiForActivity(
                                                              activity.id),
                                                          style: const TextStyle(
                                                              fontSize: 60,
                                                              fontFamily: 'Roboto'),
                                                        ),
                                                      ),
                                          ),
                                          // Number sequence badge
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: colors.pathArrowColor,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 4,
                                                    offset: Offset(0, 2),
                                                  )
                                                ],
                                              ),
                                              child: Text(
                                                '${index + 1}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (activity.isCompleted)
                                            Positioned(
                                              top: 8,
                                              right: 8,
                                              child: Container(
                                                padding: const EdgeInsets.all(4),
                                                decoration: const BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.check,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: colors.progressCardBg.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: colors.progressCardBorder.withOpacity(0.5),
                                        width: 1.5,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      activity.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: colors.progressText,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (index < widget.module.activities.length - 1)
                        MapPathConnector(fromLeftToRight: isLeft, colors: colors),
                    ],
                  );
                },
              ),
            ),
          ),

          // Fairy guide overlay
          const Positioned(
            bottom: 30,
            right: 20,
            child: FairyGuide(),
          ),

          // Top glassmorphic progress overlay
          Positioned(
            top: 10,
            left: 20,
            right: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.progressCardBg.withOpacity(0.82),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: colors.progressCardBorder.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.progressVal.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'අවසන් කළ චාරිත්‍ර',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: colors.progressText,
                            ),
                          ),
                          Text(
                            '$completedCount / ${widget.module.activities.length}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: colors.progressText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: colors.progressVal.withOpacity(0.2),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: colors.progressCardBorder.withOpacity(0.15),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(colors.progressVal),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getEmojiForActivity(String id) {
    switch (id) {
      case 'avurudu_koha':
        return '🐦';
      case 'avurudu_prep':
        return '🧹';
      case 'avurudu_moon':
        return '🌙';
      case 'avurudu_dawn':
        return '🥛';
      case 'avurudu_temple':
        return '🌸';
      case 'avurudu_hearth':
        return '🔥';
      case 'avurudu_sweets':
        return '🥨';
      case 'avurudu_table':
        return '🍚';
      case 'avurudu_elders':
        return '🙏';

      case 'avurudu_plant':
        return '🌱';

      // Eid Emojis
      case 'eid_welcome':
        return '🕌';
      case 'eid_moon':
        return '🌙';
      case 'eid_mosque':
        return '✨';
      case 'eid_charity':
        return '🪙';
      case 'eid_deeds':
        return '🤲';
      case 'eid_iftar':
        return '🍉';
      case 'eid_clothes':
        return '👕';

      // Vesak Emojis
      case 'vesak_counting':
        return '🔢';
      case 'vesak_sorting':
        return '🧺';
      case 'vesak_listening':
        return '🎧';
      case 'vesak_finding':
        return '🕵️';
      case 'vesak_drawing':
        return '🎨';
      case 'vesak_pattern':
        return '🧩';
      case 'vesak_shadow':
        return '🌓';
      case 'vesak_memory':
        return '🧠';
      case 'vesak_size':
        return '📏';
      case 'vesak_sharing':
        return '🍚';

      // Christmas Emojis
      case 'christmas_counting': return '🔢';
      case 'christmas_sorting': return '🎄';
      case 'christmas_listening': return '🎧';
      case 'christmas_finding': return '🕵️';
      case 'christmas_drawing': return '🎨';
      case 'christmas_pattern': return '🧩';
      case 'christmas_shadow': return '🌓';
      case 'christmas_memory': return '🧠';
      case 'christmas_size': return '📏';

      // Deepawali Emojis
      case 'deepawali_counting_diya': return '🪔';
      case 'deepawali_counting_flower': return '🌺';

      case 'deepawali_rangoli_color': return '🎨';
      case 'deepawali_sweet_tray': return '🥮';
      case 'deepawali_listening': return '🔔';
      case 'deepawali_finding_diya': return '🔎';
      case 'deepawali_finding_star': return '✨';
      case 'deepawali_pattern': return '💠';
      case 'deepawali_shadow': return '👤';
      case 'deepawali_memory': return '🧠';
      case 'deepawali_size': return '📏';
      case 'deepawali_drawing_rangoli': return '🖍️';
      case 'deepawali_decorate_diya': return '🎉';
      case 'deepawali_sharing': return '💖';

      default:
        return '⭐';
    }
  }

  String _getImagePathForActivity(String id) {
    if (id.startsWith('avurudu_') || id.startsWith('eid_') || id.startsWith('vesak_') || id.startsWith('christmas_') || id.startsWith('deepawali_')) {
      return '';
    }
    switch (id) {
      case 'avurudu_koha':
        return 'assets/images/avurudu_koha.png';
      case 'avurudu_prep':
        return 'assets/images/avurudu_prep.png';
      case 'avurudu_moon':
        return 'assets/images/avurudu_moon.jpg';
      case 'avurudu_dawn':
        return 'assets/images/avurudu_dawn.jpg';
      case 'avurudu_temple':
        return 'assets/images/avurudu_temple.png';
      case 'avurudu_hearth':
        return 'assets/images/avurudu_hearth.png';
      case 'avurudu_sweets':
        return 'assets/images/sweets.png';
      case 'avurudu_table':
        return 'assets/images/avurudu_table.jpg';
      case 'avurudu_elders':
        return 'assets/images/avurudu_elders.jpg';

      case 'avurudu_plant':
        return 'assets/images/avurudu_plant.png';
      default:
        return 'assets/images/avurudu_moon.jpg';
    }
  }

  void _showLanguageSelectionDialog(BuildContext context, ThemeActivity activity) {
    final colors = _getThemeColors();
    final themeColor = colors.progressCardBorder;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Dialog(
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
              side: BorderSide(color: themeColor.withValues(alpha: 0.4), width: 3),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isLandscape ? 12 : 24,
              ),
              constraints: BoxConstraints(maxWidth: isLandscape ? 450 : 400),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🗣️✨',
                      style: TextStyle(fontSize: isLandscape ? 32 : 44),
                    ),
                    SizedBox(height: isLandscape ? 8 : 16),
                    Text(
                      'භාෂාව තෝරන්න\nமொழி தேர்வு செய்யவும்\nSelect Language',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isLandscape ? 16 : 20,
                        fontWeight: FontWeight.bold,
                        color: themeColor.darken(0.15),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: isLandscape ? 12 : 24),
                    Row(
                      children: [
                        // Sinhala Option Card
                        Expanded(
                          child: _LanguageCard(
                            onTap: () async {
                              await ref.read(languageControllerProvider.notifier).setLanguage(AppLanguage.sinhala);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                _navigateToGame(context, activity);
                              }
                            },
                            emoji: '🇱🇰',
                            title: 'සිංහල',
                            titleColor: const Color(0xFF004D40),
                            gradientColors: const [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
                            borderColor: const Color(0xFF80CBC4),
                            compact: isLandscape,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Tamil Option Card
                        Expanded(
                          child: _LanguageCard(
                            onTap: () async {
                              await ref.read(languageControllerProvider.notifier).setLanguage(AppLanguage.tamil);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                _navigateToGame(context, activity);
                              }
                            },
                            emoji: '🦚',
                            title: 'தமிழ்',
                            titleColor: const Color(0xFFE65100),
                            gradientColors: const [Color(0xFFFFF3E0), Color(0xFFFFCC80)],
                            borderColor: const Color(0xFFFFB74D),
                            compact: isLandscape,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // English Option Card
                        Expanded(
                          child: _LanguageCard(
                            onTap: () async {
                              await ref.read(languageControllerProvider.notifier).setLanguage(AppLanguage.english);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                _navigateToGame(context, activity);
                              }
                            },
                            emoji: '🇬🇧',
                            title: 'English',
                            titleColor: const Color(0xFF0D47A1),
                            gradientColors: const [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                            borderColor: const Color(0xFF90CAF9),
                            compact: isLandscape,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToGame(BuildContext context, ThemeActivity baseActivity) {
    final currentLanguage = ref.read(languageControllerProvider);
    final appLang = AppLanguage.fromCode(currentLanguage.languageCode);
    final activity = baseActivity.copyWithLocalizedStrings(appLang);

    if (activity.gameType == ThemeGameType.storybook) {
      Navigator.push(
              context,
              PageCurlRoute(
                  builder: (_) => ThemeStoryScreen(activity: activity)))
          .then((_) => setState(() {}));
    } else if (activity.gameType == ThemeGameType.custom) {
      Widget customGame = getGameScreen(activity, widget.module);
      Navigator.push(context, PageCurlRoute(builder: (_) => customGame))
          .then((_) => setState(() {}));
    } else {
      Navigator.push(
              context,
              PageCurlRoute(
                  builder: (_) => ThemeGameScreen(activity: activity)))
          .then((_) => setState(() {}));
    }
  }
}

// ── Scale & Fade transition ──────────────────────────────────────────
class PageCurlRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  PageCurlRoute({required this.builder})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        );
}

class MapPathConnector extends StatelessWidget {
  final bool fromLeftToRight;
  final ThemeColors colors;

  const MapPathConnector({
    super.key,
    required this.fromLeftToRight,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: CustomPaint(
        painter: PathPainter(
          fromLeftToRight: fromLeftToRight,
          arrowColor: colors.pathArrowColor,
        ),
      ),
    );
  }
}

class PathPainter extends CustomPainter {
  final bool fromLeftToRight;
  final Color arrowColor;

  PathPainter({required this.fromLeftToRight, required this.arrowColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path();
    if (fromLeftToRight) {
      path.moveTo(size.width * 0.15, 0);
      path.cubicTo(
        size.width * 0.15,
        size.height * 0.5,
        size.width * 0.85,
        size.height * 0.5,
        size.width * 0.85,
        size.height,
      );
    } else {
      path.moveTo(size.width * 0.85, 0);
      path.cubicTo(
        size.width * 0.85,
        size.height * 0.5,
        size.width * 0.15,
        size.height * 0.5,
        size.width * 0.15,
        size.height,
      );
    }

    const dashWidth = 8.0;
    const dashSpace = 6.0;
    double distance = 0.0;
    final pathMetrics = path.computeMetrics();
    for (final pdf in pathMetrics) {
      while (distance < pdf.length) {
        canvas.drawPath(
          pdf.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }

    final arrowPaint = Paint()
      ..color = arrowColor
      ..style = PaintingStyle.fill;

    if (fromLeftToRight) {
      final arrowPath = Path()
        ..moveTo(size.width * 0.85, size.height)
        ..lineTo(size.width * 0.80, size.height - 12)
        ..lineTo(size.width * 0.90, size.height - 12)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    } else {
      final arrowPath = Path()
        ..moveTo(size.width * 0.15, size.height)
        ..lineTo(size.width * 0.10, size.height - 12)
        ..lineTo(size.width * 0.20, size.height - 12)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ThemeColors {
  final Color appBarBg;
  final Color appBarFg;
  final Color scaffoldBg;
  final Color progressCardBg;
  final Color progressCardBorder;
  final Color progressText;
  final Color progressVal;
  final Color pathArrowColor;

  const ThemeColors({
    required this.appBarBg,
    required this.appBarFg,
    required this.scaffoldBg,
    required this.progressCardBg,
    required this.progressCardBorder,
    required this.progressText,
    required this.progressVal,
    required this.pathArrowColor,
  });
}

// ── PulsingNodeWrapper Widget ──────────────────────────────────────────
class PulsingNodeWrapper extends StatefulWidget {
  final Widget child;
  final bool isPulsing;
  final Color glowColor;

  const PulsingNodeWrapper({
    super.key,
    required this.child,
    required this.isPulsing,
    required this.glowColor,
  });

  @override
  State<PulsingNodeWrapper> createState() => _PulsingNodeWrapperState();
}

class _PulsingNodeWrapperState extends State<PulsingNodeWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _glowScale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _glowScale = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    if (widget.isPulsing) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PulsingNodeWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulsing && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.isPulsing && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPulsing) return widget.child;

    return AnimatedBuilder(
      animation: _glowScale,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withOpacity(0.35 * (1.15 - _glowScale.value) / 0.15),
                blurRadius: 18 * _glowScale.value,
                spreadRadius: 8 * (_glowScale.value - 1.0) * 10,
              ),
            ],
          ),
          child: Transform.scale(
            scale: _glowScale.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

// ── Bouncy Language Selection Card ──────────────────────────────────────────
class _LanguageCard extends StatefulWidget {
  final VoidCallback onTap;
  final String emoji;
  final String title;
  final Color titleColor;
  final List<Color> gradientColors;
  final Color borderColor;
  final bool compact;

  const _LanguageCard({
    required this.onTap,
    required this.emoji,
    required this.title,
    required this.titleColor,
    required this.gradientColors,
    required this.borderColor,
    this.compact = false,
  });

  @override
  State<_LanguageCard> createState() => _LanguageCardState();
}

class _LanguageCardState extends State<_LanguageCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.92,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.reverse(),
      onTapUp: (_) => _controller.forward(),
      onTapCancel: () => _controller.forward(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _controller,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: widget.compact ? 10 : 20,
            horizontal: 6,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(widget.compact ? 18 : 24),
            border: Border.all(
              color: widget.borderColor,
              width: widget.compact ? 2 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.borderColor.withValues(alpha: 0.3),
                blurRadius: widget.compact ? 5 : 8,
                offset: Offset(0, widget.compact ? 2 : 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.emoji,
                style: TextStyle(fontSize: widget.compact ? 36 : 48),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.title,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: widget.compact ? 15 : 18,
                    fontWeight: FontWeight.bold,
                    color: widget.titleColor,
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

extension _ColorDarken on Color {
  Color darken([double amount = 0.2]) {
    assert(amount >= 0 && amount <= 1);
    final hsv = HSVColor.fromColor(this);
    final darkenedValue = (hsv.value - amount).clamp(0.0, 1.0);
    return hsv.withValue(darkenedValue).toColor();
  }
}
