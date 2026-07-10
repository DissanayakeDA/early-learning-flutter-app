import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// Christmas Game Kit — Shared Design Tokens & Widgets
// ═══════════════════════════════════════════════════════════════════════════════

// ─── Color Tokens ────────────────────────────────────────────────────────────
const Color kChristmasRed       = Color(0xFFD90429); // Berry / Candy Red
const Color kChristmasRedDeep   = Color(0xFF8D0801); // Dark slab shadow red
const Color kChristmasGreen     = Color(0xFF1E5B32); // Spruce / Pine Green
const Color kChristmasGreenDeep = Color(0xFF0F3A1E); // Dark slab shadow green
const Color kChristmasGold      = Color(0xFFFFD166); // Christmas Gold
const Color kChristmasGoldDeep  = Color(0xFFC79E30); // Deep gold slab shadow
const Color kChristmasCream     = Color(0xFFFFFDF9); // Warm white card background
const Color kChristmasTeal      = Color(0xFF2EC4B6); // Correct feedback / teal highlight
const Color kChristmasTealDeep  = Color(0xFF1B8278); // Teal deep slab shadow
const Color kChristmasDarkText  = Color(0xFF2B0E11); // Dark wine color for text
const Color kChristmasWine      = Color(0xFF5E0B15); // Deep wine color for borders/details

const double kChristmasCardRadius   = 28.0;
const double kChristmasOptionRadius = 22.0;
const double kChristmasBorderWidth  = 5.0;

// ─── Color Helper ────────────────────────────────────────────────────────────
Color christmasDeepen(Color color, {double by = 0.15}) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness - by).clamp(0.15, 1.0))
      .withSaturation((hsl.saturation + 0.10).clamp(0.0, 1.0))
      .toColor();
}

// ─── Card Decorations ────────────────────────────────────────────────────────
BoxDecoration christmasCardDecoration({
  Color borderColor = kChristmasGold,
  double radius = kChristmasCardRadius,
}) {
  return BoxDecoration(
    color: Colors.white.withOpacity(0.25),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: kChristmasBorderWidth),
    boxShadow: [
      BoxShadow(
        color: christmasDeepen(borderColor),
        blurRadius: 0,
        offset: const Offset(0, 5),
      ),
      BoxShadow(
        color: borderColor.withOpacity(0.25),
        blurRadius: 14,
        offset: const Offset(0, 9),
      ),
    ],
  );
}

BoxDecoration christmasOptionDecoration(Color accent, {bool selected = false}) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withOpacity(selected ? 0.78 : 0.58),
        Colors.white.withOpacity(selected ? 0.42 : 0.24),
      ],
    ),
    borderRadius: BorderRadius.circular(kChristmasOptionRadius),
    border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
    boxShadow: [
      BoxShadow(
        color: christmasDeepen(accent, by: 0.08),
        blurRadius: 0,
        offset: Offset(0, selected ? 2 : 6),
      ),
      BoxShadow(
        color: accent.withOpacity(0.35),
        blurRadius: 12,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

// ─── Widget: christmasGlassCard ──────────────────────────────────────────────
Widget christmasGlassCard({
  required Widget child,
  Color borderColor = kChristmasGold,
  double radius = kChristmasCardRadius,
  EdgeInsetsGeometry padding = const EdgeInsets.all(16),
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Stack(
        children: [
          Container(
            padding: padding,
            decoration: christmasCardDecoration(borderColor: borderColor, radius: radius),
            child: child,
          ),
          Positioned(
            left: 0, right: 0, top: 0, height: 14,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.55),
                    Colors.white.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─── Widget: ChristmasGlassOption ────────────────────────────────────────────
class ChristmasGlassOption extends StatefulWidget {
  const ChristmasGlassOption({
    super.key,
    required this.child,
    required this.accent,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(12),
    this.radius = kChristmasOptionRadius,
  });

  final Widget child;
  final Color accent;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  State<ChristmasGlassOption> createState() => _ChristmasGlassOptionState();
}

class _ChristmasGlassOptionState extends State<ChristmasGlassOption> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDown = _pressed || widget.selected;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(0, isDown ? 4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius + 3),
          border: Border.all(color: widget.accent, width: 4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Stack(
              children: [
                Container(
                  padding: widget.padding,
                  decoration: christmasOptionDecoration(widget.accent, selected: isDown),
                  child: widget.child,
                ),
                Positioned(
                  left: 0, right: 0, top: 0, height: 14,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(widget.radius)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.55),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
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
}

// ─── Widget: ChristmasHoverFloat ─────────────────────────────────────────────
class ChristmasHoverFloat extends StatefulWidget {
  const ChristmasHoverFloat({
    super.key,
    required this.child,
    this.amplitude = 4.0,
    this.duration = const Duration(milliseconds: 1800),
    this.delay = Duration.zero,
  });

  final Widget child;
  final double amplitude;
  final Duration duration;
  final Duration delay;

  @override
  State<ChristmasHoverFloat> createState() => _ChristmasHoverFloatState();
}

class _ChristmasHoverFloatState extends State<ChristmasHoverFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final double t = Curves.easeInOut.transform(_ctrl.value);
        return Transform.translate(
          offset: Offset(0, -widget.amplitude * t),
          child: Transform.scale(
            scale: 1.0 + (0.04 * t),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

// ─── Widget: ChristmasPulseGlow ──────────────────────────────────────────────
class ChristmasPulseGlow extends StatefulWidget {
  const ChristmasPulseGlow({
    super.key,
    required this.child,
    this.active = true,
    this.color = kChristmasGold,
    this.borderRadius = 22,
  });

  final Widget child;
  final bool active;
  final Color color;
  final double borderRadius;

  @override
  State<ChristmasPulseGlow> createState() => _ChristmasPulseGlowState();
}

class _ChristmasPulseGlowState extends State<ChristmasPulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    if (widget.active) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant ChristmasPulseGlow old) {
    super.didUpdateWidget(old);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.active) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final double t = widget.active ? _ctrl.value : 0.0;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: widget.active
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.35 + 0.30 * t),
                      blurRadius: 14 + 12 * t,
                      spreadRadius: 1 + 4 * t,
                    ),
                  ]
                : const [],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ─── Widget: ChristmasDragLift ───────────────────────────────────────────────
class ChristmasDragLift extends StatelessWidget {
  const ChristmasDragLift({super.key, required this.child, this.scale = 1.18});

  final Widget child;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Transform.scale(
        scale: scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(kChristmasOptionRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Opacity(opacity: 0.93, child: child),
        ),
      ),
    );
  }
}

// ─── Widget: ChristmasProgressBar ────────────────────────────────────────────
class ChristmasProgressBar extends StatelessWidget {
  const ChristmasProgressBar({
    super.key,
    required this.total,
    required this.filled,
  });

  final int total;
  final int filled;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kChristmasCardRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: christmasCardDecoration(borderColor: kChristmasGreen),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(total, (i) {
                final isLit = i < filled;
                return AnimatedScale(
                  scale: isLit ? 1.18 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      isLit ? '🎁' : '⚪',
                      style: TextStyle(
                        fontSize: isLit ? 26 : 14,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Widget: ChristmasShakeWidget ────────────────────────────────────────────
class ChristmasShakeWidget extends StatefulWidget {
  const ChristmasShakeWidget({
    super.key,
    required this.child,
    required this.trigger,
  });

  final Widget child;
  final int trigger;

  @override
  State<ChristmasShakeWidget> createState() => _ChristmasShakeWidgetState();
}

class _ChristmasShakeWidgetState extends State<ChristmasShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  int _lastTrigger = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _anim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticIn),
    );
  }

  @override
  void didUpdateWidget(covariant ChristmasShakeWidget old) {
    super.didUpdateWidget(old);
    if (widget.trigger != _lastTrigger) {
      _lastTrigger = widget.trigger;
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final dx = math.sin(_anim.value * math.pi * 5) * 8;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

// ─── Widget: ChristmasCompletionBurst ────────────────────────────────────────
class ChristmasCompletionBurst extends StatefulWidget {
  const ChristmasCompletionBurst({super.key});

  @override
  State<ChristmasCompletionBurst> createState() => _ChristmasCompletionBurstState();
}

class _ChristmasCompletionBurstState extends State<ChristmasCompletionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return CustomPaint(
            painter: _ChristmasBurstPainter(_ctrl.value),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ChristmasBurstPainter extends CustomPainter {
  final double t;
  _ChristmasBurstPainter(this.t);

  static const _symbols = ['❄️', '⭐', '🔔', '🎄', '✨'];

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(42);
    for (int i = 0; i < 20; i++) {
      final phase = (t + rand.nextDouble()) % 1.0;
      final x = rand.nextDouble() * size.width;
      final y = size.height * (1.0 - phase);
      final opacity = (math.sin(phase * math.pi)).clamp(0.0, 1.0);
      final sz = 16.0 + rand.nextDouble() * 20;

      final tp = TextPainter(
        text: TextSpan(
          text: _symbols[i % _symbols.length],
          style: TextStyle(
            fontSize: sz,
            color: Colors.white.withOpacity(opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rand.nextDouble() * math.pi * 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ChristmasBurstPainter old) => old.t != t;
}

// ─── Widget: ChristmasNextButton ─────────────────────────────────────────────
class ChristmasNextButton extends StatelessWidget {
  const ChristmasNextButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ChristmasGlassOption(
        accent: kChristmasGreen,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('⭐', style: TextStyle(fontSize: 22)),
            SizedBox(width: 10),
            Text(
              'ඊළඟට',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: kChristmasDarkText,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 22, color: kChristmasDarkText),
          ],
        ),
      ),
    );
  }
}
