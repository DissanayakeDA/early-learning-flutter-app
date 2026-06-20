// import 'package:flutter/material.dart';
// import '../../../core/audio/audio_service.dart';
// import '../../../core/constants/app_strings_si.dart';
// import '../../../core/constants/asset_paths.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../domain/entities/models.dart';
// import '../../widgets/activity_scaffold.dart';
// import '../activity_launcher.dart';

// class _Stroke {
//   final List<Offset> points;
//   final Color color;
//   final double width;
//   _Stroke(this.points, this.color, this.width);
// }

// /// My Drawing Book (spec 4.13). Free expressive drawing. Children learn that
// /// marks can carry ideas. Saved drawings become portfolio evidence; the
// /// spoken prompt invites the child to talk about what they drew.
// class DrawingBookScreen extends StatefulWidget {
//   final Activity activity;
//   final Activity? next;
//   const DrawingBookScreen({super.key, required this.activity, this.next});

//   @override
//   State<DrawingBookScreen> createState() => _DrawingBookScreenState();
// }

// class _DrawingBookScreenState extends State<DrawingBookScreen> with ActivityCompletion {
//   @override
//   Activity get activity => widget.activity;
//   @override
//   Activity? get next => widget.next;

//   final List<_Stroke> _strokes = [];
//   Color _color = AppColors.berry;
//   double _width = 10;

//   @override
//   Widget build(BuildContext context) {
//     return ActivityScaffold(
//       activity: widget.activity,
//       backgroundAsset: Assets.meadow1,
//       onHint: () => AudioService.instance.say(Str.promptTellAboutDrawing),
//       body: Column(
//         children: [
//           Expanded(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(24),
//               child: Container(
//                 color: Colors.white,
//                 child: GestureDetector(
//                   onPanStart: (d) =>
//                       setState(() => _strokes.add(_Stroke([d.localPosition], _color, _width))),
//                   onPanUpdate: (d) => setState(() {
//                     if (_strokes.isNotEmpty) _strokes.last.points.add(d.localPosition);
//                   }),
//                   child: CustomPaint(
//                     painter: _DrawPainter(_strokes),
//                     size: Size.infinite,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//           // Palette + brush sizes.
//           Wrap(
//             alignment: WrapAlignment.center,
//             spacing: 10,
//             runSpacing: 8,
//             crossAxisAlignment: WrapCrossAlignment.center,
//             children: [
//               for (final col in [...AppColors.playful, Colors.black, Colors.white])
//                 GestureDetector(
//                   onTap: () => setState(() => _color = col),
//                   child: Container(
//                     width: _color == col ? 44 : 36,
//                     height: _color == col ? 44 : 36,
//                     decoration: BoxDecoration(
//                       color: col,
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                           color: _color == col ? AppColors.ink : Colors.black26,
//                           width: _color == col ? 4 : 2),
//                     ),
//                   ),
//                 ),
//               for (final w in [6.0, 12.0, 22.0])
//                 GestureDetector(
//                   onTap: () => setState(() => _width = w),
//                   child: Container(
//                     width: 40,
//                     height: 40,
//                     decoration: BoxDecoration(
//                       color: _width == w ? AppColors.grape : Colors.white,
//                       shape: BoxShape.circle,
//                       border: Border.all(color: AppColors.grape, width: 2),
//                     ),
//                     child: Center(
//                       child: Container(
//                         width: w,
//                         height: w,
//                         decoration: BoxDecoration(
//                             color: _width == w ? Colors.white : AppColors.grape,
//                             shape: BoxShape.circle),
//                       ),
//                     ),
//                   ),
//                 ),
//               _btn(Icons.undo_rounded, AppColors.sun,
//                   () => setState(() => _strokes.isNotEmpty ? _strokes.removeLast() : null)),
//               _btn(Icons.delete_outline_rounded, AppColors.berry,
//                   () => setState(_strokes.clear)),
//               _btn(Icons.check_rounded, AppColors.achieved, () {
//                 final stars = _strokes.length > 6 ? 3 : (_strokes.isNotEmpty ? 2 : 1);
//                 AudioService.instance.say(Str.promptTellAboutDrawing);
//                 finishActivity(stars: stars);
//               }),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _btn(IconData i, Color c, VoidCallback onTap) => GestureDetector(
//         onTap: onTap,
//         child: Container(
//           width: 44,
//           height: 44,
//           decoration: BoxDecoration(color: c, shape: BoxShape.circle),
//           child: Icon(i, color: Colors.white, size: 24),
//         ),
//       );
// }

// class _DrawPainter extends CustomPainter {
//   final List<_Stroke> strokes;
//   _DrawPainter(this.strokes);

//   @override
//   void paint(Canvas canvas, Size size) {
//     for (final s in strokes) {
//       final paint = Paint()
//         ..color = s.color
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = s.width
//         ..strokeCap = StrokeCap.round
//         ..strokeJoin = StrokeJoin.round;
//       if (s.points.length == 1) {
//         canvas.drawCircle(s.points.first, s.width / 2, Paint()..color = s.color);
//         continue;
//       }
//       final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
//       for (final p in s.points.skip(1)) {
//         path.lineTo(p.dx, p.dy);
//       }
//       canvas.drawPath(path, paint);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _DrawPainter old) => true;
// }


// new one


import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizer.dart';
import '../../../domain/entities/models.dart';
import '../../../domain/entities/enums.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

// pubspec.yaml වලට මේවා add කරන්න:
// gal: ^2.3.0   (හෝ image_gallery_saver_plus)
// path_provider: ^2.1.0

class _Stroke {
  final List<Offset> points;
  final Color color;
  final double width;
  _Stroke(this.points, this.color, this.width);
}

/// My Drawing Book (spec 4.13). Free expressive drawing. Children learn that
/// marks can carry ideas. Saved drawings become portfolio evidence; the
/// spoken prompt invites the child to talk about what they drew.
class DrawingBookScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  const DrawingBookScreen({super.key, required this.activity, this.next});

  @override
  State<DrawingBookScreen> createState() => _DrawingBookScreenState();
}

class _DrawingBookScreenState extends State<DrawingBookScreen> with ActivityCompletion {
  @override
  Activity get activity => widget.activity;
  @override
  Activity? get next => widget.next;

  final List<_Stroke> _strokes = [];
  Color _color = AppColors.berry;
  double _width = 10;

  // Canvas එක image එකක් විදිහට අල්ලගන්න key එක
  final GlobalKey _canvasKey = GlobalKey();
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow1,
      onHint: () => AudioService.instance.say(Str.promptTellAboutDrawing),
      body: Column(
        children: [
          // ---------- වර්ණ තීරුව (උඩින්) ----------
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (final col in [...AppColors.playful, Colors.black, Colors.white])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _color = col),
                        child: Container(
                          width: _color == col ? 48 : 40,
                          height: _color == col ? 48 : 40,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == col ? AppColors.ink : Colors.black26,
                              width: _color == col ? 4 : 2,
                            ),
                            boxShadow: _color == col
                                ? [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ---------- අඳින කැන්වස් එක ----------
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: RepaintBoundary(
                key: _canvasKey,
                child: Container(
                  color: Colors.white,
                  child: GestureDetector(
                    onPanStart: (d) => setState(
                        () => _strokes.add(_Stroke([d.localPosition], _color, _width))),
                    onPanUpdate: (d) => setState(() {
                      if (_strokes.isNotEmpty) _strokes.last.points.add(d.localPosition);
                    }),
                    child: CustomPaint(
                      painter: _DrawPainter(_strokes),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ---------- Tools තීරුව (පහළින්) ----------
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Brush size buttons
                for (final w in [6.0, 12.0, 22.0])
                  GestureDetector(
                    onTap: () => setState(() => _width = w),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _width == w ? AppColors.grape : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.grape, width: 2),
                      ),
                      child: Center(
                        child: Container(
                          width: w,
                          height: w,
                          decoration: BoxDecoration(
                            color: _width == w ? Colors.white : AppColors.grape,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Undo
                _btn(
                  Icons.undo_rounded,
                  AppColors.sun,
                  () => setState(() => _strokes.isNotEmpty ? _strokes.removeLast() : null),
                ),

                // Clear all
                _btn(
                  Icons.delete_outline_rounded,
                  AppColors.berry,
                  () => setState(_strokes.clear),
                ),

                // Save / Download image
                _btn(
                  Icons.download_rounded,
                  AppColors.skyBlue,
                  _isSaving ? null : _saveDrawing,
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),

                // Done / finish activity
                _btn(
                  Icons.check_rounded,
                  AppColors.achieved,
                  () {
                    final stars = _strokes.length > 6 ? 3 : (_strokes.isNotEmpty ? 2 : 1);
                    AudioService.instance.say(Str.promptTellAboutDrawing);
                    finishActivity(stars: stars);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// කැන්වස් එක PNG image එකක් විදිහට device gallery එකට save කරයි.
  Future<void> _saveDrawing() async {
    if (_strokes.isEmpty) {
      _showSnack(AppLocalizer.currentLanguage == AppLanguage.tamil ? 'முதலில் ஏதாவது வரை! 🎨' : 'කලින් මොකක් හරි අඳින්න! 🎨');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final boundary =
          _canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      // Higher resolution image සඳහා pixelRatio වැඩි කරයි
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        _showSnack(AppLocalizer.currentLanguage == AppLanguage.tamil ? 'படத்தை சேமிக்க முடியவில்லை 😔' : 'Image save කරන්න බැරි වුණා 😔');
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // --- gal package එක use කරලා gallery එකට save කිරීම ---
      // pubspec.yaml: gal: ^2.3.0
      //
      // import 'package:gal/gal.dart';
      // await Gal.putImageBytes(pngBytes, name: 'my_drawing_${DateTime.now().millisecondsSinceEpoch}');

      // Demo / placeholder save (uncomment සහ adjust කරගන්න):
      await _saveToGallery(pngBytes);

      _showSnack(AppLocalizer.currentLanguage == AppLanguage.tamil ? 'படம் சேமிக்கப்பட்டது! 🎉' : 'චිත්‍රය save උනා! 🎉');
    } catch (e) {
      _showSnack(AppLocalizer.currentLanguage == AppLanguage.tamil ? 'சேமிக்க முடியவில்லை: $e' : 'Save කරන්න බැරි වුණා: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Gallery save logic. `gal` package එක pubspec එකට add කරලා
  /// උඩ comment කරපු import එක uncomment කරන්න.
  Future<void> _saveToGallery(Uint8List pngBytes) async {
    // ----- gal package version -----
    // import 'package:gal/gal.dart';
    // await Gal.putImageBytes(
    //   pngBytes,
    //   name: 'drawing_${DateTime.now().millisecondsSinceEpoch}',
    // );

    // ----- image_gallery_saver_plus version -----
    // import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
    // await ImageGallerySaverPlus.saveImage(
    //   pngBytes,
    //   name: 'drawing_${DateTime.now().millisecondsSinceEpoch}',
    // );

    // ⚠️ Above import comments uncomment කරලා, dependency
    // pubspec.yaml වල add කරාම මේ method එක ක්‍රියාත්මක වෙයි.
    debugPrint('PNG bytes ready (${pngBytes.length} bytes) — gallery save package එක add කරන්න.');
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _btn(IconData icon, Color color, VoidCallback? onTap, {Widget? child}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: onTap == null ? color.withOpacity(0.5) : color,
            shape: BoxShape.circle,
          ),
          child: Center(child: child ?? Icon(icon, color: Colors.white, size: 24)),
        ),
      );
}

class _DrawPainter extends CustomPainter {
  final List<_Stroke> strokes;
  _DrawPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (s.points.length == 1) {
        canvas.drawCircle(s.points.first, s.width / 2, Paint()..color = s.color);
        continue;
      }
      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (final p in s.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawPainter old) => true;
}