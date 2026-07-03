import 'dart:math' as math;

import 'package:flutter/material.dart';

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

// ── Arc chart (donut + pie) ───────────────────────────────────────────────────
/// An animated, tappable arc chart. With [holeRatio] > 0 it renders as a donut
/// (with a value in the middle); with [holeRatio] == 0 it renders as a pie.
///
/// Tapping a slice — or its legend row — selects it: the slice grows / explodes
/// and the centre (donut) updates to that slice's value. Tapping again clears.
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
    duration: const Duration(milliseconds: 850),
  )..forward();

  int? _selected;

  double get _total =>
      widget.data.fold<double>(0, (sum, d) => sum + d.value);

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

  void _handleTap(Offset local) {
    final size = widget.diameter;
    final center = Offset(size / 2, size / 2);
    final v = local - center;
    final dist = v.distance;
    final radius = size / 2;
    if (dist > radius) return;
    if (widget.holeRatio > 0 && dist < radius * widget.holeRatio) {
      setState(() => _selected = null);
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
        setState(() => _selected = _selected == i ? null : i);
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
            style: const TextStyle(color: Color(0xFF9AA8A3), fontSize: 13),
          ),
        ),
      );
    }

    final sel = _selected;
    final centerValue =
        sel != null ? _fmt(widget.data[sel].value) : widget.centerValue;
    final centerLabel = sel != null ? widget.data[sel].label : widget.centerLabel;

    final chart = GestureDetector(
      onTapUp: (d) => _handleTap(d.localPosition),
      child: SizedBox(
        width: widget.diameter,
        height: widget.diameter,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(widget.diameter),
                  painter: _ArcPainter(
                    data: widget.data,
                    total: total,
                    progress: Curves.easeOutCubic.transform(_ctrl.value),
                    holeRatio: widget.holeRatio,
                    selectedIndex: _selected,
                  ),
                ),
                if (isDonut)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        centerValue,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: sel != null
                              ? widget.data[sel].color
                              : const Color(0xFF18302A),
                        ),
                      ),
                      if (centerLabel.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            centerLabel,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7C77),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );

    final legend = _Legend(
      data: widget.data,
      total: total,
      selected: _selected,
      onTap: (i) => setState(() => _selected = _selected == i ? null : i),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Side-by-side when there's room; stacked on very narrow widths.
        if (constraints.maxWidth < 320) {
          return Column(
            children: [
              chart,
              const SizedBox(height: 14),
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
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: active ? 1 : 0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: datum.color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  datum.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
                    color: const Color(0xFF18302A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_fmt(datum.value)}  •  ${percent.round()}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7C77),
                ),
              ),
            ],
          ),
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

    double start = -math.pi / 2;
    for (var i = 0; i < data.length; i++) {
      if (data[i].value <= 0) continue;
      final sweep = data[i].value / total * 2 * math.pi * progress;
      final selected = selectedIndex == i;
      final dimmed = selectedIndex != null && !selected;
      final color =
          dimmed ? data[i].color.withValues(alpha: 0.30) : data[i].color;

      if (isDonut) {
        final paint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? band + 9 : band
          ..strokeCap = StrokeCap.butt;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: midRadius),
          start,
          sweep,
          false,
          paint,
        );
      } else {
        final mid = start + sweep / 2;
        final explode = selected ? 9.0 : 0.0;
        final c = center + Offset(math.cos(mid), math.sin(mid)) * explode;
        final path = Path()
          ..moveTo(c.dx, c.dy)
          ..arcTo(
            Rect.fromCircle(center: c, radius: radius - 4),
            start,
            sweep,
            false,
          )
          ..close();
        canvas.drawPath(path, Paint()..color = color);
      }
      start += sweep;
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

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            widget.emptyHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9AA8A3), fontSize: 13),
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
            onTap: () =>
                setState(() => _selected = _selected == i ? null : i),
          ),
      ],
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
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    datum.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: const Color(0xFF18302A),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${datum.value.round()}%',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: datum.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Container(
                height: 13,
                color: const Color(0xFFEDF1F0),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: frac.toDouble()),
                  duration: Duration(milliseconds: 650 + order * 90),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: v == 0 ? 0.0001 : v,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              datum.color.withValues(alpha: 0.78),
                              datum.color,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: (selected && datum.detail != null)
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        datum.detail!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7C77),
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
