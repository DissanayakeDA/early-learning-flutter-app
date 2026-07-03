import 'package:flutter/material.dart';

import '../../core/services/progress_service.dart';
import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../../core/localization/tr.dart';

/// Parent-facing progress report for a child: how many times each activity was
/// played and how much time was spent on it. Reached from the parent dashboard
/// and shares its exact design language (gradient header, stat cards, section
/// labels, soft surface cards) — only the content differs.
///
/// Data comes from `GET /activity-usage/:childId/summary`, which the backend
/// fills in from every math/sel/feature-game completion. Counts are exact;
/// time is "screen-open → completion" of each play (so abandoned plays and a
/// few games that never report completion are not reflected — see CLAUDE.md).
class ChildProgressScreen extends StatefulWidget {
  const ChildProgressScreen({
    super.key,
    this.authService,
    this.initialChildId,
  });

  final AuthService? authService;

  /// Which child to show first; defaults to the active child.
  final String? initialChildId;

  @override
  State<ChildProgressScreen> createState() => _ChildProgressScreenState();
}

// ── Design tokens (shared look with the parent dashboard) ────────────────────
class _T {
  static const primary = Color(0xFF0D8B6F);
  static const primaryDark = Color(0xFF0A6E58);
  static const accent = Color(0xFFFF8F00);
  static const accentSoft = Color(0xFFFFF3D6);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
}

class _ChildProgressScreenState extends State<ChildProgressScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  final _progressService = ProgressService();

  AuthUser? _user;
  String? _selectedChildId;
  ChildUsageSummary _summary = ChildUsageSummary.empty;

  bool _loadingUser = true;
  bool _loadingSummary = false;
  bool _userFailed = false;
  bool _summaryFailed = false;

  List<ChildProfile> get _children => _user?.children ?? const [];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() {
      _loadingUser = true;
      _userFailed = false;
    });
    final user = await _authService.me();
    if (!mounted) return;
    if (user == null || user.children.isEmpty) {
      setState(() {
        _user = user;
        _userFailed = user == null;
        _loadingUser = false;
      });
      return;
    }
    final activeId = await _authService.activeChildId(user);
    if (!mounted) return;

    final selected = widget.initialChildId ?? activeId ?? user.children.first.id;
    setState(() {
      _user = user;
      _selectedChildId = user.children.any((c) => c.id == selected)
          ? selected
          : user.children.first.id;
      _loadingUser = false;
    });
    await _loadSummary();
  }

  Future<void> _loadSummary() async {
    final childId = _selectedChildId;
    if (childId == null) return;
    setState(() {
      _loadingSummary = true;
      _summaryFailed = false;
    });
    try {
      final summary = await _progressService.fetchSummary(childId);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loadingSummary = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _summary = ChildUsageSummary.empty;
        _summaryFailed = true;
        _loadingSummary = false;
      });
    }
  }

  void _selectChild(String childId) {
    if (childId == _selectedChildId) return;
    setState(() {
      _selectedChildId = childId;
      _summary = ChildUsageSummary.empty;
    });
    _loadSummary();
  }

  String _displayName(ChildProfile c) =>
      c.nickname?.isNotEmpty == true ? c.nickname! : c.name;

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
        title: Text(
          tr(context, 'ප්‍රගතිය', ta: 'முன்னேற்றம்', en: 'Progress'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: tr(context, 'නැවුම් කරන්න', ta: 'புதுப்பி', en: 'Refresh'),
            onPressed: _loadingUser || _loadingSummary ? null : _loadSummary,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loadingUser
          ? const _Spinner()
          : _userFailed
              ? _ErrorView(
                  message: tr(context, 'ප්‍රගතිය පූරණය කළ නොහැක.', ta: 'முன்னேற்றத்தை ஏற்ற முடியவில்லை.', en: 'Could not load progress.'), onRetry: _loadUser)
              : _children.isEmpty
                  ? _EmptyCard(
                      icon: Icons.child_care_rounded,
                      text: tr(context, 'තවම දරුවෙක් එක් කර නැත.', ta: 'இன்னும் குழந்தை சேர்க்கப்படவில்லை.', en: 'No child added yet.'),
                    )
                  : RefreshIndicator(
                      color: _T.primary,
                      onRefresh: _loadSummary,
                      child: _buildContent(),
                    ),
    );
  }

  Widget _buildContent() {
    final activeChild = _children.firstWhere(
      (c) => c.id == _selectedChildId,
      orElse: () => _children.first,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _Header(name: _displayName(activeChild)),
        if (_children.length > 1) ...[
          const SizedBox(height: 16),
          _ChildPicker(
            children: _children,
            selectedId: _selectedChildId,
            displayName: _displayName,
            onSelect: _selectChild,
          ),
        ],
        const SizedBox(height: 20),
        if (_loadingSummary)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: _Spinner(),
          )
        else if (_summaryFailed)
          _ErrorView(
            message: tr(context, 'ප්‍රගතිය පූරණය කළ නොහැක.', ta: 'முன்னேற்றத்தை ஏற்ற முடியவில்லை.', en: 'Could not load progress.'),
            onRetry: _loadSummary,
          )
        else if (_summary.isEmpty)
          _EmptyCard(
            icon: Icons.insights_rounded,
            text: tr(context, 'තවම ක්‍රියාකාරකම් කර නැත.\nදරුවා සෙල්ලම් කිරීමට පටන් ගත් විට ප්‍රගතිය මෙහි පෙන්වයි.', ta: 'இன்னும் செயல்பாடுகள் எதுவும் செய்யப்படவில்லை.\nகுழந்தை விளையாடத் தொடங்கும்போது முன்னேற்றம் இங்கே காட்டப்படும்.', en: 'No activities played yet.\nProgress will show here once the child starts playing.'),
          )
        else
          ..._buildSummary(),
      ],
    );
  }

  List<Widget> _buildSummary() {
    final s = _summary;
    return [
      _SectionLabel(label: tr(context, 'සාරාංශය', ta: 'கண்ணோட்டம்', en: 'Overview')),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.sports_esports_rounded,
              iconColor: _T.accent,
              iconBg: _T.accentSoft,
              value: '${s.totalPlays}',
              label: tr(context, 'වාර ගණන', ta: 'மொத்த விளையாட்டுகள்', en: 'Total Plays'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.schedule_rounded,
              iconColor: _T.primary,
              iconBg: const Color(0xFFDDF3EC),
              value: _formatDuration(context, s.totalTimeSeconds),
              label: tr(context, 'මුළු කාලය', ta: 'மொத்த நேரம்', en: 'Total Time'),
            ),
          ),
        ],
      ),
      if (s.bySource.length > 1) ...[
        const SizedBox(height: 22),
        _SectionLabel(label: tr(context, 'කාණ්ඩ අනුව', ta: 'வகை வாரியாக', en: 'By Category')),
        const SizedBox(height: 10),
        for (final src in s.bySource) ...[
          _SourceRow(
            label: _sourceLabel(context, src.source),
            icon: _sourceIcon(src.source),
            playCount: src.playCount,
            durationLabel: _formatDuration(context, src.totalTimeSeconds),
          ),
          const SizedBox(height: 10),
        ],
      ],
      const SizedBox(height: 22),
      _SectionLabel(label: tr(context, 'ක්‍රියාකාරකම්', ta: 'செயல்பாடுகள்', en: 'Activities')),
      const SizedBox(height: 10),
      for (final a in s.activities) ...[
        _ActivityCard(
          title: a.title,
          sourceLabel: _sourceLabel(context, a.source),
          icon: _sourceIcon(a.source),
          playCount: a.playCount,
          durationLabel: _formatDuration(context, a.totalTimeSeconds),
          lastPlayedLabel: _lastPlayedLabel(context, a.lastPlayedAt),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }
}

// ── Sinhala formatting helpers ───────────────────────────────────────────────

/// Friendly Sinhala duration: "මිනිත්තුවකට අඩු", "12 මිනිත්තු", "1 පැය 5 මිනි.".
String _formatDuration(BuildContext context, int totalSeconds) {
  if (totalSeconds <= 0) return tr(context, '0 මිනිත්තු', ta: '0 நிமிடங்கள்', en: '0 minutes');
  if (totalSeconds < 60) return tr(context, 'මිනිත්තුවකට අඩු', ta: 'ஒரு நிமிடத்திற்கும் குறைவு', en: 'Less than a minute');
  final totalMinutes = totalSeconds ~/ 60;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours > 0) {
    return minutes > 0
        ? tr(context, '$hours පැය $minutes මිනි.', ta: '$hours மணி $minutes நிமி.', en: '$hours hr $minutes min')
        : tr(context, '$hours පැය', ta: '$hours மணி', en: '$hours hr');
  }
  return tr(context, '$minutes මිනිත්තු', ta: '$minutes நிமிடங்கள்', en: '$minutes minutes');
}

String _sourceLabel(BuildContext context, String source) {
  return switch (source) {
    'math' => tr(context, 'ගණිතය', ta: 'கணிதம்', en: 'Math'),
    'sel' => tr(context, 'හැඟීම් අධ්‍යාපනය', ta: 'சமூக உணர்ச்சி கற்றல்', en: 'Social Emotional'),
    'healthy_me' => tr(context, 'සෞඛ්‍ය', ta: 'சுகாதாரம்', en: 'Healthy Me'),
    'little_explorer' => tr(context, 'ගවේෂණ', ta: 'ஆராய்ச்சி', en: 'Little Explorer'),
    'stories' => tr(context, 'කතන්දර', ta: 'கதைகள்', en: 'Stories'),
    'good_habits' => tr(context, 'හොඳ පුරුදු', ta: 'நல்ல பழக்கங்கள்', en: 'Good Habits'),
    'letter_practice' => tr(context, 'අකුරු', ta: 'எழுத்து பயிற்சி', en: 'Letter Writing'),
    'literacy' => tr(context, 'සාක්ෂරතාව', ta: 'வாசிப்பு திறன்', en: 'Literacy'),
    'themes' => tr(context, 'නිර්මාණ', ta: 'தீம்கள்', en: 'Themes'),
    final other => other,
  };
}

IconData _sourceIcon(String source) {
  switch (source) {
    case 'math':
      return Icons.calculate_rounded;
    case 'sel':
      return Icons.favorite_rounded;
    case 'healthy_me':
      return Icons.health_and_safety_rounded;
    case 'little_explorer':
      return Icons.explore_rounded;
    case 'stories':
      return Icons.menu_book_rounded;
    case 'good_habits':
      return Icons.thumb_up_rounded;
    case 'letter_practice':
      return Icons.draw_rounded;
    default:
      return Icons.sports_esports_rounded;
  }
}

String _lastPlayedLabel(BuildContext context, DateTime? dt) {
  if (dt == null) return '';
  final local = dt.toLocal();
  final now = DateTime.now();
  final d0 = DateTime(now.year, now.month, now.day);
  final d1 = DateTime(local.year, local.month, local.day);
  final diff = d0.difference(d1).inDays;
  if (diff <= 0) return tr(context, 'අද', ta: 'இன்று', en: 'Today');
  if (diff == 1) return tr(context, 'ඊයේ', ta: 'நேற்று', en: 'Yesterday');
  if (diff < 7) return tr(context, 'දින $diff කට පෙර', ta: '$diff நாட்களுக்கு முன்பு', en: '$diff days ago');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '${local.year}-$m-$d';
}

// ── Reusable building blocks (mirrors the parent dashboard) ──────────────────

class _Header extends StatelessWidget {
  const _Header({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_T.primary, _T.primaryDark],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _T.primary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Text('📊', style: TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'ප්‍රගති වාර්තාව', ta: 'முன்னேற்ற அறிக்கை', en: 'Progress Report'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildPicker extends StatelessWidget {
  const _ChildPicker({
    required this.children,
    required this.selectedId,
    required this.displayName,
    required this.onSelect,
  });

  final List<ChildProfile> children;
  final String? selectedId;
  final String Function(ChildProfile) displayName;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: children.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = children[i];
          final selected = c.id == selectedId;
          return ChoiceChip(
            label: Text(displayName(c)),
            selected: selected,
            onSelected: (_) => onSelect(c.id),
            showCheckmark: false,
            backgroundColor: _T.surface,
            selectedColor: _T.primary,
            side: BorderSide(color: selected ? _T.primary : _T.line),
            labelStyle: TextStyle(
              color: selected ? Colors.white : _T.ink,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: _T.ink,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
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

/// Compact roll-up row for a feature group ("category"): icon + label on the
/// left, play count + time on the right.
class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.label,
    required this.icon,
    required this.playCount,
    required this.durationLabel,
  });

  final String label;
  final IconData icon;
  final int playCount;
  final String durationLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _T.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _T.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _T.ink,
              ),
            ),
          ),
          Text(
            tr(context, '$playCount වාර', ta: '$playCount முறை', en: '$playCount plays'),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _T.inkSoft,
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.schedule_rounded, size: 15, color: _T.inkSoft),
          const SizedBox(width: 4),
          Text(
            durationLabel,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _T.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// One activity's lifetime stats: title + group, with a play-count badge and
/// the time spent / last played underneath.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.title,
    required this.sourceLabel,
    required this.icon,
    required this.playCount,
    required this.durationLabel,
    required this.lastPlayedLabel,
  });

  final String title;
  final String sourceLabel;
  final IconData icon;
  final int playCount;
  final String durationLabel;
  final String lastPlayedLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: _T.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: _T.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 14, color: _T.inkSoft),
                    const SizedBox(width: 4),
                    Text(
                      durationLabel,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _T.inkSoft,
                      ),
                    ),
                    if (lastPlayedLabel.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      const Text('·',
                          style: TextStyle(color: _T.inkSoft, fontSize: 12.5)),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          lastPlayedLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _T.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _PlayBadge(count: playCount),
        ],
      ),
    );
  }
}

class _PlayBadge extends StatelessWidget {
  const _PlayBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _T.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFFB35A00),
            ),
          ),
          Text(
            tr(context, 'වාර', ta: 'முறை', en: 'plays'),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFB35A00),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: _T.inkSoft.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _T.inkSoft, fontSize: 13.5, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(_T.primary),
        ),
      );
}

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
              label: Text(tr(context, 'නැවත උත්සාහ කරන්න', ta: 'மீண்டும் முயற்சி செய்', en: 'Retry')),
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
