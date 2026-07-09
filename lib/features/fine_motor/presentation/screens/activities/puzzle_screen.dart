import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

/// Puzzle Corner
/// Play Store-ready picture puzzle:
/// - Supports 4, 16, 25, 36 pieces.
/// - Uses separated piece assets when config['pieceAssets'] is available.
/// - Falls back to runtime crop from config['image'] when piece assets are missing.
/// - Shows a faded full-picture guide on the board.
/// - Shows jigsaw-style cut lines on the board.
/// - Correct pieces snap into their matching slot.
class PuzzleScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;

  const PuzzleScreen({
    super.key,
    required this.activity,
    this.next,
  });

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> with ActivityCompletion {
  @override
  Activity get activity => widget.activity;

  @override
  Activity? get next => widget.next;

  late final int _pieces;
  late final int _cols;
  late final int _rows;
  late final String _image;
  late final List<String> _pieceAssets;

  late final List<int> _trayOrder;
  late final List<bool> _placed;

  static const double _boardBorderWidth = 5.0;
  static const double _boardInnerPadding = 5.0;

  @override
  void initState() {
    super.initState();

    final configPieces = widget.activity.config['pieces'];
    _pieces = configPieces is int && configPieces > 0 ? configPieces : 4;

    _image = (widget.activity.config['image'] as String?) ?? Assets.panda;

    final configCols = widget.activity.config['cols'];
    final configRows = widget.activity.config['rows'];

    if (configCols is int &&
        configRows is int &&
        configCols > 0 &&
        configRows > 0 &&
        configCols * configRows == _pieces) {
      _cols = configCols;
      _rows = configRows;
    } else {
      final grid = _gridForPieces(_pieces);
      _cols = grid.$1;
      _rows = grid.$2;
    }

    final rawPieceAssets = widget.activity.config['pieceAssets'];

    _pieceAssets =
        rawPieceAssets is List<String> && rawPieceAssets.length == _pieces
            ? rawPieceAssets
            : const <String>[];

    _placed = List.filled(_pieces, false);

    _trayOrder = List.generate(_pieces, (i) => i)
      ..shuffle(
        math.Random(DateTime.now().millisecondsSinceEpoch),
      );
  }

  /// Creates the most natural puzzle grid.
  /// 4 -> 2x2, 16 -> 4x4, 25 -> 5x5, 36 -> 6x6.
  (int, int) _gridForPieces(int pieces) {
    final root = math.sqrt(pieces).round();

    if (root * root == pieces) {
      return (root, root);
    }

    for (int rows = math.sqrt(pieces).floor(); rows >= 1; rows--) {
      if (pieces % rows == 0) {
        return (pieces ~/ rows, rows);
      }
    }

    return (2, 2);
  }

  bool get _solved => !_placed.contains(false);

  void _drop(int slot, int piece) {
    if (_placed[slot]) return;

    if (slot == piece) {
      setState(() {
        _placed[slot] = true;
        _trayOrder.remove(piece);
      });

      AudioService.instance.say('හරි!');

      if (_solved) {
        Future.delayed(const Duration(milliseconds: 450), () {
          if (!mounted) return;

          finishActivity(
            stars: 3,
            accuracy: 1.0,
          );
        });
      }
    } else {
      AudioService.instance.say(Str.trySlowly);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      body: LayoutBuilder(
        builder: (context, c) {
          final maxW = math.max(100.0, c.maxWidth - 28);
          final maxBoardH = math.max(150.0, c.maxHeight * 0.50);
          final aspect = _cols / _rows;

          double boardW = math.min(maxW, maxBoardH * aspect);
          double boardH = boardW / aspect;

          if (boardH > maxBoardH) {
            boardH = maxBoardH;
            boardW = boardH * aspect;
          }

          // The board Container insets its child by both the decoration
          // border (auto) and the explicit inner Padding below, so the slot
          // grid must subtract both to avoid overflowing the board.
          const boardInset = (_boardBorderWidth + _boardInnerPadding) * 2;
          final innerBoardW = boardW - boardInset;
          final innerBoardH = boardH - boardInset;

          final pieceW = innerBoardW / _cols;
          final pieceH = innerBoardH / _rows;

          final largePuzzle = _pieces >= 16;
          final veryLargePuzzle = _pieces >= 25;

          final trayPieceW = _trayPieceWidth(
            boardPieceW: pieceW,
            largePuzzle: largePuzzle,
            veryLargePuzzle: veryLargePuzzle,
          );

          final trayPieceH = trayPieceW * (pieceH / pieceW);

          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              children: [
                _buildBoard(
                  boardW,
                  boardH,
                  pieceW,
                  pieceH,
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: _buildTray(
                      trayPieceW,
                      trayPieceH,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  double _trayPieceWidth({
    required double boardPieceW,
    required bool largePuzzle,
    required bool veryLargePuzzle,
  }) {
    if (veryLargePuzzle) {
      return math.min(
        58.0,
        math.max(42.0, boardPieceW * 0.92),
      );
    }

    if (largePuzzle) {
      return math.min(
        72.0,
        math.max(48.0, boardPieceW * 0.88),
      );
    }

    return math.min(
      112.0,
      math.max(68.0, boardPieceW * 0.92),
    );
  }

  Widget _buildBoard(
    double boardW,
    double boardH,
    double pieceW,
    double pieceH,
  ) {
    return Container(
      width: boardW,
      height: boardH,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.86),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white,
          width: _boardBorderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(_boardInnerPadding),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: 0.26,
              child: Image(
                image: AppAssets.image(_image),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                filterQuality: FilterQuality.high,
              ),
            ),

            Column(
              children: [
                for (int r = 0; r < _rows; r++)
                  Row(
                    children: [
                      for (int col = 0; col < _cols; col++)
                        _slot(
                          r * _cols + col,
                          pieceW,
                          pieceH,
                        ),
                    ],
                  ),
              ],
            ),

            IgnorePointer(
              child: CustomPaint(
                painter: _PuzzleBoardPainter(
                  cols: _cols,
                  rows: _rows,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTray(
    double pieceW,
    double pieceH,
  ) {
    final compact = _pieces >= 16;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: AppColors.berryDeep.withOpacity(0.84),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.55),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Wrap(
        spacing: compact ? 8 : 14,
        runSpacing: compact ? 8 : 14,
        alignment: WrapAlignment.center,
        children: [
          for (final p in _trayOrder)
            Draggable<int>(
              data: p,
              maxSimultaneousDrags: 1,
              feedback: Material(
                color: Colors.transparent,
                child: _pieceCard(
                  p,
                  pieceW * 1.10,
                  pieceH * 1.10,
                  placed: false,
                  dragging: true,
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.25,
                child: _pieceCard(
                  p,
                  pieceW,
                  pieceH,
                  placed: false,
                ),
              ),
              child: Transform.rotate(
                angle: _angleFor(p),
                child: _pieceCard(
                  p,
                  pieceW,
                  pieceH,
                  placed: false,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _slot(
    int index,
    double w,
    double h,
  ) {
    return SizedBox(
      width: w,
      height: h,
      child: DragTarget<int>(
        onWillAcceptWithDetails: (_) => !_placed[index],
        onAcceptWithDetails: (details) => _drop(index, details.data),
        builder: (context, candidateData, rejectedData) {
          final hoveringPiece =
              candidateData.isNotEmpty ? candidateData.first : null;

          final isHover = hoveringPiece != null;
          final isCorrectHover = hoveringPiece == index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: isHover
                  ? isCorrectHover
                      ? AppColors.achieved.withOpacity(0.22)
                      : Colors.redAccent.withOpacity(0.12)
                  : Colors.transparent,
              border: isHover
                  ? Border.all(
                      color: isCorrectHover
                          ? AppColors.achieved
                          : Colors.redAccent,
                      width: 3,
                    )
                  : null,
            ),
            child: _placed[index]
                ? _placedPiece(
                    index,
                    w,
                    h,
                  )
                : _emptySlotIcon(
                    w,
                    h,
                  ),
          );
        },
      ),
    );
  }

  Widget _emptySlotIcon(
    double w,
    double h,
  ) {
    if (_pieces > 8) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Icon(
        Icons.extension_rounded,
        size: math.min(w, h) * 0.26,
        color: Colors.white.withOpacity(0.38),
      ),
    );
  }

  Widget _placedPiece(
    int index,
    double w,
    double h,
  ) {
    return SizedBox(
      width: w,
      height: h,
      child: _pieceImage(
        index,
        w,
        h,
      ),
    );
  }

  Widget _pieceCard(
    int index,
    double w,
    double h, {
    required bool placed,
    bool dragging = false,
  }) {
    if (placed) {
      return _placedPiece(
        index,
        w,
        h,
      );
    }

    return AnimatedScale(
      scale: dragging ? 1.06 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            PhysicalShape(
              clipper: _PuzzlePieceClipper(
                index: index,
                cols: _cols,
                rows: _rows,
              ),
              clipBehavior: Clip.antiAlias,
              elevation: dragging ? 10 : 6,
              color: Colors.white,
              shadowColor: Colors.black.withOpacity(0.45),
              child: SizedBox(
                width: w,
                height: h,
                child: _pieceImage(
                  index,
                  w,
                  h,
                ),
              ),
            ),

            IgnorePointer(
              child: CustomPaint(
                painter: _PuzzlePieceBorderPainter(
                  index: index,
                  cols: _cols,
                  rows: _rows,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pieceImage(
    int index,
    double w,
    double h,
  ) {
    if (_pieceAssets.length == _pieces) {
      return Image(
        image: AppAssets.image(_pieceAssets[index]),
        width: w,
        height: h,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
      );
    }

    return _croppedImage(
      index,
      w,
      h,
    );
  }

  Widget _croppedImage(
    int index,
    double w,
    double h,
  ) {
    final r = index ~/ _cols;
    final col = index % _cols;

    return ClipRect(
      child: Transform.translate(
        offset: Offset(
          -col * w,
          -r * h,
        ),
        child: SizedBox(
          width: w * _cols,
          height: h * _rows,
          child: Image(
            image: AppAssets.image(_image),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }

  double _angleFor(int index) {
    final value = (index % 5) - 2;
    return value * 0.045;
  }
}

Path _buildPuzzlePiecePath({
  required Size size,
  required int index,
  required int cols,
  required int rows,
}) {
  final w = size.width;
  final h = size.height;

  final row = index ~/ cols;
  final col = index % cols;
  final bump = math.min(w, h) * 0.18;

  final path = Path()..moveTo(0, 0);

  // Top edge.
  if (row == 0) {
    path.lineTo(w, 0);
  } else {
    final dir = ((row + col) % 2 == 0) ? 1.0 : -1.0;

    path.lineTo(w * 0.35, 0);
    path.cubicTo(
      w * 0.38,
      dir * bump,
      w * 0.62,
      dir * bump,
      w * 0.65,
      0,
    );
    path.lineTo(w, 0);
  }

  // Right edge.
  if (col == cols - 1) {
    path.lineTo(w, h);
  } else {
    final dir = ((row + col) % 2 == 0) ? -1.0 : 1.0;

    path.lineTo(w, h * 0.35);
    path.cubicTo(
      w + dir * bump,
      h * 0.38,
      w + dir * bump,
      h * 0.62,
      w,
      h * 0.65,
    );
    path.lineTo(w, h);
  }

  // Bottom edge.
  if (row == rows - 1) {
    path.lineTo(0, h);
  } else {
    final dir = ((row + col) % 2 == 0) ? -1.0 : 1.0;

    path.lineTo(w * 0.65, h);
    path.cubicTo(
      w * 0.62,
      h + dir * bump,
      w * 0.38,
      h + dir * bump,
      w * 0.35,
      h,
    );
    path.lineTo(0, h);
  }

  // Left edge.
  if (col == 0) {
    path.lineTo(0, 0);
  } else {
    final dir = ((row + col) % 2 == 0) ? 1.0 : -1.0;

    path.lineTo(0, h * 0.65);
    path.cubicTo(
      dir * bump,
      h * 0.62,
      dir * bump,
      h * 0.38,
      0,
      h * 0.35,
    );
    path.lineTo(0, 0);
  }

  path.close();
  return path;
}

class _PuzzlePieceClipper extends CustomClipper<Path> {
  final int index;
  final int cols;
  final int rows;

  const _PuzzlePieceClipper({
    required this.index,
    required this.cols,
    required this.rows,
  });

  @override
  Path getClip(Size size) {
    return _buildPuzzlePiecePath(
      size: size,
      index: index,
      cols: cols,
      rows: rows,
    );
  }

  @override
  bool shouldReclip(covariant _PuzzlePieceClipper oldClipper) {
    return oldClipper.index != index ||
        oldClipper.cols != cols ||
        oldClipper.rows != rows;
  }
}

class _PuzzlePieceBorderPainter extends CustomPainter {
  final int index;
  final int cols;
  final int rows;

  const _PuzzlePieceBorderPainter({
    required this.index,
    required this.cols,
    required this.rows,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final path = _buildPuzzlePiecePath(
      size: size,
      index: index,
      cols: cols,
      rows: rows,
    );

    final darkPaint = Paint()
      ..color = Colors.black.withOpacity(0.20)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final lightPaint = Paint()
      ..color = Colors.white.withOpacity(0.90)
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, darkPaint);
    canvas.drawPath(path, lightPaint);
  }

  @override
  bool shouldRepaint(covariant _PuzzlePieceBorderPainter oldDelegate) {
    return oldDelegate.index != index ||
        oldDelegate.cols != cols ||
        oldDelegate.rows != rows;
  }
}

class _PuzzleBoardPainter extends CustomPainter {
  final int cols;
  final int rows;

  const _PuzzleBoardPainter({
    required this.cols,
    required this.rows,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.88)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final bump = math.min(cellW, cellH) * 0.18;

    for (int c = 1; c < cols; c++) {
      final x = cellW * c;
      final path = Path()..moveTo(x, 0);

      for (int r = 0; r < rows; r++) {
        final y0 = cellH * r;
        final y1 = cellH * (r + 1);
        final dir = ((r + c) % 2 == 0) ? 1.0 : -1.0;

        path.lineTo(
          x,
          y0 + cellH * 0.35,
        );

        path.cubicTo(
          x + dir * bump,
          y0 + cellH * 0.38,
          x + dir * bump,
          y0 + cellH * 0.62,
          x,
          y0 + cellH * 0.65,
        );

        path.lineTo(
          x,
          y1,
        );
      }

      canvas.drawPath(path, shadowPaint);
      canvas.drawPath(path, linePaint);
    }

    for (int r = 1; r < rows; r++) {
      final y = cellH * r;
      final path = Path()..moveTo(0, y);

      for (int c = 0; c < cols; c++) {
        final x0 = cellW * c;
        final x1 = cellW * (c + 1);
        final dir = ((r + c) % 2 == 0) ? 1.0 : -1.0;

        path.lineTo(
          x0 + cellW * 0.35,
          y,
        );

        path.cubicTo(
          x0 + cellW * 0.38,
          y + dir * bump,
          x0 + cellW * 0.62,
          y + dir * bump,
          x0 + cellW * 0.65,
          y,
        );

        path.lineTo(
          x1,
          y,
        );
      }

      canvas.drawPath(path, shadowPaint);
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PuzzleBoardPainter oldDelegate) {
    return oldDelegate.cols != cols || oldDelegate.rows != rows;
  }
}

