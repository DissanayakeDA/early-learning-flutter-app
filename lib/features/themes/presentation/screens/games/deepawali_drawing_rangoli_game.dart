import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import 'dart:ui';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../../../../core/utils/tts_helper.dart';
import 'deepawali_grand_finale_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';

class DrawingPoint {
  final Offset point;
  final Paint paint;

  DrawingPoint({required this.point, required this.paint});
}

class DeepawaliDrawingRangoliGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliDrawingRangoliGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliDrawingRangoliGame> createState() =>
      _DeepawaliDrawingRangoliGameState();
}

class _DeepawaliDrawingRangoliGameState
    extends State<DeepawaliDrawingRangoliGame> with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<DrawingPoint?> _points = [];
  Color _selectedColor = const Color(0xFFFFB703); // Golden default
  double _strokeWidth = 15.0;

  final List<Color> _colors = [
    const Color(0xFFFFB703), // Yellow
    const Color(0xFFF72585), // Pink
    const Color(0xFF4CC9F0), // Blue
    const Color(0xFF8338EC), // Purple
    const Color(0xFF38B000), // Green
    const Color(0xFFFB5607), // Orange
    Colors.brown,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    TtsHelper.speak(_speechText);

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
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText => widget.activity.voicePrompt;

  void _completeGame() {
    TtsHelper.speak('ලස්සනයි! ඔයාගේ රංගෝලිය හරිම ලස්සනයි.');
    widget.activity.isCompleted = true;
    _successCtrl.forward();

    );
                          },
                          onPanUpdate: (details) {
                            RenderBox renderBox =
                                context.findRenderObject() as RenderBox;
                            _points.add(
                              DrawingPoint(
                                point: renderBox
                                        .globalToLocal(details.globalPosition) -
                                    const Offset(16,
                                        120), // approximate offset adjustment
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
                          Positioned.fill(
                            child: Center(
                              child: ScaleTransition(
                                scale: _successAnim,
                                child: Container(
                                  padding: const EdgeInsets.all(30),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        color: const Color(0xFFFFB703),
                                        width: 5),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 20,
                                          offset: Offset(0, 10))
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🎨',
                                          style: TextStyle(fontSize: 80)),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'ලස්සනයි!',
                                        style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFF72585)),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AvuruduCompletionScreen(
                                              completedActivity:
                                                  widget.activity,
                                              module: widget.module,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(Icons.star,
                                            color: Colors.white),
                                        label: const Text('ඉදිරියට',
                                            style: TextStyle(fontSize: 20)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFFFB703),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 30, vertical: 15),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- Tools (Colors & Done Button) ---
              if (!widget.activity.isCompleted)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Colors
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _colors.map((color) {
                              final isSelected = color == _selectedColor;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedColor = color),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white38,
                                      width: isSelected ? 4 : 2,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            const BoxShadow(
                                                color: Colors.black38,
                                                blurRadius: 4,
                                                offset: Offset(0, 2))
                                          ]
                                        : null,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),

                      // Eraser/Clear
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.white),
                        onPressed: () => setState(() => _points.clear()),
                      ),

                      // Done Button
                      ElevatedButton(
                        onPressed: _points.isEmpty ? null : _completeGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFB703),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        child: const Text('හරි',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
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
        canvas.drawLine(
            points[i]!.point, points[i + 1]!.point, points[i]!.paint);
      } else if (points[i] != null && points[i + 1] == null) {
        // Draw a single dot
        canvas.drawPoints(
            PointMode.points, [points[i]!.point], points[i]!.paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
