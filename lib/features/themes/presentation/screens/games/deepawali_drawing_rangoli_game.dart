import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';
import '../../../../../core/localization/localized_text.dart';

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
  bool _isNarrating = true;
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
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.crayon,
        start: const Alignment(-0.45, 0.80),
        end: const Alignment(0.30, -0.35),
        targets: const [
          Alignment(-0.45, 0.80),
          Alignment(0.30, -0.35),
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_drawing_rangoli_prompt.mp3');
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

  String get _speechText {
    if (widget.activity.isCompleted) {
      return 'ලස්සනයි! ඔයාගේ රංගෝලිය හරිම ලස්සනයි.';
    }
    return 'රංගෝලි රටාව ලස්සනට පාට කරමු.';
  }

  Future<void> _playFeedbackAndLock(String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _completeGame() {
    _playFeedbackAndLock('audio/themes/deepawali_drawing_rangoli_completed.mp3');
    widget.activity.isCompleted = true;
    _successCtrl.forward();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.activity.isCompleted;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_drawing_rangoli_completed.mp3');
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_drawing_rangoli_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
                  }
                },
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
                  child: _ThreeDContainer(
                    backgroundColor: Colors.white,
                    borderColor: const Color(0xFFFFB703),
                    shadowColor: const Color(0xFFE85D04),
                    borderRadius: 24,
                    borderWidth: 5.0,
                    shadowOffset: 5.0,
                    child: Stack(
                      children: [
                        // Rangoli placeholder
                        Center(
                          child: Opacity(
                            opacity: 0.18,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                _selectedColor,
                                BlendMode.srcIn,
                              ),
                              child: const Text('🪔',
                                  style: TextStyle(fontSize: 250, fontFamily: 'Roboto')),
                            ),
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
                  child: _ThreeDContainer(
                    backgroundColor: Colors.white,
                    borderColor: const Color(0xFFFFB703),
                    shadowColor: const Color(0xFF7209B7),
                    borderRadius: 28,
                    borderWidth: 5.0,
                    shadowOffset: 5.0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: _colors.map((color) {
                              final isSelected = color == _selectedColor;
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: _ThreeDButton(
                                  onTap: () {
                                    setState(() {
                                      _selectedColor = color;
                                    });
                                  },
                                  borderRadius: 24,
                                  borderWidth: isSelected ? 4.0 : 2.0,
                                  backgroundColor: color,
                                  borderColor: isSelected ? const Color(0xFF7209B7) : Colors.white,
                                  shadowColor: const Color(0xFFE85D04),
                                  shadowOffset: isSelected ? 0.0 : 4.0,
                                  child: SizedBox(
                                    width: isSelected ? 40 : 34,
                                    height: isSelected ? 40 : 34,
                                    child: isSelected
                                        ? Center(
                                            child: Icon(
                                              Icons.check_rounded,
                                              color: color == Colors.white
                                                  ? Colors.grey.shade700
                                                  : Colors.white,
                                              size: 20,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ThreeDButton(
                              onTap: () {
                                setState(() {
                                  _points.clear();
                                });
                              },
                              borderRadius: 18,
                              backgroundColor: Colors.white,
                              borderColor: const Color(0xFFD32F2F),
                              shadowColor: const Color(0xFFD32F2F).withValues(alpha: 0.5),
                              borderWidth: 3.0,
                              shadowOffset: 3.0,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.delete_sweep_rounded, size: 20, color: Color(0xFFD32F2F)),
                                    SizedBox(width: 6),
                                    Text('මකන්න',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFD32F2F))),
                                  ],
                                ),
                              ),
                            ),
                            _ThreeDButton(
                              onTap: _points.isEmpty ? () {} : _completeGame,
                              borderRadius: 18,
                              backgroundColor: const Color(0xFFFFB703),
                              borderColor: const Color(0xFFE85D04),
                              shadowColor: const Color(0xFF7209B7),
                              borderWidth: 3.0,
                              shadowOffset: 3.0,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 26, vertical: 10),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle_rounded, size: 22, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text('ඉවරයි',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.white)),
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

// ═══════════════════════════════════════════════════════════
//  KIDS-FRIENDLY 3D UI WIDGETS
// ═══════════════════════════════════════════════════════════

class _ThreeDButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;

  const _ThreeDButton({
    required this.child,
    required this.onTap,
    this.backgroundColor = const Color(0xFFFFB703),
    this.borderColor = const Color(0xFFE85D04),
    this.shadowColor = const Color(0xFF7209B7),
    this.borderRadius = 20.0,
    this.borderWidth = 4.0,
    this.shadowOffset = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyThemeOptionCard(
      accentColor: borderColor,
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }
}



class _ThreeDContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxShape shape;

  const _ThreeDContainer({
    required this.child,
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xFFFFB703),
    this.shadowColor = const Color(0xFFE85D04),
    this.borderRadius = 24.0,
    this.borderWidth = 5.0,
    this.shadowOffset = 5.0,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: GlossyThemeCard(
        accentColor: borderColor,
        borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        borderWidth: borderWidth,
        child: child,
      ),
    );
  }
}