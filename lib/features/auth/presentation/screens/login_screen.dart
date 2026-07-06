import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/config/dev_credentials.dart';

import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_card.dart';
import '../widgets/bouncing_mascot.dart';
import '../widgets/kid_button.dart';
import '../widgets/kid_text_field.dart';
import 'confirm_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Child-friendly login page. On success it returns the [AuthResult] to the
/// caller via [Navigator.pop] so the auth gate can route into the app.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final result = await widget.authService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } on EmailNotConfirmedException catch (e) {
      // Account exists but the email was never verified — route to the
      // confirm-code screen (which can resend the code), then continue.
      if (!mounted) return;
      final result = await Navigator.of(context).push<AuthResult>(
        MaterialPageRoute(
          builder: (_) => ConfirmScreen(
            authService: widget.authService,
            email: e.email,
          ),
        ),
      );
      if (result != null && mounted) {
        Navigator.of(context).pop(result);
      }
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Debug-only convenience: fills the real test account's credentials and
  /// submits through the normal backend login flow (not the demo bypass).
  void _quickFill() {
    _emailController.text = devEmail;
    _passwordController.text = devPassword;
    _submit();
  }

  Future<void> _goToForgotPassword() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordScreen(
          authService: widget.authService,
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
  }

  Future<void> _goToRegister() async {
    final result = await Navigator.of(context).push<AuthResult>(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(authService: widget.authService),
      ),
    );
    if (result != null && mounted) {
      Navigator.of(context).pop(result);
    }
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
                const BouncingMascot(emoji: '🐰'),
                const SizedBox(height: 16),
                Text(
                  tr(context, 'සාදරයෙන් පිළිගනිමු!', ta: 'வரவேற்கிறோம்!', en: 'Welcome!'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D8B6F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(context, 'නැවතත් සාදරයෙන් පිළිගනිමු!', ta: 'மீண்டும் வரவேற்கிறோம்!', en: 'Welcome back — let\'s keep learning!'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 26),
                KidTextField(
                  controller: _emailController,
                  label: tr(context, 'ඊමේල් ලිපිනය', ta: 'மின்னஞ்சல் முகவரி', en: 'Email'),
                  hint: 'amma@example.com',
                  icon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),
                KidTextField(
                  controller: _passwordController,
                  label: tr(context, 'මුරපදය', ta: 'கடவுச்சொல்', en: 'Password'),
                  icon: Icons.lock_rounded,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? tr(context, 'මුරපදය ඇතුළත් කරන්න', ta: 'கடவுச்சொல்லை உள்ளிடவும்', en: 'Please enter password') : null,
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
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : _goToForgotPassword,
                    child: Text(
                      tr(context, 'මුරපදය අමතකද?', ta: 'கடவுச்சொல் மறந்துவிட்டதா?', en: 'Forgot password?'),
                      style: const TextStyle(
                        color: Color(0xFF0D8B6F),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                KidButton(
                  label: tr(context, 'ඇතුල් වන්න', ta: 'உள்நுழைக', en: 'Log in'),
                  icon: Icons.login_rounded,
                  loading: _loading,
                  onPressed: _submit,
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: _loading ? null : _quickFill,
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: const Text('Quick Fill (Debug)'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black.withValues(alpha: 0.45),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tr(context, 'නව ගිණුමක්?', ta: 'புதிய கணக்கா?', en: 'New here?'),
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: _loading ? null : _goToRegister,
                      child: Text(
                        tr(context, 'ගිණුමක් සාදන්න', ta: 'கணக்கை உருவாக்கு', en: 'Create an account'),
                        style: const TextStyle(
                          color: Color(0xFFFF8F00),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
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
