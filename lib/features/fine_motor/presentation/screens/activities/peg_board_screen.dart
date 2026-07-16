import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/audio/sfx_player.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

// // // import 'package:flutter/material.dart';
// // // import '../../../core/audio/audio_service.dart';
// // // import '../../../core/constants/app_strings_si.dart';
// // // import '../../../core/constants/asset_paths.dart';
// // // import '../../../core/theme/app_colors.dart';
// // // import '../../../domain/entities/models.dart';
// // // import '../../widgets/activity_scaffold.dart';
// // // import '../activity_launcher.dart';

// // // /// Peg Board (spec 4.8). Drag each coloured peg into the matching hole.
// // // /// Drag-and-drop placement builds eye-hand coordination & colour matching.

// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';

// // import '../../../core/audio/audio_service.dart';
// // import '../../../core/audio/sfx_player.dart';
// // import '../../../core/constants/app_strings_si.dart';
// // import '../../../core/constants/asset_paths.dart';
// // import '../../../core/theme/app_colors.dart';
// // import '../../../domain/entities/models.dart';
// // import '../../widgets/activity_scaffold.dart';
// // import '../activity_launcher.dart';

// // /// Peg Board — 3D wooden board style.
// // /// Nursery = 2 colours.
// // /// School Readiness = 5 colours.
// // class PegBoardScreen extends StatefulWidget {
// //   final Activity activity;
// //   final Activity? next;

// //   const PegBoardScreen({
// //     super.key,
// //     required this.activity,
// //     this.next,
// //   });

// //   @override
// //   State<PegBoardScreen> createState() => _PegBoardScreenState();
// // }

// // class _PegBoardScreenState extends State<PegBoardScreen>
// //     with SingleTickerProviderStateMixin, ActivityCompletion {
// //   @override
// //   Activity get activity => widget.activity;

// //   @override
// //   Activity? get next => widget.next;

// //   late final int _count;
// //   late final List<Color> _colors;
// //   late final List<bool> _holeFilled;
// //   late final List<bool> _pegUsed;
// //   late final List<GlobalKey> _holeKeys;
// //   late final List<GlobalKey> _pegKeys;

// //   final GlobalKey _demoAreaKey = GlobalKey();
// //   late final AnimationController _demoController;

// //   bool _hintDemoReady = false;
// //   bool _demoFinished = true;
// //   int _demoStepIndex = 0;
// //   _DemoPath? _demoPath;

// //   bool get _isDemoPlaying => _hintDemoReady && !_demoFinished;

// //   List<int> get _demoPegIndexes => [
// //         for (var i = 0; i < _holeFilled.length; i++)
// //           if (!_holeFilled[i]) i,
// //       ];

// //   final List<Color> _pegColors = const [
// //     Color(0xFFE53935), // red
// //     Color(0xFF1E88E5), // blue
// //     Color(0xFFFDD835), // yellow
// //     Color(0xFF43A047), // green
// //     Color(0xFFFF7043), // orange
// //   ];

// //   @override
// //   void initState() {
// //     super.initState();

// //     final requested = (widget.activity.config['pegs'] as int?) ?? 2;
// //     _count = requested.clamp(1, 5);

// //     _colors = _pegColors.take(_count).toList();
// //     _holeFilled = List<bool>.filled(_count, false);
// //     _pegUsed = List<bool>.filled(_count, false);
// //     _holeKeys = List<GlobalKey>.generate(_count, (_) => GlobalKey());
// //     _pegKeys = List<GlobalKey>.generate(_count, (_) => GlobalKey());
// //     _demoController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(milliseconds: 1500),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _demoController.dispose();
// //     super.dispose();
// //   }

// //   bool get _allDone => !_holeFilled.contains(false);

// //   void _startHintDemoAfterIntro() {
// //     if (_hintDemoReady || !mounted) return;

// //     setState(() {
// //       _hintDemoReady = true;
// //       _demoFinished = false;
// //       _demoStepIndex = 0;
// //       _demoPath = null;
// //     });

// //     _playNextDemoStep();
// //   }

// //   void _playNextDemoStep() {
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       if (!mounted || _demoFinished) return;

// //       final demoPegs = _demoPegIndexes;
// //       if (_demoStepIndex >= demoPegs.length) {
// //         setState(() {
// //           _demoFinished = true;
// //           _demoPath = null;
// //         });
// //         return;
// //       }

// //       final path = _demoPathForPeg(demoPegs[_demoStepIndex]);
// //       if (path == null) {
// //         setState(() => _demoStepIndex++);
// //         _playNextDemoStep();
// //         return;
// //       }

// //       setState(() => _demoPath = path);
// //       _demoController.forward(from: 0).whenComplete(() {
// //         if (!mounted || _demoFinished) return;
// //         setState(() => _demoStepIndex++);
// //         _playNextDemoStep();
// //       });
// //     });
// //   }

// //   _DemoPath? _demoPathForPeg(int demoIndex) {
// //     if (demoIndex < 0 || demoIndex >= _pegKeys.length) return null;

// //     final start = _centerOf(_pegKeys[demoIndex]);
// //     final end = _centerOf(_holeKeys[demoIndex]);

// //     if (start == null || end == null) return null;
// //     return _DemoPath(start: start, end: end);
// //   }

// //   Offset? _centerOf(GlobalKey key) {
// //     final renderObject = key.currentContext?.findRenderObject();
// //     final areaObject = _demoAreaKey.currentContext?.findRenderObject();

// //     if (renderObject is! RenderBox || areaObject is! RenderBox) return null;
// //     if (!renderObject.hasSize || !areaObject.hasSize) return null;

// //     final globalCenter = renderObject.localToGlobal(
// //       renderObject.size.center(Offset.zero),
// //     );
// //     return areaObject.globalToLocal(globalCenter);
// //   }

// //   void _drop(int holeIndex, int pegIndex) {
// //     if (_isDemoPlaying || _holeFilled[holeIndex]) return;

// //     if (holeIndex == pegIndex) {
// //       HapticFeedback.lightImpact();

// //       setState(() {
// //         _holeFilled[holeIndex] = true;
// //         _pegUsed[pegIndex] = true;
// //       });

// //       AudioService.instance.say('හරි!');

// //       if (_allDone) {
// //         Future.delayed(
// //           const Duration(milliseconds: 400),
// //           () => finishActivity(stars: 3, accuracy: 1.0),
// //         );
// //       }
// //     } else {
// //       HapticFeedback.mediumImpact();
// //       SfxPlayer.playOnce('audio/wrong.mp3');
// //       AudioService.instance.say(Str.trySlowly);
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return ActivityScaffold(
// //       activity: widget.activity,
// //       backgroundAsset: Assets.meadow1,
// //       onHint: () => AudioService.instance.say(
// //         'චූටි පැටියෝ, පාට ඇණය අල්ලලා ඒ පාටට ගැලපෙන සිදුරට දමමු.',
// //       ),
// //       onIntroComplete: _startHintDemoAfterIntro,
// //       body: Stack(
// //         key: _demoAreaKey,
// //         children: [
// //           AbsorbPointer(
// //             absorbing: _isDemoPlaying,
// //             child: Column(
// //               children: [
// //                 const SizedBox(height: 14),

// //                 Expanded(
// //                   flex: 6,
// //                   child: Center(
// //                     child: _WoodenPegBoard(
// //                       count: _count,
// //                       colors: _colors,
// //                       holeFilled: _holeFilled,
// //                       holeKeys: _holeKeys,
// //                       onDrop: _drop,
// //                     ),
// //                   ),
// //                 ),

// //                 const SizedBox(height: 18),

// //                 Expanded(
// //                   flex: 2,
// //                   child: Center(
// //                     child: Wrap(
// //                       alignment: WrapAlignment.center,
// //                       spacing: 18,
// //                       runSpacing: 14,
// //                       children: [
// //                         for (var i = 0; i < _count; i++)
// //                           if (!_pegUsed[i])
// //                             KeyedSubtree(
// //                               key: _pegKeys[i],
// //                               child: Draggable<int>(
// //                                 data: i,
// //                                 feedback: Material(
// //                                   color: Colors.transparent,
// //                                   child: _Peg3D(
// //                                     color: _colors[i],
// //                                     width: 54,
// //                                     height: 118,
// //                                   ),
// //                                 ),
// //                                 childWhenDragging: Opacity(
// //                                   opacity: 0.25,
// //                                   child: _Peg3D(
// //                                     color: _colors[i],
// //                                     width: 46,
// //                                     height: 96,
// //                                   ),
// //                                 ),
// //                                 child: _Peg3D(
// //                                   color: _colors[i],
// //                                   width: 46,
// //                                   height: 96,
// //                                 ),
// //                               ),
// //                             )
// //                           else
// //                             const SizedBox(width: 46, height: 96),
// //                       ],
// //                     ),
// //                   ),
// //                 ),

// //                 const SizedBox(height: 18),
// //               ],
// //             ),
// //           ),
// //           if (_isDemoPlaying && _demoPath != null)
// //             Positioned.fill(
// //               child: _DemoHintOverlay(
// //                 animation: _demoController,
// //                 start: _demoPath!.start,
// //                 end: _demoPath!.end,
// //                 color: AppColors.sun,
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _DemoPath {
// //   final Offset start;
// //   final Offset end;

// //   const _DemoPath({required this.start, required this.end});
// // }

// // class _DemoHintOverlay extends StatelessWidget {
// //   final Animation<double> animation;
// //   final Offset start;
// //   final Offset end;
// //   final Color color;

// //   const _DemoHintOverlay({
// //     required this.animation,
// //     required this.start,
// //     required this.end,
// //     required this.color,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return IgnorePointer(
// //       child: AnimatedBuilder(
// //         animation: animation,
// //         builder: (context, _) {
// //           final progress = Curves.easeInOut.transform(
// //             animation.value.clamp(0.0, 1.0).toDouble(),
// //           );
// //           final finger = Offset.lerp(start, end, progress) ?? end;

// //           return Stack(
// //             children: [
// //               Positioned.fill(
// //                 child: CustomPaint(
// //                   painter: _DemoHintPainter(
// //                     start: start,
// //                     end: end,
// //                     finger: finger,
// //                     progress: progress,
// //                     color: color,
// //                   ),
// //                 ),
// //               ),
// //               Positioned(
// //                 left: finger.dx - 28,
// //                 top: finger.dy - 28,
// //                 child: Container(
// //                   width: 56,
// //                   height: 56,
// //                   decoration: BoxDecoration(
// //                     color: Colors.white.withOpacity(0.95),
// //                     shape: BoxShape.circle,
// //                     boxShadow: const [
// //                       BoxShadow(
// //                         color: Colors.black26,
// //                         blurRadius: 10,
// //                         offset: Offset(0, 4),
// //                       ),
// //                     ],
// //                   ),
// //                   child: Icon(
// //                     Icons.touch_app_rounded,
// //                     color: color,
// //                     size: 34,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }

// // class _DemoHintPainter extends CustomPainter {
// //   final Offset start;
// //   final Offset end;
// //   final Offset finger;
// //   final double progress;
// //   final Color color;

// //   const _DemoHintPainter({
// //     required this.start,
// //     required this.end,
// //     required this.finger,
// //     required this.progress,
// //     required this.color,
// //   });

// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final pulse = progress < 0.5 ? progress * 2 : (1 - progress) * 2;

// //     final glowPaint = Paint()
// //       ..color = color.withOpacity(0.25)
// //       ..style = PaintingStyle.fill;

// //     final strongGlowPaint = Paint()
// //       ..color = color.withOpacity(0.42)
// //       ..style = PaintingStyle.fill;

// //     canvas.drawCircle(start, 34 + (pulse * 8), glowPaint);
// //     canvas.drawCircle(end, 38 + (pulse * 10), strongGlowPaint);

// //     final pathPaint = Paint()
// //       ..color = color.withOpacity(0.95)
// //       ..strokeWidth = 8
// //       ..strokeCap = StrokeCap.round;

// //     canvas.drawLine(start, finger, pathPaint);

// //     final whitePaint = Paint()
// //       ..color = Colors.white.withOpacity(0.88)
// //       ..strokeWidth = 3
// //       ..strokeCap = StrokeCap.round;

// //     canvas.drawLine(start, finger, whitePaint);
// //   }

// //   @override
// //   bool shouldRepaint(covariant _DemoHintPainter oldDelegate) {
// //     return oldDelegate.start != start ||
// //         oldDelegate.end != end ||
// //         oldDelegate.finger != finger ||
// //         oldDelegate.progress != progress ||
// //         oldDelegate.color != color;
// //   }
// // }

// // class _WoodenPegBoard extends StatelessWidget {
// //   final int count;
// //   final List<Color> colors;
// //   final List<bool> holeFilled;
// //   final List<GlobalKey> holeKeys;
// //   final void Function(int holeIndex, int pegIndex) onDrop;

// //   const _WoodenPegBoard({
// //     required this.count,
// //     required this.colors,
// //     required this.holeFilled,
// //     required this.holeKeys,
// //     required this.onDrop,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return AspectRatio(
// //       aspectRatio: 1.18,
// //       child: Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 20),
// //         child: Transform(
// //           alignment: Alignment.center,
// //           transform: Matrix4.identity()
// //             ..setEntry(3, 2, 0.001)
// //             ..rotateX(-0.10),
// //           child: Container(
// //             padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
// //             decoration: BoxDecoration(
// //               color: const Color(0xFFE8C990),
// //               borderRadius: BorderRadius.circular(24),
// //               border: Border.all(
// //                 color: const Color(0xFFD0A968),
// //                 width: 4,
// //               ),
// //               boxShadow: const [
// //                 BoxShadow(
// //                   color: Color(0x66000000),
// //                   blurRadius: 18,
// //                   offset: Offset(0, 16),
// //                 ),
// //                 BoxShadow(
// //                   color: Color(0x33FFFFFF),
// //                   blurRadius: 8,
// //                   offset: Offset(-5, -5),
// //                 ),
// //               ],
// //             ),
// //             child: CustomPaint(
// //               painter: _WoodGrainPainter(),
// //               child: GridView.builder(
// //                 physics: const NeverScrollableScrollPhysics(),
// //                 padding: EdgeInsets.zero,
// //                 itemCount: count,
// //                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
// //                   crossAxisCount: count <= 2 ? 2 : 3,
// //                   mainAxisSpacing: 26,
// //                   crossAxisSpacing: 26,
// //                 ),
// //                 itemBuilder: (context, index) {
// //                   return Center(
// //                     child: DragTarget<int>(
// //                       onAcceptWithDetails: (details) {
// //                         onDrop(index, details.data);
// //                       },
// //                       builder: (context, candidateData, rejectedData) {
// //                         final isHovering = candidateData.isNotEmpty;
// //                         final filled = holeFilled[index];

// //                         return KeyedSubtree(
// //                           key: holeKeys[index],
// //                           child: AnimatedScale(
// //                             scale: isHovering ? 1.08 : 1.0,
// //                             duration: const Duration(milliseconds: 120),
// //                             child: filled
// //                                 ? _PegInHole3D(color: colors[index])
// //                                 : _Hole3D(
// //                                     color: colors[index],
// //                                     isHovering: isHovering,
// //                                   ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   );
// //                 },
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _Hole3D extends StatelessWidget {
// //   final Color color;
// //   final bool isHovering;

// //   const _Hole3D({
// //     required this.color,
// //     required this.isHovering,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       width: 74,
// //       height: 74,
// //       decoration: BoxDecoration(
// //         shape: BoxShape.circle,
// //         color: const Color(0xFF8A5D32),
// //         border: Border.all(
// //           color: isHovering ? Colors.white : color.withOpacity(0.85),
// //           width: isHovering ? 5 : 4,
// //         ),
// //         boxShadow: const [
// //           BoxShadow(
// //             color: Color(0x99000000),
// //             blurRadius: 8,
// //             offset: Offset(0, 5),
// //             spreadRadius: -1,
// //           ),
// //           BoxShadow(
// //             color: Color(0x55FFFFFF),
// //             blurRadius: 4,
// //             offset: Offset(-2, -2),
// //           ),
// //         ],
// //       ),
// //       child: Center(
// //         child: Container(
// //           width: 44,
// //           height: 44,
// //           decoration: const BoxDecoration(
// //             shape: BoxShape.circle,
// //             color: Color(0xFF5A351A),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: Color(0x99000000),
// //                 blurRadius: 8,
// //                 offset: Offset(0, 3),
// //                 spreadRadius: 1,
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _PegInHole3D extends StatelessWidget {
// //   final Color color;

// //   const _PegInHole3D({required this.color});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Stack(
// //       alignment: Alignment.center,
// //       clipBehavior: Clip.none,
// //       children: [
// //         _Hole3D(
// //           color: color,
// //           isHovering: false,
// //         ),
// //         Positioned(
// //           top: -54,
// //           child: _Peg3D(
// //             color: color,
// //             width: 46,
// //             height: 108,
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // class _Peg3D extends StatelessWidget {
// //   final Color color;
// //   final double width;
// //   final double height;

// //   const _Peg3D({
// //     required this.color,
// //     required this.width,
// //     required this.height,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return SizedBox(
// //       width: width,
// //       height: height,
// //       child: CustomPaint(
// //         painter: _PegPainter(color: color),
// //       ),
// //     );
// //   }
// // }

// // class _PegPainter extends CustomPainter {
// //   final Color color;

// //   _PegPainter({required this.color});

// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final bodyRect = Rect.fromLTWH(
// //       size.width * 0.16,
// //       size.height * 0.12,
// //       size.width * 0.68,
// //       size.height * 0.78,
// //     );

// //     final shadowPaint = Paint()
// //       ..color = Colors.black.withOpacity(0.28)
// //       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

// //     canvas.drawRRect(
// //       RRect.fromRectAndRadius(
// //         bodyRect.shift(const Offset(4, 5)),
// //         Radius.circular(size.width * 0.34),
// //       ),
// //       shadowPaint,
// //     );

// //     final bodyPaint = Paint()
// //       ..shader = LinearGradient(
// //         begin: Alignment.centerLeft,
// //         end: Alignment.centerRight,
// //         colors: [
// //           color.withOpacity(0.75),
// //           color,
// //           color.withOpacity(0.58),
// //         ],
// //       ).createShader(bodyRect);

// //     canvas.drawRRect(
// //       RRect.fromRectAndRadius(
// //         bodyRect,
// //         Radius.circular(size.width * 0.34),
// //       ),
// //       bodyPaint,
// //     );

// //     final topRect = Rect.fromLTWH(
// //       bodyRect.left,
// //       size.height * 0.04,
// //       bodyRect.width,
// //       size.height * 0.22,
// //     );

// //     canvas.drawOval(
// //       topRect,
// //       Paint()
// //         ..shader = RadialGradient(
// //           center: const Alignment(-0.35, -0.45),
// //           radius: 0.9,
// //           colors: [
// //             Colors.white.withOpacity(0.82),
// //             color,
// //             color.withOpacity(0.72),
// //           ],
// //         ).createShader(topRect),
// //     );

// //     canvas.drawOval(
// //       topRect,
// //       Paint()
// //         ..style = PaintingStyle.stroke
// //         ..strokeWidth = 2
// //         ..color = Colors.white.withOpacity(0.35),
// //     );

// //     final highlight = Paint()
// //       ..color = Colors.white.withOpacity(0.35)
// //       ..strokeWidth = 4
// //       ..strokeCap = StrokeCap.round;

// //     canvas.drawLine(
// //       Offset(bodyRect.left + bodyRect.width * 0.25, bodyRect.top + 12),
// //       Offset(bodyRect.left + bodyRect.width * 0.25, bodyRect.bottom - 12),
// //       highlight,
// //     );
// //   }

// //   @override
// //   bool shouldRepaint(covariant _PegPainter oldDelegate) {
// //     return oldDelegate.color != color;
// //   }
// // }

// // class _WoodGrainPainter extends CustomPainter {
// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final linePaint = Paint()
// //       ..color = const Color(0xFFD8B477).withOpacity(0.45)
// //       ..strokeWidth = 2
// //       ..strokeCap = StrokeCap.round;

// //     for (var i = 0; i < 9; i++) {
// //       final y = size.height * (0.12 + i * 0.09);
// //       final path = Path()
// //         ..moveTo(size.width * 0.05, y)
// //         ..quadraticBezierTo(
// //           size.width * 0.35,
// //           y + (i.isEven ? 8 : -8),
// //           size.width * 0.65,
// //           y,
// //         )
// //         ..quadraticBezierTo(
// //           size.width * 0.82,
// //           y + (i.isEven ? -5 : 5),
// //           size.width * 0.95,
// //           y,
// //         );

// //       canvas.drawPath(path, linePaint);
// //     }

// //     final edgePaint = Paint()
// //       ..color = const Color(0xFFB98E55).withOpacity(0.5)
// //       ..strokeWidth = 4;

// //     canvas.drawLine(
// //       Offset(0, size.height - 8),
// //       Offset(size.width, size.height - 8),
// //       edgePaint,
// //     );
// //   }

// //   @override
// //   bool shouldRepaint(covariant _WoodGrainPainter oldDelegate) => false;
// // }









// // import 'package:flutter/material.dart';
// // import '../../../core/audio/audio_service.dart';
// // import '../../../core/constants/app_strings_si.dart';
// // import '../../../core/constants/asset_paths.dart';
// // import '../../../core/theme/app_colors.dart';
// // import '../../../domain/entities/models.dart';
// // import '../../widgets/activity_scaffold.dart';
// // import '../activity_launcher.dart';

// // /// Peg Board (spec 4.8). Drag each coloured peg into the matching hole.
// // /// Drag-and-drop placement builds eye-hand coordination & colour matching.

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// import '../../../core/audio/audio_service.dart';
// import '../../../core/audio/sfx_player.dart';
// import '../../../core/constants/app_strings_si.dart';
// import '../../../core/constants/asset_paths.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../domain/entities/models.dart';
// import '../../widgets/activity_scaffold.dart';
// import '../activity_launcher.dart';

// /// Peg Board — 3D wooden board style.
// /// Nursery = 2 colours.
// /// School Readiness = 5 colours.
// class PegBoardScreen extends StatefulWidget {
//   final Activity activity;
//   final Activity? next;

//   const PegBoardScreen({
//     super.key,
//     required this.activity,
//     this.next,
//   });

//   @override
//   State<PegBoardScreen> createState() => _PegBoardScreenState();
// }

// class _PegBoardScreenState extends State<PegBoardScreen>
//     with SingleTickerProviderStateMixin, ActivityCompletion {
//   @override
//   Activity get activity => widget.activity;

//   @override
//   Activity? get next => widget.next;

//   late final int _count;
//   late final List<Color> _colors;
//   late final List<bool> _holeFilled;
//   late final List<bool> _pegUsed;
//   late final List<GlobalKey> _holeKeys;
//   late final List<GlobalKey> _pegKeys;

//   final GlobalKey _demoAreaKey = GlobalKey();
//   late final AnimationController _demoController;

//   bool _hintDemoReady = false;
//   bool _demoFinished = true;
//   int _demoStepIndex = 0;
//   _DemoPath? _demoPath;

//   bool get _isDemoPlaying => _hintDemoReady && !_demoFinished;

//   List<int> get _demoPegIndexes => [
//         for (var i = 0; i < _holeFilled.length; i++)
//           if (!_holeFilled[i]) i,
//       ];

//   final List<Color> _pegColors = const [
//     Color(0xFFE53935), // red
//     Color(0xFF1E88E5), // blue
//     Color(0xFFFDD835), // yellow
//     Color(0xFF43A047), // green
//     Color(0xFFFF7043), // orange
//     Color(0xFF8E24AA), // purple
//     Color(0xFF00ACC1), // cyan
//   ];

//   @override
//   void initState() {
//     super.initState();

//     final requested = (widget.activity.config['pegs'] as int?) ?? 2;
//     _count = requested.clamp(1, 7);

//     _colors = _pegColors.take(_count).toList();
//     _holeFilled = List<bool>.filled(_count, false);
//     _pegUsed = List<bool>.filled(_count, false);
//     _holeKeys = List<GlobalKey>.generate(_count, (_) => GlobalKey());
//     _pegKeys = List<GlobalKey>.generate(_count, (_) => GlobalKey());
//     _demoController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     );
//   }

//   @override
//   void dispose() {
//     _demoController.dispose();
//     super.dispose();
//   }

//   bool get _allDone => !_holeFilled.contains(false);

//   void _startHintDemoAfterIntro() {
//     if (_hintDemoReady || !mounted) return;

//     setState(() {
//       _hintDemoReady = true;
//       _demoFinished = false;
//       _demoStepIndex = 0;
//       _demoPath = null;
//     });

//     _playNextDemoStep();
//   }

//   void _playNextDemoStep() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted || _demoFinished) return;

//       final demoPegs = _demoPegIndexes;
//       if (_demoStepIndex >= demoPegs.length) {
//         setState(() {
//           _demoFinished = true;
//           _demoPath = null;
//         });
//         return;
//       }

//       final path = _demoPathForPeg(demoPegs[_demoStepIndex]);
//       if (path == null) {
//         setState(() => _demoStepIndex++);
//         _playNextDemoStep();
//         return;
//       }

//       setState(() => _demoPath = path);
//       _demoController.forward(from: 0).whenComplete(() {
//         if (!mounted || _demoFinished) return;
//         setState(() => _demoStepIndex++);
//         _playNextDemoStep();
//       });
//     });
//   }

//   _DemoPath? _demoPathForPeg(int demoIndex) {
//     if (demoIndex < 0 || demoIndex >= _pegKeys.length) return null;

//     final start = _centerOf(_pegKeys[demoIndex]);
//     final end = _centerOf(_holeKeys[demoIndex]);

//     if (start == null || end == null) return null;
//     return _DemoPath(start: start, end: end);
//   }

//   Offset? _centerOf(GlobalKey key) {
//     final renderObject = key.currentContext?.findRenderObject();
//     final areaObject = _demoAreaKey.currentContext?.findRenderObject();

//     if (renderObject is! RenderBox || areaObject is! RenderBox) return null;
//     if (!renderObject.hasSize || !areaObject.hasSize) return null;

//     final globalCenter = renderObject.localToGlobal(
//       renderObject.size.center(Offset.zero),
//     );
//     return areaObject.globalToLocal(globalCenter);
//   }

//   void _drop(int holeIndex, int pegIndex) {
//     if (_isDemoPlaying || _holeFilled[holeIndex]) return;

//     if (holeIndex == pegIndex) {
//       HapticFeedback.lightImpact();

//       setState(() {
//         _holeFilled[holeIndex] = true;
//         _pegUsed[pegIndex] = true;
//       });

//       AudioService.instance.say('හරි!');

//       if (_allDone) {
//         Future.delayed(
//           const Duration(milliseconds: 400),
//           () => finishActivity(stars: 3, accuracy: 1.0),
//         );
//       }
//     } else {
//       HapticFeedback.mediumImpact();
//       SfxPlayer.playOnce('audio/wrong.mp3');
//       AudioService.instance.say(Str.trySlowly);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ActivityScaffold(
//       activity: widget.activity,
//       backgroundAsset: Assets.meadow1,
//       onHint: () => AudioService.instance.say(
//         'චූටි පැටියෝ, පාට ඇණය අල්ලලා ඒ පාටට ගැලපෙන සිදුරට දමමු.',
//       ),
//       onIntroComplete: _startHintDemoAfterIntro,
//       body: Stack(
//         key: _demoAreaKey,
//         children: [
//           AbsorbPointer(
//             absorbing: _isDemoPlaying,
//             child: Column(
//               children: [
//                 const SizedBox(height: 14),

//                 Expanded(
//                   flex: 7,
//                   child: Center(
//                     child: _WoodenPegBoard(
//                       count: _count,
//                       colors: _colors,
//                       holeFilled: _holeFilled,
//                       holeKeys: _holeKeys,
//                       onDrop: _drop,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 8),

//                 Expanded(
//                   flex: 2,
//                   child: Center(
//                     child: Wrap(
//                       alignment: WrapAlignment.center,
//                       spacing: 18,
//                       runSpacing: 14,
//                       children: [
//                         for (var i = 0; i < _count; i++)
//                           if (!_pegUsed[i])
//                             KeyedSubtree(
//                               key: _pegKeys[i],
//                               child: Draggable<int>(
//                                 data: i,
//                                 feedback: Material(
//                                   color: Colors.transparent,
//                                   child: _Peg3D(
//                                     color: _colors[i],
//                                     width: 54,
//                                     height: 118,
//                                   ),
//                                 ),
//                                 childWhenDragging: Opacity(
//                                   opacity: 0.25,
//                                   child: _Peg3D(
//                                     color: _colors[i],
//                                     width: 46,
//                                     height: 96,
//                                   ),
//                                 ),
//                                 child: _Peg3D(
//                                   color: _colors[i],
//                                   width: 46,
//                                   height: 96,
//                                 ),
//                               ),
//                             )
//                           else
//                             const SizedBox(width: 46, height: 96),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 18),
//               ],
//             ),
//           ),
//           if (_isDemoPlaying && _demoPath != null)
//             Positioned.fill(
//               child: _DemoHintOverlay(
//                 animation: _demoController,
//                 start: _demoPath!.start,
//                 end: _demoPath!.end,
//                 color: AppColors.sun,
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class _DemoPath {
//   final Offset start;
//   final Offset end;

//   const _DemoPath({required this.start, required this.end});
// }

// class _DemoHintOverlay extends StatelessWidget {
//   final Animation<double> animation;
//   final Offset start;
//   final Offset end;
//   final Color color;

//   const _DemoHintOverlay({
//     required this.animation,
//     required this.start,
//     required this.end,
//     required this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return IgnorePointer(
//       child: AnimatedBuilder(
//         animation: animation,
//         builder: (context, _) {
//           final progress = Curves.easeInOut.transform(
//             animation.value.clamp(0.0, 1.0).toDouble(),
//           );
//           final finger = Offset.lerp(start, end, progress) ?? end;

//           return Stack(
//             children: [
//               Positioned.fill(
//                 child: CustomPaint(
//                   painter: _DemoHintPainter(
//                     start: start,
//                     end: end,
//                     finger: finger,
//                     progress: progress,
//                     color: color,
//                   ),
//                 ),
//               ),
//               Positioned(
//                 left: finger.dx - 28,
//                 top: finger.dy - 28,
//                 child: Container(
//                   width: 56,
//                   height: 56,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.95),
//                     shape: BoxShape.circle,
//                     boxShadow: const [
//                       BoxShadow(
//                         color: Colors.black26,
//                         blurRadius: 10,
//                         offset: Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     Icons.touch_app_rounded,
//                     color: color,
//                     size: 34,
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// class _DemoHintPainter extends CustomPainter {
//   final Offset start;
//   final Offset end;
//   final Offset finger;
//   final double progress;
//   final Color color;

//   const _DemoHintPainter({
//     required this.start,
//     required this.end,
//     required this.finger,
//     required this.progress,
//     required this.color,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final pulse = progress < 0.5 ? progress * 2 : (1 - progress) * 2;

//     final glowPaint = Paint()
//       ..color = color.withOpacity(0.25)
//       ..style = PaintingStyle.fill;

//     final strongGlowPaint = Paint()
//       ..color = color.withOpacity(0.42)
//       ..style = PaintingStyle.fill;

//     canvas.drawCircle(start, 34 + (pulse * 8), glowPaint);
//     canvas.drawCircle(end, 38 + (pulse * 10), strongGlowPaint);

//     final pathPaint = Paint()
//       ..color = color.withOpacity(0.95)
//       ..strokeWidth = 8
//       ..strokeCap = StrokeCap.round;

//     canvas.drawLine(start, finger, pathPaint);

//     final whitePaint = Paint()
//       ..color = Colors.white.withOpacity(0.88)
//       ..strokeWidth = 3
//       ..strokeCap = StrokeCap.round;

//     canvas.drawLine(start, finger, whitePaint);
//   }

//   @override
//   bool shouldRepaint(covariant _DemoHintPainter oldDelegate) {
//     return oldDelegate.start != start ||
//         oldDelegate.end != end ||
//         oldDelegate.finger != finger ||
//         oldDelegate.progress != progress ||
//         oldDelegate.color != color;
//   }
// }

// class _WoodenPegBoard extends StatelessWidget {
//   final int count;
//   final List<Color> colors;
//   final List<bool> holeFilled;
//   final List<GlobalKey> holeKeys;
//   final void Function(int holeIndex, int pegIndex) onDrop;

//   const _WoodenPegBoard({
//     required this.count,
//     required this.colors,
//     required this.holeFilled,
//     required this.holeKeys,
//     required this.onDrop,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return AspectRatio(
//       aspectRatio: 1.18,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Transform(
//           alignment: Alignment.center,
//           transform: Matrix4.identity()
//             ..setEntry(3, 2, 0.001)
//             ..rotateX(-0.10),
//           child: Container(
//             padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
//             decoration: BoxDecoration(
//               color: const Color(0xFFE8C990),
//               borderRadius: BorderRadius.circular(24),
//               border: Border.all(
//                 color: const Color(0xFFD0A968),
//                 width: 4,
//               ),
//               boxShadow: const [
//                 BoxShadow(
//                   color: Color(0x66000000),
//                   blurRadius: 18,
//                   offset: Offset(0, 16),
//                 ),
//                 BoxShadow(
//                   color: Color(0x33FFFFFF),
//                   blurRadius: 8,
//                   offset: Offset(-5, -5),
//                 ),
//               ],
//             ),
//             child: CustomPaint(
//               painter: _WoodGrainPainter(),
//               child: GridView.builder(
//                 physics: const NeverScrollableScrollPhysics(),
//                 padding: EdgeInsets.zero,
//                 itemCount: count,
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: count <= 2 ? 2 : 3,
//                   mainAxisSpacing: 26,
//                   crossAxisSpacing: 26,
//                 ),
//                 itemBuilder: (context, index) {
//                   return Center(
//                     child: DragTarget<int>(
//                       onAcceptWithDetails: (details) {
//                         onDrop(index, details.data);
//                       },
//                       builder: (context, candidateData, rejectedData) {
//                         final isHovering = candidateData.isNotEmpty;
//                         final filled = holeFilled[index];

//                         return KeyedSubtree(
//                           key: holeKeys[index],
//                           child: AnimatedScale(
//                             scale: isHovering ? 1.08 : 1.0,
//                             duration: const Duration(milliseconds: 120),
//                             child: filled
//                                 ? _PegInHole3D(color: colors[index])
//                                 : _Hole3D(
//                                     color: colors[index],
//                                     isHovering: isHovering,
//                                   ),
//                           ),
//                         );
//                       },
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _Hole3D extends StatelessWidget {
//   final Color color;
//   final bool isHovering;

//   const _Hole3D({
//     required this.color,
//     required this.isHovering,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 74,
//       height: 74,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: const Color(0xFF8A5D32),
//         border: Border.all(
//           color: isHovering ? Colors.white : color.withOpacity(0.85),
//           width: isHovering ? 5 : 4,
//         ),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x99000000),
//             blurRadius: 8,
//             offset: Offset(0, 5),
//             spreadRadius: -1,
//           ),
//           BoxShadow(
//             color: Color(0x55FFFFFF),
//             blurRadius: 4,
//             offset: Offset(-2, -2),
//           ),
//         ],
//       ),
//       child: Center(
//         child: Container(
//           width: 44,
//           height: 44,
//           decoration: const BoxDecoration(
//             shape: BoxShape.circle,
//             color: Color(0xFF5A351A),
//             boxShadow: [
//               BoxShadow(
//                 color: Color(0x99000000),
//                 blurRadius: 8,
//                 offset: Offset(0, 3),
//                 spreadRadius: 1,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _PegInHole3D extends StatelessWidget {
//   final Color color;

//   const _PegInHole3D({required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       alignment: Alignment.center,
//       clipBehavior: Clip.none,
//       children: [
//         _Hole3D(
//           color: color,
//           isHovering: false,
//         ),
//         Positioned(
//           top: -54,
//           child: _Peg3D(
//             color: color,
//             width: 46,
//             height: 108,
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _Peg3D extends StatelessWidget {
//   final Color color;
//   final double width;
//   final double height;

//   const _Peg3D({
//     required this.color,
//     required this.width,
//     required this.height,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: width,
//       height: height,
//       child: CustomPaint(
//         painter: _PegPainter(color: color),
//       ),
//     );
//   }
// }

// class _PegPainter extends CustomPainter {
//   final Color color;

//   _PegPainter({required this.color});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final bodyRect = Rect.fromLTWH(
//       size.width * 0.16,
//       size.height * 0.12,
//       size.width * 0.68,
//       size.height * 0.78,
//     );

//     final shadowPaint = Paint()
//       ..color = Colors.black.withOpacity(0.28)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         bodyRect.shift(const Offset(4, 5)),
//         Radius.circular(size.width * 0.34),
//       ),
//       shadowPaint,
//     );

//     final bodyPaint = Paint()
//       ..shader = LinearGradient(
//         begin: Alignment.centerLeft,
//         end: Alignment.centerRight,
//         colors: [
//           color.withOpacity(0.75),
//           color,
//           color.withOpacity(0.58),
//         ],
//       ).createShader(bodyRect);

//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         bodyRect,
//         Radius.circular(size.width * 0.34),
//       ),
//       bodyPaint,
//     );

//     final topRect = Rect.fromLTWH(
//       bodyRect.left,
//       size.height * 0.04,
//       bodyRect.width,
//       size.height * 0.22,
//     );

//     canvas.drawOval(
//       topRect,
//       Paint()
//         ..shader = RadialGradient(
//           center: const Alignment(-0.35, -0.45),
//           radius: 0.9,
//           colors: [
//             Colors.white.withOpacity(0.82),
//             color,
//             color.withOpacity(0.72),
//           ],
//         ).createShader(topRect),
//     );

//     canvas.drawOval(
//       topRect,
//       Paint()
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 2
//         ..color = Colors.white.withOpacity(0.35),
//     );

//     final highlight = Paint()
//       ..color = Colors.white.withOpacity(0.35)
//       ..strokeWidth = 4
//       ..strokeCap = StrokeCap.round;

//     canvas.drawLine(
//       Offset(bodyRect.left + bodyRect.width * 0.25, bodyRect.top + 12),
//       Offset(bodyRect.left + bodyRect.width * 0.25, bodyRect.bottom - 12),
//       highlight,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant _PegPainter oldDelegate) {
//     return oldDelegate.color != color;
//   }
// }

// class _WoodGrainPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final linePaint = Paint()
//       ..color = const Color(0xFFD8B477).withOpacity(0.45)
//       ..strokeWidth = 2
//       ..strokeCap = StrokeCap.round;

//     for (var i = 0; i < 9; i++) {
//       final y = size.height * (0.12 + i * 0.09);
//       final path = Path()
//         ..moveTo(size.width * 0.05, y)
//         ..quadraticBezierTo(
//           size.width * 0.35,
//           y + (i.isEven ? 8 : -8),
//           size.width * 0.65,
//           y,
//         )
//         ..quadraticBezierTo(
//           size.width * 0.82,
//           y + (i.isEven ? -5 : 5),
//           size.width * 0.95,
//           y,
//         );

//       canvas.drawPath(path, linePaint);
//     }

//     final edgePaint = Paint()
//       ..color = const Color(0xFFB98E55).withOpacity(0.5)
//       ..strokeWidth = 4;

//     canvas.drawLine(
//       Offset(0, size.height - 8),
//       Offset(size.width, size.height - 8),
//       edgePaint,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant _WoodGrainPainter oldDelegate) => false;
// }








// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// import '../../../core/audio/audio_service.dart';
// import '../../../core/audio/sfx_player.dart';
// import '../../../core/constants/app_strings_si.dart';
// import '../../../core/constants/asset_paths.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../domain/entities/models.dart';
// import '../../widgets/activity_scaffold.dart';
// import '../activity_launcher.dart';

/// Peg Board — 3D wooden board style.
/// Nursery = 2 colours.
/// School Readiness = 5 colours.
class PegBoardScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;

  const PegBoardScreen({
    super.key,
    required this.activity,
    this.next,
  });

  @override
  State<PegBoardScreen> createState() => _PegBoardScreenState();
}

class _PegBoardScreenState extends State<PegBoardScreen>
    with SingleTickerProviderStateMixin, ActivityCompletion {
  @override
  Activity get activity => widget.activity;

  @override
  Activity? get next => widget.next;

  late final int _count;
  late final List<Color> _colors;
  late final List<bool> _holeFilled;
  late final List<bool> _pegUsed;
  late final List<GlobalKey> _holeKeys;
  late final List<GlobalKey> _pegKeys;

  final GlobalKey _demoAreaKey = GlobalKey();
  late final AnimationController _demoController;

  bool _hintDemoReady = false;
  bool _demoFinished = true;
  int _demoStepIndex = 0;
  _DemoPath? _demoPath;

  bool get _isDemoPlaying => _hintDemoReady && !_demoFinished;

  List<int> get _demoPegIndexes => [
        for (var i = 0; i < _holeFilled.length; i++)
          if (!_holeFilled[i]) i,
      ];

  final List<Color> _pegColors = const [
    Color(0xFFE53935), // red
    Color(0xFF1E88E5), // blue
    Color(0xFFFDD835), // yellow
    Color(0xFF43A047), // green
    Color(0xFFFF7043), // orange
    Color(0xFF8E24AA), // purple
    Color(0xFF00ACC1), // cyan
  ];

  @override
  void initState() {
    super.initState();

    final requested = (widget.activity.config['pegs'] as int?) ?? 2;
    _count = requested.clamp(1, 7);

    _colors = _pegColors.take(_count).toList();
    _holeFilled = List<bool>.filled(_count, false);
    _pegUsed = List<bool>.filled(_count, false);
    _holeKeys = List<GlobalKey>.generate(_count, (_) => GlobalKey());
    _pegKeys = List<GlobalKey>.generate(_count, (_) => GlobalKey());
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _demoController.dispose();
    super.dispose();
  }

  bool get _allDone => !_holeFilled.contains(false);

  void _startHintDemoAfterIntro() {
    if (_hintDemoReady || !mounted) return;

    setState(() {
      _hintDemoReady = true;
      _demoFinished = false;
      _demoStepIndex = 0;
      _demoPath = null;
    });

    _playNextDemoStep();
  }

  void _playNextDemoStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _demoFinished) return;

      final demoPegs = _demoPegIndexes;
      if (_demoStepIndex >= demoPegs.length) {
        setState(() {
          _demoFinished = true;
          _demoPath = null;
        });
        return;
      }

      final path = _demoPathForPeg(demoPegs[_demoStepIndex]);
      if (path == null) {
        setState(() => _demoStepIndex++);
        _playNextDemoStep();
        return;
      }

      setState(() => _demoPath = path);
      _demoController.forward(from: 0).whenComplete(() {
        if (!mounted || _demoFinished) return;
        setState(() => _demoStepIndex++);
        _playNextDemoStep();
      });
    });
  }

  _DemoPath? _demoPathForPeg(int demoIndex) {
    if (demoIndex < 0 || demoIndex >= _pegKeys.length) return null;

    final start = _centerOf(_pegKeys[demoIndex]);
    final end = _centerOf(_holeKeys[demoIndex]);

    if (start == null || end == null) return null;
    return _DemoPath(start: start, end: end);
  }

  Offset? _centerOf(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    final areaObject = _demoAreaKey.currentContext?.findRenderObject();

    if (renderObject is! RenderBox || areaObject is! RenderBox) return null;
    if (!renderObject.hasSize || !areaObject.hasSize) return null;

    final globalCenter = renderObject.localToGlobal(
      renderObject.size.center(Offset.zero),
    );
    return areaObject.globalToLocal(globalCenter);
  }

  void _drop(int holeIndex, int pegIndex) {
    if (_isDemoPlaying || _holeFilled[holeIndex]) return;

    if (holeIndex == pegIndex) {
      HapticFeedback.lightImpact();

      setState(() {
        _holeFilled[holeIndex] = true;
        _pegUsed[pegIndex] = true;
      });

      AudioService.instance.say('හරි!');

      if (_allDone) {
        Future.delayed(
          const Duration(milliseconds: 400),
          () => finishActivity(stars: 3, accuracy: 1.0),
        );
      }
    } else {
      HapticFeedback.mediumImpact();
      SfxPlayer.playOnce('audio/wrong.mp3');
      AudioService.instance.say(Str.trySlowly);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow1,
      onHint: () => AudioService.instance.say(
        'චූටි පැටියෝ, පාට ඇණය අල්ලලා ඒ පාටට ගැලපෙන සිදුරට දමමු.',
      ),
      onIntroComplete: _startHintDemoAfterIntro,
      body: Stack(
        key: _demoAreaKey,
        children: [
          AbsorbPointer(
            absorbing: _isDemoPlaying,
            child: Column(
              children: [
                const SizedBox(height: 14),

                Expanded(
                  flex: 7,
                  child: Center(
                    child: _WoodenPegBoard(
                      count: _count,
                      colors: _colors,
                      holeFilled: _holeFilled,
                      holeKeys: _holeKeys,
                      onDrop: _drop,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  flex: 2,
                  child: Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 18,
                      runSpacing: 14,
                      children: [
                        for (var i = 0; i < _count; i++)
                          if (!_pegUsed[i])
                            KeyedSubtree(
                              key: _pegKeys[i],
                              child: Draggable<int>(
                                data: i,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: _Peg3D(
                                    color: _colors[i],
                                    width: 54,
                                    height: 118,
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.25,
                                  child: _Peg3D(
                                    color: _colors[i],
                                    width: 46,
                                    height: 96,
                                  ),
                                ),
                                child: _Peg3D(
                                  color: _colors[i],
                                  width: 46,
                                  height: 96,
                                ),
                              ),
                            )
                          else
                            const SizedBox(width: 46, height: 96),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),
              ],
            ),
          ),
          if (_isDemoPlaying && _demoPath != null)
            Positioned.fill(
              child: _DemoHintOverlay(
                animation: _demoController,
                start: _demoPath!.start,
                end: _demoPath!.end,
                color: AppColors.sun,
              ),
            ),
        ],
      ),
    );
  }
}

class _DemoPath {
  final Offset start;
  final Offset end;

  const _DemoPath({required this.start, required this.end});
}

class _DemoHintOverlay extends StatelessWidget {
  final Animation<double> animation;
  final Offset start;
  final Offset end;
  final Color color;

  const _DemoHintOverlay({
    required this.animation,
    required this.start,
    required this.end,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final progress = Curves.easeInOut.transform(
            animation.value.clamp(0.0, 1.0).toDouble(),
          );
          final finger = Offset.lerp(start, end, progress) ?? end;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DemoHintPainter(
                    start: start,
                    end: end,
                    finger: finger,
                    progress: progress,
                    color: color,
                  ),
                ),
              ),
              Positioned(
                left: finger.dx - 28,
                top: finger.dy - 28,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.touch_app_rounded,
                    color: color,
                    size: 34,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DemoHintPainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final Offset finger;
  final double progress;
  final Color color;

  const _DemoHintPainter({
    required this.start,
    required this.end,
    required this.finger,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = progress < 0.5 ? progress * 2 : (1 - progress) * 2;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    final strongGlowPaint = Paint()
      ..color = color.withOpacity(0.42)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(start, 34 + (pulse * 8), glowPaint);
    canvas.drawCircle(end, 38 + (pulse * 10), strongGlowPaint);

    final pathPaint = Paint()
      ..color = color.withOpacity(0.95)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, finger, pathPaint);

    final whitePaint = Paint()
      ..color = Colors.white.withOpacity(0.88)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, finger, whitePaint);
  }

  @override
  bool shouldRepaint(covariant _DemoHintPainter oldDelegate) {
    return oldDelegate.start != start ||
        oldDelegate.end != end ||
        oldDelegate.finger != finger ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}

class _WoodenPegBoard extends StatelessWidget {
  final int count;
  final List<Color> colors;
  final List<bool> holeFilled;
  final List<GlobalKey> holeKeys;
  final void Function(int holeIndex, int pegIndex) onDrop;

  const _WoodenPegBoard({
    required this.count,
    required this.colors,
    required this.holeFilled,
    required this.holeKeys,
    required this.onDrop,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: count >= 7 ? 0.95 : 1.18,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(-0.10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
            decoration: BoxDecoration(
              color: const Color(0xFFE8C990),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFD0A968),
                width: 4,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 18,
                  offset: Offset(0, 16),
                ),
                BoxShadow(
                  color: Color(0x33FFFFFF),
                  blurRadius: 8,
                  offset: Offset(-5, -5),
                ),
              ],
            ),
            child: CustomPaint(
              painter: _WoodGrainPainter(),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: count,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count <= 2 ? 2 : 3,
                  mainAxisSpacing: count >= 7 ? 18 : 26,
                  crossAxisSpacing: 26,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  return Center(
                    child: DragTarget<int>(
                      onAcceptWithDetails: (details) {
                        onDrop(index, details.data);
                      },
                      builder: (context, candidateData, rejectedData) {
                        final isHovering = candidateData.isNotEmpty;
                        final filled = holeFilled[index];

                        return KeyedSubtree(
                          key: holeKeys[index],
                          child: AnimatedScale(
                            scale: isHovering ? 1.08 : 1.0,
                            duration: const Duration(milliseconds: 120),
                            child: filled
                                ? _PegInHole3D(color: colors[index])
                                : _Hole3D(
                                    color: colors[index],
                                    isHovering: isHovering,
                                  ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hole3D extends StatelessWidget {
  final Color color;
  final bool isHovering;

  const _Hole3D({
    required this.color,
    required this.isHovering,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF8A5D32),
        border: Border.all(
          color: isHovering ? Colors.white : color.withOpacity(0.85),
          width: isHovering ? 5 : 4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 8,
            offset: Offset(0, 5),
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Color(0x55FFFFFF),
            blurRadius: 4,
            offset: Offset(-2, -2),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF5A351A),
            boxShadow: [
              BoxShadow(
                color: Color(0x99000000),
                blurRadius: 8,
                offset: Offset(0, 3),
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PegInHole3D extends StatelessWidget {
  final Color color;

  const _PegInHole3D({required this.color});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        _Hole3D(
          color: color,
          isHovering: false,
        ),
        Positioned(
          top: -54,
          child: _Peg3D(
            color: color,
            width: 46,
            height: 108,
          ),
        ),
      ],
    );
  }
}

class _Peg3D extends StatelessWidget {
  final Color color;
  final double width;
  final double height;

  const _Peg3D({
    required this.color,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PegPainter(color: color),
      ),
    );
  }
}

class _PegPainter extends CustomPainter {
  final Color color;

  _PegPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final bodyRect = Rect.fromLTWH(
      size.width * 0.16,
      size.height * 0.12,
      size.width * 0.68,
      size.height * 0.78,
    );

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bodyRect.shift(const Offset(4, 5)),
        Radius.circular(size.width * 0.34),
      ),
      shadowPaint,
    );

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          color.withOpacity(0.75),
          color,
          color.withOpacity(0.58),
        ],
      ).createShader(bodyRect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bodyRect,
        Radius.circular(size.width * 0.34),
      ),
      bodyPaint,
    );

    final topRect = Rect.fromLTWH(
      bodyRect.left,
      size.height * 0.04,
      bodyRect.width,
      size.height * 0.22,
    );

    canvas.drawOval(
      topRect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 0.9,
          colors: [
            Colors.white.withOpacity(0.82),
            color,
            color.withOpacity(0.72),
          ],
        ).createShader(topRect),
    );

    canvas.drawOval(
      topRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withOpacity(0.35),
    );

    final highlight = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(bodyRect.left + bodyRect.width * 0.25, bodyRect.top + 12),
      Offset(bodyRect.left + bodyRect.width * 0.25, bodyRect.bottom - 12),
      highlight,
    );
  }

  @override
  bool shouldRepaint(covariant _PegPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _WoodGrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFFD8B477).withOpacity(0.45)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 9; i++) {
      final y = size.height * (0.12 + i * 0.09);
      final path = Path()
        ..moveTo(size.width * 0.05, y)
        ..quadraticBezierTo(
          size.width * 0.35,
          y + (i.isEven ? 8 : -8),
          size.width * 0.65,
          y,
        )
        ..quadraticBezierTo(
          size.width * 0.82,
          y + (i.isEven ? -5 : 5),
          size.width * 0.95,
          y,
        );

      canvas.drawPath(path, linePaint);
    }

    final edgePaint = Paint()
      ..color = const Color(0xFFB98E55).withOpacity(0.5)
      ..strokeWidth = 4;

    canvas.drawLine(
      Offset(0, size.height - 8),
      Offset(size.width, size.height - 8),
      edgePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _WoodGrainPainter oldDelegate) => false;
}


