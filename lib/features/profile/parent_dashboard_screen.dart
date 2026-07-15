import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../core/localization/tr.dart';
import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import 'add_child_screen.dart';
import 'child_progress_screen.dart';
import 'home_activities_screen.dart';
import '../chat/data/services/chat_service.dart';
import '../chat/presentation/screens/notifications_screen.dart';
import '../screen_time/presentation/screen_time_settings_screen.dart';
import '../chat/presentation/screens/chat_list_screen.dart';

/// Professional, commercial-style dashboard for PARENT accounts.
///
/// Reached from the account hub ([ProfileScreen]) by tapping the parent details
/// card. Shares the exact same dashboard language as the teacher and institute
/// admin dashboards: a side navigation drawer, a gradient profile header, stat
/// cards, quick actions and an info card — only the content differs (the
/// parent's children instead of a teacher roster).
class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

// ── Design tokens (shared look with teacher / institute admin dashboards) ─────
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

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  final _chatService = ChatService();

  AuthUser? _user;
  String? _activeChildId;
  bool _loading = true;
  bool _busy = false; // an add/delete is in flight
  String? _error;
  int _unreadCount = 0;
  bool _loadFailed = false;


  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    final user = await _authService.me();
    if (!mounted) return;
    if (user == null) {
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
      return;
    }
    final activeId = await _authService.activeChildId(user);
    if (!mounted) return;

    int unread = 0;
    try {
      unread = await _chatService.getUnreadNotificationCount();
    } catch (e) {
      debugPrint('Failed to load notification count: $e');
    }

    setState(() {
      _user = user;
      _activeChildId = activeId;
      _unreadCount = unread;
      _loading = false;
    });
  }

  /// Back to the account swap page (the child list) to choose the active child.
  void _switchChild() => Navigator.of(context).pop();

  /// Opens the per-child screen-time limits + PIN setup.
  void _openScreenTime() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScreenTimeSettingsScreen(authService: _authService),
      ),
    );
  }

  /// Opens the per-child progress report (play counts + time per activity).
  void _openProgress() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChildProgressScreen(
          authService: _authService,
          initialChildId: _activeChildId,
        ),
      ),
    );
  }

  /// Opens the story home-activity guide, so the parent can see what each
  /// story's home activity is and do it with their child.
  void _openHomeActivities() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HomeActivitiesScreen()),
    );
  }

  Future<void> _addChild() async {
    if (_busy) return;
    final l = AppLocalizations.of(context)!;
    final child = await Navigator.of(context).push<ChildProfile>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddChildScreen(authService: _authService),
      ),
    );
    if (child == null || !mounted) return;
    _snack(l.childAdded(_displayName(child)));
    await _load();
  }

  Future<void> _confirmDelete(ChildProfile child) async {
    if (_busy) return;
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l.removeChildTitle),
        content: Text(l.removeChildBody(_displayName(child))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFD7263D)),
            child: Text(l.remove),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _authService.deleteChild(child.id);
      if (!mounted) return;
      _snack(l.childRemoved(_displayName(child)));
      await _load();
    } on AuthException catch (e) {
      _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _displayName(ChildProfile c) =>
      c.nickname?.isNotEmpty == true ? c.nickname! : c.name;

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
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _T.bg,
      drawer: _SideNav(
        name: _user?.name ?? l.parent,
        onDashboard: () => Navigator.of(context).pop(),
        onAddChild: () {
          Navigator.of(context).pop();
          _addChild();
        },
        onSwitchChild: () {
          Navigator.of(context).pop();
          _switchChild();
        },
        onProgress: () {
          Navigator.of(context).pop();
          _openProgress();
        },
        onScreenTime: () {
          Navigator.of(context).pop();
          _openScreenTime();
        },
        onHomeActivities: () {
          Navigator.of(context).pop();
          _openHomeActivities();
        },
        onChat: () {
          Navigator.of(context).pop();
          if (_user != null) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatListScreen(currentUser: _user!),
              ),
            );
          }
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
        title: Text(
          l.dashboard,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_rounded),
                onPressed: _loading || _user == null
                    ? null
                    : () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(currentUser: _user!),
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
            tooltip: l.refresh,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: (_loading || _loadFailed)
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _T.accent,
              onPressed: _addChild,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(l.childLabel,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_T.primary),
              ),
            )
          : _loadFailed
              ? _ErrorView(
                  message: l.couldNotLoadProfile, onRetry: _load)
              : Stack(
                  children: [
                    RefreshIndicator(
                      color: _T.primary,
                      onRefresh: _load,
                      child: _buildContent(),
                    ),
                    if (_busy)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Color(0x33000000),
                          child: Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(_T.primary),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _buildContent() {
    final l = AppLocalizations.of(context)!;
    final user = _user!;
    final children = user.children;
    final activeChild = children.isEmpty
        ? null
        : children.firstWhere(
            (c) => c.id == _activeChildId,
            orElse: () => children.first,
          );
    final activeName = activeChild == null
        ? '—'
        : (activeChild.nickname?.isNotEmpty == true
            ? activeChild.nickname!
            : activeChild.name);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _ProfileHeader(name: user.name),
        const SizedBox(height: 18),
        _SectionLabel(label: l.overview),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.child_care_rounded,
                iconColor: _T.accent,
                iconBg: _T.accentSoft,
                value: '${children.length}',
                label: l.children,
                onTap: _addChild,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.star_rounded,
                iconColor: _T.primary,
                iconBg: const Color(0xFFDDF3EC),
                value: activeName,
                label: l.activeChild,
                onTap: _switchChild,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionLabel(label: l.quickActions),
        const SizedBox(height: 10),
        _ActionTile(
          icon: Icons.person_add_alt_1_rounded,
          color: _T.accent,
          title: l.addChild,
          subtitle: l.addChildSubtitle,
          onTap: _addChild,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.swap_horiz_rounded,
          color: _T.primary,
          title: l.switchChild,
          subtitle: l.switchChildSubtitle,
          onTap: _switchChild,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.insights_rounded,
          color: _T.primary,
          title: tr(context, 'ප්‍රගතිය', ta: 'முன்னேற்றம்', en: 'Progress'),
          subtitle: tr(context, 'සෙල්ලම් කළ වාර ගණන සහ කාලය බලන්න', ta: 'விளையாடிய எண்ணிக்கையையும் நேரத்தையும் பாருங்கள்', en: 'View play counts and duration'),
          onTap: _openProgress,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.timelapse_rounded,
          color: _T.accent,
          title: tr(context, 'තිර කාලය', ta: 'திரை நேரம்', en: 'Screen Time'),
          subtitle: tr(context, 'දිනකට සෙල්ලම් කාලය සීමා කරන්න', ta: 'தினசரி விளையாட்டு நேரத்தை வரம்பிடவும்', en: 'Limit daily screen time'),
          onTap: _openScreenTime,
        ),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.home_rounded,
          color: _T.accent,
          title: tr(context, 'ගෙදර වැඩ', ta: 'வீட்டுப் பணிகள்', en: 'Home Activities'),
          subtitle: tr(context, 'කතාවලට අදාළ ගෙදර වැඩ බලන්න', ta: 'கதைகளுக்கான வீட்டுப் பணிகளைப் பாருங்கள்', en: "See each story's home activity"),
          onTap: _openHomeActivities,
        ),
        const SizedBox(height: 22),
        _SectionLabel(label: l.children),
        const SizedBox(height: 10),
        if (children.isEmpty)
          _EmptyCard(
            icon: Icons.child_care_rounded,
            text: l.noChildrenYet,
          )
        else
          for (final child in children) ...[
            _ChildTile(
              child: child,
              active: child.id == _activeChildId,
              // Keep at least one child on the account.
              onDelete: children.length > 1
                  ? () => _confirmDelete(child)
                  : null,
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 10),
        _SectionLabel(label: l.contactDetails),
        const SizedBox(height: 10),
        _InfoCard(
          children: [
            _InfoRow(
              icon: Icons.email_rounded,
              label: l.email,
              value: user.email,
            ),
            if (user.phone != null && user.phone!.isNotEmpty) ...[
              const _Divider(),
              _InfoRow(
                icon: Icons.phone_rounded,
                label: l.phone,
                value: user.phone!,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ── Side navigation drawer ──────────────────────────────────────────────────
class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.name,
    required this.onDashboard,
    required this.onAddChild,
    required this.onSwitchChild,
    required this.onProgress,
    required this.onScreenTime,
    required this.onHomeActivities,
    required this.onChat,
    required this.onLogout,
  });

  final String name;
  final VoidCallback onDashboard;
  final VoidCallback onAddChild;
  final VoidCallback onSwitchChild;
  final VoidCallback onProgress;
  final VoidCallback onScreenTime;
  final VoidCallback onHomeActivities;
  final VoidCallback onChat;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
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
                  child: const Text('👪', style: TextStyle(fontSize: 28)),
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
                  l.parent,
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
          _NavItem(
            icon: Icons.dashboard_rounded,
            label: l.dashboard,
            selected: true,
            onTap: onDashboard,
          ),
          _NavItem(
            icon: Icons.person_add_alt_1_rounded,
            label: l.addChild,
            onTap: onAddChild,
          ),
          _NavItem(
            icon: Icons.swap_horiz_rounded,
            label: l.switchChild,
            onTap: onSwitchChild,
          ),
          _NavItem(
            icon: Icons.insights_rounded,
            label: tr(context, 'ප්‍රගතිය', ta: 'முன்னேற்றம்', en: 'Progress'),
            onTap: onProgress,
          ),
          _NavItem(
            icon: Icons.timelapse_rounded,
            label: tr(context, 'තිර කාලය', ta: 'திரை நேரம்', en: 'Screen Time'),
            onTap: onScreenTime,
          ),
          _NavItem(
            icon: Icons.home_rounded,
            label: tr(context, 'ගෙදර වැඩ', ta: 'வீட்டுப் பணிகள்', en: 'Home Activities'),
            onTap: onHomeActivities,
          ),
          _NavItem(
            icon: Icons.chat_bubble_rounded,
            label: tr(context, 'කතාබස්', ta: 'அரட்டை', en: 'Chat'),
            onTap: onChat,
          ),
          const Spacer(),
          const Divider(height: 1, color: _T.line),
          _NavItem(
            icon: Icons.logout_rounded,
            label: l.logout,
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
  const _ProfileHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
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
            child: const Text('👪', style: TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.welcomeBack,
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
                    l.parent,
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

// ── Child list tile ─────────────────────────────────────────────────────────
class _ChildTile extends StatelessWidget {
  const _ChildTile({
    required this.child,
    required this.active,
    this.onDelete,
  });

  final ChildProfile child;
  final bool active;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final subtitle = <String>[
      child.gender == 'FEMALE' ? l.genderFemale : l.genderMale,
      if (child.age != null) l.ageYears(child.age!),
      child.gradeLevel,
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? _T.primary : _T.line,
          width: active ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: Color(0xFFDDF3EC),
            child: Text('🧒', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.nickname?.isNotEmpty == true
                      ? child.nickname!
                      : child.name,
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
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: _T.inkSoft),
                ),
              ],
            ),
          ),
          if (active) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF3EC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l.activeBadge,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  color: _T.primaryDark,
                ),
              ),
            ),
          ] else if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFB0BEC5)),
              onPressed: onDelete,
              tooltip: l.remove,
            ),
        ],
      ),
    );
  }
}

// ── Reusable building blocks ────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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

// ── Error state ─────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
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
              label: Text(l.retry),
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
