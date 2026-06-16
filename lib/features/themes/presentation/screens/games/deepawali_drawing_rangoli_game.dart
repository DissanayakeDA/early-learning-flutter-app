import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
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
    key,
    required this.activity,
    required this.module,
  }) : super(key: key);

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
    const Color(0xFFE63946), // Red
    const Color(0xFFF72585), // Pink
    const Color(0xFFFB5607), // Orange
    const Color(0xFFFFB703), // Yellow
    const Color(0xFF38B000), // Green
    const Color(0xFF4CC9F0), // Blue
    const Color(0xFF8338EC), // Purple
    Colors.brown,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/deepawali_drawing_rangoli_prompt.mp3');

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

  String get _speechText {
    if (widget.activity.isCompleted) {
      return 'ලස්සනයි! ඔයාගේ රංගෝලිය හරිම ලස්සනයි.';
    }
    return 'රංගෝලි රටාව ලස්සනට පාට කරමු.';
  }

  void _completeGame() {
    ThemeSounds.play('audio/themes/deepawali_drawing_rangoli_completed.mp3');
    widget.activity.isCompleted = true;
    _successCtrl.forward();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.activity.isCompleted;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3A0CA3), // Deep Deepawali Purple
              Color(0xFFF72585), // Festive Pink
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_drawing_rangoli_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_drawing_rangoli_prompt.mp3');
                          }
                        },
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3A0CA3),
                          ),
                        ),
                      ),
                    ],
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
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4)),
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Stack(
                      children: [
                        // Rangoli placeholder
                        Center(
                          child: Opacity(
                            opacity: 0.12,
                            child: const Text('🪔',
                                style: TextStyle(fontSize: 250)),
                          ),
                        ),

                        // Draw interactions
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

                        if (isCompleted)
                          AutoNavigateOverlay(
                            activity: widget.activity,
                            module: widget.module,
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              if (!isCompleted)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.5,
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
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: _colors.map((color) {
                              final isSelected = color == _selectedColor;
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
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black12,
                                      width: isSelected ? 2.5 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isSelected
                                            ? color.withValues(alpha: 0.5)
                                            : Colors.black12,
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _points.clear();
                                });
                              },
                              icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                              label: const Text('මකන්න',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: const Color(0xFFD32F2F),
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    side: BorderSide(
                                        color: const Color(0xFFD32F2F)
                                            .withValues(alpha: 0.3),
                                        width: 2)),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFB703),
                                    Color(0xFFFB5607),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFB5607)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: _points.isEmpty ? null : _completeGame,
                                icon: const Icon(Icons.check_circle_rounded,
                                    size: 22),
                                label: const Text('ඉවරයි',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 26, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18)),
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
        canvas.drawLine(
            points[i]!.point, points[i + 1]!.point, points[i]!.paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawCircle(points[i]!.point, points[i]!.paint.strokeWidth / 2,
            points[i]!.paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
