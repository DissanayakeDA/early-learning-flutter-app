import 'package:flutter/material.dart';
import '../../models/theme_activity.dart';
import '../../models/theme_module.dart';
import '../screens/games/avurudu_completion_screen.dart';

class AutoNavigateOverlay extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;
  final Duration delay;

  const AutoNavigateOverlay({
    super.key,
    required this.activity,
    required this.module,
    this.delay = const Duration(seconds: 6),
  });

  @override
  State<AutoNavigateOverlay> createState() => _AutoNavigateOverlayState();
}

class _AutoNavigateOverlayState extends State<AutoNavigateOverlay> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Wait for the completion sound to finish before navigating
    Future.delayed(widget.delay, () {
      if (mounted && !_navigated) {
        _navigated = true;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AvuruduCompletionScreen(
              completedActivity: widget.activity,
              module: widget.module,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
