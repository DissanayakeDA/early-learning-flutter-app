import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/auth_background.dart';
import '../auth/presentation/widgets/auth_card.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../chat/presentation/screens/chat_list_screen.dart';
import 'teacher_roster_screen.dart';

/// Home screen for TEACHER accounts. Shows the teacher's profile and lets them
/// edit the number of children they manage (the only field a teacher may change
/// — name/email/institute are set by the super admin who onboarded them).
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  Teacher? _teacher;
  bool _loading = true;
  String? _error;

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
      final teacher = await _authService.teacherMe();
      if (!mounted) return;
      setState(() {
        _teacher = teacher;
        _loading = false;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _editChildren() async {
    final teacher = _teacher;
    if (teacher == null) return;
    final updated = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditChildrenSheet(current: teacher.maxChildren),
    );
    if (updated == null || updated == teacher.maxChildren) return;
    try {
      final result = await _authService.updateTeacherChildren(updated);
      if (!mounted) return;
      setState(() => _teacher = result);
      _snack('Updated • දරුවන් ගණන යාවත්කාලීන විය');
    } on AuthException catch (e) {
      _snack(e.message, error: true);
    }
  }

  void _openRoster() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            TeacherRosterScreen(authService: _authService, readOnly: true),
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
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
          maxWidth: 520,
          child: _loading
              ? const Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Color(0xFF0D8B6F)),
                  ),
                )
              : _error != null
                  ? _ErrorView(message: _error!, onRetry: _load)
                  : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final teacher = _teacher!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircleAvatar(
          radius: 34,
          backgroundColor: Color(0xFFD8F5EC),
          child: Text('🧑‍🏫', style: TextStyle(fontSize: 34)),
        ),
        const SizedBox(height: 14),
        Text(
          teacher.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0D8B6F),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Teacher • ගුරුවරයා',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 22),
        _InfoRow(icon: Icons.email_rounded, label: 'Email', value: teacher.email),
        if (teacher.phone != null)
          _InfoRow(
              icon: Icons.phone_rounded, label: 'Phone', value: teacher.phone!),
        _InfoRow(
          icon: Icons.school_rounded,
          label: 'Institute',
          value: teacher.instituteName ?? '—',
        ),
        const SizedBox(height: 14),
        _ChildrenCard(
          count: teacher.maxChildren,
          onEdit: _editChildren,
        ),
        const SizedBox(height: 16),
        KidButton(
          label: 'Student roster  •  සිසු ලැයිස්තුව',
          icon: Icons.groups_2_rounded,
          onPressed: _openRoster,
        ),
        const SizedBox(height: 16),
        KidButton(
          label: 'Group Chat  •  කතාබස්',
          icon: Icons.chat_bubble_rounded,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatListScreen(
                  currentUser: AuthUser(
                    id: teacher.id,
                    name: teacher.name,
                    email: teacher.email,
                    role: 'TEACHER',
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        KidButton(
          label: 'Log out  •  ඉවත් වන්න',
          icon: Icons.logout_rounded,
          onPressed: _logout,
        ),
      ],
    );
  }
}

class _ChildrenCard extends StatelessWidget {
  const _ChildrenCard({required this.count, required this.onEdit});

  final int count;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFE0A3), width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, color: Color(0xFFFF8F00), size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Children you manage',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                ),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB36A00),
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text('Edit'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF0D8B6F),
              side: const BorderSide(color: Color(0xFF0D8B6F), width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF0D8B6F)),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditChildrenSheet extends StatefulWidget {
  const _EditChildrenSheet({required this.current});

  final int current;

  @override
  State<_EditChildrenSheet> createState() => _EditChildrenSheetState();
}

class _EditChildrenSheetState extends State<_EditChildrenSheet> {
  late int _value = widget.current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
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
          const SizedBox(height: 18),
          const Text(
            'Number of children',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D8B6F),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                onTap: () => setState(() {
                  if (_value > 0) _value--;
                }),
              ),
              SizedBox(
                width: 90,
                child: Text(
                  '$_value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB36A00),
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                onTap: () => setState(() {
                  if (_value < 1000) _value++;
                }),
              ),
            ],
          ),
          const SizedBox(height: 22),
          KidButton(
            label: 'Save  •  සුරකින්න',
            icon: Icons.check_rounded,
            onPressed: () => Navigator.of(context).pop(_value),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFD8F5EC),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: const Color(0xFF0D8B6F), size: 28),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline_rounded,
            color: Color(0xFFE57373), size: 48),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        KidButton(
          label: 'Retry  •  නැවත',
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
