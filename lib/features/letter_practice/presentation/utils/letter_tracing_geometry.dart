import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../data/models/sinhala_letter_model.dart';

/// A single sampled point along the writing path, expressed in board (screen)
/// space and tagged with how far along the whole letter it sits.
class TracingSample {
  const TracingSample({
    required this.point,
    required this.distance,
    required this.contour,
    required this.strokeIndex,
  });

  /// Position in board-local coordinates.
  final Offset point;

  /// Cumulative arc-length from the very start of the letter.
  final double distance;

  /// Index of the contour (sub-path) this point belongs to. Points from
  /// different contours must not be connected by a line.
  final int contour;

  /// Index of the source stroke in the letter model.
  final int strokeIndex;
}

/// Pre-computed, board-space geometry for a letter: the writing path fitted to
/// the board plus an ordered list of samples used for both the demo animation
/// and live hit-testing.
class LetterTracingGeometry {
  const LetterTracingGeometry({
    required this.samples,
    required this.totalLength,
    required this.boardSize,
  });

  final List<TracingSample> samples;
  final double totalLength;
  final double boardSize;

  bool get isEmpty => samples.isEmpty || totalLength <= 0;

  /// Builds geometry for [letter] fitted into a square board of [boardSize].
  ///
  /// Returns an empty geometry when the letter has no usable stroke paths.
  static LetterTracingGeometry build({
    required SinhalaLetterModel letter,
    required double boardSize,
    double sampleStep = 3.0,
  }) {
    final rawPaths = <int, Path>{};
    for (var i = 0; i < letter.strokes.length; i++) {
      final stroke = letter.strokes[i];
      if (!stroke.hasPath) {
        continue;
      }
      try {
        rawPaths[i] = parseSvgPathData(stroke.svgPath);
      } catch (_) {
        // Ignore malformed stroke data.
      }
    }

    if (rawPaths.isEmpty) {
      return LetterTracingGeometry(
        samples: const [],
        totalLength: 0,
        boardSize: boardSize,
      );
    }

    // Union bounds across every stroke so the whole letter is fitted nicely
    // (the source paths only occupy a small corner of the declared canvas).
    Rect? bounds;
    for (final path in rawPaths.values) {
      final b = path.getBounds();
      bounds = bounds == null ? b : bounds.expandToInclude(b);
    }
    final letterBounds = bounds!;

    final padding = boardSize * 0.16;
    final available = boardSize - padding * 2;
    final rawSpan =
        letterBounds.longestSide == 0 ? 1.0 : letterBounds.longestSide;
    final scale = available / rawSpan;

    // Centre the scaled letter inside the board.
    final scaledWidth = letterBounds.width * scale;
    final scaledHeight = letterBounds.height * scale;
    final dx = (boardSize - scaledWidth) / 2 - letterBounds.left * scale;
    final dy = (boardSize - scaledHeight) / 2 - letterBounds.top * scale;

    // Column-major 4x4 transform: scale by [scale] then translate by (dx, dy).
    final matrix = Float64List(16);
    matrix[0] = scale; // m00
    matrix[5] = scale; // m11
    matrix[10] = 1; // m22
    matrix[12] = dx; // m30 (translate x)
    matrix[13] = dy; // m31 (translate y)
    matrix[15] = 1; // m33

    final samples = <TracingSample>[];
    var cumulative = 0.0;
    var contourIndex = 0;

    for (final entry in rawPaths.entries) {
      final strokeIndex = entry.key;
      final boardPath = entry.value.transform(matrix);

      for (final metric in boardPath.computeMetrics()) {
        final length = metric.length;
        if (length <= 0) {
          continue;
        }

        var d = 0.0;
        while (d < length) {
          final tangent = metric.getTangentForOffset(d);
          if (tangent != null) {
            samples.add(
              TracingSample(
                point: tangent.position,
                distance: cumulative + d,
                contour: contourIndex,
                strokeIndex: strokeIndex,
              ),
            );
          }
          d += sampleStep;
        }

        // Always capture the exact contour end point.
        final endTangent = metric.getTangentForOffset(length);
        if (endTangent != null) {
          samples.add(
            TracingSample(
              point: endTangent.position,
              distance: cumulative + length,
              contour: contourIndex,
              strokeIndex: strokeIndex,
            ),
          );
        }

        cumulative += length;
        contourIndex++;
      }
    }

    return LetterTracingGeometry(
      samples: samples,
      totalLength: cumulative,
      boardSize: boardSize,
    );
  }

  /// Finds the sample nearest to [point] (board space). Returns null when the
  /// geometry is empty.
  ({TracingSample sample, double distance})? nearestSample(Offset point) {
    return nearestSampleInRange(point, from: 0, to: double.infinity);
  }

  /// Finds the sample nearest to [point] (board space) among only the samples
  /// whose cumulative arc-length lies within [from]..[to].
  ///
  /// Restricting the search to a window around the child's current progress is
  /// what stops the trace from "jumping" onto a far-away part of the path that
  /// merely happens to sit physically close — for example where a letter loops
  /// back over itself. Without this, overlapping strands would let progress
  /// teleport forward, auto-filling untraced ink and ending early.
  ({TracingSample sample, double distance})? nearestSampleInRange(
    Offset point, {
    required double from,
    required double to,
  }) {
    TracingSample? best;
    var bestDistanceSq = double.infinity;

    for (final sample in samples) {
      if (sample.distance < from || sample.distance > to) {
        continue;
      }
      final dx = sample.point.dx - point.dx;
      final dy = sample.point.dy - point.dy;
      final distSq = dx * dx + dy * dy;
      if (distSq < bestDistanceSq) {
        bestDistanceSq = distSq;
        best = sample;
      }
    }

    if (best == null) {
      return null;
    }

    return (sample: best, distance: math.sqrt(bestDistanceSq));
  }
}
