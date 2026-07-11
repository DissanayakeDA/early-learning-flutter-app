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
import '../../../../../core/localization/localized_text.dart';

class DeepawaliCountingDiyaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliCountingDiyaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliCountingDiyaGame> createState() =>
      _DeepawaliCountingDiyaGameState();
}

class _DeepawaliCountingDiyaGameState extends State<DeepawaliCountingDiyaGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _flameCtrl;

  int _count = 0;
  final int _targetCount = 5;

  // Track tapped status for 5 items
  final List<bool> _isTappedList = List.generate(5, (_) => false);

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      const firstAlign = Alignment(-0.55, 0.05);
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.tap,
        guideType: TeacherGuideType.pointer,
        start: firstAlign,
        end: firstAlign,
        targets: const [firstAlign],
      );

      Future.delayed(const Duration(milliseconds: 2000), () {
        if (mounted && _count == 0) {
          _onItemTapped(0);
        }
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_counting_diya_prompt.mp3');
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

    _flameCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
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
    _flameCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_count == _targetCount) {
      return 'හරිම දක්ෂයි! ඔයා පහන් පහ ම ගණන් කළා.';
    }
    return 'පහන් එකින් එක ගණන් කරමු.';
  }

  Future<void> _playFeedbackAndLock(String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onItemTapped(int index) {
    if (!_isTappedList[index]) {
      setState(() {
        _isTappedList[index] = true;
        _count++;
      });

      if (_count == _targetCount) {
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        _playFeedbackAndLock('audio/themes/deepawali_counting_diya_completed.mp3');
      } else {
        _playFeedbackAndLock('audio/correct.mp3');
      }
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
                  if (_count == _targetCount) {
                    ThemeSounds.play('audio/themes/deepawali_counting_diya_completed.mp3');
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_counting_diya_prompt.mp3');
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

              // --- Main Game Area ---
              Expanded(
                child: Stack(
                  children: [
                    // Counting Items (Diyas)
                    Center(
                      child: Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        alignment: WrapAlignment.center,
                        children: List.generate(_targetCount, (index) {
                          final isTapped = _isTappedList[index];
                          return _ThreeDButton(
                            onTap: () => _onItemTapped(index),
                            borderRadius: 50.0,
                            backgroundColor: isTapped
                                ? const Color(0xFFFFB703)
                                : Colors.white.withValues(alpha: 0.9),
                            borderColor: isTapped
                                ? const Color(0xFFE85D04)
                                : const Color(0xFF7209B7),
                            shadowColor: isTapped
                                ? const Color(0xFF7209B7)
                                : const Color(0xFFE85D04),
                            child: AnimatedBuilder(
                              animation: _flameCtrl,
                              builder: (context, _) {
                                final pulse = 1.0 + 0.12 * _flameCtrl.value;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.elasticOut,
                                  transform: Matrix4.identity()
                                    ..scale(isTapped ? 1.15 : 1.0),
                                  padding: const EdgeInsets.all(12),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Beautiful vector CustomPaint Diya
                                      SizedBox(
                                        width: 100,
                                        height: 100,
                                        child: CustomPaint(
                                          painter: DiyaPainter(
                                            isLit: isTapped,
                                            flamePulse: pulse,
                                          ),
                                        ),
                                      ),
                                      // Checkmark overlay if tapped
                                      if (isTapped)
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Colors.green,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.check,
                                                color: Colors.white, size: 16),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                      ),
                    ),

                    if (_count == _targetCount)
                      AutoNavigateOverlay(
                        activity: widget.activity,
                        module: widget.module,
                      ),
                  ],
                ),
              ),

              // --- Progress Bar ---
              _ThreeDContainer(
                backgroundColor: const Color(0xFF7209B7),
                borderColor: const Color(0xFFFFB703),
                shadowColor: const Color(0xFFE85D04),
                borderRadius: 20.0,
                borderWidth: 5.0,
                shadowOffset: 5.0,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ගණන: $_count / $_targetCount',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black45,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Container(
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _count / _targetCount,
                            backgroundColor: Colors.transparent,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFFE85D04),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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

// ─── Custom Terracotta Diya Painter ───
class DiyaPainter extends CustomPainter {
  final bool isLit;
  final double flamePulse;

  DiyaPainter({required this.isLit, this.flamePulse = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Clay base of the Diya (terracotta brown)
    final basePaint = Paint()
      ..color = const Color(0xFFD05A3F)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFFFFB703) // Gold details
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final path = Path()
      ..moveTo(10, h * 0.5)
      ..cubicTo(w * 0.15, h * 0.9, w * 0.85, h * 0.9, w - 10, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.6, 10, h * 0.5)
      ..close();

    canvas.drawPath(path, basePaint);
    canvas.drawPath(path, borderPaint);

    // Decorative golden circles along the top rim
    final dotPaint = Paint()..color = const Color(0xFFFFD166)..style = PaintingStyle.fill;
    for (int i = 1; i <= 5; i++) {
      double t = i / 6;
      double dx = 10 + t * (w - 20);
      double dy = h * 0.5 + sin(t * 3.14159) * 8;
      canvas.drawCircle(Offset(dx, dy), 3, dotPaint);
    }

    // Flame at the top (if lit)
    if (isLit) {
      final double flameHeight = 35.0 * flamePulse;
      final double flameWidth = 16.0 * flamePulse;
      final Offset flameBottom = Offset(w / 2, h * 0.5 - 2);

      // Outer warm orange glow
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.orange.withValues(alpha: 0.6),
            Colors.yellow.withValues(alpha: 0.2),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: flameBottom - Offset(0, flameHeight * 0.4), radius: 35))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(flameBottom - Offset(0, flameHeight * 0.4), 28, glowPaint);

      // Flame shape (Orange)
      final flamePath = Path()
        ..moveTo(flameBottom.dx - flameWidth / 2, flameBottom.dy)
        ..quadraticBezierTo(flameBottom.dx - flameWidth, flameBottom.dy - flameHeight * 0.4, flameBottom.dx, flameBottom.dy - flameHeight)
        ..quadraticBezierTo(flameBottom.dx + flameWidth, flameBottom.dy - flameHeight * 0.4, flameBottom.dx + flameWidth / 2, flameBottom.dy)
        ..close();

      final flameOuterPaint = Paint()
        ..color = const Color(0xFFE85D04)
        ..style = PaintingStyle.fill;
      canvas.drawPath(flamePath, flameOuterPaint);

      // Inner flame (Yellow core)
      final innerFlamePath = Path()
        ..moveTo(flameBottom.dx - flameWidth / 3, flameBottom.dy)
        ..quadraticBezierTo(flameBottom.dx - flameWidth * 0.6, flameBottom.dy - flameHeight * 0.3, flameBottom.dx, flameBottom.dy - flameHeight * 0.7)
        ..quadraticBezierTo(flameBottom.dx + flameWidth * 0.6, flameBottom.dy - flameHeight * 0.3, flameBottom.dx + flameWidth / 3, flameBottom.dy)
        ..close();

      final flameInnerPaint = Paint()
        ..color = const Color(0xFFFFD166)
        ..style = PaintingStyle.fill;
      canvas.drawPath(innerFlamePath, flameInnerPaint);

      // White hot point
      canvas.drawCircle(flameBottom - Offset(0, flameHeight * 0.2), 3.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant DiyaPainter oldDelegate) {
    return oldDelegate.isLit != isLit || oldDelegate.flamePulse != flamePulse;
  }
}
