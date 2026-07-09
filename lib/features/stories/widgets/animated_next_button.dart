import 'package:flutter/material.dart';

import 'big_action_button.dart';

/// A "Next" / "Finish" button for preschool story pages.
///
/// Stays invisible until [visible] flips to true (i.e. once the current
/// page's narration or content has finished), then does a soft heartbeat
/// pulse — scale 1.0 → 1.08 → 1.0, looping every [heartbeatDuration]
/// (800–1200ms) — to draw the child's attention without being jarring.
/// Tapping settles the pulse back to rest before calling [onPressed], so the
/// tap feels intentional rather than interrupted mid-bounce.
class AnimatedNextButton extends StatefulWidget {
  const AnimatedNextButton({
    required this.visible,
    required this.onPressed,
    this.isLastPage = false,
    this.color = const Color(0xFF43A047),
    this.nextLabel = 'Next',
    this.finishLabel = 'Finish',
    this.icon = Icons.arrow_forward_rounded,
    this.heartbeatDuration = const Duration(milliseconds: 1000),
    super.key,
  }) : assert(
          heartbeatDuration >= const Duration(milliseconds: 800) &&
              heartbeatDuration <= const Duration(milliseconds: 1200),
          'heartbeatDuration should stay within 800-1200ms for a gentle pulse',
        );

  /// Whether the page is finished — the button only renders (and pulses)
  /// once this is true. Toggle it back to false when moving to a fresh page
  /// so the button hides again until that page also finishes.
  final bool visible;

  /// Called once the tap's settle animation completes.
  final VoidCallback onPressed;

  /// Shows [finishLabel] instead of [nextLabel] on the last story page.
  final bool isLastPage;

  final Color color;
  final String nextLabel;
  final String finishLabel;
  final IconData? icon;

  /// One full 1.0 → 1.08 → 1.0 heartbeat loop (must be 800-1200ms).
  final Duration heartbeatDuration;

  @override
  State<AnimatedNextButton> createState() => _AnimatedNextButtonState();
}

class _AnimatedNextButtonState extends State<AnimatedNextButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scale;
  bool _tapped = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: widget.heartbeatDuration,
    );
    _scale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (widget.visible) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant AnimatedNextButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    if (widget.visible) {
      _tapped = false;
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_tapped || !widget.visible) return;
    _tapped = true;
    _pulseController.stop();
    // Ease back to rest scale instead of freezing mid-bounce, so the tap
    // reads as a deliberate press rather than an interrupted animation.
    await _pulseController.animateTo(
      0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.visible,
      child: AnimatedOpacity(
        opacity: widget.visible ? 1 : 0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        child: AnimatedScale(
          scale: widget.visible ? 1 : 0.85,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          child: ScaleTransition(
            scale: _scale,
            child: BigActionButton(
              label: widget.isLastPage ? widget.finishLabel : widget.nextLabel,
              icon: widget.icon,
              color: widget.color,
              expand: false,
              onTap: _handleTap,
            ),
          ),
        ),
      ),
    );
  }
}
