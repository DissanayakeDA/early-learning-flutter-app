import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/localization/tr.dart';

import '../../../auth/data/services/auth_service.dart';
import '../../data/models/analysis_models.dart';
import '../../data/services/teacher_analysis_service.dart';
import '../widgets/analysis_charts.dart';

/// Teacher dashboard → student analysis.
///
/// The teacher picks a student and a curriculum framework; the screen shows the
/// child's standing across every global learning domain — what they did
/// correctly (strengths) and where they need more attention — re-labelled for
/// the chosen framework. Backed by `/analytics/*` and `/curriculum/*`.
class StudentAnalysisScreen extends StatefulWidget {
  const StudentAnalysisScreen({
    super.key,
    this.authService,
    this.analysisService,
  });

  final AuthService? authService;
  final TeacherAnalysisService? analysisService;

  @override
  State<StudentAnalysisScreen> createState() => _StudentAnalysisScreenState();
}

// ── Design tokens (match teacher_dashboard_screen) ───────────────────────────
class _T {
  static const primary = Color(0xFF0D8B6F);
  static const primaryDark = Color(0xFF0A6E58);
  static const accent = Color(0xFFFF8F00);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
  static const danger = Color(0xFFE05757);
  static const muted = Color(0xFF9AA8A3);
}

class _StudentAnalysisScreenState extends State<StudentAnalysisScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  late final TeacherAnalysisService _service = widget.analysisService ??
      TeacherAnalysisService(authService: _authService);

  List<Framework> _frameworks = const [];
  List<StudentSummary> _students = const [];
  String _frameworkId = 'global';
  String? _studentId;

  ChildAnalysis? _analysis;
  bool _loadingMeta = true;
  bool _loadingAnalysis = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _loadingMeta = true;
      _error = null;
    });
    try {
      final frameworks = await _service.fetchFrameworks();
      final students = await _service.fetchStudents();
      if (!mounted) return;
      setState(() {
        _frameworks = frameworks;
        _students = students;
        _loadingMeta = false;
      });
    } on AnalysisException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loadingMeta = false;
      });
    }
  }

  Future<void> _loadAnalysis() async {
    final childId = _studentId;
    if (childId == null) return;
    setState(() {
      _loadingAnalysis = true;
      _error = null;
    });
    try {
      final analysis =
          await _service.fetchAnalysis(childId, framework: _frameworkId);
      if (!mounted) return;
      setState(() {
        _analysis = analysis;
        _loadingAnalysis = false;
      });
    } on AnalysisException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loadingAnalysis = false;
      });
    }
  }

  void _onStudentChanged(String? id) {
    if (id == null) return;
    setState(() => _studentId = id);
    _loadAnalysis();
  }

  void _onFrameworkChanged(String? id) {
    if (id == null) return;
    setState(() => _frameworkId = id);
    if (_studentId != null) _loadAnalysis();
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
          'Student analysis • සිසු විශ්ලේෂණය',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      body: _loadingMeta
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_T.primary),
              ),
            )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _ControlsCard(
          students: _students,
          frameworks: _frameworks,
          studentId: _studentId,
          frameworkId: _frameworkId,
          onStudentChanged: _onStudentChanged,
          onFrameworkChanged: _onFrameworkChanged,
        ),
        const SizedBox(height: 16),
        if (_error != null)
          _Banner(
            icon: Icons.error_outline_rounded,
            color: _T.danger,
            message: _error!,
            onRetry: _studentId == null ? _loadMeta : _loadAnalysis,
          )
        else if (_studentId == null)
          const _EmptyHint(
            icon: Icons.person_search_rounded,
            title: 'සිසුවෙකු තෝරන්න',
            subtitle: 'Pick a student to see their learning analysis.',
          )
        else if (_loadingAnalysis)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_T.primary),
              ),
            ),
          )
        else if (_analysis != null)
          ..._buildAnalysis(_analysis!),
      ],
    );
  }

  List<Widget> _buildAnalysis(ChildAnalysis a) {
    return [
      _ChildHeader(analysis: a),
      const SizedBox(height: 18),
      const _SectionLabel(
          label: 'Visual insights', sinhala: 'දෘශ්‍ය විශ්ලේෂණය'),
      const SizedBox(height: 10),
      _VisualInsights(analysis: a),
      const SizedBox(height: 18),
      _SummarySection(analysis: a),
      const SizedBox(height: 18),
      const _SectionLabel(
          label: 'Learning domains', sinhala: 'ඉගෙනුම් ක්ෂේත්‍ර'),
      const SizedBox(height: 10),
      for (final d in a.domains) ...[
        _DomainCard(domain: d),
        const SizedBox(height: 12),
      ],
    ];
  }
}

// ── Status colours / labels ──────────────────────────────────────────────────
Color _statusColor(String level) {
  switch (level) {
    case 'extending':
      return const Color(0xFF2E7D32);
    case 'achieved':
      return _T.primary;
    case 'developing':
      return _T.accent;
    case 'emerging':
      return _T.danger;
    default:
      return _T.muted;
  }
}

// ── Controls (student + framework pickers) ───────────────────────────────────
class _ControlsCard extends StatelessWidget {
  const _ControlsCard({
    required this.students,
    required this.frameworks,
    required this.studentId,
    required this.frameworkId,
    required this.onStudentChanged,
    required this.onFrameworkChanged,
  });

  final List<StudentSummary> students;
  final List<Framework> frameworks;
  final String? studentId;
  final String frameworkId;
  final ValueChanged<String?> onStudentChanged;
  final ValueChanged<String?> onFrameworkChanged;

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
          _FieldLabel(
              icon: Icons.groups_2_rounded,
              text: tr(context, 'සිසුවා', ta: 'மாணவர்', en: 'Student')),
          const SizedBox(height: 8),
          if (students.isEmpty)
            const Text(
              'No enrolled children with profiles yet.\nසිසුන් නොමැත.',
              style: TextStyle(color: _T.inkSoft, fontSize: 13),
            )
          else
            _Dropdown<String>(
              value: studentId,
              hint: tr(context, 'සිසුවෙකු තෝරන්න',
                  ta: 'மாணவரைத் தேர்ந்தெடுக்கவும்', en: 'Choose a student'),
              items: [
                for (final s in students)
                  DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      s.activitiesCompleted > 0
                          ? '${s.displayName}  •  ${s.activitiesCompleted} ✓'
                          : s.displayName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: onStudentChanged,
            ),
          const SizedBox(height: 16),
          const _FieldLabel(
              icon: Icons.layers_rounded, text: 'රාමුව • Framework'),
          const SizedBox(height: 8),
          _Dropdown<String>(
            value: frameworkId,
            hint: tr(context, 'රාමුවක් තෝරන්න',
                ta: 'கட்டமைப்பைத் தேர்ந்தெடுக்கவும்', en: 'Choose a framework'),
            items: [
              for (final f in frameworks)
                DropdownMenuItem(
                  value: f.id,
                  child: Text(f.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: onFrameworkChanged,
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _T.primary),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: _T.ink,
          ),
        ),
      ],
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: _T.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _T.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(hint,
              style: const TextStyle(color: _T.inkSoft, fontSize: 14)),
          icon:
              const Icon(Icons.keyboard_arrow_down_rounded, color: _T.inkSoft),
          borderRadius: BorderRadius.circular(14),
          style: const TextStyle(
              color: _T.ink, fontSize: 14.5, fontWeight: FontWeight.w600),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ── Child header ─────────────────────────────────────────────────────────────
class _ChildHeader extends StatelessWidget {
  const _ChildHeader({required this.analysis});

  final ChildAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_T.primary, _T.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _T.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Text('🧒', style: TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  analysis.childName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    analysis.frameworkLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${analysis.totalAchieved}/${analysis.totalActivities}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'done • සම්පූර්ණයි',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Summary (strengths / needs attention / not started) ──────────────────────
class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.analysis});

  final ChildAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (analysis.strengths.isNotEmpty) ...[
          _SummaryListCard(
            kind: _SummaryGroupKind.strengths,
            title: 'Strengths • ශක්තීන්',
            color: _T.primary,
            labels: analysis.strengths.map((d) => d.label).toList(),
          ),
          const SizedBox(height: 12),
        ],
        if (analysis.needsAttention.isNotEmpty) ...[
          _SummaryListCard(
            kind: _SummaryGroupKind.attention,
            title: 'Needs attention • අවධානය යොමු කරන්න',
            color: _T.accent,
            labels: analysis.needsAttention.map((d) => d.label).toList(),
          ),
          const SizedBox(height: 12),
        ],
        if (analysis.noData.isNotEmpty)
          _SummaryListCard(
            kind: _SummaryGroupKind.noData,
            title: 'No data yet • දත්ත නැත',
            color: _T.muted,
            labels: analysis.noData.map((d) => d.label).toList(),
          ),
      ],
    );
  }
}

enum _SummaryGroupKind { strengths, attention, noData }

class _SummaryListCard extends StatelessWidget {
  const _SummaryListCard({
    required this.kind,
    required this.title,
    required this.color,
    required this.labels,
  });

  final _SummaryGroupKind kind;
  final String title;
  final Color color;
  final List<String> labels;

  String get _subtitle {
    switch (kind) {
      case _SummaryGroupKind.strengths:
        return 'These learning domains are showing steady, confident progress.';
      case _SummaryGroupKind.attention:
        return 'Use this list to prioritize the next support activities and teacher check-ins.';
      case _SummaryGroupKind.noData:
        return 'These domains still need recorded activities before we can judge progress.';
    }
  }

  String get _countLabel =>
      labels.length == 1 ? '1 domain' : '${labels.length} domains';

  String get _badgeLabel {
    switch (kind) {
      case _SummaryGroupKind.strengths:
        return 'Doing well';
      case _SummaryGroupKind.attention:
        return 'Focus now';
      case _SummaryGroupKind.noData:
        return 'Waiting';
    }
  }

  IconData get _icon {
    switch (kind) {
      case _SummaryGroupKind.strengths:
        return Icons.verified_rounded;
      case _SummaryGroupKind.attention:
        return Icons.flag_rounded;
      case _SummaryGroupKind.noData:
        return Icons.hourglass_bottom_rounded;
    }
  }

  Color get _surfaceColor {
    switch (kind) {
      case _SummaryGroupKind.strengths:
        return const Color(0xFFF9FDFC);
      case _SummaryGroupKind.attention:
        return const Color(0xFFFFFCF7);
      case _SummaryGroupKind.noData:
        return const Color(0xFFF8F9F9);
    }
  }

  Color get _borderColor {
    switch (kind) {
      case _SummaryGroupKind.strengths:
        return color.withValues(alpha: 0.14);
      case _SummaryGroupKind.attention:
        return const Color(0xFFFFDEB1);
      case _SummaryGroupKind.noData:
        return const Color(0xFFDDE4E2);
    }
  }

  Color get _dividerColor {
    switch (kind) {
      case _SummaryGroupKind.strengths:
        return color.withValues(alpha: 0.10);
      case _SummaryGroupKind.attention:
        return const Color(0xFFFFECD0);
      case _SummaryGroupKind.noData:
        return const Color(0xFFE6ECEA);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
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
                    const SizedBox(height: 3),
                    Text(
                      _subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: _T.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _countLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: color == _T.muted ? _T.inkSoft : color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _badgeLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color == _T.muted ? _T.inkSoft : color,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: _dividerColor,
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 680;
              final itemWidth = twoColumns
                  ? ((constraints.maxWidth - 10) / 2).clamp(160.0, 420.0)
                  : constraints.maxWidth;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < labels.length; i++)
                    SizedBox(
                      width: itemWidth,
                      child: _SummaryDomainTile(
                        label: labels[i],
                        color: color,
                        index: i + 1,
                        muted: kind == _SummaryGroupKind.noData,
                        backgroundColor: Colors.white,
                        borderColor: _borderColor,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryDomainTile extends StatelessWidget {
  const _SummaryDomainTile({
    required this.label,
    required this.color,
    required this.index,
    required this.muted,
    required this.backgroundColor,
    required this.borderColor,
  });

  final String label;
  final Color color;
  final int index;
  final bool muted;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final textColor = muted ? _T.inkSoft : _T.ink;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: muted ? 0.10 : 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              index.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: muted ? _T.inkSoft : color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Visual insights (interactive charts) ─────────────────────────────────────
/// A single card with a Bars / Donut / Pie toggle. Each view is animated and
/// tap-interactive, giving the teacher three lenses on the same child:
///   • Bars  — completion % per learning domain
///   • Donut — overall activity outcomes (done / attention / not started)
///   • Pie   — how the domains are spread across status bands
class _VisualInsights extends StatefulWidget {
  const _VisualInsights({required this.analysis});

  final ChildAnalysis analysis;

  @override
  State<_VisualInsights> createState() => _VisualInsightsState();
}

enum _ChartMode { bars, donut, pie }

class _VisualInsightsState extends State<_VisualInsights> {
  _ChartMode _mode = _ChartMode.bars;

  String _statusText(String level) {
    switch (level) {
      case 'extending':
        return 'Extending • ඉදිරියට';
      case 'achieved':
        return 'Achieved • සපුරා ඇත';
      case 'developing':
        return 'Developing • වර්ධනය වෙමින්';
      case 'emerging':
        return 'Emerging • ඇරඹෙමින්';
      default:
        return 'No data • දත්ත නැත';
    }
  }

  List<ChartDatum> _bars() {
    return [
      for (final d in widget.analysis.domains)
        ChartDatum(
          label: d.label,
          value: d.completionPercent.toDouble(),
          color: d.hasData ? _statusColor(d.statusLevel) : _T.muted,
          detail: d.hasData
              ? '${d.achieved}/${d.total} done • ${_statusText(d.statusLevel)}'
              : 'No tracked activities yet • තවම ක්‍රියාකාරකම් නැත',
        ),
    ];
  }

  /// Overall activity outcomes across every domain.
  ({
    List<ChartDatum> data,
    int percent,
    int total,
    int achieved,
    int attention,
    int notStarted
  }) _outcomes() {
    var achieved = 0, attention = 0, total = 0;
    for (final d in widget.analysis.domains) {
      total += d.total;
      achieved += d.achieved;
      attention += d.needsAttentionCount;
    }
    final notStarted = (total - achieved - attention).clamp(0, total);
    final percent = total > 0 ? (achieved / total * 100).round() : 0;
    final attentionPercent = total > 0 ? (attention / total * 100).round() : 0;
    final notStartedPercent =
        total > 0 ? (notStarted / total * 100).round() : 0;
    return (
      data: [
        ChartDatum(
          label: 'Done correctly • නිවැරදිව',
          value: achieved.toDouble(),
          color: _T.primary,
          detail:
              '$achieved activities completed correctly • $percent% of total',
        ),
        ChartDatum(
          label: 'Needs attention • අවධානය',
          value: attention.toDouble(),
          color: _T.accent,
          detail:
              '$attention activities still need support • $attentionPercent% of total',
        ),
        ChartDatum(
          label: 'Not started • ආරම්භ නැත',
          value: notStarted.toDouble(),
          color: _T.muted,
          detail:
              '$notStarted activities not started yet • $notStartedPercent% of total',
        ),
      ],
      percent: percent,
      total: total,
      achieved: achieved,
      attention: attention,
      notStarted: notStarted,
    );
  }

  /// How many domains fall into each status band.
  List<ChartDatum> _statusSpread() {
    const order = ['extending', 'achieved', 'developing', 'emerging', 'none'];
    final counts = <String, int>{};
    final domainCount = widget.analysis.domains.length;
    for (final d in widget.analysis.domains) {
      final key = d.hasData ? d.statusLevel : 'none';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return [
      for (final level in order)
        if ((counts[level] ?? 0) > 0)
          ChartDatum(
            label: _statusText(level),
            value: counts[level]!.toDouble(),
            color: level == 'none' ? _T.muted : _statusColor(level),
            detail: '${counts[level]} of $domainCount domains',
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final outcomes = _outcomes();

    final Widget chart;
    switch (_mode) {
      case _ChartMode.bars:
        chart = HBarChart(key: const ValueKey('bars'), data: _bars());
        break;
      case _ChartMode.donut:
        chart = ArcChart(
          key: const ValueKey('donut'),
          data: outcomes.data,
          diameter: 184,
          holeRatio: 0.62,
          centerValue: '${outcomes.percent}%',
          centerLabel: 'complete • සම්පූර්ණ',
        );
        break;
      case _ChartMode.pie:
        chart = ArcChart(
          key: const ValueKey('pie'),
          data: _statusSpread(),
          holeRatio: 0,
          emptyHint: 'No domains with data yet',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ChartToggle(
            mode: _mode,
            onChanged: (m) => setState(() => _mode = m),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      switch (_mode) {
                        _ChartMode.bars => 'Completion by learning domain',
                        _ChartMode.donut => 'Overall activity outcomes',
                        _ChartMode.pie => 'Domains by progress level',
                      },
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _T.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      switch (_mode) {
                        _ChartMode.bars =>
                          'Tap a bar to see completed activity counts and the current level.',
                        _ChartMode.donut =>
                          '${outcomes.total} tracked activities across ${widget.analysis.domains.length} domains.',
                        _ChartMode.pie =>
                          'Tap a slice to focus on how many domains sit in each progress band.',
                      },
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: _T.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.touch_app_rounded,
                      size: 13, color: _T.muted.withValues(alpha: 0.9)),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to explore',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _T.muted.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_mode == _ChartMode.donut) ...[
            const SizedBox(height: 14),
            _OutcomeHighlights(
              total: outcomes.total,
              percent: outcomes.percent,
              achieved: outcomes.achieved,
              attention: outcomes.attention,
              notStarted: outcomes.notStarted,
            ),
          ],
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOut,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SizeTransition(
                sizeFactor: anim,
                alignment: Alignment.topCenter,
                child: child,
              ),
            ),
            child: chart,
          ),
        ],
      ),
    );
  }
}

class _OutcomeHighlights extends StatelessWidget {
  const _OutcomeHighlights({
    required this.total,
    required this.percent,
    required this.achieved,
    required this.attention,
    required this.notStarted,
  });

  final int total;
  final int percent;
  final int achieved;
  final int attention;
  final int notStarted;

  int _share(int count) => total > 0 ? (count / total * 100).round() : 0;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _OutcomeStat(
        label: 'Done',
        count: achieved,
        share: _share(achieved),
        color: _T.primary,
        caption: 'Completed correctly',
      ),
      _OutcomeStat(
        label: 'Needs help',
        count: attention,
        share: _share(attention),
        color: _T.accent,
        caption: 'Needs teacher support',
      ),
      _OutcomeStat(
        label: 'Not started',
        count: notStarted,
        share: _share(notStarted),
        color: _T.muted,
        caption: 'Still untouched',
      ),
    ];
    final lead = stats.reduce((a, b) => a.count >= b.count ? a : b);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _T.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  total > 0
                      ? '$total tracked activities'
                      : 'No tracked activities yet',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _T.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percent% complete',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: _T.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 420;
              final rawWidth = wide
                  ? (constraints.maxWidth - 16) / 3
                  : (constraints.maxWidth - 8) / 2;
              final itemWidth = math.max(120.0, rawWidth);
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final stat in stats)
                    SizedBox(
                      width: itemWidth.clamp(120.0, constraints.maxWidth),
                      child: _OutcomeMetric(stat: stat),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.insights_rounded, size: 16, color: lead.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${lead.label} is the largest group right now.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _T.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OutcomeMetric extends StatelessWidget {
  const _OutcomeMetric({required this.stat});

  final _OutcomeStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: stat.color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: stat.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stat.label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _T.inkSoft,
                  ),
                ),
              ),
              Text(
                '${stat.share}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: stat.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${stat.count}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _T.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stat.caption,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _T.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutcomeStat {
  const _OutcomeStat({
    required this.label,
    required this.count,
    required this.share,
    required this.color,
    required this.caption,
  });

  final String label;
  final int count;
  final int share;
  final Color color;
  final String caption;
}

class _ChartToggle extends StatelessWidget {
  const _ChartToggle({required this.mode, required this.onChanged});

  final _ChartMode mode;
  final ValueChanged<_ChartMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _T.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _seg(_ChartMode.bars, Icons.bar_chart_rounded, 'Bars'),
          _seg(_ChartMode.donut, Icons.donut_large_rounded, 'Donut'),
          _seg(_ChartMode.pie, Icons.pie_chart_rounded, 'Pie'),
        ],
      ),
    );
  }

  Widget _seg(_ChartMode value, IconData icon, String label) {
    final selected = mode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? _T.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _T.primary.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? Colors.white : _T.inkSoft),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : _T.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Domain card ──────────────────────────────────────────────────────────────
class _DomainCard extends StatelessWidget {
  const _DomainCard({required this.domain});

  final DomainAnalysis domain;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(domain.statusLevel);
    final hasDetail =
        domain.strengths.isNotEmpty || domain.attention.isNotEmpty;

    final header = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  domain.label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _StatusChip(
                  label: domain.statusLabel.si.isNotEmpty
                      ? domain.statusLabel.si
                      : domain.statusLabel.en,
                  color: color),
            ],
          ),
          const SizedBox(height: 12),
          if (domain.hasData) ...[
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: domain.completionPercent / 100,
                      minHeight: 8,
                      backgroundColor: _T.line,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${domain.achieved}/${domain.total}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _T.inkSoft,
                  ),
                ),
              ],
            ),
          ] else
            const Text(
              'No tracked activities yet • තවම ක්‍රියාකාරකම් නැත',
              style: TextStyle(fontSize: 12.5, color: _T.muted),
            ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: hasDetail
          ? Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                shape: const RoundedRectangleBorder(),
                title: header,
                children: [
                  if (domain.strengths.isNotEmpty)
                    _ActivityList(
                      title: 'Done correctly • නිවැරදිව කළා',
                      color: _T.primary,
                      icon: Icons.check_circle_rounded,
                      items: domain.strengths,
                    ),
                  if (domain.attention.isNotEmpty)
                    _ActivityList(
                      title: 'Needs attention • අවධානය යොමු කරන්න',
                      color: _T.accent,
                      icon: Icons.flag_rounded,
                      items: domain.attention,
                    ),
                ],
              ),
            )
          : header,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.title,
    required this.color,
    required this.icon,
    required this.items,
  });

  final String title;
  final Color color;
  final IconData icon;
  final List<ActivityItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 6),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(fontSize: 13, color: _T.ink),
                  ),
                ),
                if (item.isAchieved && item.score > 0)
                  Text(
                    '⭐ ${item.score}',
                    style: const TextStyle(fontSize: 12, color: _T.inkSoft),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── Small shared pieces ──────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.sinhala});

  final String label;
  final String sinhala;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            sinhala,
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

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Column(
        children: [
          Icon(icon, size: 52, color: _T.muted),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: _T.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final Color color;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry • නැවත'),
            style: FilledButton.styleFrom(backgroundColor: _T.primary),
          ),
        ],
      ),
    );
  }
}
