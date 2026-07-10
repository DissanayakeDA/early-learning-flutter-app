import 'dart:ui';
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// Shared Theme UI Design Tokens
// ═══════════════════════════════════════════════════════════════════════════════

/// Standard radius for all theme cards.
const double kThemeCardRadius = 28.0;

/// Standard border width for interactive cards.
const double kThemeCardBorderWidth = 5.0;

/// Standard border width for game option buttons.
const double kGameButtonBorderWidth = 4.0;

// ═══════════════════════════════════════════════════════════════════════════════
// Color Helpers
// ═══════════════════════════════════════════════════════════════════════════════

/// Darkens and saturates [color] for gradient shadows and header pills.
/// Same technique as `_deepen()` in math_theme.dart.
Color themeDeepen(Color color, {double by = 0.18}) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness - by).clamp(0.25, 1.0))
      .withSaturation((hsl.saturation + 0.12).clamp(0.0, 1.0))
      .toColor();
}

// ═══════════════════════════════════════════════════════════════════════════════
// GlossyThemeCard
//   A frosted-glass display card (non-pressable) for displaying content such as
//   the main illustration panel or instruction area in game screens.
//   - BackdropFilter blur 12
//   - Semi-transparent white fill
//   - Dual shadow: accent slab (blurRadius 0) + ambient soft (blurRadius 14)
//   - Glossy top highlight: 14px white gradient strip
// ═══════════════════════════════════════════════════════════════════════════════

class GlossyThemeCard extends StatelessWidget {
  const GlossyThemeCard({
    super.key,
    required this.accentColor,
    required this.child,
    this.borderRadius,
    this.borderWidth = kThemeCardBorderWidth,
    this.padding = const EdgeInsets.all(14),
    this.fillAlpha = 0.28,
  });

  final Color accentColor;
  final Widget child;
  final BorderRadius? borderRadius;
  final double borderWidth;
  final EdgeInsets padding;

  /// How opaque the white fill is (0.0–1.0). Lower = more see-through.
  final double fillAlpha;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(kThemeCardRadius);
    final deep = themeDeepen(accentColor);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Stack(
          children: [
            // Main card body
            Container(
              padding: padding,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: fillAlpha),
                borderRadius: radius,
                border: Border.all(color: accentColor, width: borderWidth),
                boxShadow: [
                  // Accent solid slab shadow — tactile 3D raise
                  BoxShadow(
                    color: deep,
                    blurRadius: 0,
                    offset: const Offset(0, 5),
                  ),
                  // Ambient soft glow
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: child,
            ),
            // Glossy top highlight strip
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 14,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                      top: radius.topLeft),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.50),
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
}

// ═══════════════════════════════════════════════════════════════════════════════
// GlossyThemeOptionCard
//   A pressable game choice/option card with:
//   - BackdropFilter blur 10 frosted glass fill
//   - Accent outer border (4px solid)
//   - Glossy top highlight strip (14px)
//   - Press → translates down 4px + shadow shrinks (same feel as mathGlassOption)
//   - Tap callback
// ═══════════════════════════════════════════════════════════════════════════════

class GlossyThemeOptionCard extends StatefulWidget {
  const GlossyThemeOptionCard({
    super.key,
    required this.accentColor,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.padding = const EdgeInsets.all(12),
    this.isSelected = false,
  });

  final Color accentColor;
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final EdgeInsets padding;
  final bool isSelected;

  @override
  State<GlossyThemeOptionCard> createState() => _GlossyThemeOptionCardState();
}

class _GlossyThemeOptionCardState extends State<GlossyThemeOptionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius =
        widget.borderRadius ?? BorderRadius.circular(kThemeCardRadius);
    final deep = themeDeepen(widget.accentColor);
    final isDown = _pressed || widget.isSelected;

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
        // Outer accent border ring
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
              color: widget.accentColor, width: kGameButtonBorderWidth),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Stack(
              children: [
                // Glass fill
                Container(
                  padding: widget.padding,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: isDown ? 0.60 : 0.42),
                        Colors.white.withValues(alpha: isDown ? 0.30 : 0.16),
                      ],
                    ),
                    borderRadius: radius,
                    boxShadow: [
                      BoxShadow(
                        color: deep,
                        blurRadius: 0,
                        offset: Offset(0, isDown ? 1 : 5),
                      ),
                      BoxShadow(
                        color: widget.accentColor.withValues(alpha: 0.35),
                        blurRadius: isDown ? 4 : 12,
                        offset: Offset(0, isDown ? 2 : 8),
                      ),
                    ],
                  ),
                  child: widget.child,
                ),
                // Glossy top highlight
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 14,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.vertical(top: radius.topLeft),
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

// ═══════════════════════════════════════════════════════════════════════════════
// ThemeHeaderPill
//   A gradient header pill (title label) — deepened accent color gradient
//   top-left → bottom-right, white text, white border, dual shadow.
//   Matches mathHeaderPillDecoration() style from math_theme.dart.
// ═══════════════════════════════════════════════════════════════════════════════

class ThemeHeaderPill extends StatelessWidget {
  const ThemeHeaderPill({
    super.key,
    required this.text,
    required this.accentColor,
    this.fontSize = 15,
    this.padding =
        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
  });

  final String text;
  final Color accentColor;
  final double fontSize;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final deep = themeDeepen(accentColor, by: 0.25);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accentColor, deep],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: deep.withValues(alpha: 0.70),
            blurRadius: 0,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: accentColor.withValues(alpha: 0.30),
            blurRadius: 10,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          shadows: const [
            Shadow(
              color: Color(0x55000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            )
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Pressable3DCard (legacy — kept for backward compat)
//   A tappable card that scales to 0.93 on press, with a raised 3D border and
//   flat bottom shadow using the provided accent color.
//   Prefer GlossyThemeOptionCard for new screens.
// ═══════════════════════════════════════════════════════════════════════════════

class Pressable3DCard extends StatefulWidget {
  const Pressable3DCard({
    super.key,
    required this.accentColor,
    required this.child,
    this.onTap,
    this.fillColor = Colors.white,
    this.borderRadius,
    this.borderWidth,
    this.padding = const EdgeInsets.all(12),
  });

  final Color accentColor;
  final Widget child;
  final VoidCallback? onTap;
  final Color fillColor;
  final BorderRadius? borderRadius;
  final double? borderWidth;
  final EdgeInsets padding;

  @override
  State<Pressable3DCard> createState() => _Pressable3DCardState();
}

class _Pressable3DCardState extends State<Pressable3DCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ??
        BorderRadius.circular(kThemeCardRadius);
    final bw = widget.borderWidth ?? kGameButtonBorderWidth;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.fillColor,
            borderRadius: radius,
            border: Border.all(color: widget.accentColor, width: bw),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor,
                blurRadius: 0,
                offset: _pressed ? const Offset(0, 1) : const Offset(0, 4),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ThemeInfoCard (legacy)
// ═══════════════════════════════════════════════════════════════════════════════

class ThemeInfoCard extends StatelessWidget {
  const ThemeInfoCard({
    super.key,
    required this.accentColor,
    required this.child,
    this.fillColor = const Color(0xFFFFFBEF),
    this.borderRadius,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  final Color accentColor;
  final Widget child;
  final Color fillColor;
  final BorderRadius? borderRadius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: borderRadius ?? BorderRadius.circular(kThemeCardRadius),
        border:
            Border.all(color: accentColor, width: kThemeCardBorderWidth),
        boxShadow: [
          BoxShadow(
            color: accentColor,
            blurRadius: 0,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// GameInstructionCard
// ═══════════════════════════════════════════════════════════════════════════════

class GameInstructionCard extends StatelessWidget {
  const GameInstructionCard({
    super.key,
    required this.text,
    required this.accentColor,
    this.guideWidget,
    this.onGuideTap,
  });

  final String text;
  final Color accentColor;
  final Widget? guideWidget;
  final VoidCallback? onGuideTap;

  @override
  Widget build(BuildContext context) {
    return GlossyThemeCard(
      accentColor: accentColor,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      fillAlpha: 0.55,
      child: Row(
        children: [
          GestureDetector(
            onTap: onGuideTap,
            child: guideWidget ??
                const Text('🧚', style: TextStyle(fontSize: 38)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade900,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
