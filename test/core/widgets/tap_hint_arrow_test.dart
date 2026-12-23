import 'package:early_learning_flutter_app/core/widgets/tap_hint_arrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the shape of a drag scene that glows the hovered drop zone: the
/// drop target rebuilds its whole parent from `onWillAcceptWithDetails`, while
/// a [DragPathHint] sits on top with `visible` still true (nothing has been
/// placed yet) — see `build_shape_house_scene.dart`.
class _DragScene extends StatefulWidget {
  const _DragScene();

  @override
  State<_DragScene> createState() => _DragSceneState();
}

class _DragSceneState extends State<_DragScene> {
  final GlobalKey _pieceKey = GlobalKey();
  final GlobalKey _zoneKey = GlobalKey();

  int? hovering;
  int? dropped;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 40,
              top: 40,
              width: 200,
              height: 200,
              child: DragTarget<int>(
                key: _zoneKey,
                onWillAcceptWithDetails: (details) {
                  setState(() => hovering = details.data);
                  return true;
                },
                onAcceptWithDetails: (details) =>
                    setState(() => dropped = details.data),
                builder: (_, __, ___) => const SizedBox.expand(),
              ),
            ),
            Positioned(
              left: 60,
              bottom: 40,
              child: Draggable<int>(
                key: _pieceKey,
                data: 1,
                feedback: const SizedBox(width: 40, height: 40),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: ColoredBox(color: Color(0xFF00AA00)),
                ),
              ),
            ),
            DragPathHint(fromKey: _pieceKey, toKey: _zoneKey),
          ],
        ),
      ),
    );
  }
}

/// The hint drives itself from post-frame callbacks, and a widget test only
/// produces a frame when something asks for one — so ask explicitly.
Future<void> _pumpFrames(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    tester.binding.scheduleFrame();
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Long enough for the hint's start delay, its path animation and the hold
/// that follows, so it has played once and removed its blocking overlay.
Future<void> _playHint(WidgetTester tester) => _pumpFrames(tester, 12);

/// Drags the piece onto the zone and holds it there for a few frames — the
/// window in which a re-inserted blocking overlay would steal the hit-test.
Future<void> _dragPieceOntoZone(WidgetTester tester) async {
  final gesture =
      await tester.startGesture(tester.getCenter(find.byType(Draggable<int>)));
  await tester.pump();
  await gesture.moveTo(tester.getCenter(find.byType(DragTarget<int>)));
  await tester.pump();
  for (var i = 0; i < 6; i++) {
    await gesture.moveBy(const Offset(1, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a drop still lands after the hint played and the scene rebuilds',
      (tester) async {
    await tester.pumpWidget(const _DragScene());
    await _playHint(tester);
    await _dragPieceOntoZone(tester);

    final state = tester.state<_DragSceneState>(find.byType(_DragScene));
    expect(state.hovering, 1);
    // Regression: hovering rebuilds the scene, and the hint used to read any
    // rebuild as a cue to re-insert its input-blocking overlay. That overlay
    // swallowed the drag's hit-test, so the drop was reported as canceled.
    expect(state.dropped, 1);
  });

  testWidgets('the hint blocks input while it is playing', (tester) async {
    await tester.pumpWidget(const _DragScene());
    await tester.pump(); // post-frame insert of the blocking overlay
    await _dragPieceOntoZone(tester);

    final state = tester.state<_DragSceneState>(find.byType(_DragScene));
    expect(state.dropped, isNull);

    await _playHint(tester); // drain the hint's pending timers
  });
}
