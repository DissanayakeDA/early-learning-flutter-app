import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../../widgets/blinking_button.dart';
import '../activity_launcher.dart';

class ColouringScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;

  const ColouringScreen({
    super.key,
    required this.activity,
    this.next,
  });

  @override
  State<ColouringScreen> createState() => _ColouringScreenState();
}

class _ColouringScreenState extends State<ColouringScreen>
    with ActivityCompletion {
  static const String _jsonAssetPath = 'assets/data/colour_control_paths.json';

  @override
  Activity get activity => widget.activity;

  @override
  Activity? get next => widget.next;

  late final String scene;
  late final Future<void> _loadFuture;

  _ColouringArtwork? _artwork;

  Color selectedColor = AppColors.berry;

  bool _isPreparingMask = false;
  bool _maskReady = false;

  Size _canvasSize = Size.zero;
  int _maskWidth = 0;
  int _maskHeight = 0;

  Uint8List? _boundaryMask;
  Uint8List? _outsideMask;
  Uint8List? _fillableMask;
  Uint8List? _colourPixels;
  ui.Image? _colourImage;

  int _fillablePixelCount = 0;
  int _colouredPixelCount = 0;

  @override
  void initState() {
    super.initState();
    scene = (widget.activity.config['scene'] as String?) ?? 'beach_ball';
    _loadFuture = _loadArtwork();
  }

  String get prompt {
    switch (scene) {
      case 'fruit':
        return 'පළතුරු ඇතුළේ පාට කරමු.';
      case 'house':
        return 'ගෙදර කොටස් ඇතුළේ පාට කරමු.';
      case 'flower':
        return 'මල් ඇතුළේ පාට කරමු.';
      case 'butterfly':
        return 'සමනලයා ඇතුළේ පාට කරමු.';
      case 'vehicle':
        return 'මෝටර් රථය ඇතුළේ පාට කරමු.';
      case 'beach_ball':
      default:
        return 'බෝලය ඇතුළේ පාට කරමු.';
    }
  }

  Future<void> _loadArtwork() async {
    final text = await AppAssets.loadString(_jsonAssetPath);
    final decoded = jsonDecode(text) as Map<String, dynamic>;
    final items = decoded['colouringPaths'] as List<dynamic>;

    Map<String, dynamic>? selected;

    for (final item in items) {
      final map = item as Map<String, dynamic>;
      if (map['id'] == scene) {
        selected = map;
        break;
      }
    }

    selected ??= items.first as Map<String, dynamic>;

    _artwork = _ColouringArtwork.fromJson(selected);
  }

  void _ensureMaskPrepared(Size size) {
    if (_artwork == null || size.width <= 0 || size.height <= 0) return;

    final targetWidth = size.width.round().clamp(240, 900);
    final targetHeight = size.height.round().clamp(240, 900);

    // Color palette එක select කරනකොට setState වෙනවා.
    // ඒ වෙලාවේ canvas size පොඩ්ඩක් වෙනස් වුණත් old colours reset කරන්න එපා.
    if (_maskReady && _colourPixels != null && _colourImage != null) {
      final widthDiff = (_maskWidth - targetWidth).abs();
      final heightDiff = (_maskHeight - targetHeight).abs();

      // Palette selected/unselected animation නිසා වෙන පොඩි size changes ignore කරන්න.
      if (widthDiff <= 20 && heightDiff <= 20) {
        _canvasSize = size;
        return;
      }

      // Filled pixels තියෙනවා නම් orientation/large resize එකක් නොවෙයි නම් reset නොකරන්න.
      if (_colouredPixelCount > 0 && widthDiff <= 80 && heightDiff <= 80) {
        _canvasSize = size;
        return;
      }
    }

    if (_maskReady &&
        _maskWidth == targetWidth &&
        _maskHeight == targetHeight) {
      return;
    }

    if (_isPreparingMask) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _prepareMasks(size);
    });
  }

  Future<void> _prepareMasks(Size size) async {
    final artwork = _artwork;
    if (artwork == null) return;

    setState(() {
      _isPreparingMask = true;
      _maskReady = false;
    });

    final width = size.width.round().clamp(240, 900);
    final height = size.height.round().clamp(240, 900);

    final maskImage = await _renderBoundaryImage(
      artwork: artwork,
      width: width,
      height: height,
    );

    final byteData = await maskImage.toByteData(format: ui.ImageByteFormat.rawRgba);
    maskImage.dispose();

    if (byteData == null) {
      if (!mounted) return;
      setState(() {
        _isPreparingMask = false;
      });
      return;
    }

    final raw = byteData.buffer.asUint8List();
    final boundary = Uint8List(width * height);

    for (int i = 0; i < boundary.length; i++) {
      final p = i * 4;
      final r = raw[p];
      final g = raw[p + 1];
      final b = raw[p + 2];
      final a = raw[p + 3];

      final brightness = (r + g + b) ~/ 3;
      if (a > 0 && brightness < 210) {
        boundary[i] = 1;
      }
    }

    final thickBoundary = _dilateBoundary(
      boundary,
      width,
      height,
      radius: 2,
    );

    final outside = _findOutsidePixels(
      thickBoundary,
      width,
      height,
    );

    final fillable = Uint8List(width * height);
    int fillableCount = 0;

    for (int i = 0; i < fillable.length; i++) {
      if (thickBoundary[i] == 0 && outside[i] == 0) {
        fillable[i] = 1;
        fillableCount++;
      }
    }

    final transparentPixels = Uint8List(width * height * 4);
    final image = await _rgbaToImage(transparentPixels, width, height);

    if (!mounted) {
      image.dispose();
      return;
    }

    _colourImage?.dispose();

    setState(() {
      _canvasSize = size;
      _maskWidth = width;
      _maskHeight = height;
      _boundaryMask = thickBoundary;
      _outsideMask = outside;
      _fillableMask = fillable;
      _colourPixels = transparentPixels;
      _colourImage = image;
      _fillablePixelCount = fillableCount;
      _colouredPixelCount = 0;
      _maskReady = true;
      _isPreparingMask = false;
    });
  }

  Future<ui.Image> _renderBoundaryImage({
    required _ColouringArtwork artwork,
    required int width,
    required int height,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final size = Size(width.toDouble(), height.toDouble());

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white,
    );

    final matrix = _viewBoxToCanvasMatrix(artwork.viewBox, size);

    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    for (final path in artwork.paths) {
      final canvasPath = path.transform(matrix);
      canvas.drawPath(canvasPath, paint);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    return image;
  }

  Uint8List _dilateBoundary(
    Uint8List source,
    int width,
    int height, {
    required int radius,
  }) {
    final output = Uint8List.fromList(source);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final index = y * width + x;
        if (source[index] != 1) continue;

        for (int dy = -radius; dy <= radius; dy++) {
          for (int dx = -radius; dx <= radius; dx++) {
            final nx = x + dx;
            final ny = y + dy;

            if (nx < 0 || ny < 0 || nx >= width || ny >= height) continue;

            output[ny * width + nx] = 1;
          }
        }
      }
    }

    return output;
  }

  Uint8List _findOutsidePixels(
    Uint8List boundary,
    int width,
    int height,
  ) {
    final outside = Uint8List(width * height);
    final queue = ListQueue<int>();

    void tryAdd(int x, int y) {
      if (x < 0 || y < 0 || x >= width || y >= height) return;

      final index = y * width + x;
      if (outside[index] == 1 || boundary[index] == 1) return;

      outside[index] = 1;
      queue.add(index);
    }

    for (int x = 0; x < width; x++) {
      tryAdd(x, 0);
      tryAdd(x, height - 1);
    }

    for (int y = 0; y < height; y++) {
      tryAdd(0, y);
      tryAdd(width - 1, y);
    }

    while (queue.isNotEmpty) {
      final index = queue.removeFirst();
      final x = index % width;
      final y = index ~/ width;

      tryAdd(x + 1, y);
      tryAdd(x - 1, y);
      tryAdd(x, y + 1);
      tryAdd(x, y - 1);
    }

    return outside;
  }

  Future<ui.Image> _rgbaToImage(
    Uint8List pixels,
    int width,
    int height,
  ) {
    final completer = Completer<ui.Image>();

    ui.decodeImageFromPixels(
      pixels,
      width,
      height,
      ui.PixelFormat.rgba8888,
      (ui.Image image) {
        completer.complete(image);
      },
    );

    return completer.future;
  }

  void _handleTap(Offset localPosition) {
    if (!_maskReady ||
        _fillableMask == null ||
        _colourPixels == null ||
        _canvasSize.width <= 0 ||
        _canvasSize.height <= 0) {
      AudioService.instance.say(prompt);
      return;
    }

    final x = ((localPosition.dx / _canvasSize.width) * _maskWidth)
        .floor()
        .clamp(0, _maskWidth - 1);

    final y = ((localPosition.dy / _canvasSize.height) * _maskHeight)
        .floor()
        .clamp(0, _maskHeight - 1);

    final start = y * _maskWidth + x;
    final fillable = _fillableMask!;

    if (fillable[start] != 1) {
      AudioService.instance.say('ඇතුළේ තැනක් අල්ලමු.');
      return;
    }

    _floodFillFrom(start);
  }

  Future<void> _floodFillFrom(int start) async {
    final fillable = _fillableMask;
    final pixels = _colourPixels;

    if (fillable == null || pixels == null) return;

    final visited = Uint8List(_maskWidth * _maskHeight);
    final queue = ListQueue<int>();

    queue.add(start);
    visited[start] = 1;

    final r = selectedColor.red;
    final g = selectedColor.green;
    final b = selectedColor.blue;
    const a = 220;

    int newlyColoured = 0;

    while (queue.isNotEmpty) {
      final index = queue.removeFirst();
      final p = index * 4;

      if (pixels[p + 3] == 0) {
        newlyColoured++;
      }

      pixels[p] = r;
      pixels[p + 1] = g;
      pixels[p + 2] = b;
      pixels[p + 3] = a;

      final x = index % _maskWidth;
      final y = index ~/ _maskWidth;

      void addNeighbour(int nx, int ny) {
        if (nx < 0 || ny < 0 || nx >= _maskWidth || ny >= _maskHeight) {
          return;
        }

        final ni = ny * _maskWidth + nx;

        if (visited[ni] == 1) return;
        if (fillable[ni] != 1) return;

        visited[ni] = 1;
        queue.add(ni);
      }

      addNeighbour(x + 1, y);
      addNeighbour(x - 1, y);
      addNeighbour(x, y + 1);
      addNeighbour(x, y - 1);
    }

    final newImage = await _rgbaToImage(pixels, _maskWidth, _maskHeight);

    if (!mounted) {
      newImage.dispose();
      return;
    }

    _colourImage?.dispose();

    setState(() {
      _colourImage = newImage;
      _colouredPixelCount += newlyColoured;
    });

    AudioService.instance.say('ලස්සනයි!');
  }

  void _finish() {
    final accuracy = _fillablePixelCount == 0
        ? 0.0
        : (_colouredPixelCount / _fillablePixelCount).clamp(0.0, 1.0);

    final stars = accuracy >= 0.65
        ? 3
        : accuracy >= 0.30
            ? 2
            : 1;

    finishActivity(stars: stars, accuracy: accuracy);
  }

  @override
  void dispose() {
    _colourImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.playful;

    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow1,
      onHint: () => AudioService.instance.say(prompt),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'colour_control_paths.json load error:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.red,
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState != ConnectionState.done ||
              _artwork == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );

                      _canvasSize = size;
                      _ensureMaskPrepared(size);

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) =>
                            _handleTap(details.localPosition),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(
                              painter: _ColouringBackgroundPainter(
                                scene: scene,
                              ),
                            ),

                            if (_colourImage != null)
                              RawImage(
                                image: _colourImage,
                                fit: BoxFit.fill,
                                filterQuality: FilterQuality.none,
                              ),

                            CustomPaint(
                              painter: _SvgArtworkPainter(
                                artwork: _artwork!,
                              ),
                            ),

                            if (_isPreparingMask)
                              Container(
                                color: Colors.white.withOpacity(0.50),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  for (final color in palette)
                    BlinkingButton(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = color;
                          });
                        },
                        child: SizedBox(
                          width: 58,
                          height: 58,
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: selectedColor == color ? 58 : 46,
                              height: selectedColor == color ? 58 : 46,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedColor == color
                                      ? Colors.white
                                      : Colors.white70,
                                  width: selectedColor == color ? 5 : 3,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  BlinkingButton(
                    child: GestureDetector(
                      onTap: _finish,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: AppColors.achieved,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ColouringArtwork {
  final String id;
  final Rect viewBox;
  final List<Path> paths;

  const _ColouringArtwork({
    required this.id,
    required this.viewBox,
    required this.paths,
  });

  factory _ColouringArtwork.fromJson(Map<String, dynamic> json) {
    final viewBoxMap = json['viewBox'] as Map<String, dynamic>;
    final strokes = json['strokes'] as List<dynamic>;

    final viewBox = Rect.fromLTWH(
      _toDouble(viewBoxMap['x']),
      _toDouble(viewBoxMap['y']),
      _toDouble(viewBoxMap['width']),
      _toDouble(viewBoxMap['height']),
    );

    final groupTransform =
        (json['groupTransform'] as String?) ?? '';

    final groupMatrix = _svgGroupTransformMatrix(groupTransform);

    final paths = <Path>[];

    for (final stroke in strokes) {
      final map = stroke as Map<String, dynamic>;
      final pathText = map['svgPath'] as String?;

      if (pathText == null || pathText.trim().isEmpty) continue;

      final path = parseSvgPathData(pathText).transform(groupMatrix);
      paths.add(path);
    }

    return _ColouringArtwork(
      id: json['id'] as String,
      viewBox: viewBox,
      paths: paths,
    );
  }
}

class _SvgArtworkPainter extends CustomPainter {
  final _ColouringArtwork artwork;

  _SvgArtworkPainter({
    required this.artwork,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final matrix = _viewBoxToCanvasMatrix(artwork.viewBox, size);

    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (final path in artwork.paths) {
      canvas.drawPath(path.transform(matrix), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SvgArtworkPainter oldDelegate) {
    return oldDelegate.artwork != artwork;
  }
}

class _ColouringBackgroundPainter extends CustomPainter {
  final String scene;

  _ColouringBackgroundPainter({
    required this.scene,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFCF4),
    );

    if (scene == 'vehicle') {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.62),
        Paint()..color = const Color(0xFFEAF9FF),
      );

      canvas.drawRect(
        Rect.fromLTWH(
          0,
          size.height * 0.72,
          size.width,
          size.height * 0.28,
        ),
        Paint()..color = const Color(0xFF686868),
      );

      canvas.drawLine(
        Offset(0, size.height * 0.86),
        Offset(size.width, size.height * 0.86),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 5,
      );
      return;
    }

    if (scene == 'fruit') {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.56),
        Paint()..color = const Color(0xFFFFF4DE),
      );

      canvas.drawRect(
        Rect.fromLTWH(
          0,
          size.height * 0.56,
          size.width,
          size.height * 0.44,
        ),
        Paint()..color = const Color(0xFFE9C89A),
      );
      return;
    }

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.62),
      Paint()..color = const Color(0xFFEAF9FF),
    );

    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.14),
      size.shortestSide * 0.055,
      Paint()..color = const Color(0xFFFFE28A),
    );

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height * 0.62,
        size.width,
        size.height * 0.38,
      ),
      Paint()..color = const Color(0xFFDFF7CB),
    );
  }

  @override
  bool shouldRepaint(covariant _ColouringBackgroundPainter oldDelegate) {
    return oldDelegate.scene != scene;
  }
}

double _toDouble(dynamic value) {
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.parse(value);
  return 0;
}

Float64List _svgGroupTransformMatrix(String transform) {
  double tx = 0;
  double ty = 0;
  double sx = 1;
  double sy = 1;

  final regex = RegExp(r'(translate|scale)\(([^)]*)\)');
  final matches = regex.allMatches(transform);

  for (final match in matches) {
    final type = match.group(1);
    final rawValues = match.group(2) ?? '';

    final values = rawValues
        .split(RegExp(r'[,\s]+'))
        .where((part) => part.trim().isNotEmpty)
        .map(double.parse)
        .toList();

    if (values.isEmpty) continue;

    if (type == 'translate') {
      tx = values[0];
      ty = values.length > 1 ? values[1] : 0;
    }

    if (type == 'scale') {
      sx = values[0];
      sy = values.length > 1 ? values[1] : sx;
    }
  }

  return Float64List.fromList([
    sx, 0, 0, 0,
    0, sy, 0, 0,
    0, 0, 1, 0,
    tx, ty, 0, 1,
  ]);
}

Float64List _viewBoxToCanvasMatrix(Rect viewBox, Size size) {
  final padding = math.max(8.0, size.shortestSide * 0.02);

  final availableWidth = math.max(1.0, size.width - padding * 2);
  final availableHeight = math.max(1.0, size.height - padding * 2);

  final scale = math.min(
    availableWidth / viewBox.width,
    availableHeight / viewBox.height,
  );

  final dx = (size.width - viewBox.width * scale) / 2 - viewBox.left * scale;
  final dy = (size.height - viewBox.height * scale) / 2 - viewBox.top * scale;

  return Float64List.fromList([
    scale, 0, 0, 0,
    0, scale, 0, 0,
    0, 0, 1, 0,
    dx, dy, 0, 1,
  ]);
}

