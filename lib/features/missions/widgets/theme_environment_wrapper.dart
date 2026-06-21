import 'package:flutter/material.dart';
import 'dart:math';
import '../../themes/presentation/screens/avurudu_node_painters.dart';

class ThemeEnvironmentWrapper extends StatefulWidget {
  final String themeId;
  final Widget child;

  const ThemeEnvironmentWrapper({
    super.key,
    required this.themeId,
    required this.child,
  });

  @override
  State<ThemeEnvironmentWrapper> createState() => _ThemeEnvironmentWrapperState();
}

class _ThemeEnvironmentWrapperState extends State<ThemeEnvironmentWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _envCtrl;

  @override
  void initState() {
    super.initState();
    _envCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _envCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        Widget background;
        
        if (widget.themeId == 'THEME_SCHOOL' || widget.themeId == 'THEME_VILLAGE') {
          background = AnimatedBuilder(
            animation: _envCtrl,
            builder: (context, _) {
              final progress = _envCtrl.value;

              final cloud1X = ((progress + 0.0) % 1.0) * (width + 100) - 80;
              final cloud2X = ((progress + 0.4) % 1.0) * (width + 100) - 80;

              return Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: AvuruduGardenPainter(
                      showSun: widget.themeId == 'THEME_SCHOOL',
                      showKohaBird: false,
                      skyTopColor: const Color(0xFF80DEEA),
                      skyMidColor: const Color(0xFFE0F7FA),
                      skyBotColor: const Color(0xFFFFF9C4),
                      backHillTopColor: widget.themeId == 'THEME_SCHOOL' ? const Color(0xFFC5E1A5) : const Color(0xFF81C784),
                      foreHillTopColor: widget.themeId == 'THEME_SCHOOL' ? const Color(0xFF9CCC65) : const Color(0xFF4CAF50),
                    ),
                  ),
                  if (widget.themeId == 'THEME_SCHOOL')
                    Positioned(
                      top: 40, left: 30,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(width: 60, height: 60, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.amber.withValues(alpha: 0.3))),
                          const Icon(Icons.wb_sunny_rounded, size: 40, color: Colors.amber),
                        ],
                      ),
                    ),
                  Positioned(
                    top: 20, left: cloud1X,
                    child: const Opacity(opacity: 0.8, child: Icon(Icons.cloud_rounded, size: 60, color: Colors.white)),
                  ),
                  Positioned(
                    top: 60, left: cloud2X,
                    child: const Opacity(opacity: 0.6, child: Icon(Icons.cloud_rounded, size: 40, color: Colors.white)),
                  ),
                ],
              );
            },
          );
        } else if (widget.themeId == 'THEME_MARKET') {
          background = AnimatedBuilder(
            animation: _envCtrl,
            builder: (context, _) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFB74D), Color(0xFFFFCC80), Color(0xFFFFF3E0)],
                      ),
                    ),
                  ),
                  Positioned(
                    top: -50, right: -20,
                    child: Icon(Icons.storefront_rounded, size: 300, color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  // Sunbeams
                  ...List.generate(5, (index) {
                    final rotation = _envCtrl.value * 2 * pi + (index * pi / 2.5);
                    return Positioned(
                      top: -100, left: -100,
                      child: Transform.rotate(
                        angle: rotation,
                        child: Container(width: 400, height: 50, color: Colors.white.withValues(alpha: 0.05)),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        } else {
          // THEME_HOME or default
          background = AnimatedBuilder(
            animation: _envCtrl,
            builder: (context, _) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [Color(0xFFFFF9C4), Color(0xFFFFCC80), Color(0xFFFFAB91)],
                      ),
                    ),
                  ),
                  // Sparkles
                  ...List.generate(15, (index) {
                    final rand = Random(index);
                    final twinkle = sin(_envCtrl.value * 20 * pi + rand.nextDouble() * 2 * pi);
                    return Positioned(
                      left: rand.nextDouble() * width,
                      top: rand.nextDouble() * height,
                      child: Opacity(
                        opacity: (0.3 + (twinkle * 0.5 + 0.5) * 0.7).clamp(0.0, 1.0),
                        child: const Text('✨', style: TextStyle(fontSize: 16)),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            background,
            widget.child,
          ],
        );
      },
    );
  }
}
