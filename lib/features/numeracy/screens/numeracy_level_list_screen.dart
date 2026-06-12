import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import 'flower_count_scene.dart';
import 'bird_feeding_scene.dart';
import 'biscuit_compare_scene.dart';
import 'fruit_vegetable_sort_scene.dart';
import 'big_small_sort_scene.dart';
import 'build_shape_house_scene.dart';

class NumeracyLevelListScreen extends StatefulWidget {
  const NumeracyLevelListScreen({super.key});

  @override
  State<NumeracyLevelListScreen> createState() =>
      _NumeracyLevelListScreenState();
}

class _NumeracyLevelListScreenState extends State<NumeracyLevelListScreen> {
  final int levelCount = 8;
  final double levelHeight = 130.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'අංක සෙල්ලම් පිටිය',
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
                            isLocked: i > 5,
                            onTap: i == 0
                                ? () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const FlowerCountScene(),
                                      ),
                                    )
                                : i == 1
                                    ? () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const BirdFeedingScene(),
                                          ),
                                        )
                                    : i == 2
                                        ? () => Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const BiscuitCompareScene(),
                                              ),
                                            )
                                        : i == 3
                                            ? () => Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const FruitVegetableSortScene(),
                                                  ),
                                                )
                                            : i == 4
                                                ? () =>
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const BigSmallSortScene(),
                                                      ),
                                                    )
                                                : i == 5
                                                    ? () =>
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (_) =>
                                                                const BuildShapeHouseScene(),
                                                          ),
                                                        )
                                                    : null,
                          ),
                        );
                      }),

                      // Extra decor
                      Positioned(
                        left: width / 2 + sin(7 * 1.1) * (width * 0.3) - 60,
                        top: totalHeight - 120 - (7 * levelHeight) - 80,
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
              : const Color(0xFF7551C7),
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
        clipBehavior: Clip.none,
        children: [
          node,
          // Faded stars for locked levels
          Positioned(
            top: -24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star,
                    color: Colors.black.withOpacity(0.2), size: 18),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Icon(Icons.star,
                      color: Colors.black.withOpacity(0.2), size: 22),
                ),
                Icon(Icons.star,
                    color: Colors.black.withOpacity(0.2), size: 18),
              ],
            ),
          ),
        ],
      );
    }

    // Animated pulsing for unlocked level
    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -5 * _animCtrl.value),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          node,
          // Bright stars for unlocked level
          Positioned(
            top: -24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.star, color: Color(0xFFFFD700), size: 20),
                Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Icon(Icons.star, color: Color(0xFFFFD700), size: 26),
                ),
                Icon(Icons.star, color: Color(0xFFFFD700), size: 20),
              ],
            ),
          ),
          // Character avatar for current level
          Positioned(
            bottom: -10,
            right: -10,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFF7551C7), width: 2),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2)),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/math-func/bunny-smile.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftBox extends StatefulWidget {
  const _GiftBox();

  @override
  State<_GiftBox> createState() => _GiftBoxState();
}

class _GiftBoxState extends State<_GiftBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -10 * _animCtrl.value),
        child: child,
      ),
      child: Container(
        width: 100,
        height: 100,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
          ],
        ),
        child: const Icon(Icons.card_giftcard, color: Colors.amber, size: 50),
      ),
    );
  }
}
