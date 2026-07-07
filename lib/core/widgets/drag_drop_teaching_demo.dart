import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owns when a [DragDropTeachingDemo] should play for one activity:
/// automatically the first time the kid ever opens it (persisted across app
/// runs via [SharedPreferences]), and again any time the kid drops wrong
/// [retryThreshold] times in a row without a correct drop in between.
class DragDropTeachingController {
  DragDropTeachingController({
    required this.activityId,
    this.retryThreshold = 3,
  });

  final String activityId;
  final int retryThreshold;

  /// Whether the demo should currently be playing. Widgets watch this via
  /// [ValueListenableBuilder].
  final ValueNotifier<bool> shouldShow = ValueNotifier<bool>(false);

  int _consecutiveFails = 0;

  String get _prefsKey => 'dragdrop_demo_seen_$activityId';

  /// Call once in `initState`. Triggers the demo if this activity's
  /// first-time flag hasn't been persisted yet.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(_prefsKey) ?? false;
    if (!seen) shouldShow.value = true;
  }

  /// Call at every correct/wrong drop site. Wrong drops accumulate; hitting
  /// [retryThreshold] in a row re-triggers the demo and resets the count.
  /// A correct drop resets the count without showing anything.
  void recordAttempt({required bool correct}) {
    if (correct) {
      _consecutiveFails = 0;
      return;
    }
    _consecutiveFails++;
    if (_consecutiveFails >= retryThreshold) {
      _consecutiveFails = 0;
      shouldShow.value = true;
    }
  }

  /// Called by [DragDropTeachingDemo] once it finishes playing.
  Future<void> markPlayed() async {
    shouldShow.value = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, true);
  }

  void dispose() => shouldShow.dispose();
}

Rect? _rectOf(GlobalKey key) {
  final renderObject = key.currentContext?.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.attached) return null;
  final topLeft = renderObject.localToGlobal(Offset.zero);
  return Rect.fromLTWH(
      topLeft.dx, topLeft.dy, renderObject.size.width, renderObject.size.height);
}

/// The one drag-and-drop teaching demo used across every drag-drop activity
/// in the app: a hand "carrying" a ghost of the real item slides along a
/// dotted diagonal path from [fromKey]'s widget to [toKey]'s widget, drops
/// with a little bounce, then repeats once more before fading away for
/// good — teaching the drag gesture with the *real* item and the *real*
/// target rather than a generic illustration.
///
/// Visibility is entirely owned by [controller]: it shows itself
/// automatically the first time a kid opens an activity, and again whenever
/// [DragDropTeachingController.recordAttempt] sees enough consecutive wrong
/// drops. Callers don't manage a `visible` flag themselves.
class DragDropTeachingDemo extends StatefulWidget {
  const DragDropTeachingDemo({
    super.key,
    required this.controller,
    required this.fromKey,
    required this.toKey,
    this.itemBuilder,
    this.handSize = 44.0,
    this.startDelay = const Duration(seconds: 1),
    this.loops = 2,
  });

  final DragDropTeachingController controller;
  final GlobalKey fromKey;
  final GlobalKey toKey;

  /// Builds a small ghost of the actual item being dragged, shown riding
  /// the path alongside the hand. When null, only the hand is shown.
  final WidgetBuilder? itemBuilder;

  final double handSize;

  /// Wait this long after the demo is triggered before it starts moving —
  /// gives the screen a moment to settle first.
  final Duration startDelay;

  /// How many times the demo plays before hiding, so it reads clearly.
  final int loops;

  @override
  State<DragDropTeachingDemo> createState() => _DragDropTeachingDemoState();
}

class _DragDropTeachingDemoState extends State<DragDropTeachingDemo>
    with SingleTickerProviderStateMixin {
  OverlayEntry? _entry;
  late final AnimationController _ctrl;
  bool _disposed = false;
  int _showToken = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    widget.controller.shouldShow.addListener(_onShouldShowChanged);
    if (widget.controller.shouldShow.value) _scheduleShow();
  }

  void _onShouldShowChanged() {
    if (widget.controller.shouldShow.value) {
      if (_entry == null) _scheduleShow();
    } else {
      _hide();
    }
  }

  void _scheduleShow() {
    final token = ++_showToken;
    Future.delayed(widget.startDelay, () {
      if (token != _showToken) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(token));
    });
  }

  Future<void> _show(int token) async {
    if (token != _showToken) return;
    if (_disposed || !mounted || _entry != null) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    if (_rectOf(widget.fromKey) == null || _rectOf(widget.toKey) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(token));
      return;
    }

    _entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            final from = _rectOf(widget.fromKey);
            final to = _rectOf(widget.toKey);
            if (from == null || to == null) return const SizedBox.shrink();
            return _DragDemoPath(
              from: from.center,
              to: to.center,
              progress: _ctrl.value,
              handSize: widget.handSize,
              itemBuilder: widget.itemBuilder,
            );
          },
        ),
      ),
    );
    overlay.insert(_entry!);

    for (var i = 0; i < widget.loops; i++) {
      if (token != _showToken || _disposed || !mounted) return;
      await _ctrl.forward(from: 0);
      if (token != _showToken || _disposed || !mounted) return;
      await Future.delayed(const Duration(milliseconds: 350));
      if (i < widget.loops - 1) _ctrl.value = 0;
    }
    if (token != _showToken || _disposed || !mounted) return;
    _hide();
    widget.controller.markPlayed();
  }

  void _hide() {
    _entry?.remove();
    _entry = null;
    if (mounted) _ctrl.value = 0;
  }

  @override
  void deactivate() {
    _hide();
    super.deactivate();
  }

  @override
  void dispose() {
    _disposed = true;
    _showToken++;
    widget.controller.shouldShow.removeListener(_onShouldShowChanged);
    _hide();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _DragDemoPath extends StatelessWidget {
  const _DragDemoPath({
    required this.from,
    required this.to,
    required this.progress,
    required this.handSize,
    required this.itemBuilder,
  });

  final Offset from;
  final Offset to;
  final double progress;
  final double handSize;
  final WidgetBuilder? itemBuilder;

  @override
  Widget build(BuildContext context) {
    // Ease the last stretch so the "drop" reads as a deliberate release
    // rather than the hand just stopping mid-slide.
    final eased = Curves.easeInOutCubic.transform(progress);
    final pos = Offset.lerp(from, to, eased)!;
    final dropT = Curves.easeOut.transform((progress - 0.85).clamp(0.0, 0.15) / 0.15);
    final scale = 1.0 - (dropT * 0.35);
    final opacity = 1.0 - dropT;

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DottedPathPainter(from: from, to: to, progress: eased),
          ),
        ),
        if (itemBuilder != null)
          Positioned(
            left: pos.dx - handSize / 2 + 4,
            top: pos.dy - handSize / 2 - handSize * 0.55,
            width: handSize,
            height: handSize,
            child: Opacity(
              opacity: opacity,
              child: Transform.scale(scale: scale, child: itemBuilder!(context)),
            ),
          ),
        Positioned(
          left: pos.dx - handSize / 2,
          top: pos.dy - handSize / 2,
          width: handSize,
          height: handSize,
          child: Opacity(
            opacity: opacity,
            child: Text('🖐️', style: TextStyle(fontSize: handSize * 0.8)),
          ),
        ),
      ],
    );
  }
}

class _DottedPathPainter extends CustomPainter {
  _DottedPathPainter({required this.from, required this.to, required this.progress});

  final Offset from;
  final Offset to;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final travelled = Offset.lerp(from, to, progress)!;
    final total = (to - from).distance;
    if (total < 1) return;

    const dotSpacing = 14.0;
    final dotCount = (total / dotSpacing).floor();
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    final dotShadow = Paint()..color = Colors.black.withValues(alpha: 0.20);
    final direction = (to - from) / total;

    for (var i = 0; i <= dotCount; i++) {
      final dot = from + direction * (dotSpacing * i);
      // Only draw dots the hand hasn't reached yet, so the path visibly
      // "consumes" itself as the demo plays.
      if ((dot - from).distance > (travelled - from).distance) {
        canvas.drawCircle(dot + const Offset(0, 1), 3.5, dotShadow);
        canvas.drawCircle(dot, 3.0, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedPathPainter old) =>
      old.progress != progress || old.from != from || old.to != to;
}
