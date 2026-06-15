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


final themeListProvider = Provider<List<ThemeModel>>((ref) {
  return [
    ThemeModel()..themeId = 'THEME_HOME'..titleKey = 'myHome'..iconPath = 'assets/icons/home.png',
    ThemeModel()..themeId = 'THEME_SCHOOL'..titleKey = 'mySchool'..iconPath = 'assets/icons/school.png',
    ThemeModel()..themeId = 'THEME_VILLAGE'..titleKey = 'myVillage'..iconPath = 'assets/icons/village.png',
    ThemeModel()..themeId = 'THEME_MARKET'..titleKey = 'theMarket'..iconPath = 'assets/icons/market.png',
  ];
});

class ThemeMapScreen extends ConsumerStatefulWidget {
  const ThemeMapScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ThemeMapScreen> createState() => _ThemeMapScreenState();
}

class _ThemeMapScreenState extends ConsumerState<ThemeMapScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  int _unlockedThemeCount = 1;
  late AnimationController _pathController;
  late AnimationController _cloudsController;

  @override
  void initState() {
    super.initState();
    _loadUnlockedCount();
    _pathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _cloudsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 35),
    )..repeat();
  }

  @override
  void dispose() {
    _pathController.dispose();
    _cloudsController.dispose();
    _scrollController.dispose();
    super.dispose();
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
      body: Stack(
        children: [
          // 1. Static background layer with waterfall animation
          const Positioned.fill(
            child: StaticBackgroundWithWaterfall(),
          ),

          // Drifting clouds overlay (in the sky area)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 350,
            child: DriftingCloudsWidget(animation: _cloudsController),
          ),
          
          // 2. Drifting magical particles (fireflies, leaves)
          Positioned.fill(
            child: DriftingParticlesWidget(animation: _pathController),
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
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const SmoothScrollPhysics(parent: BouncingScrollPhysics()),
                    child: SizedBox(
                      height: 1200, // Height matching path painting coordinate bounds
                      width: double.infinity,
                      child: AnimatedBuilder(
                        animation: _pathController,
                        builder: (context, child) {
                          return CustomPaint(
                            painter: MapPathPainter(dashOffsetVal: _pathController.value * 50.0),
                            child: child,
                          );
                        },
                        child: Stack(
                          children: _buildNodes(themes, context),
                        ),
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

  List<Widget> _buildNodes(List<ThemeModel> themes, BuildContext context) {
    // Relative coordinates for the path
    final List<Offset> positions = [
      const Offset(0.3, 0.1),
      const Offset(0.7, 0.3),
      const Offset(0.3, 0.5),
      const Offset(0.7, 0.7),
      const Offset(0.4, 0.9),
    ];

    List<Widget> nodes = [];
    for (int i = 0; i < themes.length; i++) {
      if (i < positions.length) {
        final pos = positions[i];
        final bool isLocked = i >= _unlockedThemeCount;
        nodes.add(
          Align(
            alignment: FractionalOffset(pos.dx, pos.dy),
            child: MapNodeWidget(
              theme: themes[i],
              isLocked: isLocked,
              index: i,
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ThemeIntroScreen(theme: themes[i]),
                ));
              },
            ),
          ),
        );
      }
    }
    return nodes;
  }
}

class MapPathPainter extends CustomPainter {
  final double dashOffsetVal;
  MapPathPainter({required this.dashOffsetVal});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.3, size.height * 0.1 + 50); // Offset by node size roughly
    
    // Smooth S-curves down the map
    path.cubicTo(size.width * 0.3, size.height * 0.2, size.width * 0.7, size.height * 0.2, size.width * 0.7, size.height * 0.3 + 50);
    path.cubicTo(size.width * 0.7, size.height * 0.4, size.width * 0.3, size.height * 0.4, size.width * 0.3, size.height * 0.5 + 50);
    path.cubicTo(size.width * 0.3, size.height * 0.6, size.width * 0.7, size.height * 0.6, size.width * 0.7, size.height * 0.7 + 50);
    
    // Draw shadow and animated dashes
    final dashedPath = dashPath(
      path,
      dashArray: CircularIntervalList<double>([30, 20]),
      dashOffset: DashOffset.absolute(-dashOffsetVal), // negative offset moves dashes forward
    );

    // Glow Effect
    canvas.drawPath(
      dashedPath, 
      Paint()
        ..color = Colors.amberAccent.withOpacity(0.5)
        ..strokeWidth = 24
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
    );

    canvas.drawPath(
      dashedPath.shift(const Offset(0, 4)), 
      Paint()
        ..color = Colors.black12
        ..strokeWidth = 16
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
    );

    // Draw dashed path
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) => oldDelegate.dashOffsetVal != dashOffsetVal;
}

// Glassmorphism Frosted Glass Container
class GlassmorphicContainer extends StatelessWidget {
  final double borderRadius;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BoxBorder? border;

  const GlassmorphicContainer({
    Key? key,
    required this.borderRadius,
    required this.child,
    this.padding,
    this.border,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.62),
            borderRadius: BorderRadius.circular(borderRadius),
            border: border ?? Border.all(
              color: Colors.white.withOpacity(0.45),
              width: 1.8,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// Drifting Magical Particles Widget
class DriftingParticlesWidget extends StatelessWidget {
  final Animation<double> animation;
  const DriftingParticlesWidget({Key? key, required this.animation}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return CustomPaint(
          painter: DriftPainter(progress: animation.value),
        );
      },
    );
  }
}

class DriftPainter extends CustomPainter {
  final double progress;
  DriftPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(12345); // Seeded random to keep particle positions stable
    
    // Draw fireflies (glowing golden circles in forest zone)
    for (int i = 0; i < 15; i++) {
      final double xBase = rand.nextDouble() * size.width;
      final double yBase = 250 + rand.nextDouble() * 600;
      
      // Add slight drift using sine waves and animation progress
      final double driftX = math.sin(progress * math.pi * 2 + i) * 15;
      final double driftY = math.cos(progress * math.pi * 2 + i) * 10;
      
      // Pulsing opacity
      final double opacity = 0.3 + 0.5 * math.sin(progress * math.pi * 4 + i).abs();
      
      final Paint glowPaint = Paint()
        ..color = Colors.amberAccent.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..style = PaintingStyle.fill;
        
      canvas.drawCircle(Offset(xBase + driftX, yBase + driftY), 5.0, glowPaint);
      canvas.drawCircle(Offset(xBase + driftX, yBase + driftY), 2.0, Paint()..color = Colors.white.withOpacity(opacity)..style = PaintingStyle.fill);
    }

    // Draw falling green leaves/petals in the lower section
    final leafPaint = Paint()
      ..color = Colors.green.shade400.withOpacity(0.55)
      ..style = PaintingStyle.fill;
      
    for (int i = 0; i < 8; i++) {
      final double xBase = rand.nextDouble() * size.width;
      final double yStart = 600 + rand.nextDouble() * 500;
      // Fall progress moves down and left
      final double fallProgress = (progress + i / 8.0) % 1.0;
      final double x = (xBase - fallProgress * 100) % size.width;
      final double y = yStart + fallProgress * 150;
      
      // Draw leaf shape
      final path = Path();
      path.moveTo(x, y);
      path.quadraticBezierTo(x + 8, y - 4, x + 12, y);
      path.quadraticBezierTo(x + 4, y + 8, x, y);
      path.close();
      
      canvas.save();
      // Rotate the leaf
      canvas.translate(x + 6, y + 2);
      canvas.rotate(fallProgress * math.pi * 2);
      canvas.translate(-(x + 6), -(y + 2));
      canvas.drawPath(path, leafPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant DriftPainter oldDelegate) => oldDelegate.progress != progress;
}

// Drifting clouds overlay widget
class DriftingCloudsWidget extends StatelessWidget {
  final Animation<double> animation;
  const DriftingCloudsWidget({Key? key, required this.animation}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return CustomPaint(
          painter: CloudPainter(progress: animation.value),
        );
      },
    );
  }
}

class CloudPainter extends CustomPainter {
  final double progress;
  CloudPainter({required this.progress});

  void _drawCloud(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawCircle(center, size, paint);
    canvas.drawCircle(center + Offset(-size * 0.7, size * 0.1), size * 0.7, paint);
    canvas.drawCircle(center + Offset(size * 0.7, size * 0.1), size * 0.7, paint);
    canvas.drawCircle(center + Offset(-size * 0.3, -size * 0.3), size * 0.8, paint);
    canvas.drawCircle(center + Offset(size * 0.3, -size * 0.3), size * 0.8, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.38)
      ..style = PaintingStyle.fill;

    // Cloud 1: Slow, large
    {
      final double cloudWidth = 140.0;
      final double x = ((progress + 0.0) % 1.0 * (size.width + cloudWidth)) - (cloudWidth / 2);
      _drawCloud(canvas, Offset(x, 75), 38, paint);
    }

    // Cloud 2: Medium speed, medium size
    {
      final double cloudWidth = 100.0;
      final double x = ((progress + 0.45) % 1.0 * (size.width + cloudWidth)) - (cloudWidth / 2);
      _drawCloud(canvas, Offset(x, 150), 28, paint);
    }

    // Cloud 3: Fast, small
    {
      final double cloudWidth = 80.0;
      final double x = ((progress + 0.75) % 1.0 * (size.width + cloudWidth)) - (cloudWidth / 2);
      _drawCloud(canvas, Offset(x, 230), 20, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CloudPainter oldDelegate) => oldDelegate.progress != progress;
}

// Custom physics for smooth and soft momentum scrolling
class SmoothScrollPhysics extends ScrollPhysics {
  const SmoothScrollPhysics({ScrollPhysics? parent}) : super(parent: parent);

  @override
  SmoothScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SmoothScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // Dampen drag input more for a premium, heavy drag feeling
    return super.applyPhysicsToUserOffset(position, offset * 0.68);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    final Tolerance tolerance = toleranceFor(position);
    if (velocity.abs() >= tolerance.velocity) {
      return FrictionSimulation(
        0.042, // Deceleration constant for a silky smooth, slow, gentle glide to a stop
        position.pixels,
        velocity * 0.52, // Dampen initial flick velocity significantly
        tolerance: tolerance,
      );
    }
    return super.createBallisticSimulation(position, velocity);
  }
}

// Custom Widget to render cover-fitted background image and waterfalls overlay perfectly
class StaticBackgroundWithWaterfall extends StatefulWidget {
  const StaticBackgroundWithWaterfall({Key? key}) : super(key: key);

  @override
  State<StaticBackgroundWithWaterfall> createState() => _StaticBackgroundWithWaterfallState();
}

class _StaticBackgroundWithWaterfallState extends State<StaticBackgroundWithWaterfall> with SingleTickerProviderStateMixin {
  ui.Image? _bgImage;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _loadImage();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  Future<void> _loadImage() async {
    const provider = AssetImage('assets/images/adventure_map_bg.png');
    final ImageStream stream = provider.resolve(ImageConfiguration.empty);
    stream.addListener(ImageStreamListener((ImageInfo info, bool _) {
      if (mounted) {
        setState(() {
          _bgImage = info.image;
        });
      }
    }));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_bgImage == null) {
      return Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/adventure_map_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    return CustomPaint(
      painter: MapBackgroundPainter(
        bgImage: _bgImage!,
        progress: _controller.value,
      ),
    );
  }
}

class MapBackgroundPainter extends CustomPainter {
  final ui.Image bgImage;
  final double progress;

  MapBackgroundPainter({required this.bgImage, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final double srcWidth = bgImage.width.toDouble();
    final double srcHeight = bgImage.height.toDouble();

    // Calculate BoxFit.cover source and destination rectangles
    final double scaleX = size.width / srcWidth;
    final double scaleY = size.height / srcHeight;
    final double scale = math.max(scaleX, scaleY);

    final double destWidth = srcWidth * scale;
    final double destHeight = srcHeight * scale;

    final double destX = (size.width - destWidth) / 2;
    final double destY = (size.height - destHeight) / 2;

    final Rect destRect = Rect.fromLTWH(destX, destY, destWidth, destHeight);
    final Rect srcRect = Rect.fromLTWH(0, 0, srcWidth, srcHeight);

    // Draw the background image cover-fitted
    canvas.drawImageRect(bgImage, srcRect, destRect, Paint());

    // Calculate waterfall coordinates mapped relative to the destination rect
    final double wfLeft = destRect.left + destRect.width * 0.74;
    final double wfWidth = destRect.width * 0.12;
    final double wfTop = destRect.top + destRect.height * 0.44;
    final double wfHeight = destRect.height * 0.14;

    final rand = math.Random(54321);
    
    // Draw falling water streams (cascading lines)
    for (int i = 0; i < 20; i++) {
      final double x = wfLeft + rand.nextDouble() * wfWidth;
      final double yStartFactor = rand.nextDouble() * 0.2;
      final double startY = wfTop + yStartFactor * wfHeight;
      
      final double streamProgress = (progress + rand.nextDouble()) % 1.0;
      final double currentY = startY + streamProgress * (wfTop + wfHeight - startY);
      final double length = 15.0 + rand.nextDouble() * 25.0;
      
      final paint = Paint()
        ..color = Color.lerp(Colors.white, Colors.cyan.shade200, rand.nextDouble())!
            .withOpacity(0.3 + 0.5 * math.sin(streamProgress * math.pi))
        ..strokeWidth = 1.5 + rand.nextDouble() * 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
        
      canvas.drawLine(
        Offset(x, currentY),
        Offset(x, (currentY + length).clamp(wfTop, wfTop + wfHeight)),
        paint,
      );
    }
    
    // Draw splashing foam at the bottom of the waterfall
    final splashPaint = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..style = PaintingStyle.fill;
      
    for (int i = 0; i < 12; i++) {
      final double x = wfLeft + rand.nextDouble() * wfWidth;
      final double splashProgress = (progress + rand.nextDouble()) % 1.0;
      
      final double angle = math.pi + (rand.nextDouble() * math.pi);
      final double speed = 8.0 + rand.nextDouble() * 12.0;
      
      final double dx = math.cos(angle) * speed * splashProgress;
      final double dy = math.sin(angle) * speed * splashProgress - (splashProgress * 5);
      final double radius = (1.0 - splashProgress) * 3.5;
      
      if (radius > 0) {
        canvas.drawCircle(
          Offset(x + dx, wfTop + wfHeight - 2 + dy),
          radius,
          splashPaint,
        );
      }
    }
    
    // Draw misty water ripples at the bottom base pool
    final ripplePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
      
    for (int i = 0; i < 3; i++) {
      final double rippleProgress = (progress + i / 3.0) % 1.0;
      ripplePaint.color = Colors.white.withOpacity((1.0 - rippleProgress) * 0.4);
      
      final double rippleWidth = rippleProgress * wfWidth * 1.6;
      final double rippleHeight = rippleProgress * 8.0;
      
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(wfLeft + wfWidth / 2, wfTop + wfHeight - 1),
          width: rippleWidth,
          height: rippleHeight,
        ),
        ripplePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant MapBackgroundPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.bgImage != bgImage;
}
