import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// Vesak Game Kit — Shared Design Tokens & Widgets
// Mirrors the math_theme / game_motion style for the Vesak night-sky context.
// ═══════════════════════════════════════════════════════════════════════════════

// ─── Color Tokens ────────────────────────────────────────────────────────────
const Color kVesakGold      = Color(0xFFFFB703); // Primary accent — lanterns
const Color kVesakGoldDeep  = Color(0xFFD49702); // Slab shadow for gold borders
const Color kVesakTeal      = Color(0xFF2EC4B6); // Correct / active accent
const Color kVesakTealDeep  = Color(0xFF1B8278); // Teal slab shadow
const Color kVesakCoral     = Color(0xFFE63946); // Wrong / alert
const Color kVesakCoralDeep = Color(0xFFA81D27); // Coral slab shadow
const Color kVesakCream     = Color(0xFFFFF8F0); // Warm card fill (like kMathCream)
const Color kVesakDeepBlue  = Color(0xFF1D3557); // Text on light cards
const Color kVesakGlow      = Color(0xFFFFD166); // Sparkle/glow accent
const Color kVesakPurple    = Color(0xFF5B21B6); // Shadow / mystery tint

const double kVesakCardRadius   = 28.0;
const double kVesakOptionRadius = 22.0;
const double kVesakBorderWidth  = 5.0;

// ─── Color Helper ────────────────────────────────────────────────────────────

/// Darkens and saturates [color] — used for slab shadows.
Color vesakDeepen(Color color, {double by = 0.18}) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness - by).clamp(0.20, 1.0))
      .withSaturation((hsl.saturation + 0.12).clamp(0.0, 1.0))
      .toColor();
}

// ─── Card Decorations ────────────────────────────────────────────────────────

/// Frosted glass content-area card — matches mathCardDecoration.
BoxDecoration vesakCardDecoration({
  Color borderColor = kVesakGold,
  double radius = kVesakCardRadius,
}) {
  return BoxDecoration(
    color: Colors.white.withValues(alpha: 0.22),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: kVesakBorderWidth),
    boxShadow: [
      BoxShadow(
        color: vesakDeepen(borderColor),
        blurRadius: 0,
        offset: const Offset(0, 5),
      ),
      BoxShadow(
        color: borderColor.withValues(alpha: 0.30),
        blurRadius: 14,
        offset: const Offset(0, 9),
      ),
    ],
  );
}

/// 3D raised option card decoration — matches mathOptionCardDecoration.
BoxDecoration vesakOptionDecoration(Color accent, {bool selected = false}) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withValues(alpha: selected ? 0.75 : 0.55),
        Colors.white.withValues(alpha: selected ? 0.40 : 0.22),
      ],
    ),
    borderRadius: BorderRadius.circular(kVesakOptionRadius),
    border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
    boxShadow: [
      BoxShadow(
        color: vesakDeepen(accent, by: 0.10),
        blurRadius: 0,
        offset: Offset(0, selected ? 2 : 6),
      ),
      BoxShadow(
        color: accent.withValues(alpha: 0.40),
        blurRadius: 12,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

// ─── Widget: vesakGlassCard ──────────────────────────────────────────────────

/// Wraps [child] in a frosted-glass content card (non-pressable).
/// Matches mathGlassCard exactly in structure.
Widget vesakGlassCard({
  required Widget child,
  Color borderColor = kVesakGold,
  double radius = kVesakCardRadius,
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
            decoration: vesakCardDecoration(borderColor: borderColor, radius: radius),
            child: child,
          ),
          // Glossy top-highlight strip (same 14px as math)
          Positioned(
            left: 0, right: 0, top: 0, height: 14,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.55),
                    Colors.white.withValues(alpha: 0.0),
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

// ─── Widget: VesakGlassOption ────────────────────────────────────────────────

/// Pressable 3D glass option card — matches mathGlassOption.
/// Press → translates down 4 px + shadow shrinks.
class VesakGlassOption extends StatefulWidget {
  const VesakGlassOption({
    super.key,
    required this.child,
    required this.accent,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(12),
    this.radius = kVesakOptionRadius,
  });

  final Widget child;
  final Color accent;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  State<VesakGlassOption> createState() => _VesakGlassOptionState();
}

class _VesakGlassOptionState extends State<VesakGlassOption> {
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
                  decoration: vesakOptionDecoration(widget.accent, selected: isDown),
                  child: widget.child,
                ),
                // Glossy top highlight
                Positioned(
                  left: 0, right: 0, top: 0, height: 14,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(widget.radius)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.55),
                          Colors.white.withValues(alpha: 0.0),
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

// ─── Widget: VesakHoverFloat ─────────────────────────────────────────────────

/// Gentle continuous bob animation — makes idle pieces feel alive & inviting.
/// Identical to HoverFloat from game_motion.dart.
class VesakHoverFloat extends StatefulWidget {
  const VesakHoverFloat({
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
  State<VesakHoverFloat> createState() => _VesakHoverFloatState();
}

class _VesakHoverFloatState extends State<VesakHoverFloat>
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

// ─── Widget: VesakPulseGlow ──────────────────────────────────────────────────

/// Pulsing golden glow ring — highlights a drop target while item hovers.
/// Identical to PulseGlow from game_motion.dart.
class VesakPulseGlow extends StatefulWidget {
  const VesakPulseGlow({
    super.key,
    required this.child,
    this.active = true,
    this.color = kVesakGold,
    this.borderRadius = 22,
  });

  final Widget child;
  final bool active;
  final Color color;
  final double borderRadius;

  @override
  State<VesakPulseGlow> createState() => _VesakPulseGlowState();
}

class _VesakPulseGlowState extends State<VesakPulseGlow>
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
  void didUpdateWidget(covariant VesakPulseGlow old) {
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
                      color: widget.color.withValues(alpha: 0.35 + 0.30 * t),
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

// ─── Widget: VesakDragLift ───────────────────────────────────────────────────

/// Scale-up + drop shadow for dragged items — matches DragLiftFeedback.
class VesakDragLift extends StatelessWidget {
  const VesakDragLift({super.key, required this.child, this.scale = 1.18});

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
            borderRadius: BorderRadius.circular(kVesakOptionRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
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

// ─── Widget: VesakProgressBar ────────────────────────────────────────────────

/// Row of animated lantern / star progress tiles.
class VesakProgressBar extends StatelessWidget {
  const VesakProgressBar({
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
        borderRadius: BorderRadius.circular(kVesakCardRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: vesakCardDecoration(borderColor: kVesakTeal),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(total, (i) {
                final isLit = i < filled;
                return AnimatedScale(
                  scale: isLit ? 1.15 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      isLit ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isLit ? kVesakGold : Colors.white38,
                      size: 36,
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

// ─── Widget: VesakShakeWidget ────────────────────────────────────────────────

/// Shakes the child horizontally when [trigger] changes — wrong-answer feedback.
class VesakShakeWidget extends StatefulWidget {
  const VesakShakeWidget({
    super.key,
    required this.child,
    required this.trigger,
  });

  final Widget child;
  final int trigger; // increment to fire a shake

  @override
  State<VesakShakeWidget> createState() => _VesakShakeWidgetState();
}

class _VesakShakeWidgetState extends State<VesakShakeWidget>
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
  void didUpdateWidget(covariant VesakShakeWidget old) {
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
        final dx = sin(_anim.value * pi * 5) * 8;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

// ─── Widget: VesakCompletionBurst ────────────────────────────────────────────

/// Full-screen sparkle celebration overlay shown on game completion.
class VesakCompletionBurst extends StatefulWidget {
  const VesakCompletionBurst({super.key, this.emoji = '⭐'});

  final String emoji;

  @override
  State<VesakCompletionBurst> createState() => _VesakCompletionBurstState();
}

class _VesakCompletionBurstState extends State<VesakCompletionBurst>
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
            painter: _BurstPainter(_ctrl.value, widget.emoji),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;
  final String emoji;

  _BurstPainter(this.t, this.emoji);

  static const _emojis = ['✨', '⭐', '🌟', '💫'];

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(17);
    for (int i = 0; i < 18; i++) {
      final phase = (t + rand.nextDouble()) % 1.0;
      final x = rand.nextDouble() * size.width;
      final y = size.height * (1.0 - phase);
      final opacity = (sin(phase * pi)).clamp(0.0, 1.0);
      final sz = 14.0 + rand.nextDouble() * 18;

      final tp = TextPainter(
        text: TextSpan(
          text: _emojis[i % _emojis.length],
          style: TextStyle(fontSize: sz),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rand.nextDouble() * pi * 2);
      final paint = Paint()..color = Colors.white.withValues(alpha: opacity * 0.9);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}

// ─── Widget: VesakNextButton ─────────────────────────────────────────────────

/// The "ඊළඟට →" completion button used at the bottom of every game.
class VesakNextButton extends StatelessWidget {
  const VesakNextButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: VesakGlassOption(
        accent: kVesakTeal,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star_rounded, size: 26, color: kVesakGold),
            SizedBox(width: 10),
            Text(
              'ඊළඟට',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: kVesakDeepBlue,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 22, color: kVesakDeepBlue),
          ],
        ),
      ),
    );
  }
}
