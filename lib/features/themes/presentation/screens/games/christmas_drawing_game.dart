import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import 'dart:ui';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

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
  Color _selectedColor = const Color(0xFF2A9D8F); // Pine Green default
  double _strokeWidth = 15.0;

  final List<Color> _colors = [
    const Color(0xFFE63946), // Christmas Red
    Colors.pink,
    const Color(0xFFFB5607), // Orange
    const Color(0xFFFFD166), // Golden Yellow
    const Color(0xFF2A9D8F), // Pine Green
    const Color(0xFF1D3557), // Night Blue
    Colors.purple,
    Colors.brown,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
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
    ThemeSounds.play('audio/themes/christmas_drawing_prompt.mp3');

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

  String get _speechText => widget.activity.voicePrompt;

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
      body: IgnorePointer(ignoring: _isNarrating, child: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_drawing_prompt.mp3'),
                child: Text(
                  _speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              // --- Drawing Canvas Area ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Display3DContainer(
                    borderAccent: const Color(0xFF2F9E44), // Forest Green
                    backgroundColor: Colors.white,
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
                                // Pine tree body (tints with _selectedColor)
                                Positioned(
                                  top: 40,
                                  child: Opacity(
                                    opacity: 0.18,
                                    child: ColorFiltered(
                                      colorFilter: ColorFilter.mode(
                                        _selectedColor,
                                        BlendMode.srcIn,
                                      ),
                                      child: const Text('🌲', style: TextStyle(fontSize: 240)),
                                    ),
                                  ),
                                ),
                                
                                // Star on top
                                const Positioned(
                                  top: 15,
                                  child: Opacity(
                                    opacity: 0.35,
                                    child: Text('⭐', style: TextStyle(fontSize: 40)),
                                  ),
                                ),

                                // Ornaments on branches
                                const Positioned(
                                  top: 115,
                                  left: 80,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🔴', style: TextStyle(fontSize: 18)),
                                  ),
                                ),
                                const Positioned(
                                  top: 125,
                                  right: 80,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🟡', style: TextStyle(fontSize: 18)),
                                  ),
                                ),
                                const Positioned(
                                  top: 175,
                                  left: 55,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🔵', style: TextStyle(fontSize: 20)),
                                  ),
                                ),
                                const Positioned(
                                  top: 185,
                                  right: 55,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🟠', style: TextStyle(fontSize: 20)),
                                  ),
                                ),
                                const Positioned(
                                  top: 145,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🟢', style: TextStyle(fontSize: 16)),
                                  ),
                                ),
                                const Positioned(
                                  top: 205,
                                  left: 105,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🟣', style: TextStyle(fontSize: 18)),
                                  ),
                                ),
                                const Positioned(
                                  top: 215,
                                  right: 105,
                                  child: Opacity(
                                    opacity: 0.3,
                                    child: Text('🔴', style: TextStyle(fontSize: 18)),
                                  ),
                                ),

                                // Gifts & Teddy Bear at the base
                                const Positioned(
                                  bottom: 10,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Opacity(
                                        opacity: 0.35,
                                        child: Text('🎁', style: TextStyle(fontSize: 45)),
                                      ),
                                      SizedBox(width: 8),
                                      Opacity(
                                        opacity: 0.35,
                                        child: Text('🧸', style: TextStyle(fontSize: 50)),
                                      ),
                                      SizedBox(width: 8),
                                      Opacity(
                                        opacity: 0.35,
                                        child: Text('🎁', style: TextStyle(fontSize: 45)),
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
                          ScaleTransition(
                            scale: _successAnim,
                            child: AutoNavigateOverlay(
                              activity: widget.activity,
                              module: widget.module,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Display3DContainer(
                  borderAccent: const Color(0xFFE53935), // Berry Red
                  backgroundColor: Colors.white.withOpacity(0.95),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    children: [
                      // Color picker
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
                      const SizedBox(height: 12),
                      // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Action3DButton(
                            borderAccent: const Color(0xFFE53935), // Berry Red
                            backgroundColor: Colors.white,
                            onTap: () {
                              setState(() {
                                _points.clear();
                              });
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.delete_sweep_rounded, size: 20, color: Color(0xFFE53935)),
                                SizedBox(width: 4),
                                Text(
                                  'මකන්න',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFFE53935),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Row(
                                children: [
                                  Icon(Icons.lens, size: 10, color: _selectedColor),
                                  Expanded(
                                    child: Slider(
                                      value: _strokeWidth,
                                      min: 5.0,
                                      max: 30.0,
                                      activeColor: _selectedColor,
                                      inactiveColor: const Color(0xFFBDE0FE),
                                      onChanged: (val) {
                                        setState(() {
                                          _strokeWidth = val;
                                        });
                                      },
                                    ),
                                  ),
                                  Icon(Icons.lens, size: 22, color: _selectedColor),
                                ],
                              ),
                            ),
                          ),
                          Action3DButton(
                            borderAccent: const Color(0xFF2F9E44), // Forest Green
                            backgroundColor: const Color(0xFF2F9E44),
                            onTap: widget.activity.isCompleted ? () {} : _completeGame,
                            child: const Row(
                              children: [
                                Icon(Icons.check_circle_rounded, size: 20, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  'හරි',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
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
      )),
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
        canvas.drawLine(points[i]!.point, points[i + 1]!.point, points[i]!.paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(PointMode.points, [points[i]!.point], points[i]!.paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}

class Display3DContainer extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;

  const Display3DContainer({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width,
    this.height,
    this.borderRadius = 28,
    this.backgroundColor = Colors.white,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class Action3DButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderAccent;

  const Action3DButton({
    super.key,
    required this.child,
    required this.onTap,
    this.backgroundColor = Colors.white,
    required this.borderAccent,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyThemeOptionCard(
      accentColor: borderAccent,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: child,
    );
  }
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
              color: widget.isSelected ? const Color(0xFF2F9E44) : Colors.black12,
              width: widget.isSelected ? 4.0 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? const Color(0xFF2F9E44).withOpacity(0.4)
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
