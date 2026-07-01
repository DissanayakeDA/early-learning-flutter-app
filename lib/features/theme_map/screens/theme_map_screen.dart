import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/physics.dart';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import '../widgets/map_node_widget.dart';
import '../../../core/models/theme_model.dart';
import 'theme_intro_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/assets/app_assets.dart';


final themeListProvider = Provider<List<ThemeModel>>((ref) {
  return [
    ThemeModel()..themeId = 'THEME_HOME'..titleKey = 'myHome'..iconPath = 'assets/icons/home.png',
    ThemeModel()..themeId = 'THEME_SCHOOL'..titleKey = 'mySchool'..iconPath = 'assets/icons/school.png',
    ThemeModel()..themeId = 'THEME_VILLAGE'..titleKey = 'myVillage'..iconPath = 'assets/icons/village.png',
    ThemeModel()..themeId = 'THEME_MARKET'..titleKey = 'theMarket'..iconPath = 'assets/icons/market.png',
  ];
});

class ThemeMapScreen extends ConsumerStatefulWidget {
  const ThemeMapScreen({super.key});

  @override
  ConsumerState<ThemeMapScreen> createState() => _ThemeMapScreenState();
}

class _ThemeMapScreenState extends ConsumerState<ThemeMapScreen> {
  int _unlockedThemeCount = 1;

  @override
  void initState() {
    super.initState();
    _loadUnlockedCount();
  }

  Future<void> _loadUnlockedCount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _unlockedThemeCount = prefs.getInt('unlockedThemeCount') ?? 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themes = ref.watch(themeListProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Static background layer
          Positioned.fill(
            child: Image(image: AppAssets.image(
              'assets/images/adventure_map_bg.png'),
              fit: BoxFit.cover,
            ),
          ),
          // 2. Dark overlay for readability
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.15)),
          ),

          // 3. Foreground interactive UI content
          SafeArea(
            child: Column(
              children: [
                // Top Header Bar (Glassmorphic)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          // Back Button
                          Container(
                            margin: const EdgeInsets.only(right: 12),
                            child: GlassmorphicContainer(
                              borderRadius: 30,
                              padding: EdgeInsets.zero,
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2E7D32)),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ),
                          // World Title Plaque
                          GlassmorphicContainer(
                            borderRadius: 30,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            child: Row(
                              children: [
                                const Icon(Icons.map, color: Color(0xFF4CAF50)),
                                const SizedBox(width: 8),
                                Text(
                                  l10n?.littleExplorerWorld ?? 'Little Explorer World',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      // Achievements Star
                      GlassmorphicContainer(
                        borderRadius: 30,
                        padding: EdgeInsets.zero,
                        child: IconButton(
                          icon: const Icon(Icons.star_rounded, color: Colors.amber, size: 30),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Scrollable Map Layout
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16.0, 30.0, 16.0, 40.0),
                        itemCount: themes.length,
                        itemBuilder: (context, index) {
                          final theme = themes[index];
                          final isLeft = index % 2 == 0;
                          final bool isLocked = index >= _unlockedThemeCount;

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: isLeft ? 16.0 : 0.0,
                                    right: !isLeft ? 16.0 : 0.0,
                                  ),
                                  child: MapNodeWidget(
                                    theme: theme,
                                    isLocked: isLocked,
                                    index: index,
                                    onTap: () {
                                      Navigator.of(context).push(MaterialPageRoute(
                                        builder: (_) => ThemeIntroScreen(theme: theme),
                                      ));
                                    },
                                  ),
                                ),
                              ),
                              if (index < themes.length - 1)
                                MapPathConnector(
                                  fromLeftToRight: isLeft,
                                  arrowColor: const Color(0xFF4CAF50),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ), // Closes SafeArea
        ],
      ),
    );
  }
}

// Glassmorphism Frosted Glass Container
class GlassmorphicContainer extends StatelessWidget {
  final double borderRadius;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BoxBorder? border;

  const GlassmorphicContainer({
    super.key,
    required this.borderRadius,
    required this.child,
    this.padding,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(borderRadius),
            border: border ?? Border.all(
              color: Colors.white,
              width: 3.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class MapPathConnector extends StatelessWidget {
  final bool fromLeftToRight;
  final Color arrowColor;

  const MapPathConnector({
    super.key,
    required this.fromLeftToRight,
    required this.arrowColor,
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
          arrowColor: arrowColor,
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
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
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

    const dashWidth = 14.0;
    const dashSpace = 10.0;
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
