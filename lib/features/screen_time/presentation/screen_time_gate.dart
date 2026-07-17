import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/screen_time_controller.dart';
import 'lock_overlay.dart';

/// Wraps the whole app (via [MaterialApp.builder]) and paints the screen-time
/// [LockOverlay] on top of the live navigator when the active child's daily
/// limit is reached.
///
/// Because the overlay is a sibling layer *above* the navigator — not a pushed
/// route — the screen/activity underneath stays mounted and untouched, so the
/// child resumes exactly where they were once a parent unlocks.
class ScreenTimeGate extends ConsumerStatefulWidget {
  const ScreenTimeGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ScreenTimeGate> createState() => _ScreenTimeGateState();
}

class _ScreenTimeGateState extends ConsumerState<ScreenTimeGate>
    with WidgetsBindingObserver {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Reading the provider here creates the controller, whose constructor
    // resolves the active child — so the lock decision is correct on the very
    // first frame. We must NOT call syncActiveChild() synchronously here:
    // initState runs while the widget tree is building, so mutating the
    // provider would notify listeners mid-build and Riverpod throws "Tried to
    // modify a provider while the widget tree was building". Defer the re-sync
    // to after the first frame.
    ref.read(screenTimeControllerProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(screenTimeControllerProvider.notifier).syncActiveChild();
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(screenTimeControllerProvider.notifier).tick();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(screenTimeControllerProvider.notifier);
    switch (state) {
      case AppLifecycleState.resumed:
        // A different child may have become active, or the day may have rolled
        // over while we were away — re-resolve and re-check the lock.
        controller.syncActiveChild();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        controller.flush();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only rebuild when the lock flips, not on every counted second.
    // `hasPin` is a hard safety net: without a PIN the overlay would be a dead
    // end, so a lock may never be shown unless one exists to unlock it.
    final locked = ref.watch(
        screenTimeControllerProvider.select((s) => s.locked && s.hasPin));
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: [
        widget.child,
        if (locked) const LockOverlay(),
      ],
    );
  }
}
