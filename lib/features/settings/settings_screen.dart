import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/language_controller.dart';
import '../../l10n/app_localizations.dart';
import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/screens/auth_gate.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../numeracy/widgets/math_bg_music.dart';

/// App settings for the grown-up: app info, the language switcher, and the way
/// out of the session. Kept portrait to match the home screen it's opened from.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.authService});

  /// Injectable for tests; defaults to a fresh [AuthService] in app usage.
  final AuthService? authService;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  bool _loggingOut = false;
  bool _deletingAccount = false;

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context)!;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          l10n.logoutConfirmTitle,
          style: const TextStyle(
            color: Color(0xFF0D5C49),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          l10n.logoutConfirmBody,
          style: const TextStyle(
            color: Color(0xFF1A6B57),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(
                color: Color(0xFF0D5C49),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.confirmLogout,
              style: const TextStyle(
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

  /// Collect the account password, then permanently delete the account. The
  /// dialog gates intent for this irreversible action; the server re-verifies
  /// the password and cascades the deletion to the children's data.
  Future<void> _confirmDeleteAccount() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );

    if (password == null || !mounted) return;

    setState(() => _deletingAccount = true);
    try {
      await _authService.deleteAccount(password);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _deletingAccount = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
      return;
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.deleteAccountSuccess)),
    );
    // The account (and its token) is gone — hand back to the gate, which lands
    // on the login screen.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _pickLanguage() async {
    final current = ref.read(languageControllerProvider).languageCode;
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      backgroundColor: const Color(0xFFFFF8E8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 14),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFF12B886).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.chooseLanguage,
                style: const TextStyle(
                  color: Color(0xFF0D5C49),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              for (final language in AppLanguage.values)
                _LanguageTile(
                  language: language,
                  selected: language.code == current,
                  onTap: () => Navigator.of(context).pop(language),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      await ref.read(languageControllerProvider.notifier).setLanguage(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Rebuilds whenever the language changes so the "selected" label updates.
    final activeLanguage =
        AppLanguage.fromCode(ref.watch(languageControllerProvider).languageCode);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3D6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D5C49),
        title: Text(
          l10n.settingsTitle,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _InfoCard(
              children: [
                _InfoRow(
                  emoji: '📚',
                  label: l10n.appLabel,
                  value: 'Sinhala First Learning',
                ),
                const Divider(height: 24),
                _InfoRow(
                  emoji: '🔖',
                  label: l10n.versionLabel,
                  value: '0.1.0',
                ),
                const Divider(height: 24),
                // Tap to switch language — the whole app re-localizes instantly.
                _InfoRow(
                  emoji: '🗣️',
                  label: l10n.languageLabel,
                  value: activeLanguage.nativeName,
                  onTap: _pickLanguage,
                ),
                const Divider(height: 24),
                const _MusicVolumeRow(),
              ],
            ),
            const SizedBox(height: 28),
            KidButton(
              label: l10n.logout,
              icon: Icons.logout_rounded,
              loading: _loggingOut,
              colors: const [Color(0xFFFF6B6B), Color(0xFFD9480F)],
              onPressed: _loggingOut ? null : _confirmLogout,
            ),
            const SizedBox(height: 16),
            // Deliberately de-emphasised relative to log out: a rare,
            // irreversible action that shouldn't compete for the eye.
            Center(
              child: TextButton.icon(
                onPressed: (_deletingAccount || _loggingOut)
                    ? null
                    : _confirmDeleteAccount,
                icon: _deletingAccount
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFD9480F),
                        ),
                      )
                    : const Icon(Icons.delete_forever_rounded,
                        color: Color(0xFFD9480F)),
                label: Text(
                  l10n.deleteAccount,
                  style: const TextStyle(
                    color: Color(0xFFD9480F),
                    fontWeight: FontWeight.w800,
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

// ─── Delete-account confirmation dialog ─────────────────────────────────────

/// Confirms the irreversible account deletion and collects the account
/// password. Pops with the entered password when confirmed, or null on cancel.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _error = l10n.deleteAccountPasswordRequired);
      return;
    }
    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      backgroundColor: const Color(0xFFFFF8E8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        l10n.deleteAccountConfirmTitle,
        style: const TextStyle(
          color: Color(0xFFD9480F),
          fontWeight: FontWeight.w900,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deleteAccountConfirmBody,
            style: const TextStyle(
              color: Color(0xFF1A6B57),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            autofocus: true,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: l10n.deleteAccountPasswordHint,
              errorText: _error,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  color: const Color(0xFF1A6B57),
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.cancel,
            style: const TextStyle(
              color: Color(0xFF0D5C49),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(
            l10n.confirmDeleteAccount,
            style: const TextStyle(
              color: Color(0xFFD9480F),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Background music volume ────────────────────────────────────────────────

/// Volume control for the app-wide background music: a mute toggle plus a
/// slider. Writes through [MathBgMusic.setVolume], which applies the change
/// immediately and persists it across launches.
class _MusicVolumeRow extends StatefulWidget {
  const _MusicVolumeRow();

  @override
  State<_MusicVolumeRow> createState() => _MusicVolumeRowState();
}

class _MusicVolumeRowState extends State<_MusicVolumeRow> {
  /// Last non-zero volume, so unmuting restores where the slider was.
  double _lastAudible = 1.0;

  @override
  void initState() {
    super.initState();
    if (MathBgMusic.volume.value > 0) {
      _lastAudible = MathBgMusic.volume.value;
    }
  }

  void _toggleMute(double current) {
    if (current > 0) {
      _lastAudible = current;
      MathBgMusic.setVolume(0);
    } else {
      MathBgMusic.setVolume(_lastAudible);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<double>(
      valueListenable: MathBgMusic.volume,
      builder: (context, volume, _) {
        final muted = volume == 0;
        return Row(
          children: [
            const Text('🎵', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Text(
              l10n.musicVolumeLabel,
              style: const TextStyle(
                color: Color(0xFF1A6B57),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFF12B886),
                  inactiveTrackColor:
                      const Color(0xFF12B886).withValues(alpha: 0.22),
                  thumbColor: const Color(0xFF0D5C49),
                  overlayColor:
                      const Color(0xFF12B886).withValues(alpha: 0.15),
                ),
                child: Slider(
                  value: volume,
                  onChanged: (value) {
                    if (value > 0) _lastAudible = value;
                    MathBgMusic.setVolume(value);
                  },
                ),
              ),
            ),
            IconButton(
              onPressed: () => _toggleMute(volume),
              icon: Icon(
                muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                color: muted ? const Color(0xFFD9480F) : const Color(0xFF0D5C49),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Language picker tile ───────────────────────────────────────────────────

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        language.nativeName,
        style: const TextStyle(
          color: Color(0xFF0D5C49),
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: language.nativeName == language.englishName
          ? null
          : Text(
              language.englishName,
              style: const TextStyle(
                color: Color(0xFF1A6B57),
                fontWeight: FontWeight.w600,
              ),
            ),
      trailing: selected
          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF12B886))
          : const Icon(Icons.circle_outlined, color: Color(0x331A6B57)),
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
    this.onTap,
  });

  final String emoji;
  final String label;
  final String value;

  /// When set, the row becomes tappable (used by the language switcher).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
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
        if (onTap != null) ...[
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF1A6B57)),
        ],
      ],
    );

    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: row,
      ),
    );
  }
}
