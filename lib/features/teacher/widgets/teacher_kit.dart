import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Shared playful look for the teacher screens, matching the numeracy age
// selection page: illustrated sky background, floating decorations, a round
// back button next to a green title banner, and chunky rounded cards.

const kBannerGradient = [Color(0xFF9CCC65), Color(0xFF7CB342)];
const kBackGradient = [Color(0xFF8BC34A), Color(0xFF689F38)];
const kBannerBorder = Color(0xFFFFE082);
const kGreenDark = Color(0xFF558B2F);

const kOrange = Color(0xFFFF9A3D);
const kOrangeAccent = Color(0xFFFFC861);
const kPurple = Color(0xFF7C6FE8);
const kBlueAccent = Color(0xFF67B0EC);

/// Full-screen playful scaffold: sky background + floating decorations +
/// a title banner header, with the page content fading/sliding up into view.
class PlayfulScaffold extends StatefulWidget {
  const PlayfulScaffold({
    super.key,
    required this.title,
    required this.titleEmoji,
    required this.children,
    this.showBack = true,
    this.onBack,
  });

  final String title;
  final String titleEmoji;
  final List<Widget> children;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  State<PlayfulScaffold> createState() => _PlayfulScaffoldState();
}

class _PlayfulScaffoldState extends State<PlayfulScaffold>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();
  late final AnimationController _floatCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF8FD0F0),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            isLandscape
                ? 'assets/images/math-func/agesel-bg-lands.svg'
                : 'assets/images/math-func/agesel-bg.svg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            placeholderBuilder: (_) =>
                const ColoredBox(color: Color(0xFF8FD0F0)),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.06),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.10),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          ...FloatingDecorations(controller: _floatCtrl).build(context),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                BannerHeader(
                  title: widget.title,
                  emoji: widget.titleEmoji,
                  showBack: widget.showBack,
                  onBack: widget.onBack ?? () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: _EntranceTransition(
                    controller: _entranceCtrl,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                      child: Column(children: widget.children),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntranceTransition extends StatelessWidget {
  const _EntranceTransition({required this.controller, required this.child});

  final AnimationController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: controller, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(
            CurvedAnimation(parent: controller, curve: Curves.easeOutBack)),
        child: child,
      ),
    );
  }
}

/// Round back button (optional) next to a green gradient title banner.
class BannerHeader extends StatelessWidget {
  const BannerHeader({
    super.key,
    required this.title,
    required this.emoji,
    this.showBack = true,
    this.onBack,
  });

  final String title;
  final String emoji;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          if (showBack) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: kBackGradient,
                    ),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: kGreenDark.withValues(alpha: 0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 26),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: kBannerGradient,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: kBannerBorder, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: kGreenDark.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '$emoji  $title  $emoji',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.3,
                      shadows: [
                        Shadow(
                            color: Color(0x55000000),
                            blurRadius: 4,
                            offset: Offset(0, 2)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// White rounded card with a colored border and soft shadow — the base
/// surface used for the profile, help, and content panels.
class PlayfulCard extends StatelessWidget {
  const PlayfulCard({
    super.key,
    required this.child,
    this.accent = kBannerBorder,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final Color accent;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Big tappable action card: gradient emoji circle on the left, title +
/// subtitle, and a "go" pill. Mirrors the age-selection card.
class GoActionCard extends StatelessWidget {
  const GoActionCard({
    super.key,
    required this.title,
    required this.emoji,
    required this.primary,
    required this.accent,
    required this.onTap,
    this.subtitle,
    this.goLabel = 'යමු',
    this.loading = false,
  });

  final String title;
  final String? subtitle;
  final String emoji;
  final Color primary;
  final Color accent;
  final VoidCallback onTap;
  final String goLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: loading ? null : onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: accent, width: 3),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.32),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              _EmojiCircle(emoji: emoji, primary: primary, accent: accent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: primary,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6D6D6D),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accent, primary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(11),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiCircle extends StatelessWidget {
  const _EmojiCircle({
    required this.emoji,
    required this.primary,
    required this.accent,
    this.size = 64,
  });

  final String emoji;
  final Color primary;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent, primary],
        ),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: size * 0.46)),
      ),
    );
  }
}

/// Public emoji avatar circle (reused for the teacher profile header).
class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    this.primary = kOrange,
    this.accent = kOrangeAccent,
    this.size = 84,
  });

  final String emoji;
  final Color primary;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) =>
      _EmojiCircle(emoji: emoji, primary: primary, accent: accent, size: size);
}

/// Bouncing teddy mascot with a speech bubble — the friendly footer.
class MascotWelcome extends StatefulWidget {
  const MascotWelcome({super.key, required this.message});

  final String message;

  @override
  State<MascotWelcome> createState() => _MascotWelcomeState();
}

class _MascotWelcomeState extends State<MascotWelcome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedBuilder(
          animation: _floatCtrl,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, math.sin(_floatCtrl.value * math.pi * 2) * 5),
            child: child,
          ),
          child: SizedBox(
            width: 78,
            height: 86,
            child: Image.asset(
              'assets/images/math-func/big-teddy.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Center(child: Text('🧸', style: TextStyle(fontSize: 50))),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: kBannerBorder, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              widget.message,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                height: 1.35,
                color: Color(0xFF4E342E),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Gentle floating emoji decorations scattered over the background.
class FloatingDecorations {
  FloatingDecorations({required this.controller});

  final AnimationController controller;

  static const _items = [
    (0.10, 0.08, '✨', 20.0),
    (0.16, 0.86, '⭐', 18.0),
    (0.30, 0.06, '🌟', 20.0),
    (0.42, 0.90, '💫', 16.0),
    (0.60, 0.07, '🎀', 18.0),
  ];

  List<Widget> build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return [
      for (int i = 0; i < _items.length; i++)
        Positioned(
          top: size.height * _items[i].$1,
          left: size.width * _items[i].$2,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final offset =
                  math.sin(controller.value * math.pi * 2 + i * 0.8) * 10;
              final rotation =
                  math.sin(controller.value * math.pi * 2 + i * 1.2) * 0.15;
              return Transform.translate(
                offset: Offset(0, offset),
                child: Transform.rotate(angle: rotation, child: child),
              );
            },
            child: Text(
              _items[i].$3,
              style: TextStyle(
                fontSize: _items[i].$4,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
    ];
  }
}

/// A full-width chunky button whose label scales down instead of overflowing
/// (the old KidButton clipped the long bilingual labels off-screen).
class WideButton extends StatefulWidget {
  const WideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.colors = const [kOrangeAccent, kOrange],
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final List<Color> colors;
  final bool outlined;

  @override
  State<WideButton> createState() => _WideButtonState();
}

class _WideButtonState extends State<WideButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _set(bool v) {
    if (_enabled) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final fg = widget.outlined ? widget.colors.last : Colors.white;
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: _enabled ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _enabled ? 1 : 0.6,
          duration: const Duration(milliseconds: 150),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: widget.outlined ? Colors.white : null,
              gradient: widget.outlined
                  ? null
                  : LinearGradient(colors: widget.colors),
              borderRadius: BorderRadius.circular(22),
              border: widget.outlined
                  ? Border.all(color: widget.colors.last, width: 2.5)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: widget.colors.last.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: widget.loading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation(fg),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: fg, size: 22),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.label,
                            style: TextStyle(
                              color: fg,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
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
