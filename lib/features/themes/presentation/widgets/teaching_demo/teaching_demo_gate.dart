import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'demo_choreography.dart';

/// Gates entry into a theme mini-game behind an auto-play "how to play"
/// demo. If [activity] has no matching [DemoChoreography], this skips
/// straight to the real game — a no-op fallback for unmigrated activities.
class TeachingDemoGate extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;
  final Widget Function() gameBuilder;

  const TeachingDemoGate({
    super.key,
    required this.activity,
    required this.module,
    required this.gameBuilder,
  });

  @override
  State<TeachingDemoGate> createState() => _TeachingDemoGateState();
}

class _TeachingDemoGateState extends State<TeachingDemoGate> {
  late final DemoChoreography? _choreography = DemoChoreography.resolve(widget.activity);
  bool _demoPlaying = true;

  void _finishDemo() {
    if (!mounted) return;
    setState(() => _demoPlaying = false);
  }

  @override
  Widget build(BuildContext context) {
    final choreography = _choreography;
    if (choreography == null || !_demoPlaying) {
      return widget.gameBuilder();
    }
    return choreography.build(context, widget.activity, _finishDemo);
  }
}
