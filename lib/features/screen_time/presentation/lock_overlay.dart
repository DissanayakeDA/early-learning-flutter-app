import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/language_controller.dart'
    show sharedPreferencesProvider;
import '../../auth/data/services/auth_service.dart';
import '../data/screen_time_controller.dart';
import 'widgets/pin_pad.dart';

/// Full-screen, opaque lock shown over the whole app when a child's daily
/// screen-time runs out. It is self-contained: it never pushes a route (there
/// is no [Navigator] above [MaterialApp.builder]), so every flow — PIN entry,
/// PIN recovery and setting a fresh PIN — is handled inline with [setState].
class LockOverlay extends ConsumerStatefulWidget {
  const LockOverlay({super.key});

  @override
  ConsumerState<LockOverlay> createState() => _LockOverlayState();
}

/// Swallows the Android back button while the lock overlay is on screen.
///
/// [BackButtonListener] cannot be used for this: it requires a [Router]
/// ancestor, and this app is a plain [MaterialApp] with a [Navigator] only —
/// mounting one throws "Router operation requested with a context that does
/// not include a Router" and replaces the lock UI with an error screen.
///
/// Must be registered in main() BEFORE runApp so it sits ahead of the
/// [WidgetsApp] observer in the binding's observer list: back events reach it
/// first, so while locked they are consumed before the navigator beneath the
/// overlay can pop the child's current screen.
class ScreenTimeBackBlocker with WidgetsBindingObserver {
  ScreenTimeBackBlocker._();
  static final ScreenTimeBackBlocker instance = ScreenTimeBackBlocker._();

  bool _lockShown = false;

  @override
  Future<bool> didPopRoute() async => _lockShown;
}

enum _Mode { locked, forgot, newPin }

const _ink = Color(0xFF0D5C49);
const _inkSoft = Color(0xFF1A6B57);
const _danger = Color(0xFFD9480F);

class _LockOverlayState extends ConsumerState<LockOverlay> {
  final _auth = AuthService();

  _Mode _mode = _Mode.locked;

  // PIN entry / creation state.
  String _entered = '';
  bool _error = false;

  // "Create a new PIN" two-step state.
  String _firstNewPin = '';
  bool _confirming = false;

  // Recovery form state.
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _verifying = false;
  String? _recoveryError;

  @override
  void initState() {
    super.initState();
    ScreenTimeBackBlocker.instance._lockShown = true;
    final cached =
        ref.read(sharedPreferencesProvider).getString(AuthService.accountEmailPrefsKey);
    if (cached != null) _emailCtrl.text = cached;
  }

  @override
  void dispose() {
    ScreenTimeBackBlocker.instance._lockShown = false;
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  ScreenTimeController get _controller =>
      ref.read(screenTimeControllerProvider.notifier);

  // ── PIN entry (unlock) ─────────────────────────────────────────────────────

  void _onDigit(String d) {
    if (_entered.length >= kPinLength) return;
    setState(() {
      _error = false;
      _entered += d;
    });
    if (_entered.length == kPinLength) _submit();
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _error = false;
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  Future<void> _submit() async {
    if (_mode == _Mode.newPin) {
      _submitNewPin();
      return;
    }
    // Unlock attempt.
    if (_controller.verifyPin(_entered)) {
      HapticFeedback.mediumImpact();
      await _controller.unlock();
      // unlock() flips `locked` to false, so the gate removes this overlay.
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _error = true;
        _entered = '';
      });
    }
  }

  void _submitNewPin() {
    if (!_confirming) {
      setState(() {
        _firstNewPin = _entered;
        _entered = '';
        _confirming = true;
      });
      return;
    }
    if (_entered == _firstNewPin) {
      _controller.setPin(_firstNewPin).then((_) => _controller.unlock());
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _error = true;
        _entered = '';
        _firstNewPin = '';
        _confirming = false;
      });
    }
  }

  // ── PIN recovery (account password) ────────────────────────────────────────

  Future<void> _verifyPassword() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _recoveryError =
          'විද්‍යුත් තැපෑල සහ මුරපදය ඇතුළු කරන්න. (Enter email and password.)');
      return;
    }
    setState(() {
      _verifying = true;
      _recoveryError = null;
    });
    final ok = await _auth.verifyPassword(email: email, password: password);
    if (!mounted) return;
    if (ok) {
      // Identity confirmed — force a fresh PIN, then unlock.
      setState(() {
        _verifying = false;
        _mode = _Mode.newPin;
        _entered = '';
        _firstNewPin = '';
        _confirming = false;
        _error = false;
        _passwordCtrl.clear();
      });
    } else {
      setState(() {
        _verifying = false;
        _recoveryError =
            'විද්‍යුත් තැපෑල හෝ මුරපදය වැරදියි. (Wrong email/password, or no internet.)';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // The Android back button is consumed by [ScreenTimeBackBlocker] while
    // this overlay is mounted, so it can't pop the activity hidden beneath.
    return Material(
      color: const Color(0xFFFFF3D6),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: switch (_mode) {
              _Mode.forgot => _buildForgot(),
              _ => _buildPinView(),
            },
          ),
        ),
      ),
    );
  }

  // ── Views ──────────────────────────────────────────────────────────────────

  Widget _buildPinView() {
    final creating = _mode == _Mode.newPin;
    final String title;
    final String subtitle;
    if (creating) {
      title = _confirming
          ? 'PIN එක නැවත ඇතුළු කරන්න'
          : 'නව PIN එකක් සාදන්න';
      subtitle = _confirming
          ? '(Re-enter the new PIN)'
          : '(Create a new 4-digit PIN)';
    } else {
      title = 'වෙලාව ඉවරයි! 🌙';
      subtitle =
          'අද දවසට සෙල්ලම් කරපු වෙලාව ඉවරයි.\n(Today\'s playtime is over — ask a grown-up.)';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!creating)
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Center(
              child: Text('🔒', style: TextStyle(fontSize: 40)),
            ),
          ),
        if (!creating) const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: _ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: _inkSoft,
          ),
        ),
        const SizedBox(height: 24),
        if (!creating)
          const Text(
            'දෙමාපියන්ගේ PIN එක ඇතුළු කරන්න',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
        if (!creating) const SizedBox(height: 14),
        PinDots(filled: _entered.length, error: _error),
        const SizedBox(height: 10),
        SizedBox(
          height: 22,
          child: _error
              ? Text(
                  creating
                      ? 'PIN දෙක නොගැලපුණි. (PINs didn\'t match.)'
                      : 'වැරදි PIN එකක්. (Wrong PIN.)',
                  style: const TextStyle(
                    color: _danger,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 6),
        PinKeypad(onDigit: _onDigit, onBackspace: _onBackspace),
        const SizedBox(height: 10),
        if (!creating)
          TextButton(
            onPressed: () => setState(() {
              _mode = _Mode.forgot;
              _entered = '';
              _error = false;
              _recoveryError = null;
            }),
            child: const Text(
              'PIN එක අමතක ද? (Forgot PIN?)',
              style: TextStyle(
                color: _inkSoft,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildForgot() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'ගිණුමේ මුරපදය තහවුරු කරන්න',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _ink),
          ),
          const SizedBox(height: 8),
          const Text(
            'PIN එක නැවත සැකසීමට ඔබගේ ගිණුමේ මුරපදය ඇතුළු කරන්න.\n(Confirm your account password to reset the PIN. Needs internet.)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: _inkSoft,
            ),
          ),
          const SizedBox(height: 22),
          _field(
            controller: _emailCtrl,
            label: 'විද්‍යුත් තැපෑල (Email)',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _passwordCtrl,
            label: 'මුරපදය (Password)',
            obscure: true,
          ),
          if (_recoveryError != null) ...[
            const SizedBox(height: 12),
            Text(
              _recoveryError!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _danger,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _verifying ? null : _verifyPassword,
            style: FilledButton.styleFrom(
              backgroundColor: _ink,
              minimumSize: const Size.fromHeight(52),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _verifying
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Text(
                    'තහවුරු කරන්න (Verify)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _verifying
                ? null
                : () => setState(() {
                      _mode = _Mode.locked;
                      _entered = '';
                      _error = false;
                    }),
            child: const Text(
              'ආපසු (Back)',
              style: TextStyle(
                color: _inkSoft,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      autocorrect: false,
      enableSuggestions: false,
      style: const TextStyle(fontWeight: FontWeight.w700, color: _ink),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _inkSoft, fontWeight: FontWeight.w600),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _inkSoft.withValues(alpha: 0.25), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _ink, width: 2),
        ),
      ),
    );
  }
}
