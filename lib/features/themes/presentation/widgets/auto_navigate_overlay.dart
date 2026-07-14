import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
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
  VoidCallback? _audioListener;

  @override
  void initState() {
    super.initState();
    _startNavigationTimer();
  }

  void _startNavigationTimer() {
    // If completion audio is currently playing, listen for it to finish
    if (ThemeSounds.isAudioPlaying.value) {
      _audioListener = () {
        if (!ThemeSounds.isAudioPlaying.value && mounted && !_navigated) {
          // Unregister listener immediately so it doesn't fire again
          if (_audioListener != null) {
            ThemeSounds.isAudioPlaying.removeListener(_audioListener!);
            _audioListener = null;
          }
          // Wait exactly 2 seconds after the voice finishes before navigating
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted && !_navigated) {
              _doNavigation();
            }
          });
        }
      };
      ThemeSounds.isAudioPlaying.addListener(_audioListener!);

      // Safety fallback: auto-navigate after 14 seconds anyway if listener is not triggered
      Future.delayed(const Duration(seconds: 14), () {
        if (mounted && !_navigated) {
          _doNavigation();
        }
      });
    } else {
      // If no audio is active, wait for the specified delay
      Future.delayed(widget.delay, () {
        if (mounted && !_navigated) {
          _doNavigation();
        }
      });
    }
  }

  void _doNavigation() {
    if (_navigated) return;
    _navigated = true;
    if (_audioListener != null) {
      ThemeSounds.isAudioPlaying.removeListener(_audioListener!);
    }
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

  @override
  void dispose() {
    if (_audioListener != null) {
      ThemeSounds.isAudioPlaying.removeListener(_audioListener!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
