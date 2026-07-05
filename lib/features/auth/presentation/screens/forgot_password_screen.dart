import 'package:flutter/material.dart';
import '../../../../core/localization/tr.dart';

import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_card.dart';
import '../widgets/bouncing_mascot.dart';
import '../widgets/kid_button.dart';
import '../widgets/kid_text_field.dart';

/// Self-service password reset. Phase 1 collects the email and asks Cognito to
/// email a reset code; phase 2 collects that code and the new password. On
/// success it pops back to the login screen.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.authService,
    this.initialEmail = '',
  });

  final AuthService authService;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _email.text = widget.initialEmail;
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await widget.authService.forgotPassword(_email.text);
      if (!mounted) return;
      setState(() => _codeSent = true);
      _showInfo(tr(context, 'ඔබගේ ඊමේල් එකට කේතයක් යවන ලදී', ta: 'உங்கள் மின்னஞ்சலுக்கு குறியீடு அனுப்பப்பட்டது', en: 'A reset code was sent to your email'));
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await widget.authService.resetPassword(
        email: _email.text,
        code: _code.text,
        newPassword: _newPassword.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      _showInfo(tr(context, 'මුරපදය යාවත්කාලීන විය — දැන් ඇතුළු වන්න', ta: 'கடவுச்சொல் மாற்றப்பட்டது — இப்போது உள்நுழையவும்', en: 'Password updated — you can log in now'));
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) => _snack(message, const Color(0xFFE57373));
  void _showInfo(String message) => _snack(message, const Color(0xFF0D8B6F));

  void _snack(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AuthBackground(
        child: AuthCard(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BouncingMascot(emoji: '🔑'),
                const SizedBox(height: 16),
                Text(
                  tr(context, 'මුරපදය යළි සකසන්න', ta: 'கடவுச்சொல்லை மீட்டமைக்கவும்', en: 'Reset password'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D8B6F),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _codeSent
                      ? tr(context, 'ඊමේල් එකේ ඇති කේතය සහ නව මුරපදය ඇතුළත් කරන්න', ta: 'மின்னஞ்சலில் உள்ள குறியீட்டையும் புதிய கடவுச்சொல்லையும் உள்ளிடவும்', en: 'Enter the code from your email and a new password')
                      : tr(context, 'ඔබගේ ඊමේල් ලිපිනය ඇතුළත් කරන්න', ta: 'உங்கள் மின்னஞ்சல் முகவரியை உள்ளிடவும்', en: 'Enter your email address'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 26),
                KidTextField(
                  controller: _email,
                  label: tr(context, 'ඊමේල් ලිපිනය', ta: 'மின்னஞ்சல் முகவரி', en: 'Email'),
                  hint: 'amma@example.com',
                  icon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 16),
                  KidTextField(
                    controller: _code,
                    label: tr(context, 'යළි සැකසීමේ කේතය', ta: 'மீட்டமைப்பு குறியீடு', en: 'Reset code'),
                    hint: '123456',
                    icon: Icons.pin_rounded,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? tr(context, 'කේතය ඇතුළත් කරන්න', ta: 'குறியீட்டை உள்ளிடவும்', en: 'Please enter the code')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  KidTextField(
                    controller: _newPassword,
                    label: tr(context, 'නව මුරපදය', ta: 'புதிய கடவுச்சொல்', en: 'New password'),
                    hint: tr(context, 'අවම වශයෙන් අකුරු 6ක්', ta: 'குறைந்தது 6 எழுத்துக்கள்', en: 'at least 6 characters'),
                    icon: Icons.lock_rounded,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _reset(),
                    validator: (v) => (v == null || v.length < 6)
                        ? tr(context, 'මුරපදය අවම අකුරු 6ක් විය යුතුය', ta: 'கடவுச்சொல் குறைந்தது 6 எழுத்துக்கள் இருக்க வேண்டும்', en: 'Password must be at least 6 characters')
                        : null,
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
                ],
                const SizedBox(height: 28),
                KidButton(
                  label: _codeSent
                      ? tr(context, 'මුරපදය යාවත්කාලීන කරන්න', ta: 'கடவுச்சொல்லை மாற்று', en: 'Update password')
                      : tr(context, 'කේතය එවන්න', ta: 'குறியீட்டை அனுப்பு', en: 'Send code'),
                  icon: _codeSent ? Icons.check_rounded : Icons.send_rounded,
                  loading: _loading,
                  onPressed: _codeSent ? _reset : _sendCode,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed:
                      _loading ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Color(0xFF0D8B6F)),
                  label: Text(
                    tr(context, 'නැවත ඇතුල් වීමට යන්න', ta: 'உள்நுழைவுக்குத் திரும்பு', en: 'Back to log in'),
                    style: const TextStyle(
                      color: Color(0xFF0D8B6F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return tr(context, 'ඊමේල් ලිපිනය ඇතුළත් කරන්න', ta: 'மின்னஞ்சல் முகவரியை உள்ளிடவும்', en: 'Please enter email address');
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(v)) return tr(context, 'වලංගු ඊමේල් ලිපිනයක් ඇතුළත් කරන්න', ta: 'செல்லுபடியாகும் மின்னஞ்சலை உள்ளிடவும்', en: 'Please enter a valid email address');
    return null;
  }
}
