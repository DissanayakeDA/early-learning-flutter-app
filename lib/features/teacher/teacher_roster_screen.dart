import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';

/// Shows the enrolment roster for an institute. The institute admin can upload
/// the spreadsheet that defines it; teachers open it [readOnly] to view the
/// roster (it verifies a parent's student ID when they register a child here).
///
/// Shares the same commercial dashboard language as the teacher dashboard: a
/// gradient header, soft info card, and bordered surface cards/tiles.
class TeacherRosterScreen extends StatefulWidget {
  const TeacherRosterScreen({
    super.key,
    this.authService,
    this.readOnly = false,
  });

  final AuthService? authService;

  /// When true, the upload/template actions are hidden and only the roster is
  /// shown — used for teachers, who may view but not change the roster.
  final bool readOnly;

  @override
  State<TeacherRosterScreen> createState() => _TeacherRosterScreenState();
}

// ── Design tokens (shared look with the teacher dashboard) ───────────────────
class _T {
  static const primary = Color(0xFF0D8B6F);
  static const primaryDark = Color(0xFF0A6E58);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
}

class _TeacherRosterScreenState extends State<TeacherRosterScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  List<RosterStudent>? _students;
  String? _error;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final students = await _authService.listStudents();
      if (!mounted) return;
      setState(() => _students = students);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _pickAndUpload() async {
    FilePickerResult? picked;
    try {
      picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
        withData: true,
      );
    } catch (_) {
      _snack('Could not open the file picker.', error: true);
      return;
    }
    if (picked == null || picked.files.isEmpty) return;

    final file = picked.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      _snack('Could not read the selected file.', error: true);
      return;
    }

    setState(() => _uploading = true);
    try {
      final count = await _authService.uploadStudentRoster(
        bytes: bytes,
        filename: file.name,
      );
      if (!mounted) return;
      _snack('Student list updated • $count students imported');
      await _load();
    } on AuthException catch (e) {
      _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// Builds the blank roster spreadsheet (CSV) and lets the teacher save it.
  /// The header row matches the column names the importer looks for, so the
  /// saved file uploads back without edits to the structure.
  Future<void> _downloadTemplate() async {
    const rows = <List<String>>[
      ['Student Name', 'Student ID', 'Parent Name', 'Parent Phone', 'Email'],
      ['Nimal Perera', 'STU001', 'Sunil Perera', '0771234567', 'sunil@example.com'],
      ['Kamala Silva', 'STU002', 'Anoma Silva', '0712345678', 'anoma@example.com'],
    ];
    final csv = rows.map((r) => r.map(_csvField).join(',')).join('\r\n');
    final bytes = Uint8List.fromList(utf8.encode(csv));

    try {
      final path = await FilePicker.saveFile(
        dialogTitle: 'Save student list template',
        fileName: 'student_list_template.csv',
        type: FileType.custom,
        allowedExtensions: const ['csv'],
        bytes: bytes,
      );
      if (path == null) return; // Teacher cancelled the save dialog.
      _snack('Template saved • fill it in, then upload');
    } catch (_) {
      _snack('Could not save the template.', error: true);
    }
  }

  /// Quote a CSV field when it contains a comma, quote, or newline.
  String _csvField(String value) {
    if (value.contains(RegExp(r'[",\r\n]'))) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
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
          'Student list',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _uploading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: _T.primary,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const _Header(),
            const SizedBox(height: 18),
            _HelpCard(readOnly: widget.readOnly),
            if (!widget.readOnly) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _uploading ? null : _downloadTemplate,
                icon: const Icon(Icons.download_rounded, color: _T.primary),
                label: const Text(
                  'Download template  •  අච්චුව බාගන්න',
                  style: TextStyle(
                    color: _T.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  side: const BorderSide(color: _T.primary, width: 1.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _uploading ? null : _pickAndUpload,
                icon: _uploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Icon(Icons.upload_file_rounded),
                label: const Text('Upload spreadsheet  •  උඩුගත කරන්න'),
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
            ],
            const SizedBox(height: 22),
            _buildRoster(),
          ],
        ),
      ),
    );
  }

  Widget _buildRoster() {
    if (_error != null) {
      return _SurfaceCard(
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Color(0xFFE57373), size: 40),
            const SizedBox(height: 10),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry  •  නැවත'),
              style: FilledButton.styleFrom(
                backgroundColor: _T.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final students = _students;
    if (students == null) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(_T.primary),
          ),
        ),
      );
    }
    if (students.isEmpty) {
      return _SurfaceCard(
        child: Column(
          children: [
            Icon(Icons.badge_rounded,
                size: 48, color: _T.inkSoft.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text(
              widget.readOnly
                  ? 'No students on the list yet.\nYour institute admin uploads it.'
                  : 'No students yet.\nUpload a spreadsheet to get started.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _T.inkSoft, fontSize: 13.5),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              const Text(
                'On the list',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _T.ink,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${students.length} සිසුන්',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _T.inkSoft,
                ),
              ),
            ],
          ),
        ),
        for (final student in students) ...[
          _StudentTile(student: student),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

// ── Gradient header banner ───────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header();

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
            child: const Text('📋', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'සිසු ලැයිස්තුව',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Student list',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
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

// ── Soft amber info card ─────────────────────────────────────────────────────
class _HelpCard extends StatelessWidget {
  const _HelpCard({this.readOnly = false});

  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFE0A3), width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: Color(0xFFB36A00), size: 20),
              const SizedBox(width: 8),
              Text(
                readOnly ? 'About this list' : 'Spreadsheet columns',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFB36A00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            readOnly
                ? 'This student list is uploaded by your institute admin. Parents '
                    'verify their child with the student ID shown beside each '
                    'name.'
                : 'student name, student ID, parent name, parent phone number, '
                    'email.\n'
                    'Tip: download the template below, fill it in, then upload '
                    'it. Re-uploading replaces the whole list. Parents verify '
                    'their child with the student ID you assign here.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: Colors.black.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Roster student tile ──────────────────────────────────────────────────────
class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student});

  final RosterStudent student;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF3EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person_rounded, color: _T.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                    fontSize: 14.5,
                  ),
                ),
                if (student.parentName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    student.parentName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: _T.inkSoft),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFD8F5EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              student.studentId,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D5C49),
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Plain bordered surface card ──────────────────────────────────────────────
class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: child,
    );
  }
}
