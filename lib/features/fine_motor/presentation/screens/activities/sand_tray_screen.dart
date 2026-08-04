import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../../widgets/blinking_button.dart';
import '../activity_launcher.dart';

// /// Digital Sand Tray (spec 4.5) — finger draws grooves in sand. Less formal
// /// than pencil-and-paper; encourages experimentation. Shake/clear to retry.
// class SandTrayScreen extends StatefulWidget {
//   final Activity activity;
//   final Activity? next;
//   final bool autoPlayIntro;
//   const SandTrayScreen({
//     super.key,
//     required this.activity,
//     this.next,
//     this.autoPlayIntro = true,
//   });

//   @override
//   State<SandTrayScreen> createState() => _SandTrayScreenState();
// }

// class _SandTrayScreenState extends State<SandTrayScreen>
//     with ActivityCompletion {
//   @override
//   Activity get activity => widget.activity;

//   @override
//   Activity? get next => widget.next;

//   static const double _guideHitTolerance = 38.0;

//   final List<List<Offset>> _strokes = [];
//   final AudioPlayer _sandSoundPlayer = AudioPlayer();

//   late final String _guide;

//   Size _padSize = Size.zero;
//   bool _sandSoundPlaying = false;
//   bool _startNewStroke = true;
//   DateTime? _lastOutsideVibration;

//   // Shows a green "correct" mark while the child is drawing on the guided
//   // path, and hides it as soon as they draw outside it.
//   bool _onGuidedPath = false;

//   @override
//   void initState() {
//     super.initState();
//     _guide = (widget.activity.config['guide'] as String?) ?? 'none';
//   }

//   @override
//   void dispose() {
//     _stopSandSound();
//     _sandSoundPlayer.dispose();
//     super.dispose();
//   }

//   int get _points => _strokes.fold(0, (a, s) => a + s.length);

//   Future<void> _startSandSound() async {
//     if (_sandSoundPlaying) return;

//     _sandSoundPlaying = true;

//     try {
//       await _sandSoundPlayer.setReleaseMode(ReleaseMode.loop);
//       await _sandSoundPlayer.play(
//         AppAssets.audioSource('audio/sand_draw.mp3'),
//         volume: 0.65,
//       );
//     } catch (e) {
//       _sandSoundPlaying = false;
//       debugPrint('Sand sound error: $e');
//     }
//   }

//   Future<void> _stopSandSound() async {
//     if (!_sandSoundPlaying) return;

//     _sandSoundPlaying = false;

//     try {
//       await _sandSoundPlayer.stop();
//     } catch (e) {
//       debugPrint('Stop sand sound error: $e');
//     }
//   }

//   void _handlePanStart(Offset local) {
//     _tryAddSandPoint(local, forceNewStroke: true);
//   }

//   void _handlePanUpdate(Offset local) {
//     _tryAddSandPoint(local);
//   }

//   void _handlePanEnd() {
//     _startNewStroke = true;
//     _stopSandSound();
//   }

//   void _tryAddSandPoint(Offset local, {bool forceNewStroke = false}) {
//     if (!_canDrawAt(local)) {
//       _rejectOutsideGuide();
//       return;
//     }

//     _startSandSound();

//     setState(() {
//       if (forceNewStroke || _startNewStroke || _strokes.isEmpty) {
//         _strokes.add([local]);
//         _startNewStroke = false;
//       } else {
//         _strokes.last.add(local);
//       }
//       _onGuidedPath = _guide != 'none';
//     });
//   }

//   void _rejectOutsideGuide() {
//     _startNewStroke = true;
//     _stopSandSound();
//     _vibrateOutsideGuide();
//     if (_onGuidedPath) {
//       setState(() => _onGuidedPath = false);
//     }
//   }

//   void _vibrateOutsideGuide() {
//     final now = DateTime.now();

//     if (_lastOutsideVibration != null &&
//         now.difference(_lastOutsideVibration!) <
//             const Duration(milliseconds: 350)) {
//       return;
//     }

//     _lastOutsideVibration = now;
//     HapticFeedback.mediumImpact();
//   }

//   bool _canDrawAt(Offset local) {
//     if (_padSize == Size.zero) return true;

//     final inPad = local.dx >= 0 &&
//         local.dy >= 0 &&
//         local.dx <= _padSize.width &&
//         local.dy <= _padSize.height;

//     if (!inPad) return false;

//     if (_guide == 'none') return true;

//     final guidePoints = _guidePoints(_guide, _padSize);

//     if (guidePoints.length < 2) return true;

//     return _distanceToPolyline(local, guidePoints) <= _guideHitTolerance;
//   }

//   List<Offset> _guidePoints(String guide, Size size) {
//     switch (guide) {
//       case 'circle':
//         final center = size.center(Offset.zero);
//         final r = size.shortestSide * 0.32;
//         return List.generate(97, (i) {
//           final a = (i / 96) * math.pi * 2;
//           return Offset(
//             center.dx + r * math.cos(a),
//             center.dy + r * math.sin(a),
//           );
//         });
//       case 'square':
//         final side = size.shortestSide * 0.5;
//         final rect = Rect.fromCenter(
//           center: size.center(Offset.zero),
//           width: side,
//           height: side,
//         );
//         return [
//           rect.topLeft,
//           rect.topRight,
//           rect.bottomRight,
//           rect.bottomLeft,
//           rect.topLeft,
//         ];
//       case 'triangle':
//         final c = size.center(Offset.zero);
//         final r = size.shortestSide * 0.32;
//         return [
//           Offset(c.dx, c.dy - r),
//           Offset(c.dx + r * 0.87, c.dy + r * 0.5),
//           Offset(c.dx - r * 0.87, c.dy + r * 0.5),
//           Offset(c.dx, c.dy - r),
//         ];
//       case 'line':
//         return [
//           Offset(size.width * 0.15, size.height * 0.5),
//           Offset(size.width * 0.85, size.height * 0.5),
//         ];
//       case 'wave':
//         final points = <Offset>[];
//         const segments = 4;
//         final segWidth = size.width * 0.8 / segments;

//         for (var i = 0; i < segments; i++) {
//           final startX = size.width * 0.1 + segWidth * i;
//           final endX = startX + segWidth;
//           final dir = i.isEven ? -1 : 1;
//           final p0 = Offset(startX, size.height * 0.5);
//           final p1 = Offset(
//             startX + segWidth / 2,
//             size.height * 0.5 + dir * size.height * 0.15,
//           );
//           final p2 = Offset(endX, size.height * 0.5);

//           for (var j = 0; j <= 18; j++) {
//             final t = j / 18;
//             points.add(_quadraticPoint(p0, p1, p2, t));
//           }
//         }

//         return points;
//       default:
//         return const [];
//     }
//   }

//   Offset _quadraticPoint(Offset p0, Offset p1, Offset p2, double t) {
//     final u = 1 - t;

//     return Offset(
//       u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
//       u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
//     );
//   }

//   double _distanceToPolyline(Offset p, List<Offset> line) {
//     var best = double.infinity;

//     for (var i = 0; i < line.length - 1; i++) {
//       final d = _distanceToSegment(p, line[i], line[i + 1]);

//       if (d < best) best = d;
//     }

//     return best;
//   }

//   double _distanceToSegment(Offset p, Offset a, Offset b) {
//     final ab = b - a;
//     final ap = p - a;
//     final lengthSquared = ab.dx * ab.dx + ab.dy * ab.dy;

//     if (lengthSquared == 0) return (p - a).distance;

//     final t = ((ap.dx * ab.dx + ap.dy * ab.dy) / lengthSquared).clamp(
//       0.0,
//       1.0,
//     );
//     final projection = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);

//     return (p - projection).distance;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ActivityScaffold(
//       activity: widget.activity,
//       backgroundAsset: Assets.meadow2,
//       autoPlayIntro: widget.autoPlayIntro,
//       onHint: () => AudioService.instance.say(Str.promptDrawInSand),
//       body: Column(
//         children: [
//           Expanded(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(28),
//               child: LayoutBuilder(
//                 builder: (context, constraints) {
//                   _padSize = Size(constraints.maxWidth, constraints.maxHeight);

//                   return Stack(
//                     children: [
//                       GestureDetector(
//                         behavior: HitTestBehavior.opaque,
//                         onPanStart: (d) => _handlePanStart(d.localPosition),
//                         onPanUpdate: (d) => _handlePanUpdate(d.localPosition),
//                         onPanEnd: (_) => _handlePanEnd(),
//                         onPanCancel: _handlePanEnd,
//                         child: CustomPaint(
//                           painter: _SandPainter(strokes: _strokes, guide: _guide),
//                           size: Size.infinite,
//                         ),
//                       ),
//                       if (_guide != 'none')
//                         Positioned(
//                           top: 10,
//                           right: 10,
//                           child: IgnorePointer(
//                             child: AnimatedOpacity(
//                               opacity: _onGuidedPath ? 1 : 0,
//                               duration: const Duration(milliseconds: 200),
//                               child: Container(
//                                 padding: const EdgeInsets.all(6),
//                                 decoration: const BoxDecoration(
//                                   color: Colors.white,
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black26,
//                                       blurRadius: 6,
//                                       offset: Offset(0, 2),
//                                     ),
//                                   ],
//                                 ),
//                                 child: const Icon(
//                                   Icons.check_circle_rounded,
//                                   color: Colors.green,
//                                   size: 34,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   );
//                 },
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
//                   setState(() => _strokes.clear());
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

//     // Optional faint guide for the child to trace over.
//     final guidePaint = Paint()
//       ..color = AppColors.sandDark.withOpacity(0.5)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 10
//       ..strokeCap = StrokeCap.round
//       ..strokeJoin = StrokeJoin.round;

//     switch (guide) {
//       case 'circle':
//         canvas.drawCircle(
//           size.center(Offset.zero),
//           size.shortestSide * 0.32,
//           guidePaint,
//         );
//         break;
//       case 'square':
//         final side = size.shortestSide * 0.5;
//         final rect = Rect.fromCenter(
//           center: size.center(Offset.zero),
//           width: side,
//           height: side,
//         );
//         canvas.drawRect(rect, guidePaint);
//         break;
//       case 'triangle':
//         final c = size.center(Offset.zero);
//         final r = size.shortestSide * 0.32;
//         final path = Path()
//           ..moveTo(c.dx, c.dy - r)
//           ..lineTo(c.dx + r * 0.87, c.dy + r * 0.5)
//           ..lineTo(c.dx - r * 0.87, c.dy + r * 0.5)
//           ..close();
//         canvas.drawPath(path, guidePaint);
//         break;
//       case 'line':
//         canvas.drawLine(
//           Offset(size.width * 0.15, size.height * 0.5),
//           Offset(size.width * 0.85, size.height * 0.5),
//           guidePaint,
//         );
//         break;
//       case 'wave':
//         final path = Path()..moveTo(size.width * 0.1, size.height * 0.5);
//         const segments = 4;
//         final segWidth = size.width * 0.8 / segments;
//         for (var i = 0; i < segments; i++) {
//           final startX = size.width * 0.1 + segWidth * i;
//           final endX = startX + segWidth;
//           final dir = i.isEven ? -1 : 1;
//           path.quadraticBezierTo(
//             startX + segWidth / 2,
//             size.height * 0.5 + dir * size.height * 0.15,
//             endX,
//             size.height * 0.5,
//           );
//         }
//         canvas.drawPath(path, guidePaint);
//         break;
//       default:
//         break;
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
//   const _ToolButton({
//     required this.icon,
//     required this.color,
//     required this.onTap,
//     this.big = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final s = big ? 76.0 : 60.0;
//     return BlinkingButton(
//       child: Material(
//         color: color,
//         shape: const CircleBorder(),
//         elevation: 4,
//         child: InkWell(
//           customBorder: const CircleBorder(),
//           onTap: onTap,
//           child: SizedBox(
//             width: s,
//             height: s,
//             child: Icon(
//               icon,
//               color: Colors.white,
//               size: big ? 40 : 30,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

/// Digital Sand Tray (spec 4.5) — finger draws grooves in sand. Less formal
/// than pencil-and-paper; encourages experimentation. Shake/clear to retry.
class SandTrayScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  final bool autoPlayIntro;
  const SandTrayScreen({
    super.key,
    required this.activity,
    this.next,
    this.autoPlayIntro = true,
  });

  @override
  State<SandTrayScreen> createState() => _SandTrayScreenState();
}

class _SandTrayScreenState extends State<SandTrayScreen>
    with ActivityCompletion {
  @override
  Activity get activity => widget.activity;

  @override
  Activity? get next => widget.next;

  static const double _guideHitTolerance = 38.0;
  static const List<int> _sandVibrationPattern = [0, 18, 36, 14, 48, 12];

  final List<List<Offset>> _strokes = [];
  final AudioPlayer _sandSoundPlayer = AudioPlayer();

  late final String _guide;

  Size _padSize = Size.zero;
  bool _sandSoundPlaying = false;
  bool _startNewStroke = true;
  bool _hasVibrator = false;
  bool _sandVibrationPlaying = false;
  DateTime? _lastSandHapticPulse;
  DateTime? _lastOutsideVibration;

  // Shows a green "correct" mark while the child is drawing on the guided
  // path, and hides it as soon as they draw outside it.
  bool _onGuidedPath = false;

  @override
  void initState() {
    super.initState();
    _guide = (widget.activity.config['guide'] as String?) ?? 'none';
    _initSandVibration();
  }

  Future<void> _initSandVibration() async {
    try {
      _hasVibrator = await Vibration.hasVibrator();
    } catch (_) {
      _hasVibrator = false;
    }
  }

  @override
  void dispose() {
    _stopSandTextureVibration();
    _stopSandSound();
    _sandSoundPlayer.dispose();
    super.dispose();
  }

  int get _points => _strokes.fold(0, (a, s) => a + s.length);

  Future<void> _startSandSound() async {
    if (_sandSoundPlaying) return;

    _sandSoundPlaying = true;

    try {
      await _sandSoundPlayer.setReleaseMode(ReleaseMode.loop);
      await _sandSoundPlayer.play(
        AppAssets.audioSource('audio/sand_draw.mp3'),
        volume: 0.65,
      );
    } catch (e) {
      _sandSoundPlaying = false;
      debugPrint('Sand sound error: $e');
    }
  }

  Future<void> _stopSandSound() async {
    if (!_sandSoundPlaying) return;

    _sandSoundPlaying = false;

    try {
      await _sandSoundPlayer.stop();
    } catch (e) {
      debugPrint('Stop sand sound error: $e');
    }
  }

  void _startSandTextureVibration() {
    if (!_hasVibrator) {
      _pulseSandHapticFallback();
      return;
    }

    if (_sandVibrationPlaying) return;

    _sandVibrationPlaying = true;

    try {
      Vibration.vibrate(pattern: _sandVibrationPattern, repeat: 0);
    } catch (e) {
      _sandVibrationPlaying = false;
      debugPrint('Sand vibration error: $e');
      _pulseSandHapticFallback();
    }
  }

  void _stopSandTextureVibration() {
    if (!_sandVibrationPlaying) return;

    _sandVibrationPlaying = false;

    try {
      Vibration.cancel();
    } catch (e) {
      debugPrint('Stop sand vibration error: $e');
    }
  }

  void _pulseSandHapticFallback() {
    final now = DateTime.now();

    if (_lastSandHapticPulse != null &&
        now.difference(_lastSandHapticPulse!) <
            const Duration(milliseconds: 55)) {
      return;
    }

    _lastSandHapticPulse = now;
    HapticFeedback.selectionClick();
  }

  void _handlePanStart(Offset local) {
    _tryAddSandPoint(local, forceNewStroke: true);
  }

  void _handlePanUpdate(Offset local) {
    _tryAddSandPoint(local);
  }

  void _handlePanEnd() {
    _startNewStroke = true;
    _stopSandSound();
    _stopSandTextureVibration();
  }

  void _tryAddSandPoint(Offset local, {bool forceNewStroke = false}) {
    if (!_canDrawAt(local)) {
      _rejectOutsideGuide();
      return;
    }

    _startSandSound();
    _startSandTextureVibration();

    setState(() {
      if (forceNewStroke || _startNewStroke || _strokes.isEmpty) {
        _strokes.add([local]);
        _startNewStroke = false;
      } else {
        _strokes.last.add(local);
      }
      _onGuidedPath = _guide != 'none';
    });
  }

  void _rejectOutsideGuide() {
    _startNewStroke = true;
    _stopSandSound();
    _stopSandTextureVibration();
    _vibrateOutsideGuide();
    if (_onGuidedPath) {
      setState(() => _onGuidedPath = false);
    }
  }

  void _vibrateOutsideGuide() {
    final now = DateTime.now();

    if (_lastOutsideVibration != null &&
        now.difference(_lastOutsideVibration!) <
            const Duration(milliseconds: 350)) {
      return;
    }

    _lastOutsideVibration = now;
    HapticFeedback.mediumImpact();
  }

  bool _canDrawAt(Offset local) {
    if (_padSize == Size.zero) return true;

    final inPad = local.dx >= 0 &&
        local.dy >= 0 &&
        local.dx <= _padSize.width &&
        local.dy <= _padSize.height;

    if (!inPad) return false;

    if (_guide == 'none') return true;

    final guidePoints = _guidePoints(_guide, _padSize);

    if (guidePoints.length < 2) return true;

    return _distanceToPolyline(local, guidePoints) <= _guideHitTolerance;
  }

  List<Offset> _guidePoints(String guide, Size size) {
    switch (guide) {
      case 'circle':
        final center = size.center(Offset.zero);
        final r = size.shortestSide * 0.32;
        return List.generate(97, (i) {
          final a = (i / 96) * math.pi * 2;
          return Offset(
            center.dx + r * math.cos(a),
            center.dy + r * math.sin(a),
          );
        });
      case 'square':
        final side = size.shortestSide * 0.5;
        final rect = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: side,
          height: side,
        );
        return [
          rect.topLeft,
          rect.topRight,
          rect.bottomRight,
          rect.bottomLeft,
          rect.topLeft,
        ];
      case 'triangle':
        final c = size.center(Offset.zero);
        final r = size.shortestSide * 0.32;
        return [
          Offset(c.dx, c.dy - r),
          Offset(c.dx + r * 0.87, c.dy + r * 0.5),
          Offset(c.dx - r * 0.87, c.dy + r * 0.5),
          Offset(c.dx, c.dy - r),
        ];
      case 'line':
        return [
          Offset(size.width * 0.15, size.height * 0.5),
          Offset(size.width * 0.85, size.height * 0.5),
        ];
      case 'wave':
        final points = <Offset>[];
        const segments = 4;
        final segWidth = size.width * 0.8 / segments;

        for (var i = 0; i < segments; i++) {
          final startX = size.width * 0.1 + segWidth * i;
          final endX = startX + segWidth;
          final dir = i.isEven ? -1 : 1;
          final p0 = Offset(startX, size.height * 0.5);
          final p1 = Offset(
            startX + segWidth / 2,
            size.height * 0.5 + dir * size.height * 0.15,
          );
          final p2 = Offset(endX, size.height * 0.5);

          for (var j = 0; j <= 18; j++) {
            final t = j / 18;
            points.add(_quadraticPoint(p0, p1, p2, t));
          }
        }

        return points;
      default:
        return const [];
    }
  }

  Offset _quadraticPoint(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;

    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  double _distanceToPolyline(Offset p, List<Offset> line) {
    var best = double.infinity;

    for (var i = 0; i < line.length - 1; i++) {
      final d = _distanceToSegment(p, line[i], line[i + 1]);

      if (d < best) best = d;
    }

    return best;
  }

  double _distanceToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final ap = p - a;
    final lengthSquared = ab.dx * ab.dx + ab.dy * ab.dy;

    if (lengthSquared == 0) return (p - a).distance;

    final t = ((ap.dx * ab.dx + ap.dy * ab.dy) / lengthSquared).clamp(
      0.0,
      1.0,
    );
    final projection = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);

    return (p - projection).distance;
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      autoPlayIntro: widget.autoPlayIntro,
      onHint: () => AudioService.instance.say(Str.promptDrawInSand),
      body: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _padSize = Size(constraints.maxWidth, constraints.maxHeight);

                  return Stack(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) => _handlePanStart(d.localPosition),
                        onPanUpdate: (d) => _handlePanUpdate(d.localPosition),
                        onPanEnd: (_) => _handlePanEnd(),
                        onPanCancel: _handlePanEnd,
                        child: CustomPaint(
                          painter:
                              _SandPainter(strokes: _strokes, guide: _guide),
                          size: Size.infinite,
                        ),
                      ),
                      if (_guide != 'none')
                        Positioned(
                          top: 10,
                          right: 10,
                          child: IgnorePointer(
                            child: AnimatedOpacity(
                              opacity: _onGuidedPath ? 1 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.green,
                                  size: 34,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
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
                  setState(() => _strokes.clear());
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
    final grain = Paint()..color = AppColors.sandDark.withValues(alpha: 0.18);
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
      ..color = AppColors.sandDark.withValues(alpha: 0.5)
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
          canvas.drawCircle(
              stroke.first, 9, Paint()..color = AppColors.sandDark);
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
          ..color = Colors.white.withValues(alpha: 0.6)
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
  const _ToolButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.big = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = big ? 76.0 : 60.0;
    return BlinkingButton(
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: s,
            height: s,
            child: Icon(
              icon,
              color: Colors.white,
              size: big ? 40 : 30,
            ),
          ),
        ),
      ),
    );
  }
}
