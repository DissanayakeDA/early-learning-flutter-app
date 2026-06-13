import 'package:flutter/material.dart';

import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/kid_button.dart';

/// App settings for the grown-up: a little app info and the way out of the
/// session. Kept portrait to match the home screen it's opened from.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.authService});

  /// Injectable for tests; defaults to a fresh [AuthService] in app usage.
  final AuthService? authService;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  bool _loggingOut = false;

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'ඉවත් වෙන්නද?',
          style: TextStyle(
            color: Color(0xFF0D5C49),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          'ඔබට නැවත පිවිසීමට අවශ්‍ය වනු ඇත.\n(You\'ll need to sign in again.)',
          style: TextStyle(
            color: Color(0xFF1A6B57),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'නැහැ',
              style: TextStyle(
                color: Color(0xFF0D5C49),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'ඔව්, ඉවත් වෙන්න',
              style: TextStyle(
                color: Color(0xFFD9480F),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    setState(() => _loggingOut = true);
    await _authService.logout();
    if (!mounted) return;

    // Drop the whole navigation stack and hand back to the gate, which re-checks
    // the (now-cleared) session and lands on the login screen.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3D6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D5C49),
        title: const Text(
          'සැකසුම්',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const _InfoCard(
              children: [
                _InfoRow(
                  emoji: '📚',
                  label: 'යෙදුම',
                  value: 'Sinhala First Learning',
                ),
                Divider(height: 24),
                _InfoRow(
                  emoji: '🔖',
                  label: 'අනුවාදය (Version)',
                  value: '0.1.0',
                ),
                Divider(height: 24),
                _InfoRow(
                  emoji: '🗣️',
                  label: 'භාෂාව (Language)',
                  value: 'සිංහල',
                ),
              ],
            ),
            const SizedBox(height: 28),
            KidButton(
              label: 'ඉවත් වන්න (Log out)',
              icon: Icons.logout_rounded,
              loading: _loggingOut,
              colors: const [Color(0xFFFF6B6B), Color(0xFFD9480F)],
              onPressed: _loggingOut ? null : _confirmLogout,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: const Color(0xFF12B886).withValues(alpha: 0.22), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.emoji,
    required this.label,
    required this.value,
  });

  final String emoji;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1A6B57),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF0D5C49),
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
