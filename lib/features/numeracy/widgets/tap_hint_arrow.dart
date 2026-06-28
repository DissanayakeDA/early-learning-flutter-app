import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// A click hint that renders via OverlayPortal so it is always on top.
/// The anchor SizedBox is intentionally tiny (0×0) so it doesn't push layout;
/// the Lottie plays at [size] logically-centred over the anchor.
class TapHintArrow extends StatefulWidget {
  const TapHintArrow({
    super.key,
    this.visible = true,
    this.size = 45.0,
    this.color = const Color(0xFFFFC107),
  });
  final bool visible;
  final double size;
  final Color color;

  @override
  State<TapHintArrow> createState() => _TapHintArrowState();
}

class _TapHintArrowState extends State<TapHintArrow> {
  final LayerLink _link = LayerLink();
  final OverlayPortalController _ctrl = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    if (widget.visible) _ctrl.show();
  }

  @override
  void didUpdateWidget(covariant TapHintArrow old) {
    super.didUpdateWidget(old);
    if (widget.visible != old.visible) {
      if (widget.visible) {
        _ctrl.show();
      } else {
        _ctrl.hide();
      }
    }
  }

  @override
  void dispose() {
    if (_ctrl.isShowing) _ctrl.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _ctrl,
        overlayChildBuilder: (_) => CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          // Centre the Lottie over the anchor point
          offset: Offset(-widget.size / 2, -widget.size / 2),
          child: IgnorePointer(
            child: Lottie.asset(
              'assets/images/math-func/basic/click.json',
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
            ),
          ),
        ),
        child: const SizedBox.shrink(),
      ),
    );
  }
}

/// Same as [TapHintArrow] but with default black-ish color — legacy alias.
class BlackTapHintArrow extends StatefulWidget {
  const BlackTapHintArrow({super.key, this.visible = true, this.size = 45.0});
  final bool visible;
  final double size;

  @override
  State<BlackTapHintArrow> createState() => _BlackTapHintArrowState();
}

class _BlackTapHintArrowState extends State<BlackTapHintArrow> {
  final LayerLink _link = LayerLink();
  final OverlayPortalController _ctrl = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    if (widget.visible) _ctrl.show();
  }

  @override
  void didUpdateWidget(covariant BlackTapHintArrow old) {
    super.didUpdateWidget(old);
    if (widget.visible != old.visible) {
      if (widget.visible) {
        _ctrl.show();
      } else {
        _ctrl.hide();
      }
    }
  }

  @override
  void dispose() {
    if (_ctrl.isShowing) _ctrl.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _ctrl,
        overlayChildBuilder: (_) => CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: Offset(-widget.size / 2, -widget.size / 2),
          child: IgnorePointer(
            child: Lottie.asset(
              'assets/images/math-func/basic/click.json',
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
            ),
          ),
        ),
        child: const SizedBox.shrink(),
      ),
    );
  }
}

/// A drag hint that shows an animated arrow indicating the user should drag.
/// Renders via OverlayPortal so it is always on the top layer.
class DragHintArrow extends StatefulWidget {
  const DragHintArrow({
    super.key,
    this.visible = true,
    this.travel = 70,
    this.color = Colors.black,
    this.pointDown = false,
    this.size = 90.0,
  });

  final bool visible;
  final double travel;
  final Color color;
  final bool pointDown;
  final double size;

  @override
  State<DragHintArrow> createState() => _DragHintArrowState();
}

class _DragHintArrowState extends State<DragHintArrow> {
  final LayerLink _link = LayerLink();
  final OverlayPortalController _ctrl = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    if (widget.visible) _ctrl.show();
  }

  @override
  void didUpdateWidget(covariant DragHintArrow old) {
    super.didUpdateWidget(old);
    if (widget.visible != old.visible) {
      if (widget.visible) {
        _ctrl.show();
      } else {
        _ctrl.hide();
      }
    }
  }

  @override
  void dispose() {
    if (_ctrl.isShowing) _ctrl.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _ctrl,
        overlayChildBuilder: (_) => CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          // Offset so the animation's base sits at the anchor point
          offset: Offset(-widget.size / 2, -widget.size * 0.7),
          child: IgnorePointer(
            child: RotatedBox(
              quarterTurns: widget.pointDown ? 2 : 0,
              child: Lottie.asset(
                'assets/images/math-func/basic/Drag animation.json',
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        child: const SizedBox.shrink(),
      ),
    );
  }
}
