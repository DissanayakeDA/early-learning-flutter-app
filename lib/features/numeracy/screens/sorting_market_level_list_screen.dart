import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../core/localization/localized_text.dart';
import '../widgets/game_background.dart';

import '../widgets/level_card.dart';
import 'sort_by_color_scene.dart';

class SortingMarketLevelListScreen extends StatelessWidget {
  const SortingMarketLevelListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          LocalizedText('වර්ග කිරීමේ පොළ', ta: 'வகைப்படுத்தும் சந்தை', en: 'Sorting Market').current,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          GameAsset(
            'assets/images/math-func/market.svg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => GameAsset(
              'assets/images/math-func/list-background.svg',
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay to ensure readable text
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.transparent,
                  Colors.black.withOpacity(0.2),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  // Level 1: Sort by Color
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: LevelCard(
                        title: LocalizedText('පාට අනුව වෙන් කරමු', ta: 'நிறத்தின் படி பிரிப்போம்', en: "Let's sort by color").current,
                        subtitle: LocalizedText('රතු, කහ, කොළ පාට දේවල් වෙන් කරන්න', ta: 'சிவப்பு, மஞ்சள், பச்சை நிற பொருட்களைப் பிரியுங்கள்', en: 'Separate red, yellow, green things').current,
                        levelNumber: 1,
                        onStart: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              settings:
                                  const RouteSettings(name: '/level_list'),
                              builder: (_) => const SortByColorScene(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Curved Path Image
                  SizedBox(
                    height: 100,
                    child: CustomPaint(
                      painter: _CurvedPathPainter(),
                    ),
                  ),

                  // Level 2: Sort by Shape
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: LevelCard(
                        title: LocalizedText('හැඩ අනුව වෙන් කරමු', ta: 'வடிவத்தின் படி பிரிப்போம்', en: "Let's sort by shape").current,
                        subtitle: LocalizedText('රවුම්, චතුරස්ර, ත්රිකෝණ හැඩ වෙන් කරන්න', ta: 'வட்டம், சதுரம், முக்கோணம் வடிவங்களைப் பிரியுங்கள்', en: 'Separate circles, squares, triangles').current,
                        levelNumber: 2,
                        onStart: () {
                          // The second level doesn't need to be immediately clickable if it's locked, but for now we'll allow it.
                          // Usually they unlock it after the first level, but we will make it open for testing.
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvedPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Simple S-curve connecting left card to right card
    path.moveTo(size.width * 0.2, 0);
    path.cubicTo(
      size.width * 0.2,
      size.height * 0.5,
      size.width * 0.8,
      size.height * 0.5,
      size.width * 0.8,
      size.height,
    );

    // Draw dots
    final dashPaint = Paint()
      ..color = Colors.orangeAccent
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);

    // Simple dash effect
    const dashWidth = 10.0;
    const dashSpace = 15.0;
    double distance = 0.0;
    for (ui.PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        canvas.drawPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          dashPaint,
        );
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
