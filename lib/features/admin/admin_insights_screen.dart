import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import 'data/admin_analytics_service.dart';
import 'data/admin_demo_data.dart';

/// Super-admin insights: platform-wide charts (the analytics view the
/// dashboard's "Insights" entry opens), in two blocks.
///
/// **Usage** — what children reach for: KPI stat tiles, a stacked-area trend of
/// daily completions, a ranked bar chart of feature plays, a dot plot of
/// average session length, a donut of users by role, an active-rate meter, an
/// age-distribution column chart, and a "top activities" bar card per feature.
///
/// **Behaviour** — what they do once inside: back presses, activities left
/// unfinished, impatient double-taps and retries after a wrong answer, as rates
/// per attempt so popularity doesn't decide the ranking.
///
/// Each dataset gets the form its job calls for, and both blocks come from a
/// single GET /analytics/admin/overview. Features keep one color throughout, so
/// a feature is the same visual entity in every card on the screen.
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

/// Status colors — reserved for state, never reused as series. The meter track
/// is a lighter step of the good-status ramp so state reads across the bar.
const _statusGood = Color(0xFF0CA30C);
const _statusGoodTrack = Color(0xFFDCF2DC);
const _statusIdle = Color(0xFFC3C2B7);

/// Gray for the folded "Other" slice and for features past the color ceiling.
const _otherGray = Color(0xFF898781);

/// Features get a series color in play-rank order; past this many the bars go
/// gray (labels still carry identity) rather than generating a 9th hue.
const _kColoredFeatures = 7;

/// Days shown by the daily-completions trend chart.
const _kTrendDays = 30;

/// Stacked-area series cap: top sources keep their entity color, the tail
/// folds into one gray "Other" band (never a generated hue).
const _kTrendSeries = 5;

/// Ordinal ramp for the column charts — one blue, light→dark, for scales that
/// are ordered rather than identities (child age, how far into an activity a
/// child got). Validated with the palette script (--ordinal, white surface):
/// monotone lightness, visible step gaps, light end 2.11:1.
const _ordinalRamp = [
  Color(0xFF86B6EF),
  Color(0xFF5598E7),
  Color(0xFF2A78D6),
  Color(0xFF1C5CAB),
  Color(0xFF104281),
];

const _monthAbbr = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _fmtDate(DateTime d) => '${_monthAbbr[d.month - 1]} ${d.day}';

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

String _fmtDuration(double seconds) {
  if (seconds < 60) return '${seconds.round()}s';
  final minutes = seconds / 60;
  return minutes >= 10
      ? '${minutes.round()} min'
      : '${minutes.toStringAsFixed(1)} min';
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
      // A reachable server with zero usage renders the sample dataset so the
      // dashboard is demonstrable before real data exists.
      final empty = data.featureUsage.isEmpty && data.usersByRole.isEmpty;
      setState(() {
        _data = empty ? demoAdminOverview() : data;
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

  void _showDemo() {
    setState(() {
      _data = demoAdminOverview();
      _error = null;
    });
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
              ? _ErrorView(
                  message: _error!,
                  onRetry: _load,
                  onDemo: _showDemo,
                )
              : RefreshIndicator(
                  color: _T.primary,
                  onRefresh: _load,
                  child: _buildContent(_data!),
                ),
    );
  }

  Widget _buildContent(AdminOverview data) {
    // Rank features by plays once; colors are assigned in this fixed order and
    // then follow the feature entity across every card (bars, dots, "Top …").
    final features = [...data.featureUsage]
      ..sort((a, b) => b.plays.compareTo(a.plays));
    final colorOf = <String, Color>{
      for (var i = 0; i < features.length; i++)
        features[i].source:
            i < _kColoredFeatures ? _series[i] : _otherGray,
    };

    final trend = _trendCard(data, colorOf);
    final charts = _chartCards(data, features, colorOf);
    final bars = [
      for (final top in data.topActivities)
        if (top.items.isNotEmpty)
          _ChartCard(
            title: 'Top ${_sourceLabel(top.source)}',
            subtitle: 'by plays',
            child: _Bars(rows: _rankedRows(top.items, colorOf[top.source])),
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
        // The trend gets a full-width row of its own — a time axis needs it.
        if (trend != null) ...[trend, const SizedBox(height: 12)],
        _CardGrid(minCardWidth: 320, children: charts),
        if (bars.isNotEmpty) ...[
          const SizedBox(height: 16),
          _CardGrid(minCardWidth: 320, children: bars),
        ],
        if (data.behavior.hasData) ..._behaviorSection(data.behavior, colorOf),
      ],
    );
  }

  /// The behaviour block: how children move through activities rather than how
  /// much they finish. Kept behind its own heading because it answers a
  /// different question from the usage charts above — not "what is popular" but
  /// "what is children giving up on".
  List<Widget> _behaviorSection(
    BehaviorSummary behavior,
    Map<String, Color> colorOf,
  ) {
    return [
      const SizedBox(height: 24),
      const _SectionHeader(
        title: 'Behaviour',
        subtitle: 'how children navigate activities, and where they give up',
      ),
      const SizedBox(height: 12),
      _CardGrid(minCardWidth: 150, children: [
        _StatTile(value: _fmt(behavior.backPresses), label: 'Back presses'),
        _StatTile(
          value: '${behavior.abandonRatePercent ?? 0}%',
          label: 'Left unfinished',
        ),
        _StatTile(value: _fmt(behavior.rapidBacks), label: 'Impatient taps'),
        _StatTile(value: _fmt(behavior.retries), label: 'Retries'),
      ]),
      const SizedBox(height: 12),
      _CardGrid(
        minCardWidth: 320,
        children: _behaviorCards(behavior, colorOf),
      ),
    ];
  }

  /// The behaviour cards. Features keep the same color they wear in the usage
  /// charts above, so a feature is one visual entity across the whole screen.
  List<Widget> _behaviorCards(
    BehaviorSummary behavior,
    Map<String, Color> colorOf,
  ) {
    Color colorFor(String source) => colorOf[source] ?? _otherGray;

    // Exit rate per feature — a rate, not a count, so a heavily played feature
    // doesn't lead the chart on volume alone.
    final exitRates = [
      for (final f in behavior.byFeature)
        if (f.abandonRatePercent != null && f.attempts > 0) f,
    ]..sort(
        (a, b) => b.abandonRatePercent!.compareTo(a.abandonRatePercent!),
      );
    final worstExitRate = exitRates.isEmpty
        ? 1
        : math.max(exitRates.first.abandonRatePercent!, 1);

    // Back taps normalised the same way. Per 100 opens rather than per open,
    // which keeps the numbers whole instead of a column of "1.6"s.
    final backRates = [
      for (final f in behavior.byFeature)
        if ((f.backPer100Attempts ?? 0) > 0)
          _DotRow(
            label: _sourceLabel(f.source),
            value: f.backPer100Attempts!,
            display: f.backPer100Attempts!.round().toString(),
            color: colorFor(f.source),
          ),
    ]..sort((a, b) => b.value.compareTo(a.value));

    final quitColumns = _quitDepthColumns(behavior);

    final worstExits = behavior.topExitedActivities.isEmpty
        ? 1
        : math.max(behavior.topExitedActivities.first.abandons, 1);

    return [
      if (exitRates.isNotEmpty)
        _ChartCard(
          title: 'Least finished features',
          subtitle: 'share of opens the child left unfinished',
          child: _Bars(rows: [
            for (final f in exitRates)
              _BarRow(
                label: _sourceLabel(f.source),
                fraction: f.abandonRatePercent! / worstExitRate,
                display: '${f.abandonRatePercent}%',
                color: colorFor(f.source),
              ),
          ]),
        ),
      if (backRates.isNotEmpty)
        _ChartCard(
          title: 'Back taps per 100 opens',
          subtitle: 'by feature',
          child: _DotPlot(rows: backRates),
        ),
      if (quitColumns.isNotEmpty)
        _ChartCard(
          title: 'Where children give up',
          subtitle: 'progress reached before leaving',
          child: _Columns(columns: quitColumns),
        ),
      if (behavior.topExitedActivities.isNotEmpty)
        _ChartCard(
          title: 'Most abandoned activities',
          subtitle: 'exits, with the share of opens they represent',
          child: _Bars(rows: [
            for (final a in behavior.topExitedActivities)
              _BarRow(
                label: a.title,
                fraction: a.abandons / worstExits,
                display: a.abandonRatePercent == null
                    ? _fmt(a.abandons)
                    : '${_fmt(a.abandons)} · ${a.abandonRatePercent}%',
                color: colorFor(a.source),
              ),
          ]),
        ),
    ];
  }

  /// Drop-off bands as ordered columns wearing the blue ordinal ramp — how far
  /// in a child got is a magnitude, not an identity. Labels stay as the raw
  /// band ("21-40%") because the column labels are single-line and narrow.
  List<_ColumnDatum> _quitDepthColumns(BehaviorSummary behavior) {
    final bands = behavior.quitDepth;
    if (bands.every((b) => b.count == 0)) return const [];

    return [
      for (var i = 0; i < bands.length; i++)
        _ColumnDatum(
          label: '${bands[i].label}%',
          count: bands[i].count,
          color: _ordinalRamp[bands.length <= 1
              ? _ordinalRamp.length ~/ 2
              : ((i * (_ordinalRamp.length - 1)) / (bands.length - 1)).round()],
        ),
    ];
  }

  List<Widget> _chartCards(
    AdminOverview data,
    List<FeatureUsage> features,
    Map<String, Color> colorOf,
  ) {
    final maxPlays =
        features.fold(0, (m, f) => math.max(m, f.plays)).clamp(1, 1 << 31);
    final ageColumns = _ageColumns(data);

    // Average session length — the plays/timeSeconds ratio, one dot per feature.
    final sessionDots = [
      for (final f in features)
        if (f.plays > 0 && f.timeSeconds > 0)
          _DotRow(
            label: _sourceLabel(f.source),
            value: f.timeSeconds / f.plays,
            display: _fmtDuration(f.timeSeconds / f.plays),
            color: colorOf[f.source]!,
          ),
    ]..sort((a, b) => b.value.compareTo(a.value));

    final roleSlices = _foldSlices([
      for (final r in data.usersByRole)
        _Slice(_roleLabels[r.label] ?? r.label, r.count),
    ]);

    return [
      if (features.isNotEmpty)
        _ChartCard(
          title: 'Most used features',
          subtitle: 'plays per feature',
          child: _Bars(rows: [
            for (final f in features)
              _BarRow(
                label: _sourceLabel(f.source),
                fraction: f.plays / maxPlays,
                display: _fmt(f.plays),
                color: colorOf[f.source]!,
              ),
          ]),
        ),
      if (sessionDots.isNotEmpty)
        _ChartCard(
          title: 'Avg session length',
          subtitle: 'time per play, by feature',
          child: _DotPlot(rows: sessionDots),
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
        child: _ActiveMeter(
          active: data.activeChildren,
          inactive: data.inactiveChildren,
        ),
      ),
      if (ageColumns.isNotEmpty)
        _ChartCard(
          title: 'Children by age',
          subtitle: 'all child profiles',
          child: _Columns(columns: ageColumns),
        ),
    ];
  }

  /// Age buckets as ordered columns: ascending age wears the blue ordinal ramp
  /// light→dark (age is magnitude, not identity); the "not set" bucket is gray.
  List<_ColumnDatum> _ageColumns(AdminOverview data) {
    final buckets = [...data.childrenByAge]
      ..sort((a, b) => (a.age ?? 999).compareTo(b.age ?? 999));
    final known = buckets.where((b) => b.age != null).length;

    Color rampColor(int i) => _ordinalRamp[known <= 1
        ? _ordinalRamp.length ~/ 2
        : ((i * (_ordinalRamp.length - 1)) / (known - 1)).round()];

    var rank = 0;
    return [
      for (final b in buckets)
        _ColumnDatum(
          label: b.age == null ? 'Not set' : '${b.age} yrs',
          count: b.count,
          color: b.age == null ? _otherGray : rampColor(rank++),
        ),
    ];
  }

  /// The stacked-area trend card, or null when nothing has been completed in
  /// the window (the card would be an empty plot).
  Widget? _trendCard(AdminOverview data, Map<String, Color> colorOf) {
    final days = data.completionsByDay;
    final grand =
        days.fold(0, (s, d) => s + d.counts.fold(0, (t, c) => t + c.count));
    if (days.isEmpty || grand == 0) return null;

    // Dense day axis: a fixed window ending on the latest recorded day, so
    // days without completions render as zero instead of being skipped.
    var end = days.first.date;
    for (final d in days) {
      if (d.date.isAfter(end)) end = d.date;
    }
    final start = DateTime(end.year, end.month, end.day)
        .subtract(const Duration(days: _kTrendDays - 1));
    final dates = [
      for (var i = 0; i < _kTrendDays; i++) start.add(Duration(days: i)),
    ];

    // Rank sources by window total; the tail past the series cap stacks into
    // one gray "Other" band rather than generating extra hues.
    final totals = <String, int>{};
    for (final d in days) {
      for (final c in d.counts) {
        totals[c.label] = (totals[c.label] ?? 0) + c.count;
      }
    }
    final ranked = totals.keys.toList()
      ..sort((a, b) => totals[b]!.compareTo(totals[a]!));
    final kept = ranked.take(_kTrendSeries).toSet();
    final keys = [...ranked.take(_kTrendSeries), if (ranked.length > kept.length) '_other'];

    final values = {
      for (final k in keys) k: List<double>.filled(_kTrendDays, 0),
    };
    for (final d in days) {
      final day = DateTime(d.date.year, d.date.month, d.date.day);
      final i = day.difference(start).inDays;
      if (i < 0 || i >= _kTrendDays) continue;
      for (final c in d.counts) {
        values[kept.contains(c.label) ? c.label : '_other']![i] += c.count;
      }
    }

    final series = [
      for (final k in keys)
        _AreaSeries(
          label: k == '_other' ? 'Other' : _sourceLabel(k),
          color: k == '_other' ? _otherGray : (colorOf[k] ?? _otherGray),
          values: values[k]!,
          total: k == '_other'
              ? ranked
                  .skip(_kTrendSeries)
                  .fold(0, (s, key) => s + totals[key]!)
              : totals[k]!,
        ),
    ];

    return _ChartCard(
      title: 'Daily activity',
      subtitle: 'activity completions per day · last $_kTrendDays days',
      child: _StackedArea(series: series, dates: dates),
    );
  }

  /// Single-hue ranked rows for a "Top …" card, in the card's feature color.
  List<_BarRow> _rankedRows(List<CountSlice> items, Color? color) {
    final maxCount =
        items.fold(0, (m, e) => math.max(m, e.count)).clamp(1, 1 << 31);
    return [
      for (final item in items)
        _BarRow(
          label: item.label,
          fraction: item.count / maxCount,
          display: _fmt(item.count),
          color: color ?? _otherGray,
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

/// A heading that splits the scroll into blocks answering different questions.
/// Sits on the page background rather than in a card, so it reads as a divider
/// between groups instead of as another chart.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _T.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: _T.inkSoft,
          ),
        ),
      ],
    );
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

// ── Horizontal bar chart ─────────────────────────────────────────────────────

class _BarRow {
  const _BarRow({
    required this.label,
    required this.fraction,
    required this.display,
    required this.color,
  });

  final String label;
  final double fraction;
  final String display;
  final Color color;
}

/// Ranked horizontal bars with direct value labels — rounded at the data end,
/// flat at the baseline. Rows carry their own color, so the multi-hue feature
/// ranking and the single-hue "Top …" cards share this one widget.
class _Bars extends StatelessWidget {
  const _Bars({required this.rows});

  final List<_BarRow> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.label,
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
                      row.display,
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
                      widthFactor: row.fraction.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: row.color,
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

// ── Dot plot ─────────────────────────────────────────────────────────────────

class _DotRow {
  const _DotRow({
    required this.label,
    required this.value,
    required this.display,
    required this.color,
  });

  final String label;
  final double value;
  final String display;
  final Color color;
}

/// One dot per row on a shared recessive track — magnitude reads from the
/// dot's position, scaled to the largest value. Dots wear a 2px surface ring
/// and every row carries its value directly, so nothing is color-alone.
class _DotPlot extends StatelessWidget {
  const _DotPlot({required this.rows});

  final List<_DotRow> rows;

  @override
  Widget build(BuildContext context) {
    final maxValue = rows.fold(0.0, (m, r) => math.max(m, r.value));
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 104,
                  child: Text(
                    row.label,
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
                Expanded(
                  child: SizedBox(
                    height: 14,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: _T.track,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                        Align(
                          // Map value/max onto the track: -1 is the left edge,
                          // +1 the right, so the largest dot sits at the end.
                          alignment: Alignment(
                            maxValue <= 0
                                ? -1
                                : (row.value / maxValue) * 2 - 1,
                            0,
                          ),
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: row.color,
                              // 2px surface ring keeps overlapping dots legible.
                              border: Border.all(color: _T.surface, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 56,
                  child: Text(
                    row.display,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _T.inkSoft,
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

// ── Stacked area chart ───────────────────────────────────────────────────────

class _AreaSeries {
  const _AreaSeries({
    required this.label,
    required this.color,
    required this.values,
    required this.total,
  });

  final String label;
  final Color color;

  /// One value per day of the window, dense (zeros for quiet days).
  final List<double> values;

  /// Window total, shown in the legend so no value is tooltip-gated.
  final int total;
}

/// Stacked area trend: pastel band fills with a 2px full-color line on each
/// band's top edge (the line carries series identity and separates neighbor
/// fills). The legend below carries window totals — identity is never
/// color-alone.
class _StackedArea extends StatelessWidget {
  const _StackedArea({required this.series, required this.dates});

  final List<_AreaSeries> series;
  final List<DateTime> dates;

  @override
  Widget build(BuildContext context) {
    final grand = series.fold(0, (s, e) => s + e.total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          width: double.infinity,
          child: CustomPaint(
            painter: _StackedAreaPainter(series: series, dates: dates),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 20,
          runSpacing: 2,
          children: [
            for (final s in series)
              SizedBox(
                width: 230,
                child: _LegendRow(
                  slice: _Slice(s.label, s.total, color: s.color),
                  total: grand,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StackedAreaPainter extends CustomPainter {
  _StackedAreaPainter({required this.series, required this.dates});

  final List<_AreaSeries> series;
  final List<DateTime> dates;

  static const _padLeft = 36.0;
  static const _padRight = 8.0;
  static const _padTop = 6.0;
  static const _padBottom = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final n = dates.length;
    final plotW = size.width - _padLeft - _padRight;
    final plotH = size.height - _padTop - _padBottom;
    if (n < 2 || series.isEmpty || plotW <= 0 || plotH <= 0) return;

    // cum[k][i] = the stacked height of series 0..k on day i.
    final cum = <List<double>>[];
    var prev = List<double>.filled(n, 0);
    for (final s in series) {
      final row = [for (var i = 0; i < n; i++) prev[i] + s.values[i]];
      cum.add(row);
      prev = row;
    }
    final yMax = _niceCeil(cum.last.fold(0.0, math.max));

    double x(int i) => _padLeft + plotW * i / (n - 1);
    double y(double v) => _padTop + plotH * (1 - v / yMax);

    // Recessive grid: solid hairlines at 0 / half / max with tick labels.
    final grid = Paint()
      ..color = _T.line
      ..strokeWidth = 1;
    for (final v in [0.0, yMax / 2, yMax]) {
      canvas.drawLine(
        Offset(_padLeft, y(v)),
        Offset(size.width - _padRight, y(v)),
        grid,
      );
      _label(canvas, size, _fmt(v.round()), Offset(_padLeft - 6, y(v)),
          alignRight: true, centerY: true);
    }

    // Bands, bottom-up: wash fill between the boundaries, then the top edge
    // as a 2px line in the full series color.
    for (var k = 0; k < series.length; k++) {
      final top = cum[k];
      final bottom = k == 0 ? List<double>.filled(n, 0) : cum[k - 1];

      final band = Path()..moveTo(x(0), y(top[0]));
      for (var i = 1; i < n; i++) {
        band.lineTo(x(i), y(top[i]));
      }
      for (var i = n - 1; i >= 0; i--) {
        band.lineTo(x(i), y(bottom[i]));
      }
      band.close();
      canvas.drawPath(
        band,
        Paint()..color = series[k].color.withValues(alpha: 0.28),
      );

      final edge = Path()..moveTo(x(0), y(top[0]));
      for (var i = 1; i < n; i++) {
        edge.lineTo(x(i), y(top[i]));
      }
      canvas.drawPath(
        edge,
        Paint()
          ..color = series[k].color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    // Four date ticks across the window.
    for (final i in {0, n ~/ 3, (2 * n) ~/ 3, n - 1}) {
      _label(canvas, size, _fmtDate(dates[i]),
          Offset(x(i), size.height - _padBottom + 5),
          centerX: true);
    }
  }

  /// Round up to 1/2/5 × 10^k so tick values read clean.
  static double _niceCeil(double v) {
    if (v <= 0) return 1;
    final mag = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final m in const [1, 2, 5, 10]) {
      if (m * mag >= v) return m * mag;
    }
    return 10 * mag;
  }

  void _label(
    Canvas canvas,
    Size size,
    String text,
    Offset anchor, {
    bool alignRight = false,
    bool centerX = false,
    bool centerY = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _T.inkSoft,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = anchor.dx;
    var dy = anchor.dy;
    if (alignRight) dx -= tp.width;
    if (centerX) dx -= tp.width / 2;
    if (centerY) dy -= tp.height / 2;
    tp.paint(
      canvas,
      Offset(dx.clamp(0.0, math.max(0.0, size.width - tp.width)), dy),
    );
  }

  @override
  bool shouldRepaint(_StackedAreaPainter old) =>
      old.series != series || old.dates != dates;
}

// ── Ordered columns ──────────────────────────────────────────────────────────

class _ColumnDatum {
  const _ColumnDatum({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

/// Ordered column chart: one column per bucket, value on the cap, category
/// label under the baseline. Columns wear the ordinal ramp (assigned by the
/// caller) so the bucket order reads light→dark. Labels are single-line, so
/// callers keep them short.
class _Columns extends StatelessWidget {
  const _Columns({required this.columns});

  final List<_ColumnDatum> columns;

  static const _plotHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final maxCount =
        columns.fold(0, (m, c) => math.max(m, c.count)).clamp(1, 1 << 31);
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final c in columns)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _fmt(c.count),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _T.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: math.max(_plotHeight * c.count / maxCount, 3),
                      decoration: BoxDecoration(
                        color: c.color,
                        // Rounded cap at the data end; flat at the baseline.
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        Container(height: 1, color: _T.line),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final c in columns)
              Expanded(
                child: Text(
                  c.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _T.ink,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ── Active-rate meter ────────────────────────────────────────────────────────

/// A single ratio against a whole — a meter with the percentage as the
/// headline, not a two-slice donut. Legend rows below carry both counts.
class _ActiveMeter extends StatelessWidget {
  const _ActiveMeter({required this.active, required this.inactive});

  final int active;
  final int inactive;

  @override
  Widget build(BuildContext context) {
    final total = active + inactive;
    final rate = total == 0 ? 0.0 : active / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '${(rate * 100).round()}%',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: _T.ink,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'active',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _T.inkSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 10,
            color: _statusGoodTrack,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: rate,
              child: Container(
                decoration: const BoxDecoration(
                  color: _statusGood,
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _LegendRow(
          slice: _Slice('Active', active, color: _statusGood),
          total: total,
        ),
        _LegendRow(
          slice: _Slice('Inactive', inactive, color: _statusIdle),
          total: total,
        ),
      ],
    );
  }
}

// ── Error state ─────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onDemo,
  });

  final String message;
  final VoidCallback onRetry;

  /// Opens the sample dashboard — the error stays honest (shown first), but
  /// the charts remain previewable without a reachable server.
  final VoidCallback onDemo;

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
            const SizedBox(height: 8),
            TextButton(
              onPressed: onDemo,
              style: TextButton.styleFrom(
                foregroundColor: _T.inkSoft,
                minimumSize: const Size(160, 44),
              ),
              child: const Text('View sample data'),
            ),
          ],
        ),
      ),
    );
  }
}
