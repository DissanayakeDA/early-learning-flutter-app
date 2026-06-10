import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import 'add_child_screen.dart';

/// The parent's account hub: their details plus the child profiles on the
/// account. Parents can switch which child is active (tap a card), add another
/// child, or remove one. Kept portrait to match the home screen it opens from.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.authService});

  /// Injectable for tests; defaults to a fresh [AuthService] in app usage.
  final AuthService? authService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  AuthUser? _user;
  String? _activeChildId;
  bool _loading = true;
  bool _busy = false; // a switch/add/delete is in flight

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final user = await _authService.me();
    final activeId = await _authService.activeChildId(user);
    if (!mounted) return;
    setState(() {
      _user = user;
      _activeChildId = activeId;
      _loading = false;
    });
  }

  Future<void> _switchTo(ChildProfile child) async {
    if (_busy || child.id == _activeChildId) return;
    setState(() => _busy = true);
    try {
      await _authService.switchChild(child.id);
      if (!mounted) return;
      setState(() => _activeChildId = child.id);
      HapticFeedback.selectionClick();
      _toast('දැන් සෙල්ලම් කරන්නේ: ${_displayName(child)}');
    } on AuthException catch (e) {
      _toast(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addChild() async {
    if (_busy) return;
    final child = await Navigator.of(context).push<ChildProfile>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddChildScreen(authService: _authService),
      ),
    );
    if (child == null || !mounted) return;
    _toast('${_displayName(child)} එක් කරන ලදී');
    await _load();
  }

  Future<void> _confirmDelete(ChildProfile child) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('දරුවා ඉවත් කරන්නද?'),
        content: Text(
          '${_displayName(child)} සහ ඔහුගේ/ඇයගේ ප්‍රගතිය මකා දැමේ. '
          '(This removes the child and their progress.)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFD7263D)),
            child: const Text('ඉවත් කරන්න'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _authService.deleteChild(child.id);
      if (!mounted) return;
      _toast('${_displayName(child)} ඉවත් කරන ලදී');
      await _load();
    } on AuthException catch (e) {
      _toast(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _displayName(ChildProfile c) =>
      c.nickname?.isNotEmpty == true ? c.nickname! : c.name;

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              error ? const Color(0xFFE57373) : const Color(0xFF0D5C49),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            message,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final children = user?.children ?? const <ChildProfile>[];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3D6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D5C49),
        title: const Text(
          'ගිණුම',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Color(0xFF0D8B6F)),
                ),
              )
            : user == null
                ? const _Message(
                    emoji: '🔒',
                    text:
                        'තොරතුරු පූරණය කළ නොහැක.\n(Could not load your profile.)',
                  )
                : Stack(
                    children: [
                      ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        children: [
                          _ParentCard(user: user),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const _SectionTitle('දරුවන් (Children)'),
                              Text(
                                'ගිණුම මාරු කිරීමට තට්ටු කරන්න',
                                style: TextStyle(
                                  color: const Color(0xFF1A6B57)
                                      .withValues(alpha: 0.75),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          for (final child in children) ...[
                            _ChildCard(
                              child: child,
                              active: child.id == _activeChildId,
                              onTap: () => _switchTo(child),
                              onDelete: children.length > 1
                                  ? () => _confirmDelete(child)
                                  : null,
                            ),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 8),
                          _AddChildButton(onTap: _addChild),
                        ],
                      ),
                      if (_busy)
                        const Positioned.fill(
                          child: ColoredBox(
                            color: Color(0x33000000),
                            child: Center(
                              child: CircularProgressIndicator(
                                valueColor:
                                    AlwaysStoppedAnimation(Color(0xFF0D8B6F)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }
}

// ─── Parent card ───────────────────────────────────────────────────────────────

class _ParentCard extends StatelessWidget {
  const _ParentCard({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF12B886), Color(0xFF0D8B6F)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D8B6F).withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Text(
              _initial(user.name),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (user.phone != null && user.phone!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.phone!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initial(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '🙂' : trimmed.characters.first.toUpperCase();
  }
}

// ─── Child card ────────────────────────────────────────────────────────────────

class _ChildCard extends StatelessWidget {
  const _ChildCard({
    required this.child,
    required this.active,
    required this.onTap,
    this.onDelete,
  });

  final ChildProfile child;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  String _genderLabel(String gender) =>
      gender == 'FEMALE' ? 'ගැහැණු' : 'පිරිමි';

  @override
  Widget build(BuildContext context) {
    final subtitle = <String>[
      _genderLabel(child.gender),
      if (child.age != null) '${child.age} අවුරුදු',
      child.gradeLevel,
    ].join(' · ');

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFD8F5EC) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: active
                ? const Color(0xFF12B886)
                : const Color(0xFF12B886).withValues(alpha: 0.25),
            width: active ? 2.5 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('🧒', style: TextStyle(fontSize: 34)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.nickname?.isNotEmpty == true
                        ? child.nickname!
                        : child.name,
                    style: const TextStyle(
                      color: Color(0xFF0D5C49),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFF1A6B57).withValues(alpha: 0.8),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (active)
              const _ActiveBadge()
            else if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFFB0BEC5)),
                onPressed: onDelete,
                tooltip: 'Remove',
              ),
          ],
        ),
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF12B886),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
          SizedBox(width: 4),
          Text(
            'සක්‍රීයයි',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Add child button ──────────────────────────────────────────────────────────

class _AddChildButton extends StatelessWidget {
  const _AddChildButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF12B886).withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF0D8B6F)),
            SizedBox(width: 10),
            Text(
              'තවත් දරුවෙක් එක් කරන්න',
              style: TextStyle(
                color: Color(0xFF0D5C49),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Small shared bits ─────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF0D5C49),
        fontSize: 16,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0D5C49),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
