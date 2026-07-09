import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import 'dart:ui';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'christmas_grand_finale_screen.dart';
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
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<DrawingPoint?> _points = [];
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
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
        themeColor: const Color(0xFFE85D04),
      ),
      body: ChristmasBackground(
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
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFFFD166), width: 3.5),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 5)),
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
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
                          AutoNavigateOverlay(
                            activity: widget.activity,
                            module: widget.module,
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFFFD166).withValues(alpha: 0.5),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Color picker
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: _colors.map((color) {
                            final isSelected = _selectedColor == color;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _selectedColor = color;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 6),
                                width: isSelected ? 48 : 38,
                                height: isSelected ? 48 : 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.white.withValues(alpha: 0.6),
                                      color,
                                    ],
                                    center: const Alignment(-0.3, -0.3),
                                    radius: 0.7,
                                  ),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFFFFD166) : Colors.black12,
                                    width: isSelected ? 3.0 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isSelected ? color.withValues(alpha: 0.4) : Colors.black12,
                                      blurRadius: isSelected ? 10 : 4,
                                      spreadRadius: isSelected ? 2 : 0,
                                      offset: Offset(0, isSelected ? 4 : 2),
                                    ),
                                  ],
                                ),
                                child: isSelected
                                    ? Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          color: color == Colors.white
                                              ? Colors.grey.shade700
                                              : Colors.white,
                                          size: 24,
                                          shadows: const [
                                            Shadow(
                                              color: Colors.black45,
                                              blurRadius: 3,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _points.clear();
                              });
                            },
                            icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                            label: const Text('මකන්න',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: const Color(0xFFD32F2F),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                      color: const Color(0xFFD32F2F).withValues(alpha: 0.3),
                                      width: 2)),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.lens, size: 10, color: Color(0xFF2A9D8F)),
                                  Expanded(
                                    child: Slider(
                                      value: _strokeWidth,
                                      min: 5.0,
                                      max: 30.0,
                                      activeColor: const Color(0xFF2A9D8F),
                                      inactiveColor: const Color(0xFFBDE0FE),
                                      onChanged: (val) {
                                        setState(() {
                                          _strokeWidth = val;
                                        });
                                      },
                                    ),
                                  ),
                                  const Icon(Icons.lens, size: 22, color: Color(0xFF2A9D8F)),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFE63946),
                                  Color(0xFFD62828),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                               BoxShadow(
                                  color: const Color(0xFFE63946).withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: widget.activity.isCompleted ? null : _completeGame,
                              icon: const Icon(Icons.check_circle_rounded, size: 20),
                              label: const Text('හරි',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
        // Draw a single dot
        canvas.drawPoints(PointMode.points, [points[i]!.point], points[i]!.paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
