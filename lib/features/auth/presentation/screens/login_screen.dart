import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/tr.dart';

import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_card.dart';
import '../widgets/bouncing_mascot.dart';
import '../widgets/kid_button.dart';
import '../widgets/kid_text_field.dart';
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
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                const SizedBox(height: 28),
                KidButton(
                  label: tr(context, 'ඇතුල් වන්න', ta: 'உள்நுழைக', en: 'Log in'),
                  icon: Icons.login_rounded,
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                if (kDebugMode) ...[
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            _emailController.text = 'parent@example.com';
                            _passwordController.text = 'Password123';
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D8B6F).withAlpha(20),
                            border: Border.all(
                              color: const Color(0xFF0D8B6F).withAlpha(50),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Fill Parent',
                            style: TextStyle(
                              color: Color(0xFF0D8B6F),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _emailController.text = 'superadmin@example.com';
                            _passwordController.text = 'Admin123!';
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D8B6F).withAlpha(20),
                            border: Border.all(
                              color: const Color(0xFF0D8B6F).withAlpha(50),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Fill Admin',
                            style: TextStyle(
                              color: Color(0xFF0D8B6F),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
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
