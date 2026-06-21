import 'package:flutter/material.dart';

/// A heart icon divided into [totalSegments] horizontal slices, filled red
/// from the bottom up based on [points] (10 points per segment).
class HeartProgressWidget extends StatelessWidget {
  const HeartProgressWidget({
    required this.points,
    this.totalSegments = 9,
    this.pointsPerSegment = 10,
    this.size = 64,
    super.key,
  });

  final int points;
  final int totalSegments;
  final int pointsPerSegment;
  final double size;

  @override
  Widget build(BuildContext context) {
    final filledSegments =
        (points / pointsPerSegment).floor().clamp(0, totalSegments);

    // Icons.favorite has ~12% padding at top/bottom inside its bounding box.
    // Map segment fraction into the icon's visible range (0.12 – 0.88) so the
    // fill aligns with the actual heart shape instead of the invisible padding.
    const double iconTop = 0.12;
    const double iconBottom = 0.88;
    const double visibleRange = iconBottom - iconTop;
    final double rawFraction = filledSegments / totalSegments;
    final double adjustedFraction =
        rawFraction == 0 ? 0 : rawFraction >= 1.0 ? 1.0 : iconTop + rawFraction * visibleRange;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Icon(Icons.favorite, size: size, color: const Color(0xFFE0E0E0)),
          ClipRect(
            clipper: _BottomFractionClipper(fraction: adjustedFraction),
            child: Icon(Icons.favorite,
                size: size, color: const Color(0xFFE53935)),
          ),
          for (var i = 1; i < totalSegments; i++)
            Positioned(
              top: size * (1 - (iconTop + (i / totalSegments) * visibleRange)) - 0.5,
              left: 0,
              right: 0,
              child: Container(
                  height: 1, color: Colors.white.withValues(alpha: 0.6)),
            ),
        ],
      ),
    );
  }
}

class _BottomFractionClipper extends CustomClipper<Rect> {
  _BottomFractionClipper({required this.fraction});

  final double fraction;

  @override
  Rect getClip(Size size) {
    final top = size.height * (1 - fraction);
    return Rect.fromLTWH(0, top, size.width, size.height * fraction);
  }

  @override
  bool shouldReclip(covariant _BottomFractionClipper oldClipper) {
    return oldClipper.fraction != fraction;
  }
}
