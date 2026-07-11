import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/christmas_game_kit.dart';

class DrawingPoint {
  final Offset point;
  final Paint paint;

  DrawingPoint({required this.point, required this.paint});
}

class ChristmasDrawingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasDrawingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasDrawingGame> createState() => _ChristmasDrawingGameState();
}

class _ChristmasDrawingGameState extends State<ChristmasDrawingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final List<DrawingPoint?> _points = [];
  Color _selectedColor = const Color(0xFF1E5B32); // Christmas Pine Green default
  double _strokeWidth = 15.0;

  final List<Color> _colors = [
    const Color(0xFFD90429), // Christmas Red
    Colors.pinkAccent,
    const Color(0xFFFB5607), // Orange
    const Color(0xFFFFD166), // Golden Yellow
    const Color(0xFF1E5B32), // Pine Green
    const Color(0xFF1D3557), // Night Blue
    Colors.purpleAccent,
    Colors.brown,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        guideType: TeacherGuideType.crayon,
        start: const Alignment(-0.48, 0.68),
        end: const Alignment(0.0, -0.05),
        targets: const [
          Alignment(-0.48, 0.68),
          Alignment(0.0, -0.05),
          Alignment(0.0, 0.18),
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_drawing_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    super.dispose();
  }

  void _completeGame() {
    ThemeSounds.play('audio/themes/christmas_drawing_completed.mp3');
    widget.activity.isCompleted = true;
    _successCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: ChristmasBackground(
          child: SafeArea(
            child: Column(
              children: [
                // ── Drawing Canvas Area ────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: christmasGlassCard(
                      borderColor: kChristmasGreen,
                      padding: EdgeInsets.zero,
                      child: Stack(
                        children: [
                          // Decorated Tree Template Guide
                          Center(
                            child: SizedBox(
                              width: 280,
                              height: 320,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Pine tree body
                                  Positioned(
                                    top: 40,
                                    child: Opacity(
                                      opacity: 0.18,
                                      child: ColorFiltered(
                                        colorFilter: ColorFilter.mode(
                                          _selectedColor,
                                          BlendMode.srcIn,
                                        ),
                                        child: const Text('🌲',
                                            style: TextStyle(fontSize: 240)),
                                      ),
                                    ),
                                  ),

                                  // Star on top
                                  const Positioned(
                                    top: 15,
                                    child: Opacity(
                                      opacity: 0.35,
                                      child: Text('⭐',
                                          style: TextStyle(fontSize: 40)),
                                    ),
                                  ),

                                  // Ornaments
                                  const Positioned(
                                    top: 115,
                                    left: 80,
                                    child: Opacity(
                                      opacity: 0.35,
                                      child: Text('🔴',
                                          style: TextStyle(fontSize: 18)),
                                    ),
                                  ),
                                  const Positioned(
                                    top: 125,
                                    right: 80,
                                    child: Opacity(
                                      opacity: 0.35,
                                      child: Text('🟡',
                                          style: TextStyle(fontSize: 18)),
                                    ),
                                  ),
                                  const Positioned(
                                    top: 175,
                                    left: 55,
                                    child: Opacity(
                                      opacity: 0.35,
                                      child: Text('🔵',
                                          style: TextStyle(fontSize: 20)),
                                    ),
                                  ),
                                  const Positioned(
                                    top: 185,
                                    right: 55,
                                    child: Opacity(
                                      opacity: 0.35,
                                      child: Text('🟠',
                                          style: TextStyle(fontSize: 20)),
                                    ),
                                  ),

                                  // Gifts
                                  const Positioned(
                                    bottom: 10,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Opacity(
                                          opacity: 0.35,
                                          child: Text('🎁',
                                              style: TextStyle(fontSize: 45)),
                                        ),
                                        SizedBox(width: 8),
                                        Opacity(
                                          opacity: 0.35,
                                          child: Text('🧸',
                                              style: TextStyle(fontSize: 50)),
                                        ),
                                        SizedBox(width: 8),
                                        Opacity(
                                          opacity: 0.35,
                                          child: Text('🎁',
                                              style: TextStyle(fontSize: 45)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          GestureDetector(
                            onPanStart: (details) {
                              _points.add(
                                DrawingPoint(
                                  point: details.localPosition,
                                  paint: Paint()
                                    ..color = _selectedColor
                                    ..strokeWidth = _strokeWidth
                                    ..strokeCap = StrokeCap.round
                                    ..style = PaintingStyle.stroke,
                                ),
                              );
                              setState(() {});
                            },
                            onPanUpdate: (details) {
                              _points.add(
                                DrawingPoint(
                                  point: details.localPosition,
                                  paint: Paint()
                                    ..color = _selectedColor
                                    ..strokeWidth = _strokeWidth
                                    ..strokeCap = StrokeCap.round
                                    ..style = PaintingStyle.stroke,
                                ),
                              );
                              setState(() {});
                            },
                            onPanEnd: (details) {
                              _points.add(null);
                              setState(() {});
                            },
                            child: CustomPaint(
                              painter: _DrawingPainter(points: _points),
                              size: Size.infinite,
                            ),
                          ),

                          // Success Overlay
                          if (widget.activity.isCompleted)
                            const Positioned.fill(
                              child: ChristmasCompletionBurst(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Controls & Color Picker Panel ──────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: christmasGlassCard(
                    borderColor: kChristmasGold,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Color picker list
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: _colors.map((color) {
                              final isSelected = _selectedColor == color;
                              return PressableColorCircle(
                                color: color,
                                isSelected: isSelected,
                                onTap: () {
                                  setState(() {
                                    _selectedColor = color;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Sliders & Actions
                        widget.activity.isCompleted
                            ? AutoNavigateOverlay(
                                activity: widget.activity,
                                module: widget.module,
                              )
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Clear Button
                                  SizedBox(
                                    height: 50,
                                    child: ChristmasGlassOption(
                                      accent: kChristmasRed,
                                      radius: 14,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      onTap: () {
                                        setState(() {
                                          _points.clear();
                                        });
                                      },
                                      child: const Row(
                                        children: [
                                          Icon(Icons.delete_sweep_rounded,
                                              size: 20, color: kChristmasWine),
                                          SizedBox(width: 4),
                                          Text(
                                            'මකන්න',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                              color: kChristmasWine,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Thickness Slider
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6.0),
                                      child: Row(
                                        children: [
                                          Icon(Icons.circle,
                                              size: 8, color: _selectedColor),
                                          Expanded(
                                            child: Slider(
                                              value: _strokeWidth,
                                              min: 5.0,
                                              max: 30.0,
                                              activeColor: _selectedColor,
                                              inactiveColor: kChristmasGold
                                                  .withOpacity(0.35),
                                              onChanged: (val) {
                                                setState(() {
                                                  _strokeWidth = val;
                                                });
                                              },
                                            ),
                                          ),
                                          Icon(Icons.circle,
                                              size: 20, color: _selectedColor),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Done/Finish Button
                                  SizedBox(
                                    height: 50,
                                    child: ChristmasGlassOption(
                                      accent: kChristmasGreen,
                                      radius: 14,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      onTap: _completeGame,
                                      child: const Row(
                                        children: [
                                          Icon(Icons.check_circle_rounded,
                                              size: 20, color: Colors.white),
                                          SizedBox(width: 6),
                                          Text(
                                            'හරි',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 15,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<DrawingPoint?> points;

  _DrawingPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(
            points[i]!.point, points[i + 1]!.point, points[i]!.paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(
            PointMode.points, [points[i]!.point], points[i]!.paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}

class PressableColorCircle extends StatefulWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const PressableColorCircle({
    super.key,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<PressableColorCircle> createState() => _PressableColorCircleState();
}

class _PressableColorCircleState extends State<PressableColorCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.93,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: widget.isSelected ? 48 : 38,
          height: widget.isSelected ? 48 : 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            border: Border.all(
              color: widget.isSelected ? kChristmasGreen : Colors.white54,
              width: widget.isSelected ? 4.0 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? kChristmasGreen.withOpacity(0.4)
                    : Colors.black12,
                offset: const Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: widget.isSelected
              ? Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: widget.color == Colors.white
                        ? Colors.grey.shade700
                        : Colors.white,
                    size: 24,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
