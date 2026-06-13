import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import 'widgets/teacher_kit.dart';

/// Lets a teacher upload the enrolment spreadsheet for their institute and view
/// the resulting roster. The roster is what verifies a parent's student ID when
/// they register a child under this institute.
class TeacherRosterScreen extends StatefulWidget {
  const TeacherRosterScreen({super.key, this.authService});

  final AuthService? authService;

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
    return PlayfulScaffold(
      title: 'සිසු ලැයිස්තුව',
      titleEmoji: '📋',
      onBack: _uploading ? () {} : null,
      children: [
        const _HelpCard(),
        const SizedBox(height: 16),
        WideButton(
          label: 'Download template  •  අච්චුව බාගන්න',
          icon: Icons.download_rounded,
          outlined: true,
          colors: const [Color(0xFF26A69A), Color(0xFF0D8B6F)],
          onPressed: _uploading ? null : _downloadTemplate,
        ),
        const SizedBox(height: 12),
        WideButton(
          label: 'Upload spreadsheet  •  උඩුගත කරන්න',
          icon: Icons.upload_file_rounded,
          loading: _uploading,
          onPressed: _pickAndUpload,
        ),
        const SizedBox(height: 18),
        _buildRoster(),
      ],
    );
  }

  Widget _buildRoster() {
    if (_error != null) {
      return PlayfulCard(
        child: Column(
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    final students = _students;
    if (students == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(Colors.white),
        ),
      );
    }
    if (students.isEmpty) {
      return PlayfulCard(
        child: Column(
          children: [
            const Text('🪺', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text(
              'No students yet. Upload a spreadsheet to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }
    return PlayfulCard(
      accent: const Color(0xFFD9F2EA),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              '👧  ${students.length} students on the roster',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: kGreenDark,
              ),
            ),
          ),
          // Cap the height so a large class scrolls within the card.
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: students.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _StudentTile(student: students[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard();

  @override
  Widget build(BuildContext context) {
    return PlayfulCard(
      accent: kBannerBorder,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: Color(0xFFB36A00), size: 20),
              SizedBox(width: 8),
              Text(
                'Spreadsheet columns',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFB36A00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'student name, student ID, parent name, parent phone number, email.\n'
            'Tip: download the template below, fill it in, then upload it. '
            'Re-uploading replaces the whole roster. Parents verify their child '
            'with the student ID you assign here.',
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
