import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/widgets/auth_background.dart';
import '../auth/presentation/widgets/auth_card.dart';
import '../auth/presentation/widgets/kid_button.dart';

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
              _HelpCard(),
              const SizedBox(height: 16),
              KidButton(
                label: 'Upload spreadsheet  •  උඩුගත කරන්න',
                icon: Icons.upload_file_rounded,
                loading: _uploading,
                onPressed: _pickAndUpload,
              ),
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
        'No students yet. Upload a spreadsheet to get started.',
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
