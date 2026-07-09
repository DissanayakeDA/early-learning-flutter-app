import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization/tr.dart';
import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import 'parent_dashboard_screen.dart';
import 'package:image_picker/image_picker.dart';
import '../chat/data/services/chat_service.dart';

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
      _toast(tr(context, 'දැන් සෙල්ලම් කරන්නේ: {name}', ta: 'இப்போது விளையாடுவது: {name}', en: 'Now playing: {name}').replaceAll('{name}', _displayName(child)));
    } on AuthException catch (e) {
      _toast(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ParentDashboardScreen(authService: _authService),
      ),
    );
  }

  Future<void> _changeProfilePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;

    setState(() => _busy = true);
    try {
      final bytes = await picked.readAsBytes();
      final url = await ChatService().uploadMedia(
        bytes: bytes,
        filename: picked.name,
      );
      final updatedUser = await _authService.updateProfileImage(url);
      if (!mounted) return;
      setState(() {
        _user = updatedUser;
        _busy = false;
      });
      _toast('පැතිකඩ පින්තූරය යාවත්කාලීන කරන ලදී!');
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      _toast('පින්තූරය උඩුගත කිරීම අසාර්ථකයි: $e', error: true);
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
        title: Text(
          tr(context, 'ගිණුම', ta: 'கணக்கு', en: 'Account'),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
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
                ? _Message(
                    emoji: '🔒',
                    text:
                        tr(context, 'තොරතුරු පූරණය කළ නොහැක.', ta: 'தகவலை ஏற்ற முடியவில்லை.', en: 'Could not load your profile.'),
                  )
                : Stack(
                    children: [
                      ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        children: [
                          _ParentCard(
                             user: user,
                             onTap: _openDashboard,
                             onProfilePicTap: _changeProfilePicture,
                           ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _SectionTitle(tr(context, 'දරුවන්', ta: 'குழந்தைகள்', en: 'Children')),
                              Text(
                                tr(context, 'ගිණුම මාරු කිරීමට තට්ටු කරන්න', ta: 'கணக்கை மாற்ற தட்டவும்', en: 'Tap to switch account'),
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
                            ),
                            const SizedBox(height: 12),
                          ],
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
  const _ParentCard({required this.user, this.onTap, this.onProfilePicTap});

  final AuthUser user;

  /// Opens the parent dashboard. The card is tappable when provided.
  final VoidCallback? onTap;

  /// Triggered when the user taps their profile picture.
  final VoidCallback? onProfilePicTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            GestureDetector(
              onTap: onProfilePicTap,
              child: Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: Image.network(
                              user.profileImageUrl!,
                              fit: BoxFit.cover,
                              width: 64,
                              height: 64,
                            ),
                          )
                        : Text(
                            _initial(user.name),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 12,
                        color: Color(0xFF0D8B6F),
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
                  if (onTap != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tr(context, 'උපකරණ පුවරුව', ta: 'கட்டுப்பாட்டு பலகை', en: 'Dashboard'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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
  });

  final ChildProfile child;
  final bool active;
  final VoidCallback onTap;

  String _genderLabel(BuildContext context, String gender) =>
      gender == 'FEMALE' ? tr(context, 'ගැහැණු', ta: 'பெண்', en: 'Girl') : tr(context, 'පිරිමි', ta: 'ஆண்', en: 'Boy');

  @override
  Widget build(BuildContext context) {
    final subtitle = <String>[
      _genderLabel(context, child.gender),
      if (child.age != null) tr(context, '${child.age} අවුරුදු', ta: '${child.age} வயது', en: '${child.age} years'),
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
            if (active) _ActiveBadge(),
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(
            tr(context, 'සක්‍රීයයි', ta: 'செயலில்', en: 'Active'),
            style: const TextStyle(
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
