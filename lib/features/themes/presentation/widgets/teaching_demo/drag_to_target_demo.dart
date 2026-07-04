import 'package:flutter/material.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../models/theme_activity.dart';
import 'demo_choreography.dart';

/// Auto-plays one round of a drag-to-target game: the correct item slides
/// from its starting slot into the target, narrated by the activity's
/// voicePrompt, then hands off to the real game.
class DragToTargetDemo extends DemoChoreography {
  const DragToTargetDemo();

  @override
  Widget build(BuildContext context, ThemeActivity activity, VoidCallback onDone) {
    return _DragToTargetDemoView(activity: activity, onDone: onDone);
  }
}

class _DragToTargetDemoView extends StatefulWidget {
  final ThemeActivity activity;
  final VoidCallback onDone;

  const _DragToTargetDemoView({required this.activity, required this.onDone});

  @override
  State<_DragToTargetDemoView> createState() => _DragToTargetDemoViewState();
}

class _DragToTargetDemoViewState extends State<_DragToTargetDemoView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  late final Map<String, dynamic> _demoItem;
  late final Map<String, dynamic> _target;

  @override
  void initState() {
    super.initState();

    final items = List<Map<String, dynamic>>.from(
        widget.activity.gameData['items'] ?? const []);
    _demoItem = items.firstWhere(
      (i) => i['isCorrect'] == true,
      orElse: () => items.isNotEmpty ? items.first : <String, dynamic>{'name': ''},
    );
    _target = Map<String, dynamic>.from(widget.activity.gameData['target'] ?? const {});

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _progress = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    ThemeSounds.play(
      'audio/themes/${widget.activity.id}_prompt.mp3',
      text: widget.activity.voicePrompt,
    );

    // Give the child a beat to see the starting scene before the item moves.
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _controller.forward();
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) widget.onDone();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    ThemeSounds.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final itemSize = (width * 0.22).clamp(60.0, 110.0);
            final targetSize = (height * 0.32).clamp(130.0, 230.0);

            final startOffset = Offset(width * 0.5 - itemSize / 2, height * 0.18);
            final endOffset = Offset(width * 0.5 - itemSize / 2, height * 0.55);

            return Stack(
              children: [
                Positioned(
                  top: 24,
                  left: 16,
                  right: 16,
                  child: Text(
                    widget.activity.voicePrompt,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (width > 600) ? 22 : 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[900],
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.5 - targetSize / 2,
                  top: height * 0.5 - targetSize / 2,
                  child: Container(
                    width: targetSize,
                    height: targetSize,
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.orange, width: 4),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _target['name'] ?? '',
                      style: TextStyle(
                        fontSize: (targetSize * 0.12).clamp(16.0, 24.0),
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[900],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _progress,
                  builder: (context, child) {
                    final pos = Offset.lerp(startOffset, endOffset, _progress.value)!;
                    return Positioned(
                      left: pos.dx,
                      top: pos.dy,
                      child: child!,
                    );
                  },
                  child: Container(
                    width: itemSize,
                    height: itemSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 8),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _demoItem['name'] ?? '',
                      style: TextStyle(
                        fontSize: (itemSize * 0.18).clamp(12.0, 20.0),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
