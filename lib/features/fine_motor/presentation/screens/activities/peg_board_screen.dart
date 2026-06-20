// import 'package:flutter/material.dart';
// import '../../../core/audio/audio_service.dart';
// import '../../../core/constants/app_strings_si.dart';
// import '../../../core/constants/asset_paths.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../domain/entities/models.dart';
// import '../../widgets/activity_scaffold.dart';
// import '../activity_launcher.dart';

// /// Peg Board (spec 4.8). Drag each coloured peg into the matching hole.
// /// Drag-and-drop placement builds eye-hand coordination & colour matching.
// class PegBoardScreen extends StatefulWidget {
//   final Activity activity;
//   final Activity? next;
//   const PegBoardScreen({super.key, required this.activity, this.next});

//   @override
//   State<PegBoardScreen> createState() => _PegBoardScreenState();
// }

// class _PegBoardScreenState extends State<PegBoardScreen> with ActivityCompletion {
//   @override
//   Activity get activity => widget.activity;
//   @override
//   Activity? get next => widget.next;

//   late final int _count;
//   late final List<Color> _colors;
//   late final List<bool> _holeFilled;
//   late final List<bool> _pegUsed;

//   @override
//   void initState() {
//     super.initState();
//     _count = (widget.activity.config['pegs'] as int?) ?? 3;
//     _colors = AppColors.playful.take(_count).toList();
//     _holeFilled = List.filled(_count, false);
//     _pegUsed = List.filled(_count, false);
//   }

//   bool get _allDone => !_holeFilled.contains(false);

//   void _drop(int hole, int pegColorIndex) {
//     if (hole == pegColorIndex) {
//       setState(() {
//         _holeFilled[hole] = true;
//         _pegUsed[pegColorIndex] = true;
//       });
//       AudioService.instance.say('හරි!');
//       if (_allDone) {
//         Future.delayed(const Duration(milliseconds: 300),
//             () => finishActivity(stars: 3, accuracy: 1.0));
//       }
//     } else {
//       AudioService.instance.say(Str.trySlowly);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ActivityScaffold(
//       activity: widget.activity,
//       backgroundAsset: Assets.meadow1,
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           // The board with holes.
//           Container(
//             padding: const EdgeInsets.all(22),
//             decoration: BoxDecoration(
//               color: const Color(0xFFB57B45),
//               borderRadius: BorderRadius.circular(28),
//               border: Border.all(color: const Color(0xFF8A5A2E), width: 6),
//             ),
//             child: Wrap(
//               alignment: WrapAlignment.center,
//               spacing: 18,
//               runSpacing: 18,
//               children: [
//                 for (var i = 0; i < _count; i++)
//                   DragTarget<int>(
//                     onAcceptWithDetails: (d) => _drop(i, d.data),
//                     builder: (_, cand, __) => Container(
//                       width: 64,
//                       height: 64,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: _holeFilled[i] ? _colors[i] : const Color(0xFF6E4523),
//                         border: Border.all(
//                           color: cand.isNotEmpty ? Colors.white : _colors[i],
//                           width: 4,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           const Icon(Icons.south_rounded, color: Colors.white, size: 34),
//           // The pegs to drag.
//           Wrap(
//             alignment: WrapAlignment.center,
//             spacing: 18,
//             runSpacing: 12,
//             children: [
//               for (var i = 0; i < _count; i++)
//                 if (!_pegUsed[i])
//                   Draggable<int>(
//                     data: i,
//                     feedback: _peg(_colors[i], 72),
//                     childWhenDragging: Opacity(opacity: 0.3, child: _peg(_colors[i], 60)),
//                     child: _peg(_colors[i], 60),
//                   )
//                 else
//                   const SizedBox(width: 60, height: 60),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _peg(Color c, double s) => Container(
//         width: s,
//         height: s,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: RadialGradient(
//             colors: [Colors.white.withOpacity(0.8), c],
//             center: const Alignment(-0.4, -0.4),
//           ),
//           boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 3))],
//         ),
//       );
// }


// new one


import 'package:flutter/material.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

/// Peg Board (spec 4.8). Drag each coloured peg into the matching hole.
/// Drag-and-drop placement builds eye-hand coordination & colour matching.
class PegBoardScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  const PegBoardScreen({super.key, required this.activity, this.next});

  @override
  State<PegBoardScreen> createState() => _PegBoardScreenState();
}

class _PegBoardScreenState extends State<PegBoardScreen> with ActivityCompletion {
  @override
  Activity get activity => widget.activity;
  @override
  Activity? get next => widget.next;

  late final int _count;
  late final List<Color> _colors;
  late final List<bool> _holeFilled;
  late final List<bool> _pegUsed;

  @override
  void initState() {
    super.initState();
    final requested = (widget.activity.config['pegs'] as int?) ?? 3;
    // Never ask for more pegs than we have distinct colours for, or the
    // board (and the `_colors[i]` lookups it relies on) would break.
    _count = requested.clamp(1, AppColors.playful.length).toInt();
    _colors = AppColors.playful.take(_count).toList();
    _holeFilled = List.filled(_count, false);
    _pegUsed = List.filled(_count, false);
  }

  bool get _allDone => !_holeFilled.contains(false);

  void _drop(int hole, int pegColorIndex) {
    if (hole == pegColorIndex) {
      setState(() {
        _holeFilled[hole] = true;
        _pegUsed[pegColorIndex] = true;
      });
      AudioService.instance.say('හරි!');
      if (_allDone) {
        Future.delayed(const Duration(milliseconds: 300),
            () => finishActivity(stars: 3, accuracy: 1.0));
      }
    } else {
      AudioService.instance.say(Str.trySlowly);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow1,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // The board with holes.
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFB57B45),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFF8A5A2E), width: 6),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 18,
              children: [
                for (var i = 0; i < _count; i++)
                  DragTarget<int>(
                    onAcceptWithDetails: (d) => _drop(i, d.data),
                    builder: (_, cand, __) => Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _holeFilled[i] ? _colors[i] : const Color(0xFF6E4523),
                        border: Border.all(
                          color: cand.isNotEmpty ? Colors.white : _colors[i],
                          width: 4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.south_rounded, color: Colors.white, size: 34),
          // The pegs to drag.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 12,
            children: [
              for (var i = 0; i < _count; i++)
                if (!_pegUsed[i])
                  Draggable<int>(
                    data: i,
                    feedback: _peg(_colors[i], 72),
                    childWhenDragging: Opacity(opacity: 0.3, child: _peg(_colors[i], 60)),
                    child: _peg(_colors[i], 60),
                  )
                else
                  const SizedBox(width: 60, height: 60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _peg(Color c, double s) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Colors.white.withOpacity(0.8), c],
            center: const Alignment(-0.4, -0.4),
          ),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 3))],
        ),
      );
}

