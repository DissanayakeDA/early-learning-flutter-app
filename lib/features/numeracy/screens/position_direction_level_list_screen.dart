import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../widgets/level_card.dart';
import 'position_under_table_scene.dart';
import '../../../core/assets/app_assets.dart';

class PositionDirectionLevelListScreen extends StatelessWidget {
  const PositionDirectionLevelListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'තැන සහ දිශාව',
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
          Image(image: AppAssets.image(
            'assets/images/math-func/picnic-background.svg'), // Or .jpg
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => GameAsset(
              'assets/images/math-func/list-background.svg',
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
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
                  // Level 1: Under Table
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: LevelCard(
                        title: 'පූසා මේසය යටට දාන්න',
                        subtitle: 'යට කියන තැන අඳුරගමු',
                        levelNumber: 1,
                        onStart: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              settings:
                                  const RouteSettings(name: '/level_list'),
                              builder: (_) => const PositionUnderTableScene(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 100,
                    child: CustomPaint(painter: _CurvedPathPainter()),
                  ),

                  // Level 2: Between Leaves
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: LevelCard(
                        title: 'මල කොළ දෙක අතරට දාන්න',
                        subtitle: 'අතර කියන තැන අඳුරගමු',
                        levelNumber: 2,
                        onStart: () {
                          // Unlocked for testing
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
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.2, 0);
    path.cubicTo(
      size.width * 0.2,
      size.height * 0.5,
      size.width * 0.8,
      size.height * 0.5,
      size.width * 0.8,
      size.height,
    );

    // Draw dashed path
    final dashPaint = Paint()
      ..color = Colors.cyanAccent
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);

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
