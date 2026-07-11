import 'dart:math';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';
import '../../../../../core/localization/localized_text.dart';

class DeepawaliRangoliColorGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliRangoliColorGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliRangoliColorGame> createState() =>
      _DeepawaliRangoliColorGameState();
}

class _DeepawaliRangoliColorGameState extends State<DeepawaliRangoliColorGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _pencilCtrl;
  late Animation<double> _pencilAnim;

  // Reference (correct) colors for each zone
  final Map<String, Color> _referenceColors = {
    'outer': const Color(0xFF2EC4B6),    // Teal
    'middle': const Color(0xFFF72585),   // Pink
    'center': const Color(0xFFFFB703),   // Gold
  };

  // Target colors (initially uncolored)
  late Map<String, Color> _targetColors;

  // The 3 paint colors available to the child
  final List<Color> _colors = [
    const Color(0xFF2EC4B6),   // Teal → outer petals
    const Color(0xFFF72585),   // Pink → middle petals
    const Color(0xFFFFB703),   // Gold → center
  ];

  Color _selectedColor = const Color(0xFF2EC4B6);
  bool _isColoring = false;
  Color _coloringColor = Colors.white;
  bool _isGameCompleted = false;

  void _initColors() {
    _targetColors = {
      'outer': Colors.white,
      'middle': Colors.white,
      'center': Colors.white,
    };
  }

  @override
  void initState() {
    super.initState();
    _initColors();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Show guide from first color bucket toward Rangoli
      _showNextGuide();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_rangoli_color_prompt.mp3');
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

    _pencilCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _pencilAnim = Tween<double>(begin: -0.15, end: 0.15).animate(
      CurvedAnimation(parent: _pencilCtrl, curve: Curves.easeInOutSine),
    );
  }

  void _showNextGuide() {
    if (_targetColors['outer'] == Colors.white) {
      // Guide: tap teal color bucket → outer zone of target rangoli
      _showGuide(const Alignment(-0.45, 0.80), const Alignment(0.38, 0.10));
    } else if (_targetColors['middle'] == Colors.white) {
      // Guide: tap pink bucket → middle zone
      _showGuide(const Alignment(0.0, 0.80), const Alignment(0.38, 0.0));
    } else if (_targetColors['center'] == Colors.white) {
      // Guide: tap gold bucket → center zone
      _showGuide(const Alignment(0.45, 0.80), const Alignment(0.38, -0.05));
    }
  }

  void _showGuide(Alignment start, Alignment end) {
    showAvuruduTeacherGuide(
      context,
      action: AvuruduGuideAction.drag,
      guideType: TeacherGuideType.crayon,
      start: start,
      end: end,
      duration: const Duration(milliseconds: 3200),
      targets: const [],
    );
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    _pencilCtrl.dispose();
    super.dispose();
  }

  void _onColorTapped(Color color) {
    if (_isGameCompleted || _isColoring) return;

    setState(() => _selectedColor = color);

    // Find the zone that matches this color
    String? zoneToColor;
    for (final entry in _referenceColors.entries) {
      if (entry.value == color && _targetColors[entry.key] == Colors.white) {
        zoneToColor = entry.key;
        break;
      }
    }

    if (zoneToColor != null) {
      // Correct color — trigger pencil animation then fill
      setState(() {
        _isColoring = true;
        _coloringColor = color;
      });
      _pencilCtrl.repeat(reverse: true);
      _playFeedbackAndLock('audio/correct.mp3');

      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        _pencilCtrl.stop();
        setState(() {
          _isColoring = false;
          _targetColors[zoneToColor!] = color;
        });
        _checkCompletion();
      });
    } else {
      // Wrong zone or already colored — play wrong sound
      final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
      _playFeedbackAndLock(isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
    }
  }

  Future<void> _playFeedbackAndLock(String path, {VoidCallback? onComplete}) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) {
        setState(() => _isNarrating = false);
        if (onComplete != null) onComplete();
      }
    });
  }

  void _checkCompletion() {
    final done = _referenceColors.keys.every(
      (k) => _targetColors[k] == _referenceColors[k],
    );
    if (done) {
      widget.activity.isCompleted = true;
      _isGameCompleted = true;
      _successCtrl.forward();
      _playFeedbackAndLock('audio/themes/deepawali_rangoli_color_completed.mp3');
      setState(() {});
    } else {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _showNextGuide();
      });
    }
  }

  void _resetGame() {
    setState(() {
      _initColors();
      _isGameCompleted = false;
      _isColoring = false;
    });
    _successCtrl.reset();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_rangoli_color_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: DeepawaliBackground(
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),

                // --- Main Drawing Canvas Area ---
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4)),
                        ],
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: Stack(
                        children: [
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildReferenceCard(),
                                _buildTargetCard(),
                              ],
                            ),
                          ),

                          if (_isGameCompleted) ...[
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

                // --- Color Bucket Tray ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFFFB703),
                        width: 4,
                      ),
                      boxShadow: [
                        const BoxShadow(
                          color: Color(0xFFE85D04),
                          blurRadius: 0,
                          offset: Offset(0, 5),
                        ),
                        BoxShadow(
                          color: const Color(0xFFFFB703).withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ..._colors.map((color) {
                          final isSelected = _selectedColor == color;
                          // Check if this color's zone is already done
                          String? zone;
                          for (final e in _referenceColors.entries) {
                            if (e.value == color) zone = e.key;
                          }
                          final isDone = zone != null &&
                              _targetColors[zone] == _referenceColors[zone];

                          return GestureDetector(
                            onTap: isDone ? null : () => _onColorTapped(color),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              width: isSelected ? 72 : 58,
                              height: isSelected ? 72 : 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: isDone
                                    ? null
                                    : RadialGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0.55),
                                          color,
                                        ],
                                        center: const Alignment(-0.3, -0.3),
                                        radius: 0.75,
                                      ),
                                color: isDone
                                    ? Colors.grey.shade300
                                    : null,
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : (isDone ? Colors.grey : Colors.black12),
                                  width: isSelected ? 3 : 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? color.withValues(alpha: 0.55)
                                        : Colors.black12,
                                    blurRadius: isSelected ? 12 : 4,
                                    spreadRadius: isSelected ? 2 : 0,
                                    offset: Offset(0, isSelected ? 5 : 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: isDone
                                    ? const Icon(Icons.check_rounded,
                                        color: Colors.white, size: 28)
                                    : (isSelected
                                        ? Icon(Icons.check_rounded,
                                            color: color == const Color(0xFFFFB703)
                                                ? const Color(0xFF7209B7)
                                                : Colors.white,
                                            size: 26)
                                        : null),
                              ),
                            ),
                          );
                        }),

                        // Reset button
                        GestureDetector(
                          onTap: _resetGame,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red.shade50,
                              border: Border.all(
                                  color: Colors.red.shade300, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(Icons.refresh_rounded,
                                color: Colors.red.shade400, size: 26),
                          ),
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

  Widget _buildReferenceCard() {
    return Container(
      width: 130,
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFB703), width: 3.0),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Hand ekk (reference)',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 110,
            height: 150,
            child: CustomPaint(
              painter: RangoliPainter(
                outerColor: _referenceColors['outer']!,
                middleColor: _referenceColors['middle']!,
                centerColor: _referenceColors['center']!,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Rangoli eka',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF7209B7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard() {
    return Container(
      width: 175,
      height: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF7209B7), width: 3.0),
        boxShadow: const [
          BoxShadow(
              color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Target Rangoli with current fill state
          Positioned(
            top: 20,
            child: SizedBox(
              width: 150,
              height: 200,
              child: CustomPaint(
                painter: RangoliPainter(
                  outerColor: _targetColors['outer']!,
                  middleColor: _targetColors['middle']!,
                  centerColor: _targetColors['center']!,
                ),
              ),
            ),
          ),

          // Pencil animation overlay when coloring
          if (_isColoring)
            AnimatedBuilder(
              animation: _pencilAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    _pencilAnim.value * 40,
                    _pencilAnim.value * -15,
                  ),
                  child: Transform.rotate(
                    angle: _pencilAnim.value,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: 60,
                          color: _coloringColor,
                          shadows: const [
                            Shadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(2, 2)),
                          ],
                        ),
                        Icon(
                          Icons.edit_outlined,
                          size: 60,
                          color: Colors.white.withValues(alpha: 0.55),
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
}

// ─── Rangoli Painter with 3 independently colorable zones ───
class RangoliPainter extends CustomPainter {
  final Color outerColor;
  final Color middleColor;
  final Color centerColor;

  RangoliPainter({
    required this.outerColor,
    required this.middleColor,
    required this.centerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = min(w, h) / 2 - 8;
    const double pi = 3.141592653589793;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // Outer circular background
    final bgPaint = Paint()
      ..color = const Color(0xFF7209B7).withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawCircle(center, radius, Paint()
      ..color = const Color(0xFFFFB703)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke);

    // Gold dots around the rim
    final dotPaint = Paint()
      ..color = const Color(0xFFFFB703)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      double angle = i * 2 * pi / 16;
      double dx = center.dx + cos(angle) * (radius - 7);
      double dy = center.dy + sin(angle) * (radius - 7);
      canvas.drawCircle(Offset(dx, dy), 4, dotPaint);
    }

    // ZONE 1: Outer petals (8 petals)
    final outerPetalPaint = Paint()
      ..color = outerColor == Colors.white
          ? Colors.grey.shade200
          : outerColor
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      double angle = i * 2 * pi / 8;
      final path = Path();
      double startX = center.dx + cos(angle - 0.2) * (radius * 0.4);
      double startY = center.dy + sin(angle - 0.2) * (radius * 0.4);
      double endX = center.dx + cos(angle + 0.2) * (radius * 0.4);
      double endY = center.dy + sin(angle + 0.2) * (radius * 0.4);
      double peakX = center.dx + cos(angle) * (radius * 0.85);
      double peakY = center.dy + sin(angle) * (radius * 0.85);

      path.moveTo(startX, startY);
      path.quadraticBezierTo(
          center.dx + cos(angle - 0.1) * (radius * 0.75),
          center.dy + sin(angle - 0.1) * (radius * 0.75),
          peakX,
          peakY);
      path.quadraticBezierTo(
          center.dx + cos(angle + 0.1) * (radius * 0.75),
          center.dy + sin(angle + 0.1) * (radius * 0.75),
          endX,
          endY);
      path.close();
      canvas.drawPath(path, outerPetalPaint);
      canvas.drawPath(path, borderPaint);
    }

    // ZONE 2: Middle petals (8, offset)
    final midPetalPaint = Paint()
      ..color = middleColor == Colors.white
          ? Colors.grey.shade300
          : middleColor
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      double angle = (i * 2 * pi / 8) + (pi / 8);
      final path = Path();
      double startX = center.dx + cos(angle - 0.25) * (radius * 0.2);
      double startY = center.dy + sin(angle - 0.25) * (radius * 0.2);
      double endX = center.dx + cos(angle + 0.25) * (radius * 0.2);
      double endY = center.dy + sin(angle + 0.25) * (radius * 0.2);
      double peakX = center.dx + cos(angle) * (radius * 0.6);
      double peakY = center.dy + sin(angle) * (radius * 0.6);

      path.moveTo(startX, startY);
      path.quadraticBezierTo(
          center.dx + cos(angle - 0.15) * (radius * 0.5),
          center.dy + sin(angle - 0.15) * (radius * 0.5),
          peakX,
          peakY);
      path.quadraticBezierTo(
          center.dx + cos(angle + 0.15) * (radius * 0.5),
          center.dy + sin(angle + 0.15) * (radius * 0.5),
          endX,
          endY);
      path.close();
      canvas.drawPath(path, midPetalPaint);
      canvas.drawPath(path, borderPaint);
    }

    // ZONE 3: Center petals (8 small leaf petals)
    final centerPetalPaint = Paint()
      ..color = centerColor == Colors.white
          ? Colors.grey.shade400
          : centerColor
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      double angle = i * 2 * pi / 8;
      final path = Path();
      double leftX = center.dx + cos(angle - pi / 8) * (radius * 0.2);
      double leftY = center.dy + sin(angle - pi / 8) * (radius * 0.2);
      double rightX = center.dx + cos(angle + pi / 8) * (radius * 0.2);
      double rightY = center.dy + sin(angle + pi / 8) * (radius * 0.2);
      double peakX = center.dx + cos(angle) * (radius * 0.35);
      double peakY = center.dy + sin(angle) * (radius * 0.35);

      path.moveTo(center.dx, center.dy);
      path.lineTo(leftX, leftY);
      path.lineTo(peakX, peakY);
      path.lineTo(rightX, rightY);
      path.close();
      canvas.drawPath(path, centerPetalPaint);
      canvas.drawPath(path, borderPaint);
    }

    // Center dot
    canvas.drawCircle(
        center,
        radius * 0.08,
        Paint()
          ..color = const Color(0xFFFFD166)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        center,
        radius * 0.08,
        Paint()
          ..color = const Color(0xFFE85D04)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant RangoliPainter oldDelegate) {
    return oldDelegate.outerColor != outerColor ||
        oldDelegate.middleColor != middleColor ||
        oldDelegate.centerColor != centerColor;
  }
}
