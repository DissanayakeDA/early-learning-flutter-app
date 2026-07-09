import 'package:flutter/material.dart';
import '../../../../core/localization/tr.dart';

import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_card.dart';
import '../widgets/bouncing_mascot.dart';
import '../widgets/kid_button.dart';
import '../widgets/kid_text_field.dart';
import '../../../institutes/institute_picker.dart';

/// Registration page that creates the parent account plus their first child
/// profile in one go (matching the backend's `register-parent` endpoint).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _childName = TextEditingController();
  final _childNickname = TextEditingController();
  final _childAge = TextEditingController();
  final _childStudentId = TextEditingController();

  // 'MALE' | 'FEMALE' — required, selected via the gender chips below.
  String? _gender;
  // Optional institute the first child is linked to (null = none).
  String? _instituteId;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _parentName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _childName.dispose();
    _childNickname.dispose();
    _childAge.dispose();
    _childStudentId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    // Gender isn't a form field, so validate it separately.
    if (_gender == null) {
      _showError(tr(context, 'දරුවාගේ ස්ත්‍රී/පුරුෂ භාවය තෝරන්න', ta: 'குழந்தையின் பாலினத்தைத் தேர்ந்தெடுக்கவும்', en: 'Please select the child\'s gender'));
      return;
    }

    setState(() => _loading = true);
    try {
      // Age is required and already validated by the form above. Registration
      // signs the parent straight in — no email-verification step.
      final result = await widget.authService.registerParent(
        parentName: _parentName.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
        childName: _childName.text,
        childNickname: _childNickname.text,
        childGender: _gender!,
        childAge: int.parse(_childAge.text.trim()),
        gradeLevel: 'NURSERY',
        instituteId: _instituteId,
        studentId: _instituteId == null ? null : _childStudentId.text,
      );
      if (!mounted) return;
      // Forward the live session up to the auth gate.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AuthBackground(
        child: Stack(
          children: [
            AuthCard(
              maxWidth: 520,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BouncingMascot(emoji: '🐣', size: 64),
                    const SizedBox(height: 14),
                    Text(
                      tr(context, 'අලුත් ගිණුමක්', ta: 'புதிய கணக்கு', en: 'New account'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D8B6F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr(context, 'ඔබ සහ ඔබේ පුංචි දරුවා සකසමු', ta: 'உங்களையும் உங்கள் சிறிய கற்பவரையும் அமைப்போம்', en: 'Let\'s set up you and your little learner'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _SectionLabel(
                        emoji: '👩‍👧', text: tr(context, 'දෙමාපිය', ta: 'பெற்றோர்', en: 'Parent')),
                    const SizedBox(height: 12),
                    KidTextField(
                      controller: _parentName,
                      label: tr(context, 'ඔබේ නම', ta: 'உங்கள் பெயர்', en: 'Your name'),
                      icon: Icons.person_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? tr(context, 'ඔබගේ නම ඇතුළත් කරන්න', ta: 'உங்கள் பெயரை உள்ளிடவும்', en: 'Please enter your name')
                          : null,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _email,
                      label: tr(context, 'ඊමේල් ලිපිනය', ta: 'மின்னஞ்சல் முகவரி', en: 'Email'),
                      hint: 'amma@example.com',
                      icon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _phone,
                      label: tr(context, 'දුරකථන අංකය (අත්‍යවශ්‍ය නොවේ)', ta: 'தொலைபேசி (விருப்பத்திற்குரியது)', en: 'Phone (optional)'),
                      icon: Icons.phone_rounded,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _password,
                      label: tr(context, 'මුරපදය', ta: 'கடவுச்சொல்', en: 'Password'),
                      hint: tr(context, 'අවම වශයෙන් අකුරු 6ක්', ta: 'குறைந்தது 6 எழுத்துக்கள்', en: 'at least 6 characters'),
                      icon: Icons.lock_rounded,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.next,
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
                    const SizedBox(height: 22),
                    _SectionLabel(emoji: '🧒', text: tr(context, 'දරුවා', ta: 'குழந்தை', en: 'Child')),
                    const SizedBox(height: 12),
                    KidTextField(
                      controller: _childName,
                      label: tr(context, 'දරුවාගේ නම', ta: 'குழந்தையின் பெயர்', en: 'Child\'s name'),
                      icon: Icons.child_care_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? tr(context, 'දරුවාගේ නම ඇතුළත් කරන්න', ta: 'குழந்தையின் பெயரை உள்ளிடவும்', en: 'Please enter child\'s name')
                          : null,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _childNickname,
                      label: tr(context, 'පටබැඳි නම (අත්‍යවශ්‍ය නොවේ)', ta: 'செல்லப்பெயர் (விருப்பத்திற்குரியது)', en: 'Nickname (optional)'),
                      icon: Icons.emoji_emotions_rounded,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    _GenderSelector(
                      value: _gender,
                      onChanged: (g) => setState(() => _gender = g),
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _childAge,
                      label: tr(context, 'වයස', ta: 'வயது', en: 'Age'),
                      icon: Icons.cake_rounded,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return tr(context, 'දරුවාගේ වයස ඇතුළත් කරන්න', ta: 'குழந்தையின் வயதை உள்ளிடவும்', en: 'Please enter child\'s age');
                        final age = int.tryParse(t);
                        if (age == null || age < 0 || age > 18) {
                          return tr(context, 'වයස 0–18 අතර විය යුතුය', ta: 'வயது 0-18 க்குள் இருக்க வேண்டும்', en: 'Age must be between 0 and 18');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    const _GradeChip(),
                    const SizedBox(height: 14),
                    InstitutePicker(
                      authService: widget.authService,
                      selectedId: _instituteId,
                      label: tr(context, 'ආයතනය', ta: 'நிறுவனம்', en: 'Institute'),
                      onChanged: (id) => setState(() => _instituteId = id),
                    ),
                    // When an institute is chosen the parent must supply the
                    // student ID it issued; the backend checks it against the
                    // teacher's uploaded roster before creating the account.
                    if (_instituteId != null) ...[
                      const SizedBox(height: 14),
                      KidTextField(
                        controller: _childStudentId,
                        label: tr(context, 'සිසු අංකය', ta: 'மாணவர் எண்', en: 'Student ID'),
                        icon: Icons.badge_rounded,
                        textInputAction: TextInputAction.done,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? tr(context, 'ආයතනය ලබා දුන් සිසු අංකය ඇතුළත් කරන්න', ta: 'நிறுவனம் வழங்கிய மாணவர் ஐடியை உள்ளிடவும்', en: 'Please enter student ID issued by institute')
                            : null,
                      ),
                    ],

                    const SizedBox(height: 26),
                    KidButton(
                      label: tr(context, 'ගිණුම සාදන්න', ta: 'கணக்கை உருவாக்கு', en: 'Create account'),
                      icon: Icons.celebration_rounded,
                      loading: _loading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 14),
                    TextButton.icon(
                      onPressed:
                          _loading ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Color(0xFF0D8B6F)),
                      label: Text(
                        tr(context, 'නැවත ඇතුල් වීමට යන්න', ta: 'உள்நுழைவுக்குத் திரும்பு', en: 'Back to log in'),
                        style: TextStyle(
                          color: Color(0xFF0D8B6F),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two big, kid-friendly toggle cards for choosing the child's gender.
/// [value] is 'MALE' | 'FEMALE' | null (nothing selected yet).
class _GenderSelector extends StatelessWidget {
  const _GenderSelector({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            tr(context, 'ස්ත්‍රී-පුරුෂ භාවය', ta: 'பாலினம்', en: 'Gender'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _GenderOption(
                emoji: '👦',
                label: tr(context, 'පිරිමි ළමයා', ta: 'சிறுவன்', en: 'Boy'),
                selected: value == 'MALE',
                onTap: () => onChanged('MALE'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GenderOption(
                emoji: '👧',
                label: tr(context, 'ගැහැණු ළමයා', ta: 'சிறுமி', en: 'Girl'),
                selected: value == 'FEMALE',
                onTap: () => onChanged('FEMALE'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFD8F5EC) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? const Color(0xFF0D8B6F)
                : const Color(0xFF0D8B6F).withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected
                    ? const Color(0xFF0D5C49)
                    : Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The backend currently supports a single grade level (NURSERY), so we show it
/// as a friendly fixed chip rather than an empty dropdown.
class _GradeChip extends StatelessWidget {
  const _GradeChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFE0A3), width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFFFE0A3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.school_rounded,
                color: Color(0xFFFF8F00), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'ශ්‍රේණිය', ta: 'வகுப்பு நிலை', en: 'Grade level'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withValues(alpha: 0.5),
                  ),
                ),
                Text(
                  tr(context, 'පෙර පාසල', ta: 'பாலர் பள்ளி', en: 'Nursery'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB36A00),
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
