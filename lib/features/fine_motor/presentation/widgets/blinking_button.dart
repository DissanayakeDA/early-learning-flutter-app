import 'package:flutter/material.dart';

/// Previously added a soft blink/pulse to tappable buttons. The pulsing made
/// the whole screen appear to flash with a white wash, so it is now a no-op
/// pass-through that renders its [child] unchanged. The widget (and its
/// [enabled] flag) is kept so existing call sites compile without edits.
class BlinkingButton extends StatelessWidget {
  const BlinkingButton({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) => child;
}
