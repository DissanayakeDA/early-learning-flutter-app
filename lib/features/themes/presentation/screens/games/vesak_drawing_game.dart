import '../../widgets/theme_header_bar.dart';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/localization/localized_text.dart';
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
  bool _isNarrating = true;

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
      final correctColor = _referenceColors['top']!;
      final correctColorIndex = _colors.indexOf(correctColor);
      final double startX = (correctColorIndex - 4.0) * 0.20;
      final startAlignment = Alignment(startX, 0.68);
      const endAlignment = Alignment(0.35, -0.15);

      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        guideType: TeacherGuideType.crayon,
        start: startAlignment,
        end: endAlignment,
        targets: [
          startAlignment,
          endAlignment,
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_drawing_prompt.mp3');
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

    _selectedColor = _referenceColors['top']!;
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText => 'ඔයාගේ වෙසක් කූඩුව ලස්සනට පාට කරමු.';

  Future<void> _playVoiceAndLock(String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  Future<void> _playFeedbackAndLock({required bool isCorrect}) async {
    setState(() => _isNarrating = true);
    String path;
    if (isCorrect) {
      path = 'audio/themes/vesak_sorting_correct.mp3';
    } else {
      path = (AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta')
          ? 'audio/wrong.mp3'
          : 'audio/themes/avurudu_work_wrong.mp3';
    }
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _completeGame() {
    _playVoiceAndLock('audio/themes/vesak_drawing_complete.mp3');
    widget.activity.isCompleted = true;
    _successCtrl.forward();
    setState(() {});
  }

  void _resetGame() {
    setState(() {
      _initColors();
      _showError = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_drawing_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
  }

  void _onColorDropped(String part, Color color) {
    if (widget.activity.isCompleted) return;

    final correctColor = _referenceColors[part];
    if (correctColor == color) {
      setState(() {
        _targetColors[part] = color;
        _showError = false;

        // Auto-select the correct color for the next uncolored part!
        final nextPart = _targetColors['top'] == Colors.white
            ? 'top'
            : _targetColors['middle'] == Colors.white
                ? 'middle'
                : _targetColors['bottom'] == Colors.white
                    ? 'bottom'
                    : null;
        if (nextPart != null) {
          _selectedColor = _referenceColors[nextPart]!;
        }
      });
      _checkCompletion();
    } else {
      setState(() {
        _showError = true;
      });
      _playFeedbackAndLock(isCorrect: false);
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
      _playFeedbackAndLock(isCorrect: true);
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
      body: IgnorePointer(ignoring: _isNarrating, child: Stack(
        children: [
          const Positioned.fill(
            child: VesakMagicalBackground(),
          ),
          SafeArea(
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
                        onTap: () async {
                          if (_isNarrating) return;
                          setState(() => _isNarrating = true);
                          final duration = await ThemeSounds.playPrompt(
                              'audio/themes/vesak_drawing_prompt.mp3');
                          Future.delayed(duration, () {
                            if (mounted) setState(() => _isNarrating = false);
                          });
                        },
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
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _selectedColor = color;
                                });
                              },
                              child: Draggable<Color>(
                                key: ValueKey('drag_color_${color.toARGB32()}'),
                                data: color,
                                onDragStarted: () {
                                  setState(() {
                                    _selectedColor = color;
                                  });
                                },
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: _buildPaintBucketUI(color, scale: 1.25),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: _buildPaintBucketUI(color),
                                ),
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
        ],
      )),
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
    return GlossyThemeCard(
      accentColor: const Color(0xFFFFB703),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 125,
        height: 220,
        padding: const EdgeInsets.symmetric(vertical: 8),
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
      ),
    );
  }

  Widget _buildTargetCard() {
    return GlossyThemeCard(
      accentColor: const Color(0xFFF72585),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 180,
        height: 240,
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
      Offset(width * 0.5, 0),
      Offset(width * 0.5, height * 0.28),
      accentPaint,
    );

    final borderPaint = Paint()
      ..color = const Color(0xFF2B2D42)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Define coordinates
    final topPoint = Offset(width * 0.5, height * 0.28);
    final bottomPoint = Offset(width * 0.5, height * 0.68);
    final leftPoint = Offset(width * 0.28, height * 0.48);
    final rightPoint = Offset(width * 0.72, height * 0.48);

    final topLeftOuter = Offset(width * 0.26, height * 0.32);
    final topRightOuter = Offset(width * 0.74, height * 0.32);
    final bottomLeftOuter = Offset(width * 0.26, height * 0.64);
    final bottomRightOuter = Offset(width * 0.74, height * 0.64);

    // Helpers to draw shaded panels
    void drawPanel(Offset p1, Offset p2, Offset p3, Color color, {bool shade = false}) {
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();
      
      final fillPaint = Paint()
        ..color = shade ? color.withValues(alpha: 0.82) : color
        ..style = PaintingStyle.fill;
        
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, borderPaint);
    }

    // Inner glow if colored
    if (isColored) {
      final center = Offset(width * 0.5, height * 0.48);
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.yellow.withValues(alpha: 0.45),
            Colors.yellow.withValues(alpha: 0.1),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: width * 0.32))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(center, width * 0.28, glowPaint);
    }

    // ─── Draw Tassels / Ribbons ───
    final tasselPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.fill;

    void drawRibbon(Offset start, double w, double h) {
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..lineTo(start.dx + w, start.dy)
        ..quadraticBezierTo(start.dx + w + 2, start.dy + h/2, start.dx + w, start.dy + h)
        ..lineTo(start.dx, start.dy + h)
        ..quadraticBezierTo(start.dx - 2, start.dy + h/2, start.dx, start.dy)
        ..close();
      canvas.drawPath(path, tasselPaint);
      canvas.drawPath(path, borderPaint);
    }

    // Draw bottom hanging ribbons
    drawRibbon(Offset(width * 0.48, height * 0.68), width * 0.04, height * 0.27); // Middle
    drawRibbon(Offset(width * 0.40, height * 0.64), width * 0.04, height * 0.22); // Left-Mid
    drawRibbon(Offset(width * 0.56, height * 0.64), width * 0.04, height * 0.22); // Right-Mid

    // Draw side hanging tassels
    drawRibbon(leftPoint, width * 0.03, height * 0.18);
    drawRibbon(rightPoint - Offset(width * 0.03, 0), width * 0.03, height * 0.18);

    // ─── 1. TOP PART (Triangular segments) ───
    drawPanel(topPoint, topLeftOuter, leftPoint, topColor, shade: true);
    drawPanel(topPoint, topRightOuter, rightPoint, topColor);

    // ─── 2. MIDDLE PART (Central Diamond) ───
    final centerPoint = Offset(width * 0.5, height * 0.48);
    drawPanel(topPoint, leftPoint, centerPoint, middleColor, shade: true);
    drawPanel(topPoint, rightPoint, centerPoint, middleColor);
    drawPanel(bottomPoint, leftPoint, centerPoint, middleColor, shade: true);
    drawPanel(bottomPoint, rightPoint, centerPoint, middleColor);

    // ─── 3. BOTTOM PART (Triangular segments) ───
    drawPanel(bottomPoint, bottomLeftOuter, leftPoint, bottomColor, shade: true);
    drawPanel(bottomPoint, bottomRightOuter, rightPoint, bottomColor);

    // Cute candle flame inside if colored
    if (isColored) {
      final center = Offset(width * 0.5, height * 0.48);
      final flamePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            Colors.yellowAccent.withValues(alpha: 0.9),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 8))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(center, 8, flamePaint);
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
