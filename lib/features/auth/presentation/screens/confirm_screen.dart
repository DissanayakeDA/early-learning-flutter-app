import 'package:flutter/material.dart';
import '../../../../core/localization/tr.dart';

import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_card.dart';
import '../widgets/bouncing_mascot.dart';
import '../widgets/kid_button.dart';
import '../widgets/kid_text_field.dart';

/// Collects the email-verification code Cognito sent at sign-up. On success it
/// signs the user in and returns the [AuthResult] to the caller via
/// [Navigator.pop], matching the login/register flow.
class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({
    super.key,
    required this.authService,
    required this.email,
  });

  final AuthService authService;
  final String email;

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  bool _loading = false;
  bool _resending = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final result = await widget.authService.confirmRegistration(
        email: widget.email,
        code: _code.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await widget.authService.resendCode(widget.email);
      if (!mounted) return;
      _showInfo(tr(context, 'නව කේතයක් යවන ලදී', ta: 'புதிய குறியீடு அனுப்பப்பட்டது', en: 'A new code has been sent'));
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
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
                const BouncingMascot(emoji: '📩'),
                const SizedBox(height: 16),
                Text(
                  tr(context, 'ඊමේල් එක තහවුරු කරන්න', ta: 'மின்னஞ்சலை உறுதிப்படுத்தவும்', en: 'Verify your email'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D8B6F),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    context,
                    'අපි ${widget.email} වෙත කේතයක් එව්වා. එය පහතින් ඇතුළත් කරන්න.',
                    ta: '${widget.email} க்கு ஒரு குறியீட்டை அனுப்பினோம். அதை கீழே உள்ளிடவும்.',
                    en: 'We sent a code to ${widget.email}. Enter it below.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 26),
                KidTextField(
                  controller: _code,
                  label: tr(context, 'තහවුරු කිරීමේ කේතය', ta: 'சரிபார்ப்பு குறியீடு', en: 'Verification code'),
                  hint: '123456',
                  icon: Icons.pin_rounded,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? tr(context, 'කේතය ඇතුළත් කරන්න', ta: 'குறியீட்டை உள்ளிடவும்', en: 'Please enter the code')
                      : null,
                ),
                const SizedBox(height: 28),
                KidButton(
                  label: tr(context, 'තහවුරු කර ඇතුළු වන්න', ta: 'உறுதிப்படுத்தி உள்நுழைக', en: 'Verify & continue'),
                  icon: Icons.verified_rounded,
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: (_loading || _resending) ? null : _resend,
                  icon: _resending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, color: Color(0xFF0D8B6F)),
                  label: Text(
                    tr(context, 'කේතය නැවත එවන්න', ta: 'குறியீட்டை மீண்டும் அனுப்பு', en: 'Resend code'),
                    style: const TextStyle(
                      color: Color(0xFF0D8B6F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed:
                      _loading ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Color(0xFF0D8B6F)),
                  label: Text(
                    tr(context, 'ආපසු', ta: 'பின்செல்', en: 'Back'),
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
}
