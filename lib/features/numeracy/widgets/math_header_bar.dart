import 'package:flutter/material.dart';

import 'math_dub.dart';
import 'math_theme.dart';

/// Shared header for numeracy screens, refactored to match the
/// Little Explorer (පුංචි ගවේෂකයා) header style as requested.
class MathHeaderBar extends StatelessWidget {
  const MathHeaderBar({
    required this.title,
    this.accentColor = const Color(0xFF7B68AE),
    this.progressLabel,
    this.points,
    this.onBack,
    this.isDisabled = false,
    this.blinkBack = false,
    super.key,
  });

  final String title;
  final Color accentColor;
  final String? progressLabel;
  final int? points;
  final VoidCallback? onBack;
  final bool isDisabled;
  final bool blinkBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back Button
          Center(
            child: _BlinkingWidget(
              enabled: blinkBack,
              child: Container(
                width: 42,
                height: 42,
                margin: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  color: isDisabled ? Colors.grey : accentColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isDisabled ? Colors.grey : accentColor).withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Opacity(
                    opacity: isDisabled ? 0.5 : 1.0,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      splashRadius: 22,
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 20),
                      onPressed: isDisabled ? null : (onBack ?? () { MathDub.stop(); Navigator.of(context).maybePop(); }),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Title Banner
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    color: accentColor,
                    // A capsule radius (999) looks broken once the title
                    // wraps to a second line (e.g. longer Tamil text) — a
                    // softer rounded-rect radius reads fine for both 1 and
                    // 2 lines.
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('🍃', style: TextStyle(fontSize: 15)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.visible,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('🍃', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
                if (progressLabel != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      progressLabel!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Stars/Coins Badge
          if (points != null) ...[
            const SizedBox(width: 12),
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      color: Color(0xFFFFB300), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '$points',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE65100),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(width: 42 + 12), // Placeholder to keep center alignment
          ],
        ],
      ),
    );
  }
}

class _BlinkingWidget extends StatefulWidget {
  const _BlinkingWidget({required this.child, required this.enabled});
  final Widget child;
  final bool enabled;

  @override
  State<_BlinkingWidget> createState() => _BlinkingWidgetState();
}

class _BlinkingWidgetState extends State<_BlinkingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    if (widget.enabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _BlinkingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) {
      _controller.repeat(reverse: true);
    } else if (!widget.enabled && oldWidget.enabled) {
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.3 + 0.7 * _controller.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
