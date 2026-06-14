import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../auth/presentation/widgets/kid_text_field.dart';

/// Home screen for SUPER_ADMIN accounts: onboard institutes. Each institute is
/// created together with its first admin login; that institute admin then signs
/// in to add teachers and upload the student roster.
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
    return Scaffold(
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
      ),
      body: _InstitutesTab(authService: _authService),
    );
  }
}

// ── Institutes ──────────────────────────────────────────────────────────────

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
  final _adminName = TextEditingController();
  final _adminEmail = TextEditingController();
  final _adminPhone = TextEditingController();
  final _adminPassword = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _adminName.dispose();
    _adminEmail.dispose();
    _adminPhone.dispose();
    _adminPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final institute = await widget.authService.createInstitute(
        name: _name.text,
        adminName: _adminName.text,
        adminEmail: _adminEmail.text,
        adminPhone: _adminPhone.text,
        adminPassword: _adminPassword.text,
      );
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
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 18),
            const _SectionLabel('Institute admin login'),
            const SizedBox(height: 12),
            KidTextField(
              controller: _adminName,
              label: 'Admin full name',
              icon: Icons.person_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            KidTextField(
              controller: _adminEmail,
              label: 'Admin email',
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
              controller: _adminPhone,
              label: 'Admin phone (optional)',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            KidTextField(
              controller: _adminPassword,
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

// ── Shared building blocks ──────────────────────────────────────────────────

/// Small caption that introduces a group of fields in a sheet.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Colors.black.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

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
