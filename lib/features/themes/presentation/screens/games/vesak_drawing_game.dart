import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class VesakDrawingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakDrawingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakDrawingGame> createState() => _VesakDrawingGameState();
}

class _VesakDrawingGameState extends State<VesakDrawingGame>
    with TickerProviderStateMixin {

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  Color _selectedColor = Colors.yellow;
  bool _showError = false;

  final List<Color> _colors = [
    Colors.red,
    Colors.pink,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.brown,
    Colors.white,
  ];

  final List<Color> _referencePool = [
    Colors.red,
    Colors.pink,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.brown,
  ];

  late Map<String, Color> _referenceColors;
  late Map<String, Color> _targetColors;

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
    ThemeSounds.play('audio/themes/vesak_drawing_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _initColors();
  }

  void _initColors() {
    final shuffled = List<Color>.from(_referencePool)..shuffle();
    _referenceColors = {
      'top': shuffled[0],
      'middle': shuffled[1],
      'bottom': shuffled[2],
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
    super.dispose();
  }

  String get _speechText => 'ඔයාගේ වෙසක් කූඩුව ලස්සනට පාට කරමු.';

  void _completeGame() {
    ThemeSounds.play('audio/themes/vesak_drawing_complete.mp3');
    widget.activity.isCompleted = true;
    _successCtrl.forward();
    setState(() {});
  }

  void _resetGame() {
    setState(() {
      _initColors();
      _showError = false;
    });
    ThemeSounds.play('audio/themes/vesak_drawing_prompt.mp3');
  }

  void _onColorDropped(String part, Color color) {
    if (widget.activity.isCompleted) return;

    final correctColor = _referenceColors[part];
    if (correctColor == color) {
      setState(() {
        _targetColors[part] = color;
        _showError = false;
      });
      _checkCompletion();
    } else {
      setState(() {
        _showError = true;
      });
      ThemeSounds.playWrongVoice();
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _showError = false;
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
      ThemeSounds.playCorrectVoice();
    }
  }

  void _onDonePressed() {
    if (_targetColors['top'] == _referenceColors['top'] &&
        _targetColors['middle'] == _referenceColors['middle'] &&
        _targetColors['bottom'] == _referenceColors['bottom']) {
      _completeGame();
    } else {
      // Removed TTS speak to avoid robotic voice
    }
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1D3557), // Deep Vesak Blue
              Color(0xFF3A2A72), // Night Purple
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E7),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFD166), width: 3),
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
                        onTap: () => ThemeSounds.play('audio/themes/vesak_drawing_prompt.mp3'),
                        child: Image(image: AppAssets.image('assets/images/items_and_objects/fairy_guide.png'),
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
_showError ? '❌ ආයෙත් බලලා ලස්සන පාට දාමු!' : _speechText,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _showError ? Colors.red.shade800 : const Color(0xFF2B2D42),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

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
                              child: Text('🎉', style: TextStyle(fontSize: 120)),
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
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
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
                                },
                                child: _buildPaintBucketUI(color, isSelected: isSelected),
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
                            onPressed: _resetGame,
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
                            child: ElevatedButton.icon(
                              onPressed: isCompleted ? null : _onDonePressed,
                              icon: const Icon(Icons.check_circle_rounded,
                                  size: 22),
                              label: const Text('ඉවරයි',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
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
    );
  }

  Widget _buildPaintBucketUI(Color color, {bool isSelected = false, double scale = 1.0}) {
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
                  color: color == Colors.white ? Colors.grey.shade700 : Colors.white,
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
          const Text(
            '👀',
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 100,
            height: 150,
            child: CustomPaint(
              painter: CartoonVesakLanternPainter(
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
          // The target Vesak lantern CustomPaint
          Positioned.fill(
            child: CustomPaint(
              painter: CartoonVesakLanternPainter(
                topColor: _targetColors['top']!,
                middleColor: _targetColors['middle']!,
                bottomColor: _targetColors['bottom']!,
                isColored: _targetColors['top'] != Colors.white ||
                    _targetColors['middle'] != Colors.white ||
                    _targetColors['bottom'] != Colors.white,
              ),
            ),
          ),

          // Interactive overlays for top, middle, bottom vertical slices
          _buildDragTarget(
            'top',
            top: 240 * 0.28,
            left: 180 * 0.25,
            width: 180 * 0.5,
            height: 240 * 0.16,
          ),
          _buildDragTarget(
            'middle',
            top: 240 * 0.44,
            left: 180 * 0.15,
            width: 180 * 0.7,
            height: 240 * 0.15,
          ),
          _buildDragTarget(
            'bottom',
            top: 240 * 0.59,
            left: 180 * 0.25,
            width: 180 * 0.5,
            height: 240 * 0.16,
          ),

          // Top label
          const Positioned(
            top: 8,
            child: Text(
              '🎨',
              style: TextStyle(fontSize: 24),
              textAlign: TextAlign.center,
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
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _onPartTapped(part);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isHovering ? Colors.black.withValues(alpha: 0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isHovering
                    ? Border.all(color: Colors.orange.withValues(alpha: 0.5), width: 2.0)
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class CartoonVesakLanternPainter extends CustomPainter {
  final Color topColor;
  final Color middleColor;
  final Color bottomColor;
  final bool isColored;

  CartoonVesakLanternPainter({
    required this.topColor,
    required this.middleColor,
    required this.bottomColor,
    required this.isColored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Golden yellow paint for strings and tassels
    final accentPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final fillAccentPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.fill;

    // Hanging string
    canvas.drawLine(
      Offset(width * 0.5, height * 0.05),
      Offset(width * 0.5, height * 0.3),
      accentPaint,
    );

    // Side tassels (left/right corners)
    final leftTasselPath = Path();
    leftTasselPath.moveTo(width * 0.28, height * 0.5);
    leftTasselPath.lineTo(width * 0.32, height * 0.5);
    leftTasselPath.lineTo(width * 0.32, height * 0.68);
    leftTasselPath.lineTo(width * 0.28, height * 0.68);
    leftTasselPath.close();
    canvas.drawPath(leftTasselPath, fillAccentPaint);

    final rightTasselPath = Path();
    rightTasselPath.moveTo(width * 0.68, height * 0.5);
    rightTasselPath.lineTo(width * 0.72, height * 0.5);
    rightTasselPath.lineTo(width * 0.72, height * 0.68);
    rightTasselPath.lineTo(width * 0.68, height * 0.68);
    rightTasselPath.close();
    canvas.drawPath(rightTasselPath, fillAccentPaint);

    // Bottom tassels
    // Middle bottom
    final bottomTasselPath = Path();
    bottomTasselPath.moveTo(width * 0.47, height * 0.7);
    bottomTasselPath.lineTo(width * 0.53, height * 0.7);
    bottomTasselPath.lineTo(width * 0.53, height * 0.95);
    bottomTasselPath.lineTo(width * 0.47, height * 0.95);
    bottomTasselPath.close();
    canvas.drawPath(bottomTasselPath, fillAccentPaint);

    // Left bottom tassel
    final leftBottomPath = Path();
    leftBottomPath.moveTo(width * 0.38, height * 0.65);
    leftBottomPath.lineTo(width * 0.42, height * 0.65);
    leftBottomPath.lineTo(width * 0.42, height * 0.88);
    leftBottomPath.lineTo(width * 0.38, height * 0.88);
    leftBottomPath.close();
    canvas.drawPath(leftBottomPath, fillAccentPaint);

    // Right bottom tassel
    final rightBottomPath = Path();
    rightBottomPath.moveTo(width * 0.58, height * 0.65);
    rightBottomPath.lineTo(width * 0.62, height * 0.65);
    rightBottomPath.lineTo(width * 0.62, height * 0.88);
    rightBottomPath.lineTo(width * 0.58, height * 0.88);
    rightBottomPath.close();
    canvas.drawPath(rightBottomPath, fillAccentPaint);

    // Border line paints
    final strokePaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // 1. Top Part (Top-left and Top-right triangles)
    final topPaint = Paint()
      ..color = topColor
      ..style = PaintingStyle.fill;
    final topLeftPath = Path();
    topLeftPath.moveTo(width * 0.5, height * 0.3);
    topLeftPath.lineTo(width * 0.3, height * 0.5);
    topLeftPath.lineTo(width * 0.3, height * 0.3);
    topLeftPath.close();
    canvas.drawPath(topLeftPath, topPaint);
    canvas.drawPath(topLeftPath, strokePaint);

    final topRightPath = Path();
    topRightPath.moveTo(width * 0.5, height * 0.3);
    topRightPath.lineTo(width * 0.7, height * 0.5);
    topRightPath.lineTo(width * 0.7, height * 0.3);
    topRightPath.close();
    canvas.drawPath(topRightPath, topPaint);
    canvas.drawPath(topRightPath, strokePaint);

    // 2. Middle Part (Central Diamond)
    final middlePaint = Paint()
      ..color = middleColor
      ..style = PaintingStyle.fill;
    final diamondPath = Path();
    diamondPath.moveTo(width * 0.5, height * 0.3);
    diamondPath.lineTo(width * 0.7, height * 0.5);
    diamondPath.lineTo(width * 0.5, height * 0.7);
    diamondPath.lineTo(width * 0.3, height * 0.5);
    diamondPath.close();
    canvas.drawPath(diamondPath, middlePaint);
    canvas.drawPath(diamondPath, strokePaint);

    // 3. Bottom Part (Bottom-left and Bottom-right triangles)
    final bottomPaint = Paint()
      ..color = bottomColor
      ..style = PaintingStyle.fill;
    final bottomLeftPath = Path();
    bottomLeftPath.moveTo(width * 0.5, height * 0.7);
    bottomLeftPath.lineTo(width * 0.3, height * 0.5);
    bottomLeftPath.lineTo(width * 0.3, height * 0.7);
    bottomLeftPath.close();
    canvas.drawPath(bottomLeftPath, bottomPaint);
    canvas.drawPath(bottomLeftPath, strokePaint);

    final bottomRightPath = Path();
    bottomRightPath.moveTo(width * 0.5, height * 0.7);
    bottomRightPath.lineTo(width * 0.7, height * 0.5);
    bottomRightPath.lineTo(width * 0.7, height * 0.7);
    bottomRightPath.close();
    canvas.drawPath(bottomRightPath, bottomPaint);
    canvas.drawPath(bottomRightPath, strokePaint);

    // Draw little inner frame lines for decorative effect
    final decorPaint = Paint()
      ..color = const Color(0xFF2B2D42).withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(diamondPath, decorPaint);

    // Sheen/Highlight
    if (isColored) {
      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      final highlightPath = Path();
      highlightPath.moveTo(width * 0.5, height * 0.33);
      highlightPath.lineTo(width * 0.53, height * 0.38);
      highlightPath.lineTo(width * 0.47, height * 0.38);
      highlightPath.close();
      canvas.drawPath(highlightPath, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CartoonVesakLanternPainter oldDelegate) {
    return oldDelegate.topColor != topColor ||
        oldDelegate.middleColor != middleColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.isColored != isColored;
  }
}
