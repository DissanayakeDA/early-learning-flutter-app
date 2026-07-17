import 'package:flutter/material.dart';

import '../../core/localization/tr.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/auth_background.dart';
import '../auth/presentation/widgets/auth_card.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../attendance/presentation/screens/attendance_marking_screen.dart';
import '../attendance/presentation/screens/student_insights_screen.dart';
import '../chat/presentation/screens/chat_list_screen.dart';
import '../teacher_dashboard/presentation/screens/student_analysis_screen.dart';
import '../teacher_tasks/presentation/screens/teacher_tasks_screen.dart';
import 'teacher_roster_screen.dart';
import '../chat/data/services/chat_service.dart';
import 'package:image_picker/image_picker.dart';
import '../chat/presentation/screens/notifications_screen.dart';

/// Professional, commercial-style home screen for TEACHER accounts.
///
/// A clean dashboard with a side navigation drawer: an overview with profile and
/// stat cards, quick actions, and the ability to edit the number of children the
/// teacher manages (the only field a teacher may change — name/email/institute
/// are set by the super admin who onboarded them).
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

// ── Design tokens ───────────────────────────────────────────────────────────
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

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  final _chatService = ChatService();

  Teacher? _teacher;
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
      final teacher = await _authService.teacherMe();
      if (!mounted) return;

      int unread = 0;
      try {
        unread = await _chatService.getUnreadNotificationCount();
      } catch (e) {
        debugPrint('Failed to load notification count: $e');
      }

      setState(() {
        _teacher = teacher;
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
      _snack(tr(context, 'දරුවන් ගණන යාවත්කාලීන විය', ta: 'குழந்தைகளின் எண்ணிக்கை புதுப்பிக்கப்பட்டது', en: 'Capacity updated'));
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

  void _openAnalysis() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudentAnalysisScreen(authService: _authService),
      ),
    );
  }

  void _openTasks() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeacherTasksScreen(authService: _authService),
      ),
    );
  }

  void _openAttendance() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AttendanceMarkingScreen(authService: _authService),
      ),
    );
  }

  void _openInsights() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudentInsightsScreen(authService: _authService),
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

  Future<void> _changeProfilePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;

    setState(() => _loading = true);
    try {
      final bytes = await picked.readAsBytes();
      final url = await ChatService().uploadMedia(
        bytes: bytes,
        filename: picked.name,
      );
      await _authService.updateProfileImage(url);
      _load(); // Reload the teacher profile to refresh the UI
      _snack('Profile picture updated successfully!');
    } catch (e) {
      setState(() => _loading = false);
      _snack('Failed to upload profile picture: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      drawer: _SideNav(
        teacher: _teacher,
        onDashboard: () => Navigator.of(context).pop(),
        onAttendance: () {
          Navigator.of(context).pop();
          _openAttendance();
        },
        onInsights: () {
          Navigator.of(context).pop();
          _openInsights();
        },
        onAnalysis: () {
          Navigator.of(context).pop();
          _openAnalysis();
        },
        onTasks: () {
          Navigator.of(context).pop();
          _openTasks();
        },
        onRoster: () {
          Navigator.of(context).pop();
          _openRoster();
        },
        onEditCapacity: () {
          Navigator.of(context).pop();
          _editChildren();
        },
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
                tooltip: tr(context, 'දැනුම්දීම්', ta: 'அறிவிப்புகள்', en: 'Notifications'),
                icon: const Icon(Icons.notifications_rounded),
                onPressed: _loading || _teacher == null
                    ? null
                    : () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(
                              currentUser: AuthUser(
                                id: _teacher!.id,
                                name: _teacher!.name,
                                email: _teacher!.email,
                                role: 'TEACHER',
                                profileImageUrl: _teacher!.profileImageUrl,
                              ),
                            ),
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
            tooltip: tr(context, 'නැවුම් කරන්න', ta: 'புதுப்பி', en: 'Refresh'),
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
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
                  child: _buildContent(),
                ),
    );
  }

  Widget _buildContent() {
    final teacher = _teacher!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _ProfileHeader(
          teacher: teacher,
          onProfilePicTap: _changeProfilePicture,
        ),
        const SizedBox(height: 18),
        _SectionLabel(label: 'Overview', sinhala: 'සාරාංශය', tamil: 'கண்ணோட்டம்'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.groups_rounded,
                iconColor: _T.accent,
                iconBg: _T.accentSoft,
                value: '${teacher.maxChildren}',
                label: tr(context, 'දරුවන් ගණන', ta: 'குழந்தைகள்', en: 'Children managed'),
                onTap: _editChildren,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.school_rounded,
                iconColor: _T.primary,
                iconBg: const Color(0xFFDDF3EC),
                value: teacher.instituteName ?? '—',
                label: tr(context, 'ආයතනය', ta: 'நிறுவனம்', en: 'Institute'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionLabel(label: 'Quick actions', sinhala: 'ක්‍රියා', tamil: 'விரைவுச் செயல்கள்'),
        const SizedBox(height: 10),
        _ActionTile(
          icon: Icons.fact_check_rounded,
          color: _T.primary,
          title: tr(context, 'පැමිණීම සලකුණු කරන්න', ta: 'வருகையைக் குறிக்கவும்', en: 'Mark attendance'),
          subtitle: tr(context, 'අද දින පන්ති ලේඛනය', ta: 'இன்றைய வகுப்புப் பதிவேடு', en: "Today's class register"),
          onTap: _openAttendance,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.query_stats_rounded,
          color: _T.primary,
          title: tr(context, 'සිසු තීක්ෂ්ණතා', ta: 'மாணவர் நுண்ணறிவு', en: 'Student insights'),
          subtitle: tr(context, 'පැමිණීම් හා ක්‍රියාකාරකම් ප්‍රස්තාර', ta: 'வருகை மற்றும் செயல்பாட்டு வரைபடங்கள்', en: 'Attendance & activity graphs'),
          onTap: _openInsights,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.insights_rounded,
          color: _T.primary,
          title: tr(context, 'සිසු විශ්ලේෂණය', ta: 'மாணவர் பகுப்பாய்வு', en: 'Student analysis'),
          subtitle: tr(context, 'රාමුව අනුව ප්‍රගතිය', ta: 'கட்டமைப்பு வாரியாக முன்னேற்றம்', en: 'Progress by framework'),
          onTap: _openAnalysis,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.checklist_rounded,
          color: _T.primary,
          title: tr(context, 'මගේ කාර්යයන්', ta: 'எனது பணிகள்', en: 'My tasks'),
          subtitle: tr(context, 'සතිය, මාසය හෝ වසර අනුව බලන්න', ta: 'வாரம், மாதம் அல்லது ஆண்டு வாரியாகப் பார்க்கவும்', en: 'To-do list by week, month or year'),
          onTap: _openTasks,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.groups_2_rounded,
          color: _T.primary,
          title: tr(context, 'සිසු ලැයිස්තුව', ta: 'மாணவர் பட்டியல்', en: 'Student roster'),
          subtitle: tr(context, 'ඔබේ පන්ති ලැයිස්තුව බලන්න', ta: 'உங்கள் வகுப்புப் பட்டியலைப் பார்க்கவும்', en: 'View your class list'),
          onTap: _openRoster,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.edit_rounded,
          color: _T.accent,
          title: tr(context, 'දරුවන් ගණන වෙනස් කරන්න', ta: 'அளவை மாற்றியமைக்கவும்', en: 'Edit capacity'),
          subtitle: tr(context, 'ඔබ කළමනාකරණය කරන දරුවන් ගණන සකසන්න', ta: 'நீங்கள் நிர்வகிக்கும் குழந்தைகளின் எண்ணிக்கையை அமைக்கவும்', en: 'Set children you manage'),
          onTap: _editChildren,
        ),
        const SizedBox(height: 16),
        KidButton(
          label: tr(context, 'කතාබස්', ta: 'குழு அரட்டை', en: 'Group Chat'),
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
                    profileImageUrl: teacher.profileImageUrl,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        _SectionLabel(label: 'Contact details', sinhala: 'විස්තර', tamil: 'தொடர்பு விவரங்கள்'),
        const SizedBox(height: 10),
        _InfoCard(
          children: [
            _InfoRow(
              icon: Icons.email_rounded,
              label: tr(context, 'ඊමේල්', ta: 'மின்னஞ்சல்', en: 'Email'),
              value: teacher.email,
            ),
            if (teacher.phone != null) ...[
              const _Divider(),
              _InfoRow(
                icon: Icons.phone_rounded,
                label: tr(context, 'දුරකථනය', ta: 'தொலைபேசி', en: 'Phone'),
                value: teacher.phone!,
              ),
            ],
            const _Divider(),
            _InfoRow(
              icon: Icons.school_rounded,
              label: 'Institute',
              value: teacher.instituteName ?? '—',
            ),
          ],
        ),
      ],
    );
  }
}

// ── Side navigation drawer ──────────────────────────────────────────────────
class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.teacher,
    required this.onDashboard,
    required this.onAttendance,
    required this.onInsights,
    required this.onAnalysis,
    required this.onTasks,
    required this.onRoster,
    required this.onEditCapacity,
    required this.onLogout,
  });

  final Teacher? teacher;
  final VoidCallback onDashboard;
  final VoidCallback onAttendance;
  final VoidCallback onInsights;
  final VoidCallback onAnalysis;
  final VoidCallback onTasks;
  final VoidCallback onRoster;
  final VoidCallback onEditCapacity;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: _T.surface,
      child: Column(
        children: [
          // Brand / profile header.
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
                  backgroundImage: teacher?.profileImageUrl != null && teacher!.profileImageUrl!.isNotEmpty
                      ? NetworkImage(teacher!.profileImageUrl!)
                      : null,
                  child: teacher?.profileImageUrl == null || teacher!.profileImageUrl!.isEmpty
                      ? const Text('🧑‍🏫', style: TextStyle(fontSize: 28))
                      : null,
                ),
                const SizedBox(height: 14),
                Text(
                  teacher?.name ?? tr(context, 'ගුරුවරයා', ta: 'ஆசிரியர்', en: 'Teacher'),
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
                  'Teacher • ගුරුවරයා',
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
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _NavItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  selected: true,
                  onTap: onDashboard,
                ),
                _NavItem(
                  icon: Icons.fact_check_rounded,
                  label: 'Attendance',
                  onTap: onAttendance,
                ),
                _NavItem(
                  icon: Icons.query_stats_rounded,
                  label: 'Student insights',
                  onTap: onInsights,
                ),
                _NavItem(
                  icon: Icons.insights_rounded,
                  label: 'Student analysis',
                  onTap: onAnalysis,
                ),
                _NavItem(
                  icon: Icons.checklist_rounded,
                  label: 'My tasks',
                  onTap: onTasks,
                ),
                _NavItem(
                  icon: Icons.groups_2_rounded,
                  label: 'Student roster',
                  onTap: onRoster,
                ),
                _NavItem(
                  icon: Icons.tune_rounded,
                  label: 'Edit capacity',
                  onTap: onEditCapacity,
                ),
              ],
            ),
          ),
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
  const _ProfileHeader({required this.teacher, this.onProfilePicTap});

  final Teacher teacher;
  final VoidCallback? onProfilePicTap;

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
          GestureDetector(
            onTap: onProfilePicTap,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  backgroundImage: teacher.profileImageUrl != null && teacher.profileImageUrl!.isNotEmpty
                      ? NetworkImage(teacher.profileImageUrl!)
                      : null,
                  child: teacher.profileImageUrl == null || teacher.profileImageUrl!.isEmpty
                      ? const Text('🧑‍🏫', style: TextStyle(fontSize: 30))
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 10,
                      color: _T.primary,
                    ),
                  ),
                ),
              ],
            ),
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
                  teacher.name,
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
                  child: const Text(
                    'Teacher • ගුරුවරයා',
                    style: TextStyle(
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
  const _SectionLabel({required this.label, required this.sinhala, required this.tamil});

  final String label;
  final String sinhala;
  final String tamil;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        tr(context, sinhala, ta: tamil, en: label),
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: _T.ink,
        ),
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: _T.line);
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
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _T.primary),
          const SizedBox(width: 14),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: _T.inkSoft,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: _T.ink,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Edit children bottom sheet ──────────────────────────────────────────────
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
          const Text(
            'Children you manage',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _T.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'දරුවන් ගණන',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _T.inkSoft,
            ),
          ),
          const SizedBox(height: 22),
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
                width: 96,
                child: Text(
                  '$_value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: _T.primary,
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
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(_value),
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
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFE9F6F1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: _T.primary, size: 28),
        ),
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
