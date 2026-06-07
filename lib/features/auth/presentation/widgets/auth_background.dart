import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Full-screen decorative background used across the auth screens.
///
/// Renders the supplied login illustration (`login-bg.svg`) covering the whole
/// viewport, with a soft gradient scrim on top so form text stays readable no
/// matter how the artwork is cropped in landscape.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  final Widget child;

  static const _asset = 'assets/images/login-signup/login-bg.svg';

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fallback colour shows instantly while the (large) SVG decodes.
        const ColoredBox(color: Color(0xFFFFF3D6)),
        SvgPicture.asset(
          _asset,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          placeholderBuilder: (_) => const ColoredBox(color: Color(0xFFFFF3D6)),
        ),
        // Readability scrim — gentle at the top, stronger behind the card.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.22),
              ],
            ),
          ),
          child: const SizedBox.expand(),
        ),
        SafeArea(child: child),
      ],
    );
  }
}
