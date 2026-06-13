import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../main.dart' show storageServiceProvider;
import '../../core/services/analytics_service.dart';
import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import 'models/child_report.dart';

/// Parent-facing analytics: for each child, headline totals plus per-domain
/// strengths and focus areas, computed by the backend from real play data.
///
/// Sinhala-first to match the rest of the app, with short English glosses.
class ParentDashboardScreen extends ConsumerStatefulWidget {
  const ParentDashboardScreen({super.key, this.authService});

  /// Injectable for tests; defaults to a fresh [AuthService] in app usage.
  final AuthService? authService;

  @override
  ConsumerState<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen> {
  late final AuthService _auth = widget.authService ?? AuthService();
  late final AnalyticsService _analytics = AnalyticsService(
    storage: ref.read(storageServiceProvider),
    auth: _auth,
  );

  List<ChildProfile> _children = const [];
  String? _selectedChildId;

  bool _loading = true;
  String? _error;
  ChildSummary _summary = ChildSummary.empty;
  ChildReport _report = ChildReport.empty;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  /// Resolve the parent's children, pick the active one, then load its report.
  Future<void> _bootstrap() async {
    try {
      final user = await _auth.me();
      final children = user?.children ?? const <ChildProfile>[];
      final active = await _auth.activeChildId(user);
      if (!mounted) return;
      setState(() {
        _children = children;
        _selectedChildId =
            active ?? (children.isNotEmpty ? children.first.id : null);
      });
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'තොරතුරු ලබා ගත නොහැකි විය. (Could not load report.)';
      });
    }
  }

  /// Push any unsynced play data, then fetch the freshest summary + report.
  Future<void> _load() async {
    final childId = _selectedChildId;
    if (childId == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Best-effort: get the latest local sessions onto the server first.
      await _analytics.syncPendingAttempts(childId);
      final summaryJson = await _analytics.fetchSummary(childId);
      final reportJson = await _analytics.fetchReport(childId);
      if (!mounted) return;
      setState(() {
        _summary = ChildSummary.fromJson(summaryJson);
        _report = ChildReport.fromJson(reportJson);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _onSelectChild(String? childId) {
    if (childId == null || childId == _selectedChildId) return;
    setState(() => _selectedChildId = childId);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F6),
      appBar: AppBar(
        title: const Text('දරුවාගේ වාර්තාව'),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_children.isEmpty) {
      return _centeredMessage(
        'තවම දරුවන් එක් කර නැත. (No children added yet.)',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _childSelector(),
        const SizedBox(height: 16),
        if (_error != null) ...[
          _errorBanner(_error!),
          const SizedBox(height: 16),
        ],
        _summaryGrid(),
        const SizedBox(height: 24),
        _section('ශක්තීන් (Strengths)', _report.strengths,
            empty: 'තවම ශක්තියක් ලෙස ලකුණු කිරීමට තරම් දත්ත නැත.',
            accent: const Color(0xFF2F9E44)),
        const SizedBox(height: 20),
        _section('අවධානය යොමු කළ යුතු තැන් (Focus areas)', _report.focusAreas,
            empty: 'විශේෂයෙන් අවධානය යොමු කළ යුතු දුර්වලතා නැත. 🎉',
            accent: const Color(0xFFE8590C)),
        const SizedBox(height: 24),
        _allDomains(),
      ],
    );
  }

  // ── Child selector ──────────────────────────────────────────────────────────

  Widget _childSelector() {
    if (_children.length <= 1) {
      final only = _children.isNotEmpty ? _displayName(_children.first) : '';
      return _card(
        child: Row(
          children: [
            const Icon(Icons.child_care_rounded, color: Color(0xFF0D8B6F)),
            const SizedBox(width: 12),
            Text(only,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }
    return _card(
      child: Row(
        children: [
          const Icon(Icons.child_care_rounded, color: Color(0xFF0D8B6F)),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedChildId,
                items: _children
                    .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(_displayName(c)),
                        ))
                    .toList(),
                onChanged: _onSelectChild,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Summary cards ─────────────────────────────────────────────────────────────

  Widget _summaryGrid() {
    final cards = [
      _stat('ලකුණු', '${_summary.totalPoints}', Icons.star_rounded,
          const Color(0xFFF59F00)),
      _stat('සම්පූර්ණ කළ', '${_summary.activitiesCompleted}',
          Icons.task_alt_rounded, const Color(0xFF2F9E44)),
      _stat('සාර්ථකත්වය', '${(_summary.overallSuccessRate * 100).round()}%',
          Icons.trending_up_rounded, const Color(0xFF1971C2)),
      _stat('කාලය', _formatDuration(_summary.totalTimeSeconds),
          Icons.timer_rounded, const Color(0xFF7048E8)),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: cards,
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return _card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(value,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }

  // ── Strength / focus sections ────────────────────────────────────────────────

  Widget _section(String title, List<DomainStat> items,
      {required String empty, required Color accent}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        if (items.isEmpty)
          _card(
            child: Text(empty,
                style: const TextStyle(color: Color(0xFF6B7280))),
          )
        else
          ...items.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _card(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_domainName(d.domain),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(d.message,
                                style: const TextStyle(
                                    fontSize: 13, color: Color(0xFF4B5563))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  // ── Per-domain detail ─────────────────────────────────────────────────────────

  Widget _allDomains() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('සෑම ක්ෂේත්‍රයක්ම (All areas)',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        if (_report.domains.isEmpty)
          _card(
            child: const Text(
              'තවම ක්‍රියාකාරකම් වාර්තා වී නැත. දරුවා ක්‍රීඩා කළ පසු මෙහි දත්ත පෙනේ.\n'
              '(No activity recorded yet — data appears once your child plays.)',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          )
        else
          ..._report.domains.map(_domainRow),
      ],
    );
  }

  Widget _domainRow(DomainStat d) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(_domainName(d.domain),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Text('${(d.successRate * 100).round()}%',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: Color(0xFF0D8B6F))),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: d.successRate.clamp(0, 1),
                minHeight: 8,
                backgroundColor: const Color(0xFFE5E7EB),
                color: _levelColor(d.level),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'උත්සාහ: ${d.sessions}  •  සමත්: ${d.passes}  •  '
              'සාමාන්‍ය උත්සාහ/සමත්: ${d.avgTriesToPass.toStringAsFixed(1)}  •  '
              'සාමාන්‍ය කාලය: ${_formatDuration(d.avgDurationSeconds)}  •  '
              'ලකුණු: ${d.points}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Small helpers ─────────────────────────────────────────────────────────────

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _errorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD8A8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Color(0xFFE8590C)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(message,
                  style: const TextStyle(color: Color(0xFF8A4B0A)))),
        ],
      ),
    );
  }

  Widget _centeredMessage(String text) {
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280))),
        ),
      ],
    );
  }

  String _displayName(ChildProfile c) {
    final nick = c.nickname?.trim() ?? '';
    return nick.isNotEmpty ? nick : c.name.trim();
  }

  static String _domainName(String domain) {
    switch (domain) {
      case 'MATH':
        return 'ගණිතය (Maths)';
      case 'LITERACY':
        return 'අකුරු හා භාෂාව (Letters)';
      case 'HEALTH':
        return 'සෞඛ්‍ය පුරුදු (Healthy habits)';
      case 'EXPLORER':
        return 'ගවේෂණය (Exploring)';
      default:
        return 'සාමාන්‍ය (General)';
    }
  }

  static Color _levelColor(String level) {
    switch (level) {
      case 'strength':
        return const Color(0xFF2F9E44);
      case 'focus':
        return const Color(0xFFE8590C);
      default:
        return const Color(0xFF1971C2);
    }
  }

  static String _formatDuration(int seconds) {
    if (seconds <= 0) return '0 මි.';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m == 0) return '$s තත්.';
    if (s == 0) return '$m මි.';
    return '$m මි. $s තත්.';
  }
}
