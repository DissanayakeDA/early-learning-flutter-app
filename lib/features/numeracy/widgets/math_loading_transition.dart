import 'package:flutter/material.dart';

import 'math_loading_screen.dart';

/// Wraps [child] so a [MathLoadingScreen] overlay is shown on top of it for
/// a brief moment, then fades away.
///
/// Used when navigating into a level map: [child] is already building and
/// painting underneath the overlay from frame one, so by the time the
/// overlay fades out the destination's background is already on screen —
/// no intermediate blank/blue flash.
class MathLoadingTransition extends StatefulWidget {
  const MathLoadingTransition({
    super.key,
    required this.child,
    this.message = 'සූදානම් වෙමින්... 🎈',
    this.minDuration = const Duration(milliseconds: 700),
  });

  final Widget child;
  final String message;
  final Duration minDuration;

  @override
  State<MathLoadingTransition> createState() => _MathLoadingTransitionState();
}

class _MathLoadingTransitionState extends State<MathLoadingTransition> {
  bool _showLoading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.minDuration, () {
      if (mounted) setState(() => _showLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Destination is already built/painting underneath, so once the
        // loading overlay fades out there's nothing left to flash.
        widget.child,
        AnimatedOpacity(
          duration: const Duration(milliseconds: 350),
          opacity: _showLoading ? 1.0 : 0.0,
          curve: Curves.easeOut,
          child: IgnorePointer(
            ignoring: !_showLoading,
            child: MathLoadingScreen(message: widget.message),
          ),
        ),
      ],
    );
  }
}
