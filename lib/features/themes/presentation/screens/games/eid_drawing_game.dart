import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class EidDrawingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidDrawingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidDrawingGame> createState() => _EidDrawingGameState();
}

class _EidDrawingGameState extends State<EidDrawingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  late AnimationController _pencilCtrl;
  late Animation<double> _pencilAnim;

  Color _selectedColor = Colors.orange;
  String _wrongPartId = '';

  final List<Color> _colors = [
    Colors.orange,
    Colors.purple,
    Colors.green,
  ];

  bool _isColoring = false;
  String _coloringPart = '';
  Color _coloringColor = Colors.white;
  bool _isGameCompleted = false;

  late Map<String, Color> _referenceColors;
  late Map<String, Color> _targetColors;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Auto-color the Top part as a tutorial - delayed enough for the prompt voice to finish first
      Future.delayed(const Duration(milliseconds: 5000), () {
        if (!mounted || widget.activity.isCompleted) return;
        _onColorDropped('top', _referenceColors['top']!);
      });
    });
    ThemeSounds.play('audio/themes/eid_drawing_prompt.mp3');
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && _isNarrating) setState(() => _isNarrating = false);
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _pencilCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _pencilAnim = Tween<double>(begin: -0.15, end: 0.15).animate(
      CurvedAnimation(parent: _pencilCtrl, curve: Curves.easeInOutSine),
    );

    _initColors();
  }

  void _initColors() {
    // Fixed colors instead of shuffled
    _referenceColors = {
      'top': Colors.orange,
      'middle': Colors.purple,
      'bottom': Colors.green,
    };

    _targetColors = {
      'top': Colors.white,
      'middle': Colors.white,
      'bottom': Colors.white,
    };
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _pencilCtrl.dispose();
    super.dispose();
  }

  String get _speechText => widget.activity.voicePrompt;

  void _showNextGuide() {
    // Paint buckets are in the bottom panel: orange(left)≈x=-0.45, purple≈x=0.0, green(right)≈x=+0.45
    // Target lantern card is on the right side of screen (x≈0.35):
    //   top section    ≈ y=-0.38
    //   middle section ≈ y=-0.02
    //   bottom section ≈ y=+0.22
    if (_targetColors['top'] == Colors.white) {
      // Drag orange bucket → top of lantern
      _showGuide(const Alignment(-0.45, 0.82), const Alignment(0.35, -0.38));
    } else if (_targetColors['middle'] == Colors.white) {
      // Drag purple bucket → middle of lantern
      _showGuide(const Alignment(0.0, 0.82), const Alignment(0.35, -0.02));
    } else if (_targetColors['bottom'] == Colors.white) {
      // Drag green bucket → bottom of lantern
      _showGuide(const Alignment(0.45, 0.82), const Alignment(0.35, 0.22));
    }
  }

  void _showGuide(Alignment startAlignment, Alignment endAlignment) {
    showAvuruduTeacherGuide(
      context,
      action: AvuruduGuideAction.drag,
      guideType: TeacherGuideType.crayon,
      start: startAlignment,
      end: endAlignment,
      duration: const Duration(milliseconds: 3200),
      targets: const [],
    );
  }

  void _completeGame() {
    ThemeSounds.play('audio/themes/eid_drawing_completed.mp3');
    widget.activity.isCompleted = true;
    _isGameCompleted = true;
    _successCtrl.forward();
    setState(() {});
  }

  void _resetGame() {
    setState(() {
      _initColors();
      _wrongPartId = '';
    });
    ThemeSounds.play('audio/themes/eid_drawing_prompt.mp3');
  }

  void _onColorDropped(String part, Color color) {
    if (_isGameCompleted) return;

    final correctColor = _referenceColors[part];
    if (correctColor == color) {
      // Play pencil animation
      setState(() {
        _wrongPartId = '';
        _isColoring = true;
        _coloringPart = part;
        _coloringColor = color;
      });
      _pencilCtrl.repeat(reverse: true);
      ThemeSounds.play('audio/themes/eid_drawing_correct.mp3');

      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        _pencilCtrl.stop();
        setState(() {
          _isColoring = false;
          _targetColors[part] = color;
        });
        _checkCompletion();
      });
    } else {
      setState(() {
        _wrongPartId = part;
      });
      ThemeSounds.play('audio/themes/eid_drawing_wrong.mp3');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted && _wrongPartId == part) {
          setState(() {
            _wrongPartId = '';
          });
        }
      });
    }
  }

  void _onPartTapped(String part) {
    _onColorDropped(part, _selectedColor);
  }

  void _checkCompletion() {
    if (_targetColors['top'] == _referenceColors['top'] &&
        _targetColors['middle'] == _referenceColors['middle'] &&
        _targetColors['bottom'] == _referenceColors['bottom']) {
      _completeGame();
    } else {
      // Show guide for next part after a tiny delay
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _showNextGuide();
      });
    }
  }

  void _onDonePressed() {
    if (_targetColors['top'] == _referenceColors['top'] &&
        _targetColors['middle'] == _referenceColors['middle'] &&
        _targetColors['bottom'] == _referenceColors['bottom']) {
      _completeGame();
    } else {
      ThemeSounds.play('audio/themes/eid_drawing_incomplete.mp3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _isGameCompleted;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0A2E), // Deep midnight
              Color(0xFF1A0A4E), // Indigo night
              Color(0xFF2D1B69), // Rich purple
              Color(0xFF4A2080), // Violet
              Color(0xFF7B3F20), // Warm dusk horizon
              Color(0xFFB5601A), // Golden horizon
            ],
            stops: [0.0, 0.25, 0.45, 0.60, 0.80, 1.0],
          ),
        ),
        child: IgnorePointer(
          ignoring: _isNarrating,
          child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),

              // --- Drawing Canvas Area (Interactive Cards) ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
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
                        // Background content
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildReferenceCard(),
                              _buildTargetCard(),
                            ],
                          ),
                        ),

                        if (isCompleted) ...[
                          ScaleTransition(
                            scale: _successAnim,
                            child: const Center(
                              child:
                                  Text('🎉', style: TextStyle(fontSize: 120)),
                            ),
                          ),
                          AutoNavigateOverlay(
                            activity: widget.activity,
                            module: widget.module,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // --- Tools & Colors ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _colors.map((color) {
                          final isSelected = _selectedColor == color;
                          return Draggable<Color>(
                            key: ValueKey('drag_color_${color.toARGB32()}'),
                            data: color,
                            feedback: Material(
                              color: Colors.transparent,
                              child: _buildPaintBucketUI(color, scale: 1.25),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _buildPaintBucketUI(color),
                            ),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _selectedColor = color;
                                });
                                // Automatically color the corresponding part when selected (similar to house coloring game)
                                if (color == Colors.orange && _targetColors['top'] == Colors.white) {
                                  _onColorDropped('top', Colors.orange);
                                } else if (color == Colors.purple && _targetColors['middle'] == Colors.white) {
                                  _onColorDropped('middle', Colors.purple);
                                } else if (color == Colors.green && _targetColors['bottom'] == Colors.white) {
                                  _onColorDropped('bottom', Colors.green);
                                }
                              },
                              child: _buildPaintBucketUI(color,
                                  isSelected: isSelected),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _resetGame,
                            icon: const Icon(Icons.delete_sweep_rounded,
                                size: 20),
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
                                  Color(0xFFFFD166),
                                  Color(0xFFFFB703),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB703)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: isCompleted ? null : _onDonePressed,
                              child: const Icon(Icons.check_circle_rounded,
                                  size: 28),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: const Color(0xFF1D3557),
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
      ),
    );
  }

  Widget _buildPaintBucketUI(Color color,
      {bool isSelected = false, double scale = 1.0}) {
    return Transform.scale(
      scale: scale,
      child: AnimatedContainer(
        key: ValueKey('paint_bucket_${color.toARGB32()}_$isSelected'),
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
            color: isSelected ? Colors.white : Colors.black12,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? color.withValues(alpha: 0.5) : Colors.black12,
              blurRadius: isSelected ? 10 : 4,
              spreadRadius: isSelected ? 2 : 0,
              offset: Offset(0, isSelected ? 4 : 2),
            ),
          ],
        ),
        child: isSelected
            ? Center(
                key: ValueKey('checkmark_icon_${color.toARGB32()}'),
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
  }

  Widget _buildReferenceCard() {
    return Container(
      width: 125,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.amber.shade50.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade200, width: 2.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          SizedBox(
            width: 100,
            height: 150,
            child: CustomPaint(
              painter: CartoonLanternPainter(
                topColor: _referenceColors['top']!,
                middleColor: _referenceColors['middle']!,
                bottomColor: _referenceColors['bottom']!,
                isColored: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard() {
    return Container(
      width: 180,
      height: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade200, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The target lantern CustomPaint
          Positioned.fill(
            child: CustomPaint(
              painter: CartoonLanternPainter(
                topColor: _targetColors['top']!,
                middleColor: _targetColors['middle']!,
                bottomColor: _targetColors['bottom']!,
                isColored: _targetColors['top'] != Colors.white ||
                    _targetColors['middle'] != Colors.white ||
                    _targetColors['bottom'] != Colors.white,
              ),
            ),
          ),

          // Interactive overlay elements to receive drops/taps
          _buildDragTarget(
            'top',
            top: 240 * 0.14,
            left: 180 * 0.25,
            width: 180 * 0.5,
            height: 240 * 0.1,
          ),
          _buildDragTarget(
            'middle',
            top: 240 * 0.24,
            left: 180 * 0.15,
            width: 180 * 0.7,
            height: 240 * 0.52,
          ),
          _buildDragTarget(
            'bottom',
            top: 240 * 0.76,
            left: 180 * 0.25,
            width: 180 * 0.5,
            height: 240 * 0.1,
          ),

          // Pencil Animation Overlay
          if (_isColoring)
            Positioned(
              left: 180 *
                  (_coloringPart == 'top'
                      ? 0.35
                      : _coloringPart == 'middle'
                          ? 0.4
                          : 0.35),
              top: 240 *
                  (_coloringPart == 'top'
                      ? 0.12
                      : _coloringPart == 'middle'
                          ? 0.4
                          : 0.72),
              child: AnimatedBuilder(
                animation: _pencilAnim,
                builder: (context, child) {
                  return Transform.translate(
                    offset:
                        Offset(_pencilAnim.value * 50, _pencilAnim.value * -20),
                    child: Transform.rotate(
                      angle: _pencilAnim.value,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 64,
                            color: _coloringColor,
                            shadows: const [
                              Shadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(2, 2)),
                            ],
                          ),
                          // Add outline for contrast
                          Icon(
                            Icons.edit_outlined,
                            size: 64,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDragTarget(String part,
      {required double top,
      required double left,
      required double width,
      required double height}) {
    return Positioned(
      top: top,
      left: left,
      width: width,
      height: height,
      child: DragTarget<Color>(
        onAcceptWithDetails: (details) {
          _onColorDropped(part, details.data);
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          final isWrong = _wrongPartId == part;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _onPartTapped(part);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isWrong
                    ? Colors.red.withValues(alpha: 0.25)
                    : isHovering
                        ? Colors.black.withValues(alpha: 0.08)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isWrong
                    ? Border.all(color: Colors.red, width: 3.0)
                    : isHovering
                        ? Border.all(
                            color: Colors.orange.withValues(alpha: 0.5),
                            width: 2.0)
                        : null,
                boxShadow: isWrong
                    ? [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class CartoonLanternPainter extends CustomPainter {
  final Color topColor;
  final Color middleColor;
  final Color bottomColor;
  final bool isColored;

  CartoonLanternPainter({
    required this.topColor,
    required this.middleColor,
    required this.bottomColor,
    required this.isColored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Paints
    final goldPaint = Paint()
      ..color = const Color(0xFFFFD166) // Gold accents
      ..style = PaintingStyle.fill;

    final goldStrokePaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final borderPaint = Paint()
      ..color = const Color(0xFF2B2D42) // Premium dark slate border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // 1. Hanging Chain & Star Ornament at top
    canvas.drawLine(Offset(width * 0.5, height * 0.04),
        Offset(width * 0.5, height * 0.16), goldStrokePaint);
    canvas.drawCircle(Offset(width * 0.5, height * 0.04), 4.5, goldPaint);
    canvas.drawCircle(Offset(width * 0.5, height * 0.08), 3.5, goldPaint);
    canvas.drawCircle(Offset(width * 0.5, height * 0.12), 3.5, goldPaint);

    // Star hanging at top
    final starPath = Path();
    const double starSize = 8.0;
    final Offset starCenter = Offset(width * 0.5, height * 0.06);
    for (int i = 0; i < 5; i++) {
      final double angle = (i * 4 * pi) / 5 - (pi / 2);
      final x = starCenter.dx + starSize * cos(angle);
      final y = starCenter.dy + starSize * sin(angle);
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, goldPaint);
    canvas.drawPath(starPath, borderPaint);

    // 2. Top Cap (Mosque Dome Style with Gradients)
    final topPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          topColor.withValues(alpha: 0.8),
          topColor,
        ],
      ).createShader(Rect.fromLTRB(width * 0.35, height * 0.14, width * 0.65, height * 0.24))
      ..style = PaintingStyle.fill;

    final topPath = Path();
    topPath.moveTo(width * 0.35, height * 0.24); // Bottom left of cap
    topPath.lineTo(width * 0.65, height * 0.24); // Bottom right of cap
    topPath.quadraticBezierTo(
        width * 0.65, height * 0.19, width * 0.56, height * 0.18);
    topPath.quadraticBezierTo(
        width * 0.5, height * 0.15, width * 0.5, height * 0.14); // Peak
    topPath.quadraticBezierTo(
        width * 0.5, height * 0.15, width * 0.44, height * 0.18);
    topPath.quadraticBezierTo(
        width * 0.35, height * 0.19, width * 0.35, height * 0.24);
    topPath.close();

    canvas.drawPath(topPath, topPaint);
    canvas.drawPath(topPath, borderPaint);

    // Golden rim at the bottom of the top cap
    final topRimRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(width * 0.33, height * 0.23, width * 0.67, height * 0.26),
      const Radius.circular(4),
    );
    canvas.drawRRect(topRimRect, goldPaint);
    canvas.drawRRect(topRimRect, borderPaint);

    // 3. Middle Body (Slightly bulged oval with beautiful Radial Glow Gradient)
    final middlePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          middleColor,
          middleColor.withValues(alpha: 0.95),
        ],
        center: const Alignment(0.0, -0.1),
        radius: 0.85,
      ).createShader(Rect.fromLTRB(width * 0.2, height * 0.26, width * 0.8, height * 0.74))
      ..style = PaintingStyle.fill;

    final middlePath = Path();
    middlePath.moveTo(width * 0.37, height * 0.26); // Top-left of body
    middlePath.cubicTo(
      width * 0.14,
      height * 0.38,
      width * 0.14,
      height * 0.62,
      width * 0.37,
      height * 0.74,
    );
    middlePath.lineTo(width * 0.63, height * 0.74); // Bottom-right of body
    middlePath.cubicTo(
      width * 0.86,
      height * 0.62,
      width * 0.86,
      height * 0.38,
      width * 0.63,
      height * 0.26,
    );
    middlePath.close();

    canvas.drawPath(middlePath, middlePaint);
    canvas.drawPath(middlePath, borderPaint);

    // Draw vertical ribbed contours for segmented glass pane effect
    final panePaint = Paint()
      ..color = const Color(0xFF2B2D42).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Draw center-left vertical curve
    final leftPanePath = Path();
    leftPanePath.moveTo(width * 0.45, height * 0.26);
    leftPanePath.cubicTo(
      width * 0.31,
      height * 0.38,
      width * 0.31,
      height * 0.62,
      width * 0.45,
      height * 0.74,
    );
    canvas.drawPath(leftPanePath, panePaint);

    // Draw center-right vertical curve
    final rightPanePath = Path();
    rightPanePath.moveTo(width * 0.55, height * 0.26);
    rightPanePath.cubicTo(
      width * 0.69,
      height * 0.38,
      width * 0.69,
      height * 0.62,
      width * 0.55,
      height * 0.74,
    );
    canvas.drawPath(rightPanePath, panePaint);

    // Glass panel star details (Tiny cute stars)
    final starPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    void drawTinyStar(Offset center, double size) {
      final path = Path();
      for (int i = 0; i < 5; i++) {
        final double angle = (i * 4 * pi) / 5 - (pi / 2);
        final x = center.dx + size * cos(angle);
        final y = center.dy + size * sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, starPaint);
    }

    drawTinyStar(Offset(width * 0.5, height * 0.36), 6);
    drawTinyStar(Offset(width * 0.34, height * 0.44), 4.5);
    drawTinyStar(Offset(width * 0.66, height * 0.44), 4.5);

    // --- CUTE CARTOON FACIAL DETAILS (Kawaii Eyes & Smile) ---
    final facePaint = Paint()
      ..color = const Color(0xFF2B2D42) // Dark Slate
      ..style = PaintingStyle.fill;

    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw eyes
    canvas.drawCircle(Offset(width * 0.43, height * 0.52), width * 0.038, facePaint);
    canvas.drawCircle(Offset(width * 0.57, height * 0.52), width * 0.038, facePaint);

    // Eye highlights (sparkling reflection)
    canvas.drawCircle(Offset(width * 0.442, height * 0.505), width * 0.014, whitePaint);
    canvas.drawCircle(Offset(width * 0.582, height * 0.505), width * 0.014, whitePaint);
    canvas.drawCircle(Offset(width * 0.418, height * 0.535), width * 0.007, whitePaint);
    canvas.drawCircle(Offset(width * 0.558, height * 0.535), width * 0.007, whitePaint);

    // Rosy cheeks (cute pink blush)
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF85A1).withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(width * 0.35, height * 0.56), width * 0.035, cheekPaint);
    canvas.drawCircle(Offset(width * 0.65, height * 0.56), width * 0.035, cheekPaint);

    // Happy smiling mouth
    final mouthPaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final mouthPath = Path();
    mouthPath.moveTo(width * 0.47, height * 0.56);
    mouthPath.quadraticBezierTo(width * 0.5, height * 0.61, width * 0.53, height * 0.56);
    canvas.drawPath(mouthPath, mouthPaint);

    // 4. Bottom Cap (Dome cap with Gradients)
    final bottomPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          bottomColor,
          bottomColor.withValues(alpha: 0.8),
        ],
      ).createShader(Rect.fromLTRB(width * 0.37, height * 0.74, width * 0.63, height * 0.83))
      ..style = PaintingStyle.fill;

    final bottomPath = Path();
    bottomPath.moveTo(width * 0.37, height * 0.74);
    bottomPath.lineTo(width * 0.63, height * 0.74);
    bottomPath.quadraticBezierTo(
        width * 0.63, height * 0.79, width * 0.56, height * 0.8);
    bottomPath.quadraticBezierTo(
        width * 0.5, height * 0.82, width * 0.5, height * 0.83); // Bottom peak
    bottomPath.quadraticBezierTo(
        width * 0.5, height * 0.82, width * 0.44, height * 0.8);
    bottomPath.quadraticBezierTo(
        width * 0.37, height * 0.79, width * 0.37, height * 0.74);
    bottomPath.close();

    canvas.drawPath(bottomPath, bottomPaint);
    canvas.drawPath(bottomPath, borderPaint);

    // Golden rim at the top of the bottom cap
    final bottomRimRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(width * 0.33, height * 0.72, width * 0.67, height * 0.75),
      const Radius.circular(4),
    );
    canvas.drawRRect(bottomRimRect, goldPaint);
    canvas.drawRRect(bottomRimRect, borderPaint);

    // 5. Hanging Beads & Flowing Tassels at bottom
    final beadCenter1 = Offset(width * 0.5, height * 0.86);
    final beadCenter2 = Offset(width * 0.5, height * 0.89);
    canvas.drawCircle(beadCenter1, 4.5, goldPaint);
    canvas.drawCircle(beadCenter1, 4.5, borderPaint);
    canvas.drawCircle(beadCenter2, 3.5, goldPaint);
    canvas.drawCircle(beadCenter2, 3.5, borderPaint);

    final tasselStrokePaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final tasselBorderPaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    void drawTasselStrand(Path strandPath) {
      canvas.drawPath(strandPath, tasselBorderPaint);
      canvas.drawPath(strandPath, tasselStrokePaint);
    }

    final pCenter = Path()
      ..moveTo(width * 0.5, height * 0.90)
      ..quadraticBezierTo(
          width * 0.5, height * 0.94, width * 0.5, height * 0.97);
    drawTasselStrand(pCenter);

    final pLeft = Path()
      ..moveTo(width * 0.49, height * 0.90)
      ..quadraticBezierTo(
          width * 0.45, height * 0.93, width * 0.44, height * 0.95);
    drawTasselStrand(pLeft);

    final pRight = Path()
      ..moveTo(width * 0.51, height * 0.90)
      ..quadraticBezierTo(
          width * 0.55, height * 0.93, width * 0.56, height * 0.95);
    drawTasselStrand(pRight);

    // Highlight sheen
    if (isColored) {
      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
          Offset(width * 0.42, height * 0.20), width * 0.015, highlightPaint);

      final highlightPath = Path();
      highlightPath.moveTo(width * 0.35, height * 0.32);
      highlightPath.quadraticBezierTo(
          width * 0.28, height * 0.5, width * 0.35, height * 0.68);
      highlightPath.quadraticBezierTo(
          width * 0.38, height * 0.5, width * 0.35, height * 0.32);
      canvas.drawPath(highlightPath, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CartoonLanternPainter oldDelegate) {
    return oldDelegate.topColor != topColor ||
        oldDelegate.middleColor != middleColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.isColored != isColored;
  }
}
