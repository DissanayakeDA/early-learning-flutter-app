import 'package:flutter/material.dart';

import '../../../../core/localization/tr.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/models/attendance_models.dart';
import '../../data/services/attendance_service.dart';

/// Teacher dashboard → attendance register.
///
/// The teacher picks a day (today by default), marks every child Present /
/// Late / Absent with one tap, and saves the whole register in one request.
/// Saving again for the same day corrects earlier marks.
class AttendanceMarkingScreen extends StatefulWidget {
  const AttendanceMarkingScreen({
    super.key,
    this.authService,
    this.attendanceService,
  });

  final AuthService? authService;
  final AttendanceService? attendanceService;

  @override
  State<AttendanceMarkingScreen> createState() =>
      _AttendanceMarkingScreenState();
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

/// The three status options in marking order, with their visual identity.
/// Colour is never the only carrier — every option shows an icon + label.
class _StatusOption {
  const _StatusOption(this.status, this.icon, this.color, this.si, this.ta, this.en);

  final String status;
  final IconData icon;
  final Color color;
  final String si;
  final String ta;
  final String en;
}

const _statusOptions = [
  _StatusOption(AttendanceStatus.present, Icons.check_circle_rounded,
      _T.primary, 'පැමිණ ඇත', 'வந்துள்ளார்', 'Present'),
  _StatusOption(AttendanceStatus.late, Icons.schedule_rounded, _T.accent,
      'ප්‍රමාදයි', 'தாமதம்', 'Late'),
  _StatusOption(AttendanceStatus.absent, Icons.cancel_rounded, _T.danger,
      'නොපැමිණි', 'வரவில்லை', 'Absent'),
];

class _AttendanceMarkingScreenState extends State<AttendanceMarkingScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  late final AttendanceService _service = widget.attendanceService ??
      AttendanceService(authService: _authService);

  DateTime _date = DateTime.now();
  DayRoster? _roster;

  /// Local (unsaved) edits: childId → status.
  final Map<String, String> _edits = {};

  bool _loading = true;
  bool _saving = false;
  String? _error;

  String get _dateKey =>
      '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';

  bool get _isToday {
    final now = DateTime.now();
    return _date.year == now.year &&
        _date.month == now.month &&
        _date.day == now.day;
  }

  bool get _dirty => _edits.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _edits.clear();
    });
    try {
      final roster = await _service.fetchRoster(_dateKey);
      if (!mounted) return;
      setState(() {
        _roster = roster;
        _loading = false;
      });
    } on AttendanceException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _shiftDay(int delta) {
    final next = _date.add(Duration(days: delta));
    if (next.isAfter(DateTime.now())) return;
    setState(() => _date = next);
    _load();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() => _date = picked);
    _load();
  }

  /// The effective status for a child: local edit first, then the saved mark.
  String? _statusOf(RosterStudent s) => _edits[s.id] ?? s.status;

  void _setStatus(RosterStudent s, String status) {
    setState(() {
      if (s.status == status) {
        _edits.remove(s.id);
      } else {
        _edits[s.id] = status;
      }
    });
  }

  void _markAllPresent() {
    final roster = _roster;
    if (roster == null) return;
    setState(() {
      for (final s in roster.students) {
        if (s.status == AttendanceStatus.present) {
          _edits.remove(s.id);
        } else {
          _edits[s.id] = AttendanceStatus.present;
        }
      }
    });
  }

  Future<void> _save() async {
    if (!_dirty || _saving) return;
    setState(() => _saving = true);
    try {
      final roster = await _service.markDay(_dateKey, Map.of(_edits));
      if (!mounted) return;
      setState(() {
        _roster = roster;
        _edits.clear();
        _saving = false;
      });
      _snack(tr(context, 'පැමිණීම සුරකින ලදී', ta: 'வருகை சேமிக்கப்பட்டது', en: 'Attendance saved'));
    } on AttendanceException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(e.message, error: true);
    }
  }

  void _snack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: error ? _T.danger : _T.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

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
          'Attendance • පැමිණීම',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: tr(context, 'නැවුම් කරන්න', ta: 'புதுப்பி', en: 'Refresh'),
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          _DateBar(
            label: _dateKey,
            isToday: _isToday,
            onPrev: () => _shiftDay(-1),
            onNext: _isToday ? null : () => _shiftDay(1),
            onPickDate: _pickDate,
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(_T.primary),
                    ),
                  )
                : _error != null
                    ? _ErrorView(message: _error!, onRetry: _load)
                    : _buildRoster(),
          ),
        ],
      ),
      bottomNavigationBar: _dirty ? _buildSaveBar() : null,
    );
  }

  Widget _buildRoster() {
    final roster = _roster!;
    if (roster.students.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            tr(
              context,
              'මෙම ආයතනයේ ලියාපදිංචි දරුවන් නොමැත',
              ta: 'இந்த நிறுவனத்தில் பதிவு செய்யப்பட்ட குழந்தைகள் இல்லை',
              en: 'No children are enrolled at your institute yet.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _T.inkSoft),
          ),
        ),
      );
    }

    // Live counts reflect unsaved edits so the header always matches the list.
    var present = 0, late = 0, absent = 0, unmarked = 0;
    for (final s in roster.students) {
      switch (_statusOf(s)) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        default:
          unmarked++;
      }
    }

    return RefreshIndicator(
      color: _T.primary,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              _CountChip(
                icon: Icons.check_circle_rounded,
                color: _T.primary,
                count: present,
                label: tr(context, 'පැමිණ', ta: 'வந்தவர்', en: 'Present'),
              ),
              const SizedBox(width: 8),
              _CountChip(
                icon: Icons.schedule_rounded,
                color: _T.accent,
                count: late,
                label: tr(context, 'ප්‍රමාද', ta: 'தாமதம்', en: 'Late'),
              ),
              const SizedBox(width: 8),
              _CountChip(
                icon: Icons.cancel_rounded,
                color: _T.danger,
                count: absent,
                label: tr(context, 'නොපැමිණි', ta: 'வரவில்லை', en: 'Absent'),
              ),
              const SizedBox(width: 8),
              _CountChip(
                icon: Icons.radio_button_unchecked_rounded,
                color: _T.muted,
                count: unmarked,
                label: tr(context, 'නොසලකුණු', ta: 'குறிக்கப்படாதவை', en: 'Unmarked'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _markAllPresent,
              icon: const Icon(Icons.done_all_rounded, size: 20),
              label: Text(tr(
                context,
                'සියල්ල පැමිණ ලෙස ලකුණු කරන්න',
                ta: 'அனைவரையும் வந்தவர் எனக் குறி',
                en: 'Mark all present',
              )),
              style: TextButton.styleFrom(foregroundColor: _T.primary),
            ),
          ),
          const SizedBox(height: 4),
          for (final s in roster.students) ...[
            _StudentTile(
              student: s,
              status: _statusOf(s),
              edited: _edits.containsKey(s.id),
              onStatus: (status) => _setStatus(s, status),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildSaveBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : const Icon(Icons.save_rounded),
          label: Text(
            '${tr(context, 'සුරකින්න', ta: 'சேமி', en: 'Save')} (${_edits.length})',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: _T.primary,
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Date bar ──────────────────────────────────────────────────────────────────
class _DateBar extends StatelessWidget {
  const _DateBar({
    required this.label,
    required this.isToday,
    required this.onPrev,
    required this.onNext,
    required this.onPickDate,
  });

  final String label;
  final bool isToday;
  final VoidCallback onPrev;
  final VoidCallback? onNext;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _T.surface,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left_rounded, color: _T.inkSoft),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onPickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_rounded,
                            size: 17, color: _T.primary),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: _T.ink,
                          ),
                        ),
                      ],
                    ),
                    if (isToday)
                      Text(
                        tr(context, 'අද', ta: 'இன்று', en: 'Today'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _T.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: Icon(
              Icons.chevron_right_rounded,
              color: onNext == null ? _T.line : _T.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Count chip ────────────────────────────────────────────────────────────────
class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.icon,
    required this.color,
    required this.count,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: _T.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _T.line),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _T.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Student row with the three-way status selector ────────────────────────────
class _StudentTile extends StatelessWidget {
  const _StudentTile({
    required this.student,
    required this.status,
    required this.edited,
    required this.onStatus,
  });

  final RosterStudent student;
  final String? status;
  final bool edited;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: edited ? _T.primary : _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: _T.primary.withValues(alpha: 0.1),
                child: Text(
                  student.displayName.isNotEmpty
                      ? student.displayName.characters.first
                      : '?',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _T.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: _T.ink,
                      ),
                    ),
                    if (student.studentId != null)
                      Text(
                        student.studentId!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _T.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final option in _statusOptions) ...[
                Expanded(
                  child: _StatusButton(
                    option: option,
                    selected: status == option.status,
                    onTap: () => onStatus(option.status),
                  ),
                ),
                if (option != _statusOptions.last) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _StatusOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = option.color;
    return Material(
      color: selected ? color : color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(option.icon,
                  size: 16, color: selected ? Colors.white : color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  tr(context, option.si, ta: option.ta, en: option.en),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Error state ───────────────────────────────────────────────────────────────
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
            const Icon(Icons.error_outline_rounded, color: _T.danger, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                  tr(context, 'නැවත උත්සාහ කරන්න', ta: 'மீண்டும் முயற்சி செய்', en: 'Retry')),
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
