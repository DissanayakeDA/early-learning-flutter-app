import 'package:flutter/material.dart';

import '../../../../core/localization/tr.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/models/teacher_task_models.dart';
import '../../data/services/teacher_task_service.dart';

/// Teacher to-do list with week / month / year views.
///
/// The view switcher + anchor date define an inclusive date window; tasks in
/// that window are fetched from the API and grouped by day (week & month
/// views) or by month (year view). Tasks can be added, edited, completed and
/// deleted in place.
class TeacherTasksScreen extends StatefulWidget {
  const TeacherTasksScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<TeacherTasksScreen> createState() => _TeacherTasksScreenState();
}

// ── Design tokens (matches the teacher dashboard) ───────────────────────────
class _T {
  static const primary = Color(0xFF0D8B6F);
  static const primaryDark = Color(0xFF0A6E58);
  static const accent = Color(0xFFFF8F00);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
  static const danger = Color(0xFFD9534F);
}

enum _ViewMode { week, month, year }

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const _weekdayNames = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

class _TeacherTasksScreenState extends State<TeacherTasksScreen> {
  late final TeacherTaskService _service = TeacherTaskService(
    authService: widget.authService,
  );

  _ViewMode _mode = _ViewMode.week;

  /// Any day inside the currently visible week/month/year.
  DateTime _anchor = _today();

  List<TeacherTask> _tasks = const [];
  bool _loading = true;
  String? _error;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // ── Date window for the current view ─────────────────────────────────────

  DateTime get _rangeStart {
    switch (_mode) {
      case _ViewMode.week:
        return _anchor.subtract(Duration(days: _anchor.weekday - 1));
      case _ViewMode.month:
        return DateTime(_anchor.year, _anchor.month, 1);
      case _ViewMode.year:
        return DateTime(_anchor.year, 1, 1);
    }
  }

  DateTime get _rangeEnd {
    switch (_mode) {
      case _ViewMode.week:
        return _rangeStart.add(const Duration(days: 6));
      case _ViewMode.month:
        return DateTime(_anchor.year, _anchor.month + 1, 0);
      case _ViewMode.year:
        return DateTime(_anchor.year, 12, 31);
    }
  }

  String get _rangeLabel {
    final start = _rangeStart;
    final end = _rangeEnd;
    switch (_mode) {
      case _ViewMode.week:
        final sameMonth = start.month == end.month;
        final startLabel = '${_monthNames[start.month - 1].substring(0, 3)} ${start.day}';
        final endLabel = sameMonth
            ? '${end.day}'
            : '${_monthNames[end.month - 1].substring(0, 3)} ${end.day}';
        return '$startLabel – $endLabel, ${end.year}';
      case _ViewMode.month:
        return '${_monthNames[start.month - 1]} ${start.year}';
      case _ViewMode.year:
        return '${start.year}';
    }
  }

  void _shift(int direction) {
    setState(() {
      switch (_mode) {
        case _ViewMode.week:
          _anchor = _anchor.add(Duration(days: 7 * direction));
        case _ViewMode.month:
          _anchor = DateTime(_anchor.year, _anchor.month + direction, 1);
        case _ViewMode.year:
          _anchor = DateTime(_anchor.year + direction, _anchor.month, 1);
      }
    });
    _load();
  }

  void _goToday() {
    setState(() => _anchor = _today());
    _load();
  }

  // ── Data ──────────────────────────────────────────────────────────────────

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
      final tasks = await _service.fetchTasks(from: _rangeStart, to: _rangeEnd);
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _loading = false;
      });
    } on TaskException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _addTask() async {
    final draft = await showModalBottomSheet<_TaskDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaskSheet(
        // New tasks default to the visible window so they appear right away.
        initialDate: _rangeContainsToday ? _today() : _rangeStart,
      ),
    );
    if (draft == null) return;
    try {
      await _service.createTask(
        title: draft.title,
        description: draft.description,
        dueDate: draft.dueDate,
        priority: draft.priority,
      );
      if (!mounted) return;
      _snack(tr(context, 'කාර්යය එකතු විය', ta: 'பணி சேர்க்கப்பட்டது', en: 'Task added'));
      _load();
    } on TaskException catch (e) {
      _snack(e.message, error: true);
    }
  }

  Future<void> _editTask(TeacherTask task) async {
    final draft = await showModalBottomSheet<_TaskDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaskSheet(existing: task, initialDate: task.dueDate),
    );
    if (draft == null) return;
    try {
      await _service.updateTask(
        task.id,
        title: draft.title,
        description: draft.description ?? '',
        dueDate: draft.dueDate,
        priority: draft.priority,
      );
      if (!mounted) return;
      _snack(tr(context, 'කාර්යය යාවත්කාලීන විය', ta: 'பணி புதுப்பிக்கப்பட்டது', en: 'Task updated'));
      _load();
    } on TaskException catch (e) {
      _snack(e.message, error: true);
    }
  }

  Future<void> _toggleTask(TeacherTask task, bool completed) async {
    // Optimistic flip so the checkbox feels instant.
    setState(() {
      _tasks = [
        for (final t in _tasks)
          t.id == task.id
              ? TeacherTask(
                  id: t.id,
                  title: t.title,
                  description: t.description,
                  dueDate: t.dueDate,
                  priority: t.priority,
                  completed: completed,
                )
              : t,
      ];
    });
    try {
      await _service.updateTask(task.id, completed: completed);
    } on TaskException catch (e) {
      _snack(e.message, error: true);
      _load();
    }
  }

  Future<void> _deleteTask(TeacherTask task) async {
    final previous = _tasks;
    setState(() => _tasks = _tasks.where((t) => t.id != task.id).toList());
    try {
      await _service.deleteTask(task.id);
      if (!mounted) return;
      _snack(tr(context, 'කාර්යය මකා දැමිණි', ta: 'பணி நீக்கப்பட்டது', en: 'Task deleted'));
    } on TaskException catch (e) {
      if (!mounted) return;
      setState(() => _tasks = previous);
      _snack(e.message, error: true);
    }
  }

  bool get _rangeContainsToday {
    final today = _today();
    return !today.isBefore(_rangeStart) && !today.isAfter(_rangeEnd);
  }

  void _snack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFFE57373) : _T.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
  }

  // ── UI ────────────────────────────────────────────────────────────────────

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
          tr(context, 'මගේ කාර්යයන්', ta: 'எனது பணிகள்', en: 'My Tasks'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          if (!_rangeContainsToday)
            TextButton(
              onPressed: _goToday,
              child: Text(
                tr(context, 'අද', ta: 'இன்று', en: 'Today'),
                style: const TextStyle(
                  color: _T.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          IconButton(
            tooltip: tr(context, 'නැවුම් කරන්න', ta: 'புதுப்பி', en: 'Refresh'),
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        backgroundColor: _T.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          tr(context, 'කාර්යයක්', ta: 'பணி', en: 'New task'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          _buildViewControls(),
          Expanded(
            child: _loading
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
                        child: _buildTaskList(),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewControls() {
    return Container(
      color: _T.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          SegmentedButton<_ViewMode>(
            segments: [
              ButtonSegment(
                value: _ViewMode.week,
                label: Text(tr(context, 'සතිය', ta: 'வாரம்', en: 'Week')),
              ),
              ButtonSegment(
                value: _ViewMode.month,
                label: Text(tr(context, 'මාසය', ta: 'மாதம்', en: 'Month')),
              ),
              ButtonSegment(
                value: _ViewMode.year,
                label: Text(tr(context, 'වසර', ta: 'ஆண்டு', en: 'Year')),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selection) {
              setState(() => _mode = selection.first);
              _load();
            },
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              side: WidgetStateProperty.all(const BorderSide(color: _T.line)),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? const Color(0xFFE9F6F1)
                    : _T.surface,
              ),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? _T.primaryDark
                    : _T.inkSoft,
              ),
              textStyle: WidgetStateProperty.all(
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left_rounded, color: _T.ink),
              ),
              Expanded(
                child: Text(
                  _rangeLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right_rounded, color: _T.ink),
              ),
            ],
          ),
          if (_tasks.isNotEmpty) _ProgressBar(tasks: _tasks),
        ],
      ),
    );
  }

  Widget _buildTaskList() {
    if (_tasks.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 90),
          const Icon(Icons.task_alt_rounded, size: 56, color: _T.line),
          const SizedBox(height: 14),
          Text(
            tr(
              context,
              'මෙම කාලය සඳහා කාර්යයන් නොමැත',
              ta: 'இந்தக் காலத்திற்கு பணிகள் இல்லை',
              en: 'No tasks for this period',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _T.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    final groups = _groupTasks();
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      group.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: group.isToday ? _T.primary : _T.inkSoft,
                      ),
                    ),
                  ),
                  Text(
                    '${group.tasks.where((t) => t.completed).length}/${group.tasks.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _T.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            for (final task in group.tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TaskTile(
                  task: task,
                  showDate: _mode == _ViewMode.year,
                  onToggle: (v) => _toggleTask(task, v),
                  onTap: () => _editTask(task),
                  onDelete: () => _deleteTask(task),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Week & month views group by day; the year view groups by month.
  List<_TaskGroup> _groupTasks() {
    final today = _today();
    final groups = <String, _TaskGroup>{};
    for (final task in _tasks) {
      final d = task.dueDate;
      final String key;
      final String label;
      bool isToday = false;
      if (_mode == _ViewMode.year) {
        key = '${d.year}-${d.month}';
        label = _monthNames[d.month - 1];
      } else {
        key = '${d.year}-${d.month}-${d.day}';
        isToday = d == today;
        final weekday = _weekdayNames[d.weekday - 1].substring(0, 3);
        final month = _monthNames[d.month - 1].substring(0, 3);
        label = isToday
            ? '${tr(context, 'අද', ta: 'இன்று', en: 'Today')} • $weekday, $month ${d.day}'
            : '$weekday, $month ${d.day}';
      }
      groups
          .putIfAbsent(key, () => _TaskGroup(label: label, isToday: isToday))
          .tasks
          .add(task);
    }
    return groups.values.toList();
  }
}

class _TaskGroup {
  _TaskGroup({required this.label, required this.isToday});
  final String label;
  final bool isToday;
  final List<TeacherTask> tasks = [];
}

// ── Progress summary ────────────────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.tasks});

  final List<TeacherTask> tasks;

  @override
  Widget build(BuildContext context) {
    final done = tasks.where((t) => t.completed).length;
    final ratio = tasks.isEmpty ? 0.0 : done / tasks.length;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 7,
                backgroundColor: _T.line,
                valueColor: const AlwaysStoppedAnimation(_T.primary),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$done/${tasks.length} ${tr(context, 'අවසන්', ta: 'முடிந்தது', en: 'done')}',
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

// ── Task tile ───────────────────────────────────────────────────────────────
class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.showDate,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  final TeacherTask task;
  final bool showDate;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.low:
        return const Color(0xFF64B5F6);
      case TaskPriority.medium:
        return _T.accent;
      case TaskPriority.high:
        return _T.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: _T.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Material(
        color: _T.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _T.line),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: task.completed,
                  onChanged: (v) => onToggle(v ?? false),
                  activeColor: _T.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: task.completed ? _T.inkSoft : _T.ink,
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if ((task.description ?? '').isNotEmpty ||
                          showDate) ...[
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (showDate)
                              '${_monthNames[task.dueDate.month - 1].substring(0, 3)} ${task.dueDate.day}',
                            if ((task.description ?? '').isNotEmpty)
                              task.description!,
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _T.inkSoft,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Add / edit bottom sheet ─────────────────────────────────────────────────
class _TaskDraft {
  const _TaskDraft({
    required this.title,
    required this.dueDate,
    required this.priority,
    this.description,
  });

  final String title;
  final String? description;
  final DateTime dueDate;
  final TaskPriority priority;
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet({required this.initialDate, this.existing});

  final DateTime initialDate;
  final TeacherTask? existing;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  late final _titleController =
      TextEditingController(text: widget.existing?.title ?? '');
  late final _descriptionController =
      TextEditingController(text: widget.existing?.description ?? '');
  late DateTime _dueDate = widget.initialDate;
  late TaskPriority _priority =
      widget.existing?.priority ?? TaskPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 3),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: _T.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() =>
          _dueDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(_TaskDraft(
      title: title,
      description: _descriptionController.text.trim(),
      dueDate: _dueDate,
      priority: _priority,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isEdit
                ? tr(context, 'කාර්යය සංස්කරණය', ta: 'பணியைத் திருத்து', en: 'Edit task')
                : tr(context, 'නව කාර්යයක්', ta: 'புதிய பணி', en: 'New task'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _titleController,
            autofocus: !isEdit,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 200,
            decoration: _fieldDecoration(
              tr(context, 'මාතෘකාව', ta: 'தலைப்பு', en: 'Title'),
            ).copyWith(counterText: ''),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            maxLength: 1000,
            decoration: _fieldDecoration(
              tr(context, 'විස්තරය (විකල්ප)', ta: 'விவரம் (விருப்பம்)', en: 'Description (optional)'),
            ).copyWith(counterText: ''),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickDate,
            child: InputDecorator(
              decoration: _fieldDecoration(
                tr(context, 'නියමිත දිනය', ta: 'நிலுவைத் தேதி', en: 'Due date'),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_rounded, size: 20, color: _T.primary),
                  const SizedBox(width: 10),
                  Text(
                    '${_monthNames[_dueDate.month - 1]} ${_dueDate.day}, ${_dueDate.year}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _T.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final p in TaskPriority.values) ...[
                Expanded(child: _priorityChip(p)),
                if (p != TaskPriority.values.last) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: Text(tr(context, 'සුරකින්න', ta: 'சேமி', en: 'Save')),
              style: FilledButton.styleFrom(
                backgroundColor: _T.primary,
                minimumSize: const Size.fromHeight(52),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityChip(TaskPriority priority) {
    final selected = _priority == priority;
    final (label, color) = switch (priority) {
      TaskPriority.low => (
          tr(context, 'අඩු', ta: 'குறைந்த', en: 'Low'),
          const Color(0xFF64B5F6),
        ),
      TaskPriority.medium => (
          tr(context, 'මධ්‍යම', ta: 'நடுத்தர', en: 'Medium'),
          _T.accent,
        ),
      TaskPriority.high => (
          tr(context, 'ඉහළ', ta: 'உயர்', en: 'High'),
          _T.danger,
        ),
    };
    return Material(
      color: selected ? color.withValues(alpha: 0.14) : _T.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _priority = priority),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? color : _T.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? _T.ink : _T.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _T.inkSoft, fontSize: 14),
      filled: true,
      fillColor: _T.bg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _T.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _T.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _T.primary, width: 1.5),
      ),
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
