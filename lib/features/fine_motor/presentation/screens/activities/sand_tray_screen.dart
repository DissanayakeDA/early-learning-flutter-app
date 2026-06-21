// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import '../../../core/audio/audio_service.dart';
// import '../../../core/constants/app_strings_si.dart';
// import '../../../core/constants/asset_paths.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../domain/entities/models.dart';
// import '../../widgets/activity_scaffold.dart';
// import '../activity_launcher.dart';

// /// Digital Sand Tray (spec 4.5) — finger draws grooves in sand. Less formal
// /// than pencil-and-paper; encourages experimentation. Shake/clear to retry.
// class SandTrayScreen extends StatefulWidget {
//   final Activity activity;
//   final Activity? next;
//   const SandTrayScreen({super.key, required this.activity, this.next});

//   @override
//   State<SandTrayScreen> createState() => _SandTrayScreenState();
// }

// class _SandTrayScreenState extends State<SandTrayScreen> with ActivityCompletion {
//   @override
//   Activity get activity => widget.activity;
//   @override
//   Activity? get next => widget.next;

//   final List<List<Offset>> _strokes = [];
//   late final String _guide;

//   @override
//   void initState() {
//     super.initState();
//     _guide = (widget.activity.config['guide'] as String?) ?? 'none';
//   }

//   int get _points => _strokes.fold(0, (a, s) => a + s.length);

//   @override
//   Widget build(BuildContext context) {
//     return ActivityScaffold(
//       activity: widget.activity,
//       backgroundAsset: Assets.meadow2,
//       onHint: () => AudioService.instance.say(Str.promptDrawInSand),
//       body: Column(
//         children: [
//           Expanded(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(28),
//               child: GestureDetector(
//                 onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
//                 onPanUpdate: (d) => setState(() {
//                   if (_strokes.isNotEmpty) _strokes.last.add(d.localPosition);
//                 }),
//                 child: CustomPaint(
//                   painter: _SandPainter(strokes: _strokes, guide: _guide),
//                   size: Size.infinite,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               _ToolButton(
//                 icon: Icons.cleaning_services_rounded,
//                 color: AppColors.sun,
//                 onTap: () {
//                   setState(_strokes.clear);
//                   AudioService.instance.say(Str.oneMore);
//                 },
//               ),
//               const SizedBox(width: 20),
//               _ToolButton(
//                 icon: Icons.check_rounded,
//                 color: AppColors.achieved,
//                 big: true,
//                 onTap: () {
//                   final stars = _points > 120 ? 3 : (_points > 30 ? 2 : 1);
//                   finishActivity(stars: stars, accuracy: null);
//                 },
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SandPainter extends CustomPainter {
//   final List<List<Offset>> strokes;
//   final String guide;
//   _SandPainter({required this.strokes, required this.guide});

//   @override
//   void paint(Canvas canvas, Size size) {
//     // Sand base with subtle grain.
//     canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.sand);
//     final grain = Paint()..color = AppColors.sandDark.withOpacity(0.18);
//     final rng = math.Random(7);
//     for (var i = 0; i < 400; i++) {
//       canvas.drawCircle(
//         Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
//         rng.nextDouble() * 1.4,
//         grain,
//       );
//     }

//     // Optional faint guide (e.g. a circle to copy).
//     if (guide == 'circle') {
//       final c = size.center(Offset.zero);
//       canvas.drawCircle(
//         c,
//         size.shortestSide * 0.32,
//         Paint()
//           ..color = AppColors.sandDark.withOpacity(0.5)
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 10,
//       );
//     }

//     // Grooves: a dark valley with a light raised edge for a carved look.
//     for (final stroke in strokes) {
//       if (stroke.length < 2) {
//         if (stroke.isNotEmpty) {
//           canvas.drawCircle(stroke.first, 9, Paint()..color = AppColors.sandDark);
//         }
//         continue;
//       }
//       final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
//       for (final p in stroke.skip(1)) {
//         path.lineTo(p.dx, p.dy);
//       }
//       canvas.drawPath(
//         path,
//         Paint()
//           ..color = Colors.white.withOpacity(0.6)
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 22
//           ..strokeCap = StrokeCap.round
//           ..strokeJoin = StrokeJoin.round,
//       );
//       canvas.drawPath(
//         path,
//         Paint()
//           ..color = AppColors.sandDark
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 14
//           ..strokeCap = StrokeCap.round
//           ..strokeJoin = StrokeJoin.round,
//       );
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _SandPainter old) => true;
// }

// class _ToolButton extends StatelessWidget {
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//   final bool big;
//   const _ToolButton(
//       {required this.icon, required this.color, required this.onTap, this.big = false});

//   @override
//   Widget build(BuildContext context) {
//     final s = big ? 76.0 : 60.0;
//     return Material(
//       color: color,
//       shape: const CircleBorder(),
//       elevation: 4,
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(width: s, height: s, child: Icon(icon, color: Colors.white, size: big ? 40 : 30)),
//       ),
//     );
//   }
// }

// new one

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

/// Digital Sand Tray (spec 4.5) — finger draws grooves in sand. Less formal
/// than pencil-and-paper; encourages experimentation. Shake/clear to retry.
class SandTrayScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  const SandTrayScreen({super.key, required this.activity, this.next});

  @override
  State<SandTrayScreen> createState() => _SandTrayScreenState();
}

class _SandTrayScreenState extends State<SandTrayScreen> with ActivityCompletion {
  @override
  Activity get activity => widget.activity;
  @override
  Activity? get next => widget.next;

  final List<List<Offset>> _strokes = [];
  late final String _guide;

  @override
  void initState() {
    super.initState();
    _guide = (widget.activity.config['guide'] as String?) ?? 'none';
  }

  int get _points => _strokes.fold(0, (a, s) => a + s.length);

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      onHint: () => AudioService.instance.say(Str.promptDrawInSand),
      body: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: GestureDetector(
                onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
                onPanUpdate: (d) => setState(() {
                  if (_strokes.isNotEmpty) _strokes.last.add(d.localPosition);
                }),
                child: CustomPaint(
                  painter: _SandPainter(strokes: _strokes, guide: _guide),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ToolButton(
                icon: Icons.cleaning_services_rounded,
                color: AppColors.sun,
                onTap: () {
                  setState(_strokes.clear);
                  AudioService.instance.say(Str.oneMore);
                },
              ),
              const SizedBox(width: 20),
              _ToolButton(
                icon: Icons.check_rounded,
                color: AppColors.achieved,
                big: true,
                onTap: () {
                  final stars = _points > 120 ? 3 : (_points > 30 ? 2 : 1);
                  finishActivity(stars: stars, accuracy: null);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SandPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final String guide;
  _SandPainter({required this.strokes, required this.guide});

  @override
  void paint(Canvas canvas, Size size) {
    // Sand base with subtle grain.
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.sand);
    final grain = Paint()..color = AppColors.sandDark.withOpacity(0.18);
    final rng = math.Random(7);
    for (var i = 0; i < 400; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        rng.nextDouble() * 1.4,
        grain,
      );
    }

    // Optional faint guide for the child to trace over.
    final guidePaint = Paint()
      ..color = AppColors.sandDark.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (guide) {
      case 'circle':
        canvas.drawCircle(
          size.center(Offset.zero),
          size.shortestSide * 0.32,
          guidePaint,
        );
        break;
      case 'square':
        final side = size.shortestSide * 0.5;
        final rect = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: side,
          height: side,
        );
        canvas.drawRect(rect, guidePaint);
        break;
      case 'triangle':
        final c = size.center(Offset.zero);
        final r = size.shortestSide * 0.32;
        final path = Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * 0.87, c.dy + r * 0.5)
          ..lineTo(c.dx - r * 0.87, c.dy + r * 0.5)
          ..close();
        canvas.drawPath(path, guidePaint);
        break;
      case 'line':
        canvas.drawLine(
          Offset(size.width * 0.15, size.height * 0.5),
          Offset(size.width * 0.85, size.height * 0.5),
          guidePaint,
        );
        break;
      case 'wave':
        final path = Path()..moveTo(size.width * 0.1, size.height * 0.5);
        const segments = 4;
        final segWidth = size.width * 0.8 / segments;
        for (var i = 0; i < segments; i++) {
          final startX = size.width * 0.1 + segWidth * i;
          final endX = startX + segWidth;
          final dir = i.isEven ? -1 : 1;
          path.quadraticBezierTo(
            startX + segWidth / 2,
            size.height * 0.5 + dir * size.height * 0.15,
            endX,
            size.height * 0.5,
          );
        }
        canvas.drawPath(path, guidePaint);
        break;
      default:
        break;
    }

    // Grooves: a dark valley with a light raised edge for a carved look.
    for (final stroke in strokes) {
      if (stroke.length < 2) {
        if (stroke.isNotEmpty) {
          canvas.drawCircle(stroke.first, 9, Paint()..color = AppColors.sandDark);
        }
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.sandDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SandPainter old) => true;
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool big;
  const _ToolButton(
      {required this.icon, required this.color, required this.onTap, this.big = false});

  @override
  Widget build(BuildContext context) {
    final s = big ? 76.0 : 60.0;
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: s, height: s, child: Icon(icon, color: Colors.white, size: big ? 40 : 30)),
      ),
    );
  }
}

