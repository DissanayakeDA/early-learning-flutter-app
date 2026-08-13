import 'package:flutter/material.dart';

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
      _showError('දරුවාගේ ස්ත්‍රී/පුරුෂ භාවය තෝරන්න (Please select the child\'s gender)');
      return;
    }

    setState(() => _loading = true);
    try {
      // Age is required and already validated by the form above.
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
                    const Text(
                      'අලුත් ගිණුමක්',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D8B6F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Let\'s set up you and your little learner',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel(
                        emoji: '👩‍👧', text: 'Parent / දෙමාපිය'),
                    const SizedBox(height: 12),
                    KidTextField(
                      controller: _parentName,
                      label: 'Your name',
                      icon: Icons.person_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'ඔබගේ නම ඇතුළත් කරන්න'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _email,
                      label: 'Email',
                      hint: 'amma@example.com',
                      icon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _phone,
                      label: 'Phone (optional)',
                      icon: Icons.phone_rounded,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _password,
                      label: 'Password',
                      hint: 'at least 6 characters',
                      icon: Icons.lock_rounded,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.length < 6)
                          ? 'මුරපදය අවම අකුරු 6ක් විය යුතුය'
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
                    const _SectionLabel(emoji: '🧒', text: 'Child / දරුවා'),
                    const SizedBox(height: 12),
                    KidTextField(
                      controller: _childName,
                      label: "Child's name",
                      icon: Icons.child_care_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'දරුවාගේ නම ඇතුළත් කරන්න'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    KidTextField(
                      controller: _childNickname,
                      label: 'Nickname (optional)',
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
                      label: 'Age  •  වයස',
                      icon: Icons.cake_rounded,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'දරුවාගේ වයස ඇතුළත් කරන්න';
                        final age = int.tryParse(t);
                        if (age == null || age < 0 || age > 18) {
                          return 'වයස 0–18 අතර විය යුතුය';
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
                      label: 'Institute  •  ආයතනය',
                      onChanged: (id) => setState(() => _instituteId = id),
                    ),
                    // When an institute is chosen the parent must supply the
                    // student ID it issued; the backend checks it against the
                    // teacher's uploaded roster before creating the account.
                    if (_instituteId != null) ...[
                      const SizedBox(height: 14),
                      KidTextField(
                        controller: _childStudentId,
                        label: 'Student ID  •  සිසු අංකය',
                        icon: Icons.badge_rounded,
                        textInputAction: TextInputAction.done,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'ආයතනය ලබා දුන් සිසු අංකය ඇතුළත් කරන්න'
                            : null,
                      ),
                    ],

                    const SizedBox(height: 26),
                    KidButton(
                      label: 'ගිණුම සාදන්න  •  Create',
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
                      label: const Text(
                        'Back to log in',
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
    if (v.isEmpty) return 'ඊමේල් ලිපිනය ඇතුළත් කරන්න';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(v)) return 'වලංගු ඊමේල් ලිපිනයක් ඇතුළත් කරන්න';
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
            'Gender / ස්ත්‍රී–පුරුෂ භාවය',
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
                label: 'Boy  •  පිරිමි',
                selected: value == 'MALE',
                onTap: () => onChanged('MALE'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GenderOption(
                emoji: '👧',
                label: 'Girl  •  ගැහැණු',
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
                  'Grade level',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withValues(alpha: 0.5),
                  ),
                ),
                const Text(
                  'Nursery  •  පෙර පාසල',
                  style: TextStyle(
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
