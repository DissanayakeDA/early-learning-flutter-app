import 'package:flutter/material.dart';

import '../../../../core/localization/tr.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../../teacher_dashboard/data/models/analysis_models.dart';
import '../../../teacher_dashboard/data/services/teacher_analysis_service.dart';
import '../../../teacher_dashboard/presentation/widgets/analysis_charts.dart';
import '../../data/models/attendance_models.dart';
import '../../data/services/attendance_service.dart';
import '../widgets/insight_charts.dart';

/// Teacher dashboard → student insights.
///
/// The teacher picks a student and a time window; the screen shows the child's
/// attendance story (rate donut, weekly trend line, day-by-day calendar) next
/// to their activity story (overall completion, per-area bars, weekly
/// completions) — each reading through a different chart form on purpose, so
/// rate, trend, pattern and split each get the graph that fits.
class StudentInsightsScreen extends StatefulWidget {
  const StudentInsightsScreen({
    super.key,
    this.authService,
    this.attendanceService,
    this.analysisService,
  });

  final AuthService? authService;
  final AttendanceService? attendanceService;
  final TeacherAnalysisService? analysisService;

  @override
  State<StudentInsightsScreen> createState() => _StudentInsightsScreenState();
}

// ── Design tokens (match teacher_dashboard_screen) ───────────────────────────
class _T {
  static const primary = Color(0xFF0D8B6F);
  static const accent = Color(0xFFFF8F00);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
  static const danger = Color(0xFFE05252);
  static const muted = Color(0xFF9AA8A3);
}

/// Fixed categorical order for the per-area bars — hues follow the area, never
/// its rank, so switching students/windows never repaints a surviving area.
const _sourcePalette = [
  Color(0xFF0D8B6F),
  Color(0xFF7E57C2),
  Color(0xFF1E88E5),
  Color(0xFFFF8F00),
  Color(0xFFD81B60),
  Color(0xFF00ACC1),
  Color(0xFFF4511E),
  Color(0xFF5C6BC0),
];

class _StudentInsightsScreenState extends State<StudentInsightsScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  late final AttendanceService _service = widget.attendanceService ??
      AttendanceService(authService: _authService);
  late final TeacherAnalysisService _analysisService = widget.analysisService ??
      TeacherAnalysisService(authService: _authService);

  List<StudentSummary> _students = const [];
  String? _studentId;
  int _days = 84;

  ChildInsights? _insights;
  bool _loadingMeta = true;
  bool _loadingInsights = false;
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
      final students = await _analysisService.fetchStudents();
      if (!mounted) return;
      setState(() {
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

  Future<void> _loadInsights() async {
    final childId = _studentId;
    if (childId == null) return;
    setState(() {
      _loadingInsights = true;
      _error = null;
    });
    try {
      final insights = await _service.fetchInsights(childId, days: _days);
      if (!mounted) return;
      setState(() {
        _insights = insights;
        _loadingInsights = false;
      });
    } on AttendanceException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loadingInsights = false;
      });
    }
  }

  void _onStudentChanged(String? id) {
    if (id == null) return;
    setState(() => _studentId = id);
    _loadInsights();
  }

  void _onDaysChanged(int days) {
    if (days == _days) return;
    setState(() => _days = days);
    if (_studentId != null) _loadInsights();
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
          'Student insights • සිසු තීක්ෂ්ණතා',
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
          studentId: _studentId,
          days: _days,
          onStudentChanged: _onStudentChanged,
          onDaysChanged: _onDaysChanged,
        ),
        const SizedBox(height: 16),
        if (_error != null)
          _Banner(
            message: _error!,
            onRetry: _studentId == null ? _loadMeta : _loadInsights,
          )
        else if (_studentId == null)
          const _EmptyHint(
            icon: Icons.person_search_rounded,
            title: 'සිසුවෙකු තෝරන්න',
            subtitle: 'Pick a student to see their attendance and activity insights.',
          )
        else if (_loadingInsights)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_T.primary),
              ),
            ),
          )
        else if (_insights != null)
          ..._buildInsights(_insights!),
      ],
    );
  }

  List<Widget> _buildInsights(ChildInsights ins) {
    final a = ins.attendanceSummary;
    return [
      // ── Attendance ──────────────────────────────────────────────────────
      _SectionLabel(
        label: 'Attendance • පැමිණීම',
        sub: '${ins.windowFrom} → ${ins.windowTo}',
      ),
      const SizedBox(height: 10),
      _ChartCard(
        title: tr(context, 'සමස්ත පැමිණීම', ta: 'மொத்த வருகை', en: 'Overall attendance'),
        child: Column(
          children: [
            ArcChart(
              data: [
                ChartDatum(
                  label: tr(context, 'පැමිණ ඇත', ta: 'வந்துள்ளார்', en: 'Present'),
                  value: a.present.toDouble(),
                  color: _T.primary,
                  detail: tr(context, 'දින', ta: 'நாட்கள்', en: 'days'),
                ),
                ChartDatum(
                  label: tr(context, 'ප්‍රමාදයි', ta: 'தாமதம்', en: 'Late'),
                  value: a.late.toDouble(),
                  color: _T.accent,
                  detail: tr(context, 'දින', ta: 'நாட்கள்', en: 'days'),
                ),
                ChartDatum(
                  label: tr(context, 'නොපැමිණි', ta: 'வரவில்லை', en: 'Absent'),
                  value: a.absent.toDouble(),
                  color: _T.danger,
                  detail: tr(context, 'දින', ta: 'நாட்கள்', en: 'days'),
                ),
              ],
              centerValue: '${a.attendanceRatePercent}%',
              centerLabel: tr(context, 'පැමිණීමේ අනුපාතය', ta: 'வருகை விகிதம்', en: 'Attendance rate'),
              emptyHint: tr(
                context,
                'තවම පැමිණීම් සලකුණු කර නැත',
                ta: 'இன்னும் வருகை குறிக்கப்படவில்லை',
                en: 'No attendance marked in this window yet.',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatTile(
                  value: '${a.markedDays}',
                  label: tr(context, 'සලකුණු දින', ta: 'குறித்த நாட்கள்', en: 'Marked days'),
                ),
                const SizedBox(width: 10),
                _StatTile(
                  value: '${a.currentStreak}',
                  label: tr(context, 'අඛණ්ඩ දින', ta: 'தொடர் நாட்கள்', en: 'Day streak'),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _ChartCard(
        title: tr(context, 'සතිපතා ප්‍රවණතාව', ta: 'வாராந்திர போக்கு', en: 'Weekly trend'),
        subtitle: tr(
          context,
          'සතියකට පැමිණීමේ අනුපාතය',
          ta: 'வாரத்திற்கு வருகை விகிதம்',
          en: 'Attendance rate per week — gaps are unmarked weeks',
        ),
        child: TrendLineChart(
          data: [
            for (final w in ins.weekly)
              TrendPoint(
                label: _weekLabel(w.weekStart),
                value: w.ratePercent?.toDouble(),
                detail:
                    '${w.present + w.late}/${w.marked} ${tr(context, 'දින පැමිණ ඇත', ta: 'நாட்கள் வந்துள்ளார்', en: 'days attended')}'
                    '${w.late > 0 ? ' • ${w.late} ${tr(context, 'ප්‍රමාද', ta: 'தாமதம்', en: 'late')}' : ''}',
              ),
          ],
          color: _T.primary,
        ),
      ),
      const SizedBox(height: 12),
      _ChartCard(
        title: tr(context, 'දින සිතියම', ta: 'நாள் வரைபடம்', en: 'Day-by-day calendar'),
        child: AttendanceHeatmap(
          from: DateTime.parse(ins.windowFrom),
          to: DateTime.parse(ins.windowTo),
          statusByDate: {for (final d in ins.daily) d.date: d.status},
          keys: [
            HeatmapKey(
              status: AttendanceStatus.present,
              color: _T.primary,
              label: tr(context, 'පැමිණ ඇත', ta: 'வந்துள்ளார்', en: 'Present'),
            ),
            HeatmapKey(
              status: AttendanceStatus.late,
              color: _T.accent,
              label: tr(context, 'ප්‍රමාදයි', ta: 'தாமதம்', en: 'Late'),
            ),
            HeatmapKey(
              status: AttendanceStatus.absent,
              color: _T.danger,
              label: tr(context, 'නොපැමිණි', ta: 'வரவில்லை', en: 'Absent'),
            ),
          ],
          unmarkedLabel: tr(context, 'නොසලකුණු', ta: 'குறிக்கப்படவில்லை', en: 'Not marked'),
        ),
      ),
      const SizedBox(height: 18),

      // ── Activity completion ─────────────────────────────────────────────
      _SectionLabel(
        label: 'Activity completion • ක්‍රියාකාරකම්',
        sub: tr(
          context,
          'සම්පූර්ණ කළ ක්‍රියාකාරකම්: ${ins.totalCompleted}/${ins.totalActivities}',
          ta: 'முடித்த செயல்பாடுகள்: ${ins.totalCompleted}/${ins.totalActivities}',
          en: 'Completed ${ins.totalCompleted} of ${ins.totalActivities} activities',
        ),
      ),
      const SizedBox(height: 10),
      _ChartCard(
        title: tr(context, 'සමස්ත ප්‍රගතිය', ta: 'மொத்த முன்னேற்றம்', en: 'Overall progress'),
        child: Column(
          children: [
            ArcChart(
              data: [
                ChartDatum(
                  label: tr(context, 'සම්පූර්ණයි', ta: 'முடிந்தது', en: 'Completed'),
                  value: ins.totalCompleted.toDouble(),
                  color: _T.primary,
                ),
                ChartDatum(
                  label: tr(context, 'ඉතිරි', ta: 'மீதம்', en: 'Remaining'),
                  value: (ins.totalActivities - ins.totalCompleted)
                      .clamp(0, 1 << 31)
                      .toDouble(),
                  color: _T.line,
                ),
              ],
              centerValue: '${ins.completionPercent}%',
              centerLabel: tr(context, 'සම්පූර්ණ කර ඇත', ta: 'முடிக்கப்பட்டது', en: 'Completed'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatTile(
                  value: '${ins.totalPlays}',
                  label: tr(context, 'ක්‍රීඩා වාර', ta: 'விளையாடிய முறை', en: 'Total plays'),
                ),
                const SizedBox(width: 10),
                _StatTile(
                  value: _fmtDuration(ins.totalTimeSeconds),
                  label: tr(context, 'ගත කළ කාලය', ta: 'செலவழித்த நேரம்', en: 'Time spent'),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _ChartCard(
        title: tr(context, 'ක්ෂේත්‍ර අනුව', ta: 'பகுதி வாரியாக', en: 'By learning area'),
        child: HBarChart(
          data: [
            for (var i = 0; i < ins.bySource.length; i++)
              ChartDatum(
                label: _sourceLabel(ins.bySource[i].source),
                value: ins.bySource[i].percent.toDouble(),
                color: _sourcePalette[i % _sourcePalette.length],
                detail:
                    '${ins.bySource[i].completed}/${ins.bySource[i].total} ${tr(context, 'සම්පූර්ණයි', ta: 'முடிந்தது', en: 'completed')}',
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _ChartCard(
        title: tr(context, 'සතිපතා සම්පූර්ණ කිරීම්', ta: 'வாராந்திர நிறைவுகள்', en: 'Completions per week'),
        subtitle: tr(
          context,
          'සතියක් තුළ සම්පූර්ණ කළ ක්‍රියාකාරකම් ගණන',
          ta: 'ஒரு வாரத்தில் முடித்த செயல்பாடுகளின் எண்ணிக்கை',
          en: 'Activities the child finished each week',
        ),
        child: WeeklyBarChart(
          data: [
            for (final w in ins.weeklyCompletions)
              TrendPoint(
                label: _weekLabel(w.weekStart),
                value: w.count.toDouble(),
                detail: tr(
                  context,
                  'ක්‍රියාකාරකම් ${w.count} ක්',
                  ta: '${w.count} செயல்பாடுகள்',
                  en: '${w.count} activities completed',
                ),
              ),
          ],
          color: _T.accent,
        ),
      ),
    ];
  }

  /// 'YYYY-MM-DD' → 'M/D' (compact x-axis label).
  String _weekLabel(String weekStart) {
    final d = DateTime.tryParse(weekStart);
    if (d == null) return weekStart;
    return '${d.month}/${d.day}';
  }

  String _fmtDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  String _sourceLabel(String source) {
    switch (source) {
      case 'math':
        return tr(context, 'ගණිතය', ta: 'கணிதம்', en: 'Maths');
      case 'sel':
        return tr(context, 'හැඟීම් හා සබඳතා', ta: 'உணர்வுகள்', en: 'Feelings (SEL)');
      case 'healthy_me':
        return tr(context, 'නිරෝගී මම', ta: 'ஆரோக்கியம்', en: 'Healthy Me');
      case 'good_habits':
        return tr(context, 'හොඳ පුරුදු', ta: 'நல்ல பழக்கங்கள்', en: 'Good Habits');
      case 'stories':
        return tr(context, 'කතන්දර', ta: 'கதைகள்', en: 'Stories');
      case 'little_explorer':
        return tr(context, 'කුඩා ගවේෂකයා', ta: 'சிறு ஆய்வாளர்', en: 'Little Explorer');
      case 'pre_reading':
        return tr(context, 'පූර්ව කියවීම', ta: 'முன் வாசிப்பு', en: 'Pre-reading');
      case 'fine_motor':
        return tr(context, 'සියුම් චලන', ta: 'நுண் இயக்கம்', en: 'Fine motor');
      default:
        // Fallback: 'letter_practice' → 'Letter practice'.
        final words = source.replaceAll('_', ' ');
        return words.isEmpty
            ? source
            : words[0].toUpperCase() + words.substring(1);
    }
  }
}

// ── Controls (student picker + window chips) ──────────────────────────────────
class _ControlsCard extends StatelessWidget {
  const _ControlsCard({
    required this.students,
    required this.studentId,
    required this.days,
    required this.onStudentChanged,
    required this.onDaysChanged,
  });

  final List<StudentSummary> students;
  final String? studentId;
  final int days;
  final ValueChanged<String?> onStudentChanged;
  final ValueChanged<int> onDaysChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'සිසුවා', ta: 'மாணவர்', en: 'Student'),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: _T.inkSoft,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: _T.bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _T.line),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: studentId,
                isExpanded: true,
                hint: Text(
                  tr(context, 'සිසුවෙකු තෝරන්න', ta: 'மாணவரைத் தேர்ந்தெடு', en: 'Pick a student'),
                  style: const TextStyle(fontSize: 14, color: _T.muted),
                ),
                icon: const Icon(Icons.expand_more_rounded, color: _T.inkSoft),
                items: [
                  for (final s in students)
                    DropdownMenuItem(
                      value: s.id,
                      child: Text(
                        s.studentId != null
                            ? '${s.displayName} (${s.studentId})'
                            : s.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _T.ink,
                        ),
                      ),
                    ),
                ],
                onChanged: onStudentChanged,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr(context, 'කාල සීමාව', ta: 'கால அளவு', en: 'Window'),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: _T.inkSoft,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final option in const [
                (28, '4'),
                (56, '8'),
                (84, '12'),
              ]) ...[
                Expanded(
                  child: _WindowChip(
                    label:
                        '${option.$2} ${tr(context, 'සති', ta: 'வாரங்கள்', en: 'weeks')}',
                    selected: days == option.$1,
                    onTap: () => onDaysChanged(option.$1),
                  ),
                ),
                if (option.$1 != 84) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _WindowChip extends StatelessWidget {
  const _WindowChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _T.primary : _T.bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? _T.primary : _T.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : _T.inkSoft,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Building blocks ───────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, this.sub});

  final String label;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          if (sub != null)
            Text(
              sub!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _T.inkSoft,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, this.subtitle, required this.child});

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
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: _T.inkSoft,
                ),
              ),
            ),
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
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: _T.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _T.line),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _T.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _T.inkSoft,
              ),
            ),
          ],
        ),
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: _T.muted),
          const SizedBox(height: 12),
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
  const _Banner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.danger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.danger.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: _T.danger),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _T.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(tr(context, 'නැවත උත්සාහ කරන්න', ta: 'மீண்டும் முயற்சி', en: 'Retry')),
              style: TextButton.styleFrom(foregroundColor: _T.danger),
            ),
          ),
        ],
      ),
    );
  }
}
