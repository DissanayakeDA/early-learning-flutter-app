import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import 'count_mango_scene.dart';
import '../../../core/assets/app_assets.dart';

class CountingGardenLevelListScreen extends StatefulWidget {
  const CountingGardenLevelListScreen({super.key});

  @override
  State<CountingGardenLevelListScreen> createState() =>
      _CountingGardenLevelListScreenState();
}

class _CountingGardenLevelListScreenState
    extends State<CountingGardenLevelListScreen> {
  final int levelCount = 4;
  final double levelHeight = 130.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              'ගණන් කිරීමේ උයන',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            Text(
              'ගණන් කර නිවැරදි අංකය තෝරන්න',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: GameAsset(
              'assets/images/math-func/list-background.svg',
              fit: BoxFit.cover,
            ),
          ),
          // Scrollable Map
          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double totalHeight =
                  (levelCount * levelHeight) + 200; // Extra padding

              return SingleChildScrollView(
                reverse: true, // Start from bottom
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  height: totalHeight,
                  width: width,
                  child: Stack(
                    children: [
                      // Path Painter
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _PathPainter(
                            levelCount: levelCount,
                            levelHeight: levelHeight,
                            width: width,
                          ),
                        ),
                      ),
                      // Level Nodes
                      ...List.generate(levelCount, (index) {
                        final i = index; // 0 is Level 1
                        final double y = totalHeight - 120 - (i * levelHeight);
                        final double x =
                            width / 2 + sin(i * 1.1) * (width * 0.3);

                        return Positioned(
                          left: x - 40,
                          top: y - 40,
                          child: _LevelNode(
                            level: i + 1,
                            isLocked: i > 0, // Only Level 1 is unlocked for now
                            onTap: i == 0
                                ? () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const CountMangoScene(),
                                      ),
                                    )
                                : null,
                          ),
                        );
                      }),

                      // Extra decor
                      Positioned(
                        left: width / 2 + sin(3 * 1.1) * (width * 0.3) - 60,
                        top: totalHeight - 120 - (3 * levelHeight) - 80,
                        child: const _GiftBox(),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  final int levelCount;
  final double levelHeight;
  final double width;

  _PathPainter(
      {required this.levelCount,
      required this.levelHeight,
      required this.width});

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 32
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (int i = 0; i < levelCount; i++) {
      final double y = size.height - 120 - (i * levelHeight);
      final double x = width / 2 + sin(i * 1.1) * (width * 0.3);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        // Use a cubic bezier for a smooth wavy line
        final double prevY = size.height - 120 - ((i - 1) * levelHeight);
        final double prevX = width / 2 + sin((i - 1) * 1.1) * (width * 0.3);
        final double controlY = (y + prevY) / 2;
        path.cubicTo(prevX, controlY, x, controlY, x, y);
      }
    }

    // Draw thick white path
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LevelNode extends StatefulWidget {
  final int level;
  final bool isLocked;
  final VoidCallback? onTap;

  const _LevelNode({required this.level, required this.isLocked, this.onTap});

  @override
  State<_LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<_LevelNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isLocked
              ? const Color(0xFFBCA6E8)
              : const Color(0xFFDE9B52), // Wooden button vibe for unlocked
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          widget.level.toString(),
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color:
                widget.isLocked ? Colors.white.withOpacity(0.8) : Colors.white,
          ),
        ),
      ),
    );

    if (widget.isLocked) {
      return Stack(
        alignment: Alignment.center,
        children: [
          node,
          Icon(Icons.lock_rounded,
              color: Colors.white.withOpacity(0.9), size: 32),
        ],
      );
    }

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, sin(_animCtrl.value * pi * 2) * 4),
          child: child,
        );
      },
      child: node,
    );
  }
}

class _GiftBox extends StatelessWidget {
  const _GiftBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AppAssets.image('assets/images/math-func/gift.png'),
        ),
      ),
    );
  }
}
