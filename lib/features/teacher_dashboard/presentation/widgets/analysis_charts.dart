import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One slice / bar in a chart: a label, a numeric value and a colour.
/// [detail] is an optional secondary line shown when the datum is selected.
class ChartDatum {
  const ChartDatum({
    required this.label,
    required this.value,
    required this.color,
    this.detail,
  });

  final String label;
  final double value;
  final Color color;
  final String? detail;
}

// ── Shared palette ────────────────────────────────────────────────────────────
const _ink = Color(0xFF18302A);
const _inkSoft = Color(0xFF6B7C77);
const _muted = Color(0xFF9AA8A3);
const _track = Color(0xFFEDF1F0);

// ── Arc chart (donut + pie) ───────────────────────────────────────────────────
/// An animated, tappable arc chart. With [holeRatio] > 0 it renders as a donut
/// (with a value in the middle); with [holeRatio] == 0 it renders as a pie.
///
/// Slices are drawn as separated, glowing segments. Tapping a slice — or its
/// legend row — selects it: the slice thickens / lifts and lights up, and the
/// centre (donut) morphs to that slice's value. Tapping again clears.
class ArcChart extends StatefulWidget {
  const ArcChart({
    super.key,
    required this.data,
    this.holeRatio = 0.62,
    this.diameter = 158,
    this.centerValue = '',
    this.centerLabel = '',
    this.emptyHint = 'No data yet • දත්ත නැත',
  });

  final List<ChartDatum> data;
  final double holeRatio;
  final double diameter;
  final String centerValue;
  final String centerLabel;
  final String emptyHint;

  @override
  State<ArcChart> createState() => _ArcChartState();
}

class _ArcChartState extends State<ArcChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  int? _selected;

  double get _total => widget.data.fold<double>(0, (sum, d) => sum + d.value);

  @override
  void didUpdateWidget(covariant ArcChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameValues(oldWidget.data, widget.data)) {
      _selected = null;
      _ctrl.forward(from: 0);
    }
  }

  bool _sameValues(List<ChartDatum> a, List<ChartDatum> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value || a[i].label != b[i].label) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _select(int? i) {
    if (_selected == i) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = i);
  }

  void _handleTap(Offset local) {
    final size = widget.diameter;
    final center = Offset(size / 2, size / 2);
    final v = local - center;
    final dist = v.distance;
    final radius = size / 2;
    if (dist > radius) return;
    if (widget.holeRatio > 0 && dist < radius * widget.holeRatio) {
      _select(null);
      return;
    }
    final total = _total;
    if (total <= 0) return;
    var angle = math.atan2(v.dy, v.dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    double acc = 0;
    for (var i = 0; i < widget.data.length; i++) {
      final sweep = widget.data[i].value / total * 2 * math.pi;
      if (angle >= acc && angle < acc + sweep) {
        _select(_selected == i ? null : i);
        return;
      }
      acc += sweep;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _total;
    final isDonut = widget.holeRatio > 0;

    if (total <= 0) {
      return SizedBox(
        height: widget.diameter,
        child: Center(
          child: Text(
            widget.emptyHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
        ),
      );
    }

    final sel = _selected;
    final centerValue =
        sel != null ? _fmt(widget.data[sel].value) : widget.centerValue;
    final centerLabel =
        sel != null ? widget.data[sel].label : widget.centerLabel;
    final centerColor = sel != null ? widget.data[sel].color : _ink;

    final chart = GestureDetector(
      onTapUp: (d) => _handleTap(d.localPosition),
      child: SizedBox(
        width: widget.diameter,
        height: widget.diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                size: Size.square(widget.diameter),
                painter: _ArcPainter(
                  data: widget.data,
                  total: total,
                  progress: Curves.easeOutCubic.transform(_ctrl.value),
                  holeRatio: widget.holeRatio,
                  selectedIndex: _selected,
                ),
              ),
            ),
            if (isDonut)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.82, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey('$centerValue|$centerLabel'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerValue,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: centerColor,
                      ),
                    ),
                    if (centerLabel.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          centerLabel,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: _inkSoft,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    final legend = _Legend(
      data: widget.data,
      total: total,
      selected: _selected,
      onTap: (i) => _select(_selected == i ? null : i),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Stack sooner on phone widths so the legend can keep readable labels.
        if (constraints.maxWidth < 430) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: chart),
              const SizedBox(height: 16),
              legend,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            chart,
            const SizedBox(width: 18),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

class _Legend extends StatelessWidget {
  const _Legend({
    required this.data,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final List<ChartDatum> data;
  final double total;
  final int? selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < data.length; i++)
          _LegendRow(
            datum: data[i],
            percent: total > 0 ? data[i].value / total * 100 : 0,
            active: selected == null || selected == i,
            highlighted: selected == i,
            onTap: () => onTap(i),
          ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.datum,
    required this.percent,
    required this.active,
    required this.highlighted,
    required this.onTap,
  });

  final ChartDatum datum;
  final double percent;
  final bool active;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
            decoration: BoxDecoration(
              color: highlighted
                  ? datum.color.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: active ? 1 : 0.42,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: datum.color,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: highlighted
                              ? [
                                  BoxShadow(
                                    color: datum.color.withValues(alpha: 0.55),
                                    blurRadius: 7,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          datum.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                highlighted ? FontWeight.w800 : FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _fmt(datum.value),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                          ),
                          Text(
                            '${percent.round()}%',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: _inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  _MiniBar(color: datum.color, fraction: percent / 100),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    child: highlighted && datum.detail != null
                        ? Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Text(
                              datum.detail!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                                color: _inkSoft,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A thin proportion bar under each legend row, so the split reads at a glance.
class _MiniBar extends StatelessWidget {
  const _MiniBar({required this.color, required this.fraction});

  final Color color;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: _track)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: v <= 0 ? 0.0001 : v,
                  child: ColoredBox(color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.data,
    required this.total,
    required this.progress,
    required this.holeRatio,
    required this.selectedIndex,
  });

  final List<ChartDatum> data;
  final double total;
  final double progress;
  final double holeRatio;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final isDonut = holeRatio > 0;
    final band = radius * (1 - holeRatio);
    final midRadius = radius - band / 2;

    final visible = data.where((d) => d.value > 0).length;
    // Small breathing space between segments — clearer, more modern read.
    final gap = visible > 1 ? (isDonut ? 0.055 : 0.03) : 0.0;

    if (isDonut) {
      // Faint full ring so the gaps read as intentional separators.
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: midRadius),
        -math.pi / 2,
        2 * math.pi,
        false,
        Paint()
          ..color = const Color(0xFFEFF3F2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = band,
      );
    }

    double start = -math.pi / 2;
    for (var i = 0; i < data.length; i++) {
      if (data[i].value <= 0) continue;
      final fullSweep = data[i].value / total * 2 * math.pi * progress;
      final selected = selectedIndex == i;
      final dimmed = selectedIndex != null && !selected;
      final color =
          dimmed ? data[i].color.withValues(alpha: 0.26) : data[i].color;

      if (isDonut) {
        final segStart = start + gap / 2;
        final sweep = math.max(0.0, fullSweep - gap);
        final rect = Rect.fromCircle(center: center, radius: midRadius);
        if (selected) {
          canvas.drawArc(
            rect,
            segStart,
            sweep,
            false,
            Paint()
              ..color = color.withValues(alpha: 0.55)
              ..style = PaintingStyle.stroke
              ..strokeWidth = band + 12
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
          );
        }
        canvas.drawArc(
          rect,
          segStart,
          sweep,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = selected ? band + 8 : band,
        );
      } else {
        final mid = start + fullSweep / 2;
        final explode = selected ? 10.0 : 0.0;
        final c = center + Offset(math.cos(mid), math.sin(mid)) * explode;
        final r = radius - 4;
        // A single 100% slice sweeps a full circle. Path.arcTo with a 2π sweep
        // collapses to an empty path in Skia (start == end point), so the pie
        // would draw nothing — draw a plain filled disc for that case instead.
        if (fullSweep >= 2 * math.pi - 1e-4) {
          if (selected) {
            canvas.drawCircle(
              c,
              r,
              Paint()
                ..color = color.withValues(alpha: 0.5)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
            );
          }
          canvas.drawCircle(c, r, Paint()..color = color);
          start += fullSweep;
          continue;
        }
        final path = Path()
          ..moveTo(c.dx, c.dy)
          ..arcTo(
            Rect.fromCircle(center: c, radius: r),
            start,
            fullSweep,
            false,
          )
          ..close();
        if (selected) {
          canvas.drawPath(
            path,
            Paint()
              ..color = color.withValues(alpha: 0.5)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
          );
        }
        canvas.drawPath(path, Paint()..color = color);
        // White seams between slices for a crisp, segmented look.
        if (gap > 0) {
          canvas.drawPath(
            path,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..strokeJoin = StrokeJoin.round,
          );
        }
      }
      start += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) =>
      old.progress != progress ||
      old.selectedIndex != selectedIndex ||
      old.data != data ||
      old.total != total;
}

// ── Horizontal bar chart ──────────────────────────────────────────────────────
/// An animated, tappable horizontal bar chart. Each [ChartDatum.value] is a
/// percentage (0–[maxValue]); [detail] is shown beneath a bar when selected.
/// A quarter-scale grid sits behind every bar so values read at a glance.
class HBarChart extends StatefulWidget {
  const HBarChart({
    super.key,
    required this.data,
    this.maxValue = 100,
    this.emptyHint = 'No tracked activities yet • තවම ක්‍රියාකාරකම් නැත',
  });

  final List<ChartDatum> data;
  final double maxValue;
  final String emptyHint;

  @override
  State<HBarChart> createState() => _HBarChartState();
}

class _HBarChartState extends State<HBarChart> {
  int? _selected;

  void _select(int i) {
    HapticFeedback.selectionClick();
    setState(() => _selected = _selected == i ? null : i);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            widget.emptyHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < widget.data.length; i++)
          _Bar(
            datum: widget.data[i],
            maxValue: widget.maxValue,
            order: i,
            selected: _selected == i,
            onTap: () => _select(i),
          ),
        const _ScaleRuler(),
      ],
    );
  }
}

/// 0 / 50 / 100 baseline aligned to the bar tracks.
class _ScaleRuler extends StatelessWidget {
  const _ScaleRuler();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      color: _muted,
    );
    return const Padding(
      padding: EdgeInsets.only(top: 4, left: 10, right: 10),
      child: Row(
        children: [
          Text('0%', style: style),
          Expanded(child: Center(child: Text('50%', style: style))),
          Text('100%', style: style),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.datum,
    required this.maxValue,
    required this.order,
    required this.selected,
    required this.onTap,
  });

  final ChartDatum datum;
  final double maxValue;
  final int order;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frac = (maxValue > 0 ? datum.value / maxValue : 0).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
              color: selected
                  ? datum.color.withValues(alpha: 0.06)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? datum.color.withValues(alpha: 0.22)
                    : Colors.transparent,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        datum.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: _ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: selected
                            ? datum.color
                            : datum.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${datum.value.round()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : datum.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 14,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: const CustomPaint(painter: _BarTrackPainter()),
                        ),
                      ),
                      Positioned.fill(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: frac.toDouble()),
                          duration: Duration(milliseconds: 700 + order * 90),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, __) => Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: v <= 0 ? 0.0001 : v,
                              child: _BarFill(
                                  color: datum.color, selected: selected),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  child: (selected && datum.detail != null)
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            datum.detail!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _inkSoft,
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The gradient fill with a soft glow and a bright node marking the value.
class _BarFill extends StatelessWidget {
  const _BarFill({required this.color, required this.selected});

  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.72), color],
        ),
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: selected ? 0.55 : 0.36),
            blurRadius: selected ? 11 : 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Transform.translate(
          offset: const Offset(2, 0),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Track background with faint quarter-marks (25 / 50 / 75%).
class _BarTrackPainter extends CustomPainter {
  const _BarTrackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _track);
    final tick = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 1.4;
    for (final f in const [0.25, 0.5, 0.75]) {
      final x = size.width * f;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), tick);
    }
  }

  @override
  bool shouldRepaint(covariant _BarTrackPainter old) => false;
}
