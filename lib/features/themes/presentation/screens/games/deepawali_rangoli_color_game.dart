import 'dart:ui';
import 'dart:math';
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

class DeepawaliRangoliColorGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliRangoliColorGame({
    key,
    required this.activity,
    required this.module,
  }) : super(key: key);

  @override
  State<DeepawaliRangoliColorGame> createState() =>
      _DeepawaliRangoliColorGameState();
}

class _DeepawaliRangoliColorGameState extends State<DeepawaliRangoliColorGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The target color is Yellow
  final Color targetColor = Colors.yellow;
  final String targetColorName = 'කහ';
  bool _isCompleted = false;

  final List<Map<String, dynamic>> _colors = [
    {'color': Colors.red, 'name': 'රතු'},
    {'color': Colors.yellow, 'name': 'කහ'},
    {'color': Colors.blue, 'name': 'නිල්'},
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    _colors.shuffle(); // Shuffle the options
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.crayon,
        start: const Alignment(0.0, 0.68),
        end: const Alignment(0.0, 0.0),
        targets: const [
          Alignment(-0.45, 0.68),
          Alignment(0.0, 0.68),
          Alignment(0.45, 0.68),
          Alignment(0.0, 0.0),
        ],
      );
    });
    ThemeSounds.play('audio/themes/deepawali_rangoli_color_prompt.mp3');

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
    if (_isCompleted) {
      return 'නියමයි! ඔයා රංගෝලි රටාව සාර්ථකව පාට කළා.';
    }
    return 'රංගෝලි රටාවට ගැලපෙන පාට තෝරලා සම්පූර්ණ කරමු.';
  }

  void _onColorSelected(Color color) {
    if (_isCompleted) return;

    if (color == targetColor) {
      setState(() {
        _isCompleted = true;
      });
      widget.activity.isCompleted = true;
      _successCtrl.forward();
      ThemeSounds.play('audio/themes/deepawali_rangoli_color_completed.mp3');
    } else {
      ThemeSounds.playWrongVoice();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  if (_isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_rangoli_color_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_rangoli_color_prompt.mp3');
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

              // --- Main Game Area ---
              Expanded(
                flex: 3,
                child: Center(
                  child: _ThreeDContainer(
                    borderColor: const Color(0xFF7209B7),
                    shadowColor: const Color(0xFFFFB703),
                    backgroundColor: const Color(0xFFFFF3E0),
                    borderRadius: 28,
                    borderWidth: 5.0,
                    shadowOffset: 5.0,
                    width: 270,
                    height: 270,
                    padding: const EdgeInsets.all(8),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Beautiful vector CustomPaint flower mandala Rangoli
                        SizedBox(
                          width: 230,
                          height: 230,
                          child: CustomPaint(
                            painter: RangoliPainter(
                              isLit: _isCompleted,
                            ),
                          ),
                        ),
                        if (_isCompleted)
                          ScaleTransition(
                            scale: _successAnim,
                            child: const Center(
                              child: Text('🎉', style: TextStyle(fontSize: 100)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- Color Options ---
              Expanded(
                flex: 2,
                child: _ThreeDContainer(
                  backgroundColor: Colors.white,
                  borderColor: const Color(0xFFFFB703),
                  shadowColor: const Color(0xFF7209B7),
                  borderRadius: 28,
                  borderWidth: 5.0,
                  shadowOffset: 5.0,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _colors.map((colorMap) {
                            final color = colorMap['color'] as Color;
                            // Assign the button's own color as the accentColor
                            Color accentColor;
                            if (color == Colors.red) {
                              accentColor = Colors.red;
                            } else if (color == Colors.yellow) {
                              accentColor = Colors.amber;
                            } else {
                              accentColor = Colors.blue;
                            }
                            return _ThreeDButton(
                              onTap: () => _onColorSelected(color),
                              borderRadius: 38.0,
                              backgroundColor: color,
                              borderColor: accentColor,
                              shadowColor: const Color(0xFFE85D04),
                              child: const SizedBox(
                                width: 68,
                                height: 68,
                              ),
                            );
                          }).toList(),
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

// ─── Custom Rangoli Painter (Mandala Art) ───
class RangoliPainter extends CustomPainter {
  final bool isLit;

  RangoliPainter({required this.isLit});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = min(w, h) / 2 - 10;
    const double pi = 3.141592653589793;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // 1. Outer circular frame with gold dots
    final bgPaint = Paint()
      ..color = const Color(0xFF7209B7).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawCircle(center, radius, borderPaint);

    final dotPaint = Paint()..color = const Color(0xFFFFB703)..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      double angle = i * 2 * pi / 16;
      double dx = center.dx + cos(angle) * (radius - 8);
      double dy = center.dy + sin(angle) * (radius - 8);
      canvas.drawCircle(Offset(dx, dy), 4, dotPaint);
    }

    // 2. Outer petals (Teal)
    final outerPetalPaint = Paint()
      ..color = const Color(0xFF2EC4B6)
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
      path.quadraticBezierTo(center.dx + cos(angle - 0.1) * (radius * 0.75), center.dy + sin(angle - 0.1) * (radius * 0.75), peakX, peakY);
      path.quadraticBezierTo(center.dx + cos(angle + 0.1) * (radius * 0.75), center.dy + sin(angle + 0.1) * (radius * 0.75), endX, endY);
      path.close();
      canvas.drawPath(path, outerPetalPaint);
      canvas.drawPath(path, borderPaint);
    }

    // 3. Middle petals (Pink)
    final midPetalPaint = Paint()
      ..color = const Color(0xFFF72585)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      double angle = (i * 2 * pi / 8) + (pi / 8); // Offset to interlock
      final path = Path();
      double startX = center.dx + cos(angle - 0.25) * (radius * 0.2);
      double startY = center.dy + sin(angle - 0.25) * (radius * 0.2);
      double endX = center.dx + cos(angle + 0.25) * (radius * 0.2);
      double endY = center.dy + sin(angle + 0.25) * (radius * 0.2);
      double peakX = center.dx + cos(angle) * (radius * 0.6);
      double peakY = center.dy + sin(angle) * (radius * 0.6);

      path.moveTo(startX, startY);
      path.quadraticBezierTo(center.dx + cos(angle - 0.15) * (radius * 0.5), center.dy + sin(angle - 0.15) * (radius * 0.5), peakX, peakY);
      path.quadraticBezierTo(center.dx + cos(angle + 0.15) * (radius * 0.5), center.dy + sin(angle + 0.15) * (radius * 0.5), endX, endY);
      path.close();
      canvas.drawPath(path, midPetalPaint);
      canvas.drawPath(path, borderPaint);
    }

    // 4. Center petals (Yellow if completed, Grey if not)
    final centerPetalPaint = Paint()
      ..color = isLit ? const Color(0xFFFFB703) : Colors.grey.shade400
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      double angle = i * 2 * pi / 8;
      final path = Path();
      double startX = center.dx;
      double startY = center.dy;
      double peakX = center.dx + cos(angle) * (radius * 0.35);
      double peakY = center.dy + sin(angle) * (radius * 0.35);
      double leftX = center.dx + cos(angle - pi / 8) * (radius * 0.2);
      double leftY = center.dy + sin(angle - pi / 8) * (radius * 0.2);
      double rightX = center.dx + cos(angle + pi / 8) * (radius * 0.2);
      double rightY = center.dy + sin(angle + pi / 8) * (radius * 0.2);

      path.moveTo(startX, startY);
      path.lineTo(leftX, leftY);
      path.lineTo(peakX, peakY);
      path.lineTo(rightX, rightY);
      path.close();
      canvas.drawPath(path, centerPetalPaint);
      canvas.drawPath(path, borderPaint);
    }

    // 5. Very core center circle
    final corePaint = Paint()
      ..color = isLit ? Colors.white : Colors.grey.shade300
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.08, corePaint);
    canvas.drawCircle(center, radius * 0.08, borderPaint);
  }

  @override
  bool shouldRepaint(covariant RangoliPainter oldDelegate) {
    return oldDelegate.isLit != isLit;
  }
}
