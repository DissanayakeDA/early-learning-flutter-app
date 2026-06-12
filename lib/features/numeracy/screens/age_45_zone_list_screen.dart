import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import 'count_mango_scene.dart';
import 'sort_by_color_scene.dart';
import 'shape_three_sides_scene.dart';
import 'pattern_continue_scene.dart';
import 'position_under_table_scene.dart';

class Age45ZoneListScreen extends StatefulWidget {
  const Age45ZoneListScreen({super.key});

  @override
  State<Age45ZoneListScreen> createState() => _Age45ZoneListScreenState();
}

class _Age45ZoneListScreenState extends State<Age45ZoneListScreen> {
  final int zoneCount = 5;
  final double zoneHeight = 150.0;

  static const List<String> _zoneTitles = [
    'ගණන් කිරීමේ උයන',
    'වර්ග කිරීමේ පොළ',
    'හැඩ ගෙදර',
    'රටා මාවත',
    'තැන සහ දිශාව',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'වයස 4-5 ක්‍රීඩා මාවත',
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
        children: [
          Positioned.fill(
            child: GameAsset(
              'assets/images/math-func/list-background.svg',
              fit: BoxFit.cover,
            ),
          ),
          Container(color: Colors.black.withOpacity(0.12)),
          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double totalHeight = (zoneCount * zoneHeight) + 220;

              return SingleChildScrollView(
                reverse: true,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  height: totalHeight,
                  width: width,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _PathPainter(
                            zoneCount: zoneCount,
                            zoneHeight: zoneHeight,
                            width: width,
                          ),
                        ),
                      ),
                      ...List.generate(zoneCount, (index) {
                        final i = index;
                        final double y = totalHeight - 130 - (i * zoneHeight);
                        final double x =
                            width / 2 + sin(i * 1.1) * (width * 0.3);
                        final bool labelOnRight = cos(i * 1.1) >= 0;

                        return Positioned(
                          left: x - 44,
                          top: y - 44,
                          child: _ZoneNode(
                            zoneNumber: i + 1,
                            title: _zoneTitles[i],
                            labelOnRight: labelOnRight,
                            isLocked: i > 4,
                            onTap: () => _openZone(context, i),
                          ),
                        );
                      }),
                      Positioned(
                        left: width / 2 + sin(4 * 1.1) * (width * 0.3) - 60,
                        top: totalHeight - 130 - (4 * zoneHeight) - 100,
                        child: const _GiftBox(),
                      ),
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

  void _openZone(BuildContext context, int zoneIndex) {
    Widget scene;
    switch (zoneIndex) {
      case 0:
        scene = const CountMangoScene();
        break;
      case 1:
        scene = const SortByColorScene();
        break;
      case 2:
        scene = const ShapeThreeSidesScene();
        break;
      case 3:
        scene = const PatternContinueScene();
        break;
      case 4:
        scene = const PositionUnderTableScene();
        break;
      default:
        return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => scene),
    );
  }
}

class _PathPainter extends CustomPainter {
  final int zoneCount;
  final double zoneHeight;
  final double width;

  _PathPainter(
      {required this.zoneCount, required this.zoneHeight, required this.width});

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 32
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (int i = 0; i < zoneCount; i++) {
      final double y = size.height - 130 - (i * zoneHeight);
      final double x = width / 2 + sin(i * 1.1) * (width * 0.3);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final double prevY = size.height - 130 - ((i - 1) * zoneHeight);
        final double prevX = width / 2 + sin((i - 1) * 1.1) * (width * 0.3);
        final double controlY = (y + prevY) / 2;
        path.cubicTo(prevX, controlY, x, controlY, x, y);
      }
    }

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ZoneNode extends StatefulWidget {
  final int zoneNumber;
  final String title;
  final bool labelOnRight;
  final bool isLocked;
  final VoidCallback? onTap;

  const _ZoneNode({
    required this.zoneNumber,
    required this.title,
    required this.labelOnRight,
    required this.isLocked,
    this.onTap,
  });

  @override
  State<_ZoneNode> createState() => _ZoneNodeState();
}

class _ZoneNodeState extends State<_ZoneNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;

  static const List<Color> _zoneColors = [
    Color(0xFF7551C7),
    Color(0xFF26A69A),
    Color(0xFFFF8A65),
    Color(0xFFEC5990),
    Color(0xFF42A5F5),
  ];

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
    final Color color = widget.isLocked
        ? const Color(0xFFBCA6E8)
        : _zoneColors[(widget.zoneNumber - 1) % _zoneColors.length];

    final node = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.8), color],
          ),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          widget.zoneNumber.toString(),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color:
                widget.isLocked ? Colors.white.withOpacity(0.85) : Colors.white,
            shadows: const [
              Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
        ),
      ),
    );

    final label = Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Text(
        widget.title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF4A2F1D),
        ),
      ),
    );

    final stack = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        node,
        if (widget.isLocked)
          Icon(Icons.lock_rounded,
              color: Colors.white.withOpacity(0.9), size: 34)
        else
          Positioned(
            top: -22,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.star, color: Color(0xFFFFD700), size: 18),
                Padding(
                  padding: EdgeInsets.only(bottom: 6.0),
                  child: Icon(Icons.star, color: Color(0xFFFFD700), size: 24),
                ),
                Icon(Icons.star, color: Color(0xFFFFD700), size: 18),
              ],
            ),
          ),
        Positioned(
          left: widget.labelOnRight ? 100 : null,
          right: widget.labelOnRight ? null : 100,
          child: label,
        ),
      ],
    );

    if (widget.isLocked) return stack;

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -6 * _animCtrl.value),
        child: child,
      ),
      child: stack,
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
