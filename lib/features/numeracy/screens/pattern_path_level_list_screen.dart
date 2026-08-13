import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../core/localization/localized_text.dart';
import '../widgets/game_background.dart';

import '../widgets/level_card.dart';
import 'pattern_continue_scene.dart';

class PatternPathLevelListScreen extends StatelessWidget {
  const PatternPathLevelListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          LocalizedText('රටා මාවත', ta: 'வடிவமைப்பு பாதை', en: 'Pattern Path').current,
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
            'assets/images/math-func/flower-garden.svg', // Or flower-garden.jpg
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
                  // Level 1: Pattern Continue
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: LevelCard(
                        title: LocalizedText('රටාව සම්පූර්ණ කරමු', ta: 'வடிவமைப்பை நிறைவு செய்வோம்', en: 'Complete the pattern').current,
                        subtitle: LocalizedText('ඊළඟට එන දේ තෝරන්න', ta: 'அடுத்து வருவதைத் தேர்ந்தெடுங்கள்', en: 'Choose what comes next').current,
                        levelNumber: 1,
                        onStart: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              settings:
                                  const RouteSettings(name: '/level_list'),
                              builder: (_) => const PatternContinueScene(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 80,
                    child: CustomPaint(
                        painter: _CurvedPathPainter(isLeftToRight: true)),
                  ),

                  // Level 2: Pattern Fix
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: LevelCard(
                        title: LocalizedText('කැඩුණු රටාව හදමු', ta: 'உடைந்த வடிவமைப்பை சரிசெய்வோம்', en: 'Fix broken pattern').current,
                        subtitle: LocalizedText('අඩු හැඩය හරි තැනට දාන්න', ta: 'விடுபட்ட வடிவத்தை சரியான இடத்தில் வையுங்கள்', en: 'Put missing shape in the right place').current,
                        levelNumber: 2,
                        onStart: () {
                          // Unlocked for testing
                        },
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 80,
                    child: CustomPaint(
                        painter: _CurvedPathPainter(isLeftToRight: false)),
                  ),

                  // Level 3: Pattern Create
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: LevelCard(
                        title: LocalizedText('මගේ රටාව හදමු', ta: 'என் வடிவமைப்பை உருவாக்குவோம்', en: 'Create my pattern').current,
                        subtitle: LocalizedText('ඔයාගේම රටාවක් හදන්න', ta: 'உங்கள் சொந்த வடிவமைப்பை உருவாக்குங்கள்', en: 'Create your own pattern').current,
                        levelNumber: 3,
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
  final bool isLeftToRight;
  _CurvedPathPainter({required this.isLeftToRight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    if (isLeftToRight) {
      path.moveTo(size.width * 0.2, 0);
      path.cubicTo(
        size.width * 0.2,
        size.height * 0.5,
        size.width * 0.8,
        size.height * 0.5,
        size.width * 0.8,
        size.height,
      );
    } else {
      path.moveTo(size.width * 0.8, 0);
      path.cubicTo(
        size.width * 0.8,
        size.height * 0.5,
        size.width * 0.2,
        size.height * 0.5,
        size.width * 0.2,
        size.height,
      );
    }

    // Draw dots
    final dashPaint = Paint()
      ..color = Colors.pinkAccent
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
