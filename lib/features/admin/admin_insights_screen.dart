import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import 'data/admin_analytics_service.dart';

/// Super-admin insights: platform-wide usage charts (the analytics view the
/// dashboard's "Insights" entry opens). Three donuts — feature usage share,
/// users by role, active vs inactive children — plus a "top activities" bar
/// card per feature, all fed by GET /analytics/admin/overview.
class AdminInsightsScreen extends StatefulWidget {
  const AdminInsightsScreen({super.key, this.service});

  final AdminAnalyticsService? service;

  @override
  State<AdminInsightsScreen> createState() => _AdminInsightsScreenState();
}

// ── Design tokens (shared look with the admin dashboard) ─────────────────────
class _T {
  static const primary = Color(0xFF0D8B6F);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
  static const track = Color(0xFFF0EFEC);
}

/// Categorical series palette (validated: worst adjacent CVD ΔE 24.2 on white).
/// Slots are assigned in this fixed order, never cycled; low-contrast slots are
/// relieved by the visible value labels every chart carries.
const _series = [
  Color(0xFF2A78D6), // blue
  Color(0xFF1BAF7A), // aqua
  Color(0xFFEDA100), // yellow
  Color(0xFF008300), // green
  Color(0xFF4A3AA7), // violet
  Color(0xFFE34948), // red
  Color(0xFFE87BA4), // magenta
  Color(0xFFEB6834), // orange
];

/// Status colors — reserved for state, never reused as series.
const _statusGood = Color(0xFF0CA30C);
const _statusIdle = Color(0xFFC3C2B7);

/// Gray for the folded "Other" slice.
const _otherGray = Color(0xFF898781);

const _sourceLabels = <String, String>{
  'stories': 'Stories',
  'good_habits': 'Good Habits',
  'little_explorer': 'Little Explorer',
  'letter_practice': 'Letter Practice',
  'healthy_me': 'Healthy Me',
  'fine_motor': 'Fine Motor',
  'pre_reading': 'Pre-Reading',
  'numeracy': 'Numeracy',
  'math': 'Math',
  'sel': 'SEL',
};

const _roleLabels = <String, String>{
  'PARENT': 'Parents',
  'TEACHER': 'Teachers',
  'INSTITUTE_ADMIN': 'Institute Admins',
  'SUPER_ADMIN': 'Super Admins',
};

String _sourceLabel(String source) =>
    _sourceLabels[source] ??
    source
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');

String _fmt(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 10000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

class _AdminInsightsScreenState extends State<AdminInsightsScreen> {
  late final AdminAnalyticsService _service =
      widget.service ?? AdminAnalyticsService();

  AdminOverview? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.fetchOverview();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: _T.surface,
        foregroundColor: _T.ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: _T.surface,
        title: const Text(
          'Insights',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_T.primary),
              ),
            )
          : _error != null
              ? _ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  color: _T.primary,
                  onRefresh: _load,
                  child: _buildContent(_data!),
                ),
    );
  }

  Widget _buildContent(AdminOverview data) {
    final donuts = _donutCards(data);
    final bars = [
      for (final top in data.topActivities)
        if (top.items.isNotEmpty)
          _ChartCard(
            title: 'Top ${_sourceLabel(top.source)}',
            subtitle: 'by plays',
            child: _BarList(
              items: top.items,
              color: _colorForSource(data, top.source),
            ),
          ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        _CardGrid(minCardWidth: 150, children: [
          _StatTile(value: _fmt(data.institutes), label: 'Institutes'),
          _StatTile(value: _fmt(data.users), label: 'Accounts'),
          _StatTile(value: _fmt(data.children), label: 'Children'),
          _StatTile(
            value: _fmt(data.featureUsage.fold(0, (s, f) => s + f.plays)),
            label: 'Total plays',
          ),
        ]),
        const SizedBox(height: 16),
        if (data.featureUsage.isEmpty && data.usersByRole.isEmpty)
          const _EmptyCard(
            text: 'No usage recorded yet.\n'
                'Charts appear once children start playing activities.',
          )
        else ...[
          _CardGrid(minCardWidth: 320, children: donuts),
          if (bars.isNotEmpty) ...[
            const SizedBox(height: 16),
            _CardGrid(minCardWidth: 320, children: bars),
          ],
        ],
      ],
    );
  }

  /// The donut slice color a feature got, so its "Top …" bar card matches.
  Color _colorForSource(AdminOverview data, String source) {
    final i = data.featureUsage.indexWhere((f) => f.source == source);
    return i >= 0 && i < _series.length ? _series[i] : _otherGray;
  }

  List<Widget> _donutCards(AdminOverview data) {
    final featureSlices = _foldSlices([
      for (final f in data.featureUsage)
        _Slice(_sourceLabel(f.source), f.plays),
    ]);
    final roleSlices = _foldSlices([
      for (final r in data.usersByRole)
        _Slice(_roleLabels[r.label] ?? r.label, r.count),
    ]);

    return [
      if (featureSlices.isNotEmpty)
        _ChartCard(
          title: 'Most used features',
          subtitle: 'share of all plays',
          child: _Donut(slices: featureSlices, centerCaption: 'plays'),
        ),
      if (roleSlices.isNotEmpty)
        _ChartCard(
          title: 'Users by role',
          subtitle: 'all accounts',
          child: _Donut(slices: roleSlices, centerCaption: 'accounts'),
        ),
      _ChartCard(
        title: 'Account status',
        subtitle: 'children active in last ${data.activeWindowDays} days',
        child: _Donut(
          slices: [
            _Slice('Active', data.activeChildren, color: _statusGood),
            _Slice('Inactive', data.inactiveChildren, color: _statusIdle),
          ],
          centerCaption: 'children',
        ),
      ),
    ];
  }

  /// Assign fixed-order series colors; fold everything past 5 into "Other".
  List<_Slice> _foldSlices(List<_Slice> raw) {
    final kept = <_Slice>[];
    var other = 0;
    for (var i = 0; i < raw.length; i++) {
      if (i < 5) {
        kept.add(_Slice(raw[i].label, raw[i].value, color: _series[i]));
      } else {
        other += raw[i].value;
      }
    }
    if (other > 0) kept.add(_Slice('Other', other, color: _otherGray));
    return kept;
  }
}

// ── Layout helpers ───────────────────────────────────────────────────────────

/// Responsive card grid: as many equal-width columns as fit [minCardWidth].
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.minCardWidth, required this.children});

  final double minCardWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 12.0;
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final cols = math.max(1, ((w + gap) / (minCardWidth + gap)).floor());
      final itemWidth = (w - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: itemWidth, child: child),
        ],
      );
    });
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _T.inkSoft,
              ),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _T.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        children: [
          Icon(Icons.insights_rounded,
              size: 48, color: _T.inkSoft.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _T.inkSoft, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

// ── Donut chart ──────────────────────────────────────────────────────────────

class _Slice {
  const _Slice(this.label, this.value, {this.color = _otherGray});

  final String label;
  final int value;
  final Color color;
}

/// Ring chart with the total in the hole and a value legend beside it. The
/// legend carries the numbers (identity is never color-alone), which also
/// satisfies the relief rule for the low-contrast palette slots.
class _Donut extends StatelessWidget {
  const _Donut({required this.slices, required this.centerCaption});

  final List<_Slice> slices;
  final String centerCaption;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold(0, (s, e) => s + e.value);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 128,
          height: 128,
          child: CustomPaint(
            painter: _DonutPainter(slices: slices, total: total),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _fmt(total),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _T.ink,
                    ),
                  ),
                  Text(
                    centerCaption,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _T.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in slices) _LegendRow(slice: s, total: total),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.slice, required this.total});

  final _Slice slice;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : slice.value / total * 100;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: slice.color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              slice.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _T.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_fmt(slice.value)} · ${pct.round()}%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _T.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.slices, required this.total});

  final List<_Slice> slices;
  final int total;

  static const _stroke = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;

    if (total <= 0) {
      canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = _T.track);
      return;
    }

    // 2px surface gap between segments, expressed as an angle at this radius.
    final visible = slices.where((s) => s.value > 0).toList();
    final gap = visible.length > 1 ? 2.0 / radius : 0.0;

    var start = -math.pi / 2;
    for (final s in visible) {
      final sweep = s.value / total * math.pi * 2;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(sweep - gap, 0.001),
        false,
        paint..color = s.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.total != total || old.slices != slices;
}

// ── Horizontal bar list ──────────────────────────────────────────────────────

/// Ranked horizontal bars with direct value labels — one hue per card (the
/// card's feature identity), rounded at the data end, flat at the baseline.
class _BarList extends StatelessWidget {
  const _BarList({required this.items, required this.color});

  final List<CountSlice> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxValue =
        items.fold(0, (m, e) => math.max(m, e.count)).clamp(1, 1 << 31);
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _T.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _fmt(item.count),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _T.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    height: 10,
                    color: _T.track,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: item.count / maxValue,
                      child: Container(
                        decoration: BoxDecoration(
                          color: color,
                          // Rounded at the data end only; flat baseline.
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── Error state ─────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Color(0xFFE57373), size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry  •  නැවත'),
              style: FilledButton.styleFrom(
                backgroundColor: _T.primary,
                minimumSize: const Size(160, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
