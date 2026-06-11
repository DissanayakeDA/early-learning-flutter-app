import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../auth/presentation/widgets/kid_text_field.dart';
import '../institutes/institute_picker.dart';

/// Home screen for SUPER_ADMIN accounts: onboard institutes and teachers.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF7E8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D8B6F),
          foregroundColor: Colors.white,
          title: const Text('Admin • පරිපාලක',
              style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            IconButton(
              tooltip: 'Log out',
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFFFFB300),
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.w800),
            tabs: [
              Tab(icon: Icon(Icons.school_rounded), text: 'Institutes'),
              Tab(icon: Icon(Icons.groups_rounded), text: 'Teachers'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _InstitutesTab(authService: _authService),
            _TeachersTab(authService: _authService),
          ],
        ),
      ),
    );
  }
}

// ── Institutes tab ──────────────────────────────────────────────────────────

class _InstitutesTab extends StatefulWidget {
  const _InstitutesTab({required this.authService});

  final AuthService authService;

  @override
  State<_InstitutesTab> createState() => _InstitutesTabState();
}

class _InstitutesTabState extends State<_InstitutesTab> {
  List<Institute>? _institutes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final institutes = await widget.authService.listInstitutes();
      if (!mounted) return;
      setState(() => _institutes = institutes);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _addInstitute() async {
    final created = await showModalBottomSheet<Institute>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddInstituteSheet(authService: widget.authService),
    );
    if (created != null) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF8F00),
        onPressed: _addInstitute,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Institute',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _ListBody(
        error: _error,
        onRetry: _load,
        items: _institutes,
        emptyIcon: Icons.school_rounded,
        emptyText: 'No institutes yet.\nTap “Institute” to add one.',
        itemBuilder: (institute) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFD8F5EC),
              child: Icon(Icons.school_rounded, color: Color(0xFF0D8B6F)),
            ),
            title: Text(institute.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}

class _AddInstituteSheet extends StatefulWidget {
  const _AddInstituteSheet({required this.authService});

  final AuthService authService;

  @override
  State<_AddInstituteSheet> createState() => _AddInstituteSheetState();
}

class _AddInstituteSheetState extends State<_AddInstituteSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final institute = await widget.authService.createInstitute(_name.text);
      if (!mounted) return;
      Navigator.of(context).pop(institute);
    } on AuthException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE57373),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'New institute',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KidTextField(
              controller: _name,
              label: 'Institute name',
              icon: Icons.school_rounded,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 20),
            KidButton(
              label: 'Create  •  සාදන්න',
              icon: Icons.check_rounded,
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Teachers tab ────────────────────────────────────────────────────────────

class _TeachersTab extends StatefulWidget {
  const _TeachersTab({required this.authService});

  final AuthService authService;

  @override
  State<_TeachersTab> createState() => _TeachersTabState();
}

class _TeachersTabState extends State<_TeachersTab> {
  List<Teacher>? _teachers;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final teachers = await widget.authService.listTeachers();
      if (!mounted) return;
      setState(() => _teachers = teachers);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _addTeacher() async {
    final created = await showModalBottomSheet<Teacher>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTeacherSheet(authService: widget.authService),
    );
    if (created != null) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF8F00),
        onPressed: _addTeacher,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Teacher',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _ListBody(
        error: _error,
        onRetry: _load,
        items: _teachers,
        emptyIcon: Icons.groups_rounded,
        emptyText: 'No teachers yet.\nTap “Teacher” to onboard one.',
        itemBuilder: (teacher) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFD8F5EC),
              child: Text('🧑‍🏫'),
            ),
            title: Text(teacher.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              '${teacher.email}\n'
              '${teacher.instituteName ?? '—'} • ${teacher.maxChildren} children',
            ),
            isThreeLine: true,
          ),
        ),
      ),
    );
  }
}

class _AddTeacherSheet extends StatefulWidget {
  const _AddTeacherSheet({required this.authService});

  final AuthService authService;

  @override
  State<_AddTeacherSheet> createState() => _AddTeacherSheetState();
}

class _AddTeacherSheetState extends State<_AddTeacherSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _maxChildren = TextEditingController();
  final _password = TextEditingController();
  String? _instituteId;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _maxChildren.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final teacher = await widget.authService.createTeacher(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        maxChildren: int.parse(_maxChildren.text.trim()),
        password: _password.text,
        instituteId: _instituteId!,
      );
      if (!mounted) return;
      Navigator.of(context).pop(teacher);
    } on AuthException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE57373),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Onboard teacher',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KidTextField(
              controller: _name,
              label: 'Full name',
              icon: Icons.person_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            KidTextField(
              controller: _email,
              label: 'Email',
              icon: Icons.email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final s = v?.trim() ?? '';
                final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
                return ok ? null : 'Enter a valid email';
              },
            ),
            const SizedBox(height: 12),
            KidTextField(
              controller: _phone,
              label: 'Phone',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a phone number' : null,
            ),
            const SizedBox(height: 12),
            KidTextField(
              controller: _maxChildren,
              label: 'Number of children',
              icon: Icons.groups_rounded,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                if (n == null || n < 0 || n > 1000) return 'Enter 0–1000';
                return null;
              },
            ),
            const SizedBox(height: 12),
            InstitutePicker(
              authService: widget.authService,
              selectedId: _instituteId,
              optional: false,
              onChanged: (id) => setState(() => _instituteId = id),
            ),
            const SizedBox(height: 12),
            KidTextField(
              controller: _password,
              label: 'Temporary password',
              icon: Icons.lock_rounded,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) =>
                  (v == null || v.length < 6) ? 'At least 6 characters' : null,
              suffix: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  color: const Color(0xFF0D8B6F),
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            const SizedBox(height: 20),
            KidButton(
              label: 'Onboard  •  ඇතුළත් කරන්න',
              icon: Icons.check_rounded,
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared building blocks ──────────────────────────────────────────────────

/// Generic list body that handles loading, error, empty, and populated states.
class _ListBody<T> extends StatelessWidget {
  const _ListBody({
    required this.error,
    required this.onRetry,
    required this.items,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyText,
  });

  final String? error;
  final VoidCallback onRetry;
  final List<T>? items;
  final Widget Function(T) itemBuilder;
  final IconData emptyIcon;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Color(0xFFE57373), size: 44),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(error!, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    final data = items;
    if (data == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(Color(0xFF0D8B6F)),
        ),
      );
    }
    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(emptyIcon,
                size: 60, color: Colors.black.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text(
              emptyText,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black.withValues(alpha: 0.5)),
            ),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      children: [for (final item in data) itemBuilder(item)],
    );
  }
}

/// Rounded bottom-sheet container that keeps form fields above the keyboard.
class _SheetShell extends StatelessWidget {
  const _SheetShell({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D8B6F),
                ),
              ),
              const SizedBox(height: 18),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
