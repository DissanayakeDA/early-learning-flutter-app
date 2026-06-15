import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/widgets/auth_background.dart';
import '../auth/presentation/widgets/auth_card.dart';
import '../auth/presentation/widgets/kid_button.dart';

/// Shows the enrolment roster for an institute. The institute admin can upload
/// the spreadsheet that defines it; teachers open it [readOnly] to view the
/// roster (it verifies a parent's student ID when they register a child here).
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
      _snack('Roster updated • $count students imported');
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
        dialogTitle: 'Save roster template',
        fileName: 'student_roster_template.csv',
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
        backgroundColor:
            error ? const Color(0xFFE57373) : const Color(0xFF0D8B6F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: AuthCard(
          maxWidth: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFD8F5EC),
                child: Text('📋', style: TextStyle(fontSize: 30)),
              ),
              const SizedBox(height: 12),
              const Text(
                'සිසු ලැයිස්තුව',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D8B6F),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Student roster',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 16),
              _HelpCard(readOnly: widget.readOnly),
              if (!widget.readOnly) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _uploading ? null : _downloadTemplate,
                  icon: const Icon(Icons.download_rounded,
                      color: Color(0xFF0D8B6F)),
                  label: const Text(
                    'Download template  •  අච්චුව බාගන්න',
                    style: TextStyle(
                      color: Color(0xFF0D8B6F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: Color(0xFF0D8B6F), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                KidButton(
                  label: 'Upload spreadsheet  •  උඩුගත කරන්න',
                  icon: Icons.upload_file_rounded,
                  loading: _uploading,
                  onPressed: _pickAndUpload,
                ),
              ],
              const SizedBox(height: 18),
              _buildRoster(),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed:
                    _uploading ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded,
                    color: Color(0xFF0D8B6F)),
                label: const Text(
                  'Back',
                  style: TextStyle(
                    color: Color(0xFF0D8B6F),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoster() {
    if (_error != null) {
      return Column(
        children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          TextButton(onPressed: _load, child: const Text('Retry')),
        ],
      );
    }
    final students = _students;
    if (students == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(Color(0xFF0D8B6F)),
        ),
      );
    }
    if (students.isEmpty) {
      return Text(
        widget.readOnly
            ? 'No students on the roster yet. Your institute admin uploads it.'
            : 'No students yet. Upload a spreadsheet to get started.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.black.withValues(alpha: 0.55)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            '${students.length} students on the roster',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),
        ),
        // Cap the height so a large class scrolls within the card.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 280),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: students.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _StudentTile(student: students[i]),
          ),
        ),
      ],
    );
  }
}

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
        border: Border.all(color: const Color(0xFFFFE0A3), width: 2),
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
                readOnly ? 'About this roster' : 'Spreadsheet columns',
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
                ? 'This roster is uploaded by your institute admin. Parents '
                    'verify their child with the student ID shown beside each '
                    'name.'
                : 'student name, student ID, parent name, parent phone number, '
                    'email.\n'
                    'Tip: download the template below, fill it in, then upload '
                    'it. Re-uploading replaces the whole roster. Parents verify '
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

class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student});

  final RosterStudent student;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBF8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD9F2EA), width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (student.parentName != null)
                  Text(
                    student.parentName!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                  ),
              ],
            ),
          ),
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
