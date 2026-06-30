import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

Widget _hintOverlay({
  required LayerLink link,
  required double size,
  required Widget lottie,
  Offset offset = Offset.zero,
}) {
  return Positioned(
    width: size,
    height: size,
    child: CompositedTransformFollower(
      link: link,
      showWhenUnlinked: false,
      offset: offset,
      child: IgnorePointer(child: lottie),
    ),
  );
}

class TapHintArrow extends StatefulWidget {
  const TapHintArrow({
    super.key,
    this.visible = true,
    this.size = 80.0,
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
    if (widget.visible && !_ctrl.isShowing) _ctrl.show();
    if (!widget.visible && _ctrl.isShowing) _ctrl.hide();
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
        overlayChildBuilder: (_) => _hintOverlay(
          link: _link,
          size: widget.size,
          offset: Offset(-widget.size / 2, -widget.size / 2),
          lottie: SizedBox(
            width: widget.size,
            height: widget.size,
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

class BlackTapHintArrow extends StatefulWidget {
  const BlackTapHintArrow({super.key, this.visible = true, this.size = 72.0});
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
    if (widget.visible && !_ctrl.isShowing) _ctrl.show();
    if (!widget.visible && _ctrl.isShowing) _ctrl.hide();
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
        overlayChildBuilder: (_) => _hintOverlay(
          link: _link,
          size: widget.size,
          offset: Offset(-widget.size / 2, -widget.size / 2),
          lottie: SizedBox(
            width: widget.size,
            height: widget.size,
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
    if (widget.visible && !_ctrl.isShowing) _ctrl.show();
    if (!widget.visible && _ctrl.isShowing) _ctrl.hide();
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
        overlayChildBuilder: (_) => _hintOverlay(
          link: _link,
          size: widget.size,
          offset: Offset(-widget.size / 2, -widget.size),
          lottie: SizedBox(
            width: widget.size,
            height: widget.size,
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
