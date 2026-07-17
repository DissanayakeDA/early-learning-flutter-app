import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Time-series charts for the attendance/insights screens, in the same visual
// language as the analysis charts (thin marks, recessive grid, tap-to-select
// detail). All are self-contained CustomPaint widgets — no chart packages.

// ── Shared palette (matches analysis_charts.dart) ─────────────────────────────
const _ink = Color(0xFF18302A);
const _inkSoft = Color(0xFF6B7C77);
const _muted = Color(0xFF9AA8A3);
const _track = Color(0xFFEDF1F0);
const _grid = Color(0xFFE6ECEA);

/// One x-position on a time-series chart. [value] == null renders as a gap
/// (no data), which is different from 0. [detail] shows when selected.
class TrendPoint {
  const TrendPoint({
    required this.label,
    required this.value,
    this.detail,
  });

  /// Short x-axis label (e.g. "07/14" or "W3").
  final String label;
  final double? value;
  final String? detail;
}

String _fmtNum(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

// ── Trend line chart ──────────────────────────────────────────────────────────
/// An animated single-series line chart. Null values break the line into
/// segments (a gap week reads as "not marked", never as zero). Tapping a
/// point selects it and reveals its detail line under the chart.
class TrendLineChart extends StatefulWidget {
  const TrendLineChart({
    super.key,
    required this.data,
    required this.color,
    this.maxValue = 100,
    this.height = 170,
    this.unit = '%',
    this.emptyHint = 'No data yet • දත්ත නැත',
  });

  final List<TrendPoint> data;
  final Color color;
  final double maxValue;
  final double height;
  final String unit;
  final String emptyHint;

  @override
  State<TrendLineChart> createState() => _TrendLineChartState();
}

class _TrendLineChartState extends State<TrendLineChart> {
  int? _selected;

  bool get _hasData => widget.data.any((d) => d.value != null);

  void _handleTap(Offset local, Size size) {
    const leftPad = _TrendPainter.leftPad;
    final plotWidth = size.width - leftPad - _TrendPainter.rightPad;
    if (widget.data.isEmpty || plotWidth <= 0) return;
    final step = widget.data.length > 1
        ? plotWidth / (widget.data.length - 1)
        : plotWidth;
    int? best;
    double bestDist = double.infinity;
    for (var i = 0; i < widget.data.length; i++) {
      if (widget.data[i].value == null) continue;
      final x = leftPad + (widget.data.length > 1 ? step * i : plotWidth / 2);
      final d = (local.dx - x).abs();
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    if (best == null || bestDist > math.max(24, step / 2)) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = _selected == best ? null : best);
  }

  @override
  void didUpdateWidget(covariant TrendLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data.length != widget.data.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasData) {
      return SizedBox(
        height: widget.height,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapUp: (d) => _handleTap(
              d.localPosition,
              Size(constraints.maxWidth, widget.height),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (_, t, __) => CustomPaint(
                size: Size(constraints.maxWidth, widget.height),
                painter: _TrendPainter(
                  data: widget.data,
                  color: widget.color,
                  maxValue: widget.maxValue,
                  progress: t,
                  selected: _selected,
                  unit: widget.unit,
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: sel != null && widget.data[sel].value != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _SelectedDetail(
                    color: widget.color,
                    title:
                        '${widget.data[sel].label} — ${_fmtNum(widget.data[sel].value!)}${widget.unit}',
                    detail: widget.data[sel].detail,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.data,
    required this.color,
    required this.maxValue,
    required this.progress,
    required this.selected,
    required this.unit,
  });

  static const leftPad = 34.0;
  static const rightPad = 10.0;
  static const topPad = 8.0;
  static const bottomPad = 22.0;

  final List<TrendPoint> data;
  final Color color;
  final double maxValue;
  final double progress;
  final int? selected;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      leftPad,
      topPad,
      size.width - rightPad,
      size.height - bottomPad,
    );
    if (plot.width <= 0 || plot.height <= 0 || data.isEmpty) return;

    // Recessive grid: baseline + halves, with y labels in muted ink.
    final gridPaint = Paint()
      ..color = _grid
      ..strokeWidth = 1;
    for (final f in const [0.0, 0.5, 1.0]) {
      final y = plot.bottom - plot.height * f;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _text(
        canvas,
        '${_fmtNum(maxValue * f)}$unit',
        Offset(0, y - 6),
        const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _muted),
        maxWidth: leftPad - 6,
      );
    }

    final step = data.length > 1 ? plot.width / (data.length - 1) : 0.0;
    Offset pointAt(int i) {
      final x = data.length > 1 ? plot.left + step * i : plot.center.dx;
      final v = (data[i].value ?? 0).clamp(0, maxValue) * progress;
      final y = plot.bottom - plot.height * (maxValue > 0 ? v / maxValue : 0);
      return Offset(x, y);
    }

    // Sparse x labels: at most ~6, always the first and last.
    final every = math.max(1, (data.length / 6).ceil());
    for (var i = 0; i < data.length; i++) {
      if (i % every != 0 && i != data.length - 1) continue;
      final x = data.length > 1 ? plot.left + step * i : plot.center.dx;
      _text(
        canvas,
        data[i].label,
        Offset(x - 20, plot.bottom + 6),
        const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _muted),
        maxWidth: 40,
        align: TextAlign.center,
      );
    }

    // Line segments between consecutive non-null points; soft fill underneath.
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    Path? segment;
    Path? fill;
    double segStartX = 0;
    void flush(double endX) {
      if (segment == null) return;
      if (fill != null) {
        fill!
          ..lineTo(endX, plot.bottom)
          ..lineTo(segStartX, plot.bottom)
          ..close();
        canvas.drawPath(
          fill!,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0.0)],
            ).createShader(plot),
        );
      }
      canvas.drawPath(segment!, linePaint);
      segment = null;
      fill = null;
    }

    double lastX = plot.left;
    for (var i = 0; i < data.length; i++) {
      if (data[i].value == null) {
        flush(lastX);
        continue;
      }
      final p = pointAt(i);
      if (segment == null) {
        segment = Path()..moveTo(p.dx, p.dy);
        fill = Path()..moveTo(p.dx, p.dy);
        segStartX = p.dx;
      } else {
        segment!.lineTo(p.dx, p.dy);
        fill!.lineTo(p.dx, p.dy);
      }
      lastX = p.dx;
    }
    flush(lastX);

    // Markers on every real point; the selected one gets a ring + halo.
    for (var i = 0; i < data.length; i++) {
      if (data[i].value == null) continue;
      final p = pointAt(i);
      final isSel = selected == i;
      if (isSel) {
        canvas.drawCircle(
          p,
          11,
          Paint()..color = color.withValues(alpha: 0.18),
        );
      }
      canvas.drawCircle(p, isSel ? 5.5 : 4, Paint()..color = Colors.white);
      canvas.drawCircle(
        p,
        isSel ? 5.5 : 4,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    TextStyle style, {
    double maxWidth = 60,
    TextAlign align = TextAlign.left,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: align == TextAlign.center ? maxWidth : 0, maxWidth: maxWidth);
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.progress != progress ||
      old.selected != selected ||
      old.data != data ||
      old.color != color;
}

// ── Weekly vertical bar chart ─────────────────────────────────────────────────
/// Animated vertical bars for per-week counts. Bars have rounded data-ends and
/// a surface gap; only the peak bar is direct-labeled — tap any bar for its
/// exact value and detail.
class WeeklyBarChart extends StatefulWidget {
  const WeeklyBarChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 170,
    this.emptyHint = 'No data yet • දත්ත නැත',
  });

  final List<TrendPoint> data;
  final Color color;
  final double height;
  final String emptyHint;

  @override
  State<WeeklyBarChart> createState() => _WeeklyBarChartState();
}

class _WeeklyBarChartState extends State<WeeklyBarChart> {
  int? _selected;

  double get _max =>
      widget.data.fold<double>(0, (m, d) => math.max(m, d.value ?? 0));

  void _handleTap(Offset local, double width) {
    if (widget.data.isEmpty) return;
    const leftPad = _BarsPainter.leftPad;
    final plotWidth = width - leftPad - _BarsPainter.rightPad;
    final slot = plotWidth / widget.data.length;
    final i = ((local.dx - leftPad) / slot).floor();
    if (i < 0 || i >= widget.data.length) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = _selected == i ? null : i);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty || _max <= 0) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text(
            widget.emptyHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
        ),
      );
    }

    // Nice y ceiling so the grid lands on whole numbers.
    final ceilMax = _niceCeil(_max);
    final sel = _selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapUp: (d) => _handleTap(d.localPosition, constraints.maxWidth),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 750),
              curve: Curves.easeOutCubic,
              builder: (_, t, __) => CustomPaint(
                size: Size(constraints.maxWidth, widget.height),
                painter: _BarsPainter(
                  data: widget.data,
                  color: widget.color,
                  maxValue: ceilMax,
                  progress: t,
                  selected: _selected,
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: sel != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _SelectedDetail(
                    color: widget.color,
                    title:
                        '${widget.data[sel].label} — ${_fmtNum(widget.data[sel].value ?? 0)}',
                    detail: widget.data[sel].detail,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  double _niceCeil(double v) {
    if (v <= 5) return 5;
    if (v <= 10) return 10;
    final mag = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    return (v / mag).ceil() * mag;
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.data,
    required this.color,
    required this.maxValue,
    required this.progress,
    required this.selected,
  });

  static const leftPad = 28.0;
  static const rightPad = 6.0;
  static const topPad = 14.0;
  static const bottomPad = 22.0;

  final List<TrendPoint> data;
  final Color color;
  final double maxValue;
  final double progress;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      leftPad,
      topPad,
      size.width - rightPad,
      size.height - bottomPad,
    );
    if (plot.width <= 0 || plot.height <= 0 || data.isEmpty) return;

    final gridPaint = Paint()
      ..color = _grid
      ..strokeWidth = 1;
    for (final f in const [0.0, 0.5, 1.0]) {
      final y = plot.bottom - plot.height * f;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _text(
        canvas,
        _fmtNum(maxValue * f),
        Offset(0, y - 6),
        const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _muted),
        maxWidth: leftPad - 6,
      );
    }

    final slot = plot.width / data.length;
    final barWidth = math.min(22.0, slot * 0.55);
    var peak = 0;
    for (var i = 0; i < data.length; i++) {
      if ((data[i].value ?? 0) > (data[peak].value ?? 0)) peak = i;
    }

    final every = math.max(1, (data.length / 6).ceil());
    for (var i = 0; i < data.length; i++) {
      final v = (data[i].value ?? 0).clamp(0, maxValue) * progress;
      final h = maxValue > 0 ? plot.height * (v / maxValue) : 0.0;
      final cx = plot.left + slot * i + slot / 2;
      final isSel = selected == i;
      final dimmed = selected != null && !isSel;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barWidth / 2, plot.bottom - h, barWidth, h),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = dimmed
              ? color.withValues(alpha: 0.25)
              : (isSel ? color : color.withValues(alpha: 0.85)),
      );

      // Direct-label the peak only (or the current selection).
      if ((i == peak && selected == null) || isSel) {
        _text(
          canvas,
          _fmtNum((data[i].value ?? 0)),
          Offset(cx - 20, plot.bottom - h - 13),
          TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color),
          maxWidth: 40,
          align: TextAlign.center,
        );
      }

      if (i % every == 0 || i == data.length - 1) {
        _text(
          canvas,
          data[i].label,
          Offset(cx - 20, plot.bottom + 6),
          const TextStyle(
              fontSize: 10, fontWeight: FontWeight.w700, color: _muted),
          maxWidth: 40,
          align: TextAlign.center,
        );
      }
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    TextStyle style, {
    double maxWidth = 60,
    TextAlign align = TextAlign.left,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: align == TextAlign.center ? maxWidth : 0, maxWidth: maxWidth);
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.progress != progress ||
      old.selected != selected ||
      old.data != data ||
      old.maxValue != maxValue;
}

// ── Attendance calendar heatmap ───────────────────────────────────────────────
/// One cell of the heatmap legend: a status key, its colour and label.
class HeatmapKey {
  const HeatmapKey({required this.status, required this.color, required this.label});

  final String status;
  final Color color;
  final String label;
}

/// A GitHub-style day grid: one column per week (Mon-first), one row per
/// weekday. Cell colour = that day's attendance status; light track = a day in
/// the window with no mark. Tap a cell to read its exact date + status below —
/// identity is never colour-alone (legend + tap detail).
class AttendanceHeatmap extends StatefulWidget {
  const AttendanceHeatmap({
    super.key,
    required this.from,
    required this.to,
    required this.statusByDate,
    required this.keys,
    this.unmarkedLabel = 'Not marked',
  });

  final DateTime from;
  final DateTime to;

  /// YYYY-MM-DD → status string.
  final Map<String, String> statusByDate;
  final List<HeatmapKey> keys;
  final String unmarkedLabel;

  @override
  State<AttendanceHeatmap> createState() => _AttendanceHeatmapState();
}

class _AttendanceHeatmapState extends State<AttendanceHeatmap> {
  DateTime? _selected;

  static const _dayLabelWidth = 26.0;
  static const _gap = 3.0;
  static const _monthLabelHeight = 16.0;

  DateTime get _gridStart {
    final d = DateTime(widget.from.year, widget.from.month, widget.from.day);
    return d.subtract(Duration(days: (d.weekday - 1) % 7));
  }

  int get _weeks {
    final days = widget.to.difference(_gridStart).inDays + 1;
    return (days / 7).ceil();
  }

  Color _colorFor(String status) {
    for (final k in widget.keys) {
      if (k.status == status) return k.color;
    }
    return _muted;
  }

  String _labelFor(String status) {
    for (final k in widget.keys) {
      if (k.status == status) return k.label;
    }
    return status;
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _handleTap(Offset local, double cell) {
    final col =
        ((local.dx - _dayLabelWidth) / (cell + _gap)).floor();
    final row = ((local.dy - _monthLabelHeight) / (cell + _gap)).floor();
    if (col < 0 || col >= _weeks || row < 0 || row >= 7) return;
    final day = _gridStart.add(Duration(days: col * 7 + row));
    if (day.isBefore(widget.from) || day.isAfter(widget.to)) return;
    HapticFeedback.selectionClick();
    setState(() =>
        _selected = _selected != null && _selected!.isAtSameMomentAs(day) ? null : day);
  }

  @override
  Widget build(BuildContext context) {
    final sel = _selected;
    final selStatus = sel != null ? widget.statusByDate[_dateKey(sel)] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cell = math.min(
              18.0,
              (constraints.maxWidth - _dayLabelWidth - _gap * (_weeks - 1)) /
                  _weeks,
            );
            final height = _monthLabelHeight + 7 * cell + 6 * _gap;
            return GestureDetector(
              onTapUp: (d) => _handleTap(d.localPosition, cell),
              child: CustomPaint(
                size: Size(constraints.maxWidth, height),
                painter: _HeatmapPainter(
                  gridStart: _gridStart,
                  from: widget.from,
                  to: widget.to,
                  weeks: _weeks,
                  cell: cell,
                  gap: _gap,
                  dayLabelWidth: _dayLabelWidth,
                  monthLabelHeight: _monthLabelHeight,
                  statusByDate: widget.statusByDate,
                  colorFor: _colorFor,
                  selected: _selected,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        // Legend — identity carried by swatch + text, never colour alone.
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final k in widget.keys) _legendItem(k.color, k.label),
            _legendItem(_track, widget.unmarkedLabel),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: sel != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _SelectedDetail(
                    color: selStatus != null ? _colorFor(selStatus) : _muted,
                    title:
                        '${_dateKey(sel)} — ${selStatus != null ? _labelFor(selStatus) : widget.unmarkedLabel}',
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: _inkSoft,
          ),
        ),
      ],
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.gridStart,
    required this.from,
    required this.to,
    required this.weeks,
    required this.cell,
    required this.gap,
    required this.dayLabelWidth,
    required this.monthLabelHeight,
    required this.statusByDate,
    required this.colorFor,
    required this.selected,
  });

  final DateTime gridStart;
  final DateTime from;
  final DateTime to;
  final int weeks;
  final double cell;
  final double gap;
  final double dayLabelWidth;
  final double monthLabelHeight;
  final Map<String, String> statusByDate;
  final Color Function(String) colorFor;
  final DateTime? selected;

  static const _dayLabels = ['M', '', 'W', '', 'F', '', 'S'];

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void paint(Canvas canvas, Size size) {
    const labelStyle =
        TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: _muted);

    // Weekday letters down the left, on alternating rows.
    for (var row = 0; row < 7; row++) {
      if (_dayLabels[row].isEmpty) continue;
      final tp = TextPainter(
        text: TextSpan(text: _dayLabels[row], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          (dayLabelWidth - 8 - tp.width) / 2,
          monthLabelHeight + row * (cell + gap) + (cell - tp.height) / 2,
        ),
      );
    }

    int? lastMonth;
    for (var col = 0; col < weeks; col++) {
      final monday = gridStart.add(Duration(days: col * 7));
      // Month label above the first column that enters a new month.
      if (monday.month != lastMonth) {
        lastMonth = monday.month;
        final tp = TextPainter(
          text: TextSpan(
            text: _monthShort(monday.month),
            style: labelStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(dayLabelWidth + col * (cell + gap), 0));
      }

      for (var row = 0; row < 7; row++) {
        final day = monday.add(Duration(days: row));
        if (day.isBefore(from) || day.isAfter(to)) continue;
        final status = statusByDate[_dateKey(day)];
        final color = status != null ? colorFor(status) : _track;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            dayLabelWidth + col * (cell + gap),
            monthLabelHeight + row * (cell + gap),
            cell,
            cell,
          ),
          const Radius.circular(4),
        );
        canvas.drawRRect(rect, Paint()..color = color);
        final isSel = selected != null &&
            selected!.year == day.year &&
            selected!.month == day.month &&
            selected!.day == day.day;
        if (isSel) {
          canvas.drawRRect(
            rect,
            Paint()
              ..color = _ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
      }
    }
  }

  String _monthShort(int m) => const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][m - 1];

  @override
  bool shouldRepaint(covariant _HeatmapPainter old) =>
      old.selected != selected ||
      old.statusByDate != statusByDate ||
      old.cell != cell ||
      old.weeks != weeks;
}

// ── Shared "selected datum" detail row ────────────────────────────────────────
class _SelectedDetail extends StatelessWidget {
  const _SelectedDetail({required this.color, required this.title, this.detail});

  final Color color;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          if (detail != null && detail!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                detail!,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: _inkSoft,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
