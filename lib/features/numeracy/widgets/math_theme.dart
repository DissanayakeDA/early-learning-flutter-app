import 'dart:ui';

import 'package:flutter/material.dart';

import 'game_background.dart';
import '../../../core/assets/app_assets.dart';

/// Shared "3D colorful" design tokens for the numeracy (math) activities.
///
/// Cream cards with thick pink borders, a green circular back button, a
/// red title banner and gold star badges — matching the family-album style
/// reference used across the age 3-4 and age 4-5 tracks.

const Color kMathCream = Color(0xFFFFF8EC);
const Color kMathPinkBorder = Color(0xFFFFB6CE);
const Color kMathPinkSoft = Color(0xFFFFE1EC);
const Color kMathGreenTop = Color(0xFF8BC34A);
const Color kMathGreenBottom = Color(0xFF689F38);
const Color kMathRed = Color(0xFFE53935);
const Color kMathGold = Color(0xFFFFD54F);
const Color kMathBrownText = Color(0xFF5C3A21);

/// Pastel accent colors for variety beyond pink — used for card/option
/// borders so different screens don't all look pink.
const Color kMathPastelBlue = Color(0xFFBEE3F8);
const Color kMathPastelMint = Color(0xFFC8F0DD);
const Color kMathPastelPeach = Color(0xFFFFE0C2);
const Color kMathPastelLavender = Color(0xFFE3D7FF);
const Color kMathPastelYellow = Color(0xFFFFF3B0);

const List<Color> kMathPastelBorders = [
  kMathPastelBlue,
  kMathPastelMint,
  kMathPastelPeach,
  kMathPastelLavender,
  kMathPastelYellow,
  kMathPinkBorder,
];

const double kMathCardRadius = 28.0;
const double kMathPillRadius = 24.0;
const double kMathOptionRadius = 20.0;

/// Solid-color pill banner used for screen/section titles. Filled with
/// [accent] (the activity's theme color) so the white title text reads
/// clearly on top of it.
BoxDecoration mathHeaderPillDecoration(Color accent,
    {double radius = kMathPillRadius}) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [_deepen(accent, by: 0.08), _deepen(accent, by: 0.30)],
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white, width: 4),
    boxShadow: [
      BoxShadow(
        color: accent.withValues(alpha: 0.55),
        blurRadius: 0,
        offset: const Offset(0, 4),
      ),
      const BoxShadow(
        color: Color(0x33000000),
        blurRadius: 10,
        offset: Offset(0, 7),
      ),
    ],
  );
}

/// Cream pill banner used for screen/section titles.
BoxDecoration mathPillDecoration(
    {double radius = kMathPillRadius, Color borderColor = kMathPinkBorder}) {
  return BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white, kMathCream],
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 4),
    boxShadow: [
      BoxShadow(
        color: borderColor.withValues(alpha: 0.55),
        blurRadius: 0,
        offset: const Offset(0, 4),
      ),
      const BoxShadow(
        color: Color(0x33000000),
        blurRadius: 10,
        offset: Offset(0, 7),
      ),
    ],
  );
}

/// Big rounded "glass" content card (main illustration / activity area).
/// Frosted, semi-transparent fill with a colored border so the playful
/// background art shows through.
BoxDecoration mathCardDecoration(
    {double radius = kMathCardRadius, Color borderColor = kMathPinkBorder}) {
  return BoxDecoration(
    color: Colors.white.withValues(alpha: 0.32),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 5),
    boxShadow: [
      BoxShadow(
        color: borderColor.withValues(alpha: 0.5),
        blurRadius: 0,
        offset: const Offset(0, 5),
      ),
      const BoxShadow(
        color: Color(0x2E000000),
        blurRadius: 14,
        offset: Offset(0, 9),
      ),
    ],
  );
}

/// Full-bleed scene background: the activity's illustrated background image
/// (e.g. `bg1.svg`, `picnic-background.svg`) with a soft color tint matching
/// the activity's theme, with [child] drawn on top.
Widget mathSceneBackground({
  required String asset,
  required Color tint,
  required Widget child,
}) {
  return Stack(
    fit: StackFit.expand,
    children: [
      Image(image: AppAssets.image(
        'assets/images/icons/home_page/background.jpeg'),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
      Container(color: tint.withValues(alpha: 0.16)),
      child,
    ],
  );
}

/// Wraps [child] in a frosted "glass" card: blurred, semi-transparent fill
/// with a colored border. Use for content cards (illustrations, flowers,
/// matching pairs) and answer-option groups.
Widget mathGlassCard({
  required Widget child,
  Color borderColor = kMathPinkBorder,
  double radius = kMathCardRadius,
  EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  VoidCallback? onReplayVoice,
}) {
  final card = ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Container(
        padding: padding,
        decoration:
            mathCardDecoration(radius: radius, borderColor: borderColor),
        child: child,
      ),
    ),
  );

  if (onReplayVoice == null) return card;

  return Stack(
    clipBehavior: Clip.none,
    children: [
      card,
      Positioned(
        top: -6,
        left: -6,
        child: _ReplayButton(onPressed: onReplayVoice),
      ),
    ],
  );
}

class _ReplayButton extends StatefulWidget {
  const _ReplayButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  State<_ReplayButton> createState() => _ReplayButtonState();
}

class _ReplayButtonState extends State<_ReplayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.85,
      upperBound: 1.0,
    )..value = 1.0;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: const Color(0xFFFF7043), width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x30000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.volume_up_rounded,
            color: Color(0xFFFF7043),
            size: 20,
          ),
        ),
      ),
    );
  }
}

/// Rounded-square option/answer card with a frosted glass fill, a colored
/// accent border, and a "3D" raised look (top glass highlight + a solid
/// accent-colored slab shadow beneath, like a pressable button).
BoxDecoration mathOptionCardDecoration(Color accent, {bool selected = false}) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withValues(alpha: selected ? 0.7 : 0.5),
        Colors.white.withValues(alpha: selected ? 0.4 : 0.2),
      ],
    ),
    borderRadius: BorderRadius.circular(kMathOptionRadius),
    border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
    boxShadow: [
      // Solid accent-colored "slab" beneath, for a raised 3D button look.
      BoxShadow(
        color: _deepen(accent, by: 0.08),
        blurRadius: 0,
        offset: Offset(0, selected ? 2 : 6),
      ),
      BoxShadow(
        color: accent.withValues(alpha: 0.45),
        blurRadius: 12,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

/// Wraps [child] in a frosted "glass" option/answer card (see
/// [mathOptionCardDecoration]) with a backdrop blur, an outer accent-colored
/// border, and a glossy top highlight for a 3D raised look.
Widget mathGlassOption({
  required Widget child,
  required Color accent,
  bool selected = false,
  EdgeInsetsGeometry padding = const EdgeInsets.all(8),
}) {
  return AnimatedContainer(
    duration: const Duration(milliseconds: 120),
    transform: Matrix4.translationValues(0, selected ? 4 : 0, 0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(kMathOptionRadius + 3),
      border: Border.all(color: accent, width: 3.5),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(kMathOptionRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Stack(
          children: [
            Container(
              padding: padding,
              decoration: mathOptionCardDecoration(accent, selected: selected),
              child: child,
            ),
            // Glossy top highlight for a 3D glass effect.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 14,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(kMathOptionRadius)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.55),
                      Colors.white.withValues(alpha: 0.0)
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Returns a darker, more saturated shade of [color], used to build
/// solid-fill header pills so white title text stays readable even when
/// [color] is a light pastel.
Color _deepen(Color color, {double by = 0.2}) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness - by).clamp(0.35, 1.0))
      .withSaturation((hsl.saturation + 0.15).clamp(0.0, 1.0))
      .toColor();
}

/// Green circular button decoration (back button / sound button).
BoxDecoration mathGreenCircleDecoration() {
  return BoxDecoration(
    shape: BoxShape.circle,
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [kMathGreenTop, kMathGreenBottom],
    ),
    border: Border.all(color: Colors.white, width: 3),
    boxShadow: [
      BoxShadow(
        color: kMathGreenBottom.withValues(alpha: 0.45),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
