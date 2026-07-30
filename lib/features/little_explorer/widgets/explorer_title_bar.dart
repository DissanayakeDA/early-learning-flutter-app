import 'package:flutter/material.dart';

class ExplorerBackButton extends StatefulWidget {
  const ExplorerBackButton({required this.color, this.onTap, super.key});

  final Color color;
  final VoidCallback? onTap;

  @override
  State<ExplorerBackButton> createState() => _ExplorerBackButtonState();
}

class _ExplorerBackButtonState extends State<ExplorerBackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap ?? () => Navigator.of(context).maybePop(),
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            width: 44,
            height: 44,
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _lighten(widget.color, 0.1),
                  widget.color,
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.45),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

/// Twin of [ExplorerBackButton] for the opposite corner: leaves a multi-screen
/// activity in one tap instead of pressing back through every step.
class ExplorerCloseButton extends StatefulWidget {
  const ExplorerCloseButton(
      {required this.color, required this.onTap, super.key});

  final Color color;
  final VoidCallback onTap;

  @override
  State<ExplorerCloseButton> createState() => _ExplorerCloseButtonState();
}

class _ExplorerCloseButtonState extends State<ExplorerCloseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            width: 44,
            height: 44,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _lighten(widget.color, 0.1),
                  widget.color,
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.45),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class ExplorerTitlePill extends StatefulWidget {
  const ExplorerTitlePill({
    required this.text,
    required this.color,
    this.decoration = '🌿',
    super.key,
  });

  final String text;
  final Color color;
  final String decoration;

  @override
  State<ExplorerTitlePill> createState() => _ExplorerTitlePillState();
}

class _ExplorerTitlePillState extends State<ExplorerTitlePill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine;

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shine,
      builder: (context, child) {
        final t = _shine.value;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _lighten(widget.color, 0.08),
                widget.color,
                _darken(widget.color, 0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.7),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.40),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(-1.0 + 3.0 * t, 0),
                end: Alignment(-0.5 + 3.0 * t, 0),
                colors: [
                  Colors.white.withValues(alpha: 0.0),
                  Colors.white.withValues(alpha: 0.25),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcATop,
            child: child!,
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.decoration, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              widget.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(widget.decoration, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}

Color _lighten(Color color, [double amount = 0.1]) {
  final hsv = HSVColor.fromColor(color);
  return hsv
      .withValue((hsv.value + amount).clamp(0.0, 1.0))
      .withSaturation((hsv.saturation - amount * 0.5).clamp(0.0, 1.0))
      .toColor();
}

Color _darken(Color color, [double amount = 0.1]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
