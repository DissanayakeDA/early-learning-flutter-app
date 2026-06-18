import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/kid_text_field.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../chat/presentation/screens/chat_list_screen.dart';
import '../teacher/teacher_roster_screen.dart';
import '../chat/data/services/chat_service.dart';
import '../chat/presentation/screens/notifications_screen.dart';

/// Home screen for INSTITUTE_ADMIN accounts: onboard teachers for their own
/// institute and manage the student roster (the spreadsheet a super admin used
/// to hand to teachers). The institute is implied by the signed-in admin, so
/// nothing here asks which institute to act on.
///
/// Shares the same commercial dashboard language as the teacher dashboard: a
/// side navigation drawer, a gradient profile header, stat cards and quick
/// actions, with the teachers listed inline below.
class InstituteAdminDashboardScreen extends StatefulWidget {
  const InstituteAdminDashboardScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<InstituteAdminDashboardScreen> createState() =>
      _InstituteAdminDashboardScreenState();
}

// ── Design tokens (shared look with the teacher dashboard) ───────────────────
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

class _InstituteAdminDashboardScreenState
    extends State<InstituteAdminDashboardScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  final _chatService = ChatService();

  AuthUser? _admin;
  List<Teacher>? _teachers;
  bool _loading = true;
  String? _error;
  int _unreadCount = 0;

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
      final admin = await _authService.me();
      final teachers = await _authService.listTeachers();
      
      int unread = 0;
      try {
        unread = await _chatService.getUnreadNotificationCount();
      } catch (e) {
        debugPrint('Failed to load notification count: $e');
      }

      if (!mounted) return;
      setState(() {
        _admin = admin;
        _teachers = teachers;
        _unreadCount = unread;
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

  Future<void> _addTeacher() async {
    final created = await showModalBottomSheet<Teacher>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTeacherSheet(authService: _authService),
    );
    if (created != null) {
      _snack('Teacher onboarded • ගුරුවරයා ඇතුළත් කරන ලදී');
      _load();
    }
  }

  void _openRoster() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeacherRosterScreen(authService: _authService),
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
        backgroundColor: error ? const Color(0xFFE57373) : _T.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final instituteName = _admin?.instituteName ?? 'Institute';
    return Scaffold(
      backgroundColor: _T.bg,
      drawer: _SideNav(
        name: _admin?.name ?? 'Institute admin',
        roleLabel: 'Institute admin • ආයතන පරිපාලක',
        emoji: '🏫',
        items: [
          _NavEntry(
            icon: Icons.dashboard_rounded,
            label: 'Dashboard',
            selected: true,
            onTap: () => Navigator.of(context).pop(),
          ),
          _NavEntry(
            icon: Icons.person_add_alt_1_rounded,
            label: 'Onboard teacher',
            onTap: () {
              Navigator.of(context).pop();
              _addTeacher();
            },
          ),
          _NavEntry(
            icon: Icons.groups_2_rounded,
            label: 'Student roster',
            onTap: () {
              Navigator.of(context).pop();
              _openRoster();
            },
          ),
        ],
        onLogout: () {
          Navigator.of(context).pop();
          _logout();
        },
      ),
      appBar: AppBar(
        backgroundColor: _T.surface,
        foregroundColor: _T.ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: _T.surface,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_rounded),
                onPressed: _loading || _admin == null
                    ? null
                    : () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(currentUser: _admin!),
                          ),
                        );
                        _load(); // Refresh unread count on pop
                      },
              ),
              if (_unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$_unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _T.accent,
        onPressed: _addTeacher,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Teacher',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _loading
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
                  child: _buildContent(instituteName),
                ),
    );
  }

  Widget _buildContent(String instituteName) {
    final teachers = _teachers ?? const <Teacher>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _ProfileHeader(
          name: _admin?.name ?? 'Institute admin',
          roleLabel: 'Institute admin • ආයතන පරිපාලක',
          emoji: '🏫',
        ),
        const SizedBox(height: 18),
        const _SectionLabel(label: 'Overview', sinhala: 'සාරාංශය'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.groups_rounded,
                iconColor: _T.accent,
                iconBg: _T.accentSoft,
                value: '${teachers.length}',
                label: 'Teachers',
                onTap: _addTeacher,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.school_rounded,
                iconColor: _T.primary,
                iconBg: const Color(0xFFDDF3EC),
                value: instituteName,
                label: 'Institute',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const _SectionLabel(label: 'Quick actions', sinhala: 'ක්‍රියා'),
        const SizedBox(height: 10),
        _ActionTile(
          icon: Icons.person_add_alt_1_rounded,
          color: _T.accent,
          title: 'Onboard teacher',
          subtitle: 'ගුරුවරයා — add a teacher login',
          onTap: _addTeacher,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.groups_2_rounded,
          color: _T.primary,
          title: 'Student roster',
          subtitle: 'සිසු ලැයිස්තුව — upload & view enrolment',
          onTap: _openRoster,
        ),
        const SizedBox(height: 16),
        KidButton(
          label: 'Group Chat  •  කතාබස්',
          icon: Icons.chat_bubble_rounded,
          onPressed: () {
            if (_admin != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatListScreen(currentUser: _admin!),
                ),
              );
            }
          },
        ),
        const SizedBox(height: 22),
        const _SectionLabel(label: 'Teachers', sinhala: 'ගුරුවරු'),
        const SizedBox(height: 10),
        if (teachers.isEmpty)
          const _EmptyCard(
            icon: Icons.groups_rounded,
            text: 'No teachers yet.\nTap “Teacher” to onboard one.',
          )
        else
          for (final teacher in teachers) ...[
            _TeacherTile(teacher: teacher),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

// ── Teacher list tile ────────────────────────────────────────────────────────
class _TeacherTile extends StatelessWidget {
  const _TeacherTile({required this.teacher});

  final Teacher teacher;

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
          const CircleAvatar(
            radius: 24,
            backgroundColor: Color(0xFFDDF3EC),
            child: Text('🧑‍🏫', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teacher.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: _T.inkSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _T.accentSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${teacher.maxChildren} 👧',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
                color: Color(0xFFB36A00),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Add teacher bottom sheet ─────────────────────────────────────────────────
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
  bool _loading = false;
  bool _obscure = true;
  // Shown inline inside the sheet — a floating snackbar would sit behind it.
  String? _error;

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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final teacher = await widget.authService.createTeacher(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        maxChildren: int.parse(_maxChildren.text.trim()),
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(teacher);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Unexpected error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Onboard teacher',
      sinhala: 'ගුරුවරයා ඇතුළත් කරන්න',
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
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a phone number'
                  : null,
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
                  color: _T.primary,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _SheetError(message: _error!),
            ],
            const SizedBox(height: 20),
            _SheetSubmitButton(
              label: 'Onboard  •  ඇතුළත් කරන්න',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Side navigation drawer ──────────────────────────────────────────────────
class _NavEntry {
  const _NavEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.name,
    required this.roleLabel,
    required this.emoji,
    required this.items,
    required this.onLogout,
  });

  final String name;
  final String roleLabel;
  final String emoji;
  final List<_NavEntry> items;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: _T.surface,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 24,
              20,
              24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_T.primary, _T.primaryDark],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Text(emoji, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 14),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  roleLabel,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            _NavItem(
              icon: item.icon,
              label: item.label,
              selected: item.selected,
              onTap: item.onTap,
            ),
          const Spacer(),
          const Divider(height: 1, color: _T.line),
          _NavItem(
            icon: Icons.logout_rounded,
            label: 'Log out',
            danger: true,
            onTap: onLogout,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? const Color(0xFFD9534F)
        : selected
            ? _T.primary
            : _T.inkSoft;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected ? const Color(0xFFE9F6F1) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: TextStyle(
                    color: danger ? color : _T.ink,
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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

// ── Profile header ──────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.roleLabel,
    required this.emoji,
  });

  final String name;
  final String roleLabel;
  final String emoji;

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
            radius: 30,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(emoji, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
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
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    roleLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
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

// ── Reusable building blocks ────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.sinhala});

  final String label;
  final String sinhala;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            sinhala,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _T.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 132,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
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
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _T.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _T.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _T.line),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _T.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _T.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _T.inkSoft),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: _T.inkSoft.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _T.inkSoft, fontSize: 13.5),
          ),
        ],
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
              label: const Text('Retry  •  නැවත'),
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

// ── Bottom-sheet building blocks ─────────────────────────────────────────────

/// Rounded bottom-sheet container with a grab handle and EN + Sinhala title,
/// matching the teacher dashboard's sheets. Keeps fields above the keyboard.
class _SheetShell extends StatelessWidget {
  const _SheetShell({
    required this.title,
    required this.sinhala,
    required this.child,
  });

  final String title;
  final String sinhala;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        decoration: const BoxDecoration(
          color: _T.surface,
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
                  color: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _T.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sinhala,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _T.inkSoft,
                ),
              ),
              const SizedBox(height: 22),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetError extends StatelessWidget {
  const _SheetError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFFC62828),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Primary save button styled to match the teacher dashboard's sheet CTA.
class _SheetSubmitButton extends StatelessWidget {
  const _SheetSubmitButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : const Icon(Icons.check_rounded),
        label: Text(label),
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
    );
  }
}
