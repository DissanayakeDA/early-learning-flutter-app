import 'package:flutter/material.dart';
import '../../core/localization/tr.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';
import '../auth/presentation/widgets/auth_background.dart';
import '../auth/presentation/widgets/auth_card.dart';
import '../auth/presentation/widgets/bouncing_mascot.dart';
import '../auth/presentation/widgets/kid_button.dart';
import '../auth/presentation/widgets/kid_text_field.dart';
import '../institutes/institute_picker.dart';

/// Adds another child profile to the signed-in parent. Mirrors the child half
/// of the registration form, but talks to `POST /children`. Pops with the newly
/// created [ChildProfile] on success so the caller can refresh its list.
class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key, this.authService});

  /// Injectable for tests; defaults to a fresh [AuthService] in app usage.
  final AuthService? authService;

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nickname = TextEditingController();
  final _age = TextEditingController();
  final _studentId = TextEditingController();

  // 'MALE' | 'FEMALE' — required, selected via the gender chips below.
  String? _gender;
  // Optional institute the child is linked to (null = none).
  String? _instituteId;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    _age.dispose();
    _studentId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_gender == null) {
      _showError(tr(context, 'දරුවාගේ ස්ත්‍රී/පුරුෂ භාවය තෝරන්න', ta: 'குழந்தையின் பாலினத்தைத் தேர்ந்தெடுக்கவும்', en: 'Please select the child\'s gender'));
      return;
    }

    setState(() => _loading = true);
    try {
      // Age is required and already validated by the form above.
      final child = await _authService.addChild(
        name: _name.text,
        nickname: _nickname.text,
        gender: _gender!,
        age: int.parse(_age.text.trim()),
        gradeLevel: 'NURSERY',
        instituteId: _instituteId,
        studentId: _instituteId == null ? null : _studentId.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(child);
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
        child: AuthCard(
          maxWidth: 520,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BouncingMascot(emoji: '🧒', size: 64),
                const SizedBox(height: 14),
                Text(
                  tr(context, 'තවත් දරුවෙක්', ta: 'மற்றொரு குழந்தை', en: 'Another Child'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D8B6F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(context, 'තවත් පුංචි දරුවෙක් එක් කරමු', ta: 'மற்றொரு சிறிய கற்பவரைச் சேர்க்கவும்', en: 'Add another little learner'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                KidTextField(
                  controller: _name,
                  label: tr(context, 'දරුවාගේ නම', ta: 'குழந்தையின் பெயர்', en: 'Child\'s name'),
                  icon: Icons.child_care_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? tr(context, 'දරුවාගේ නම ඇතුළත් කරන්න', ta: 'குழந்தையின் பெயரை உள்ளிடவும்', en: 'Please enter child\'s name')
                      : null,
                ),
                const SizedBox(height: 14),
                KidTextField(
                  controller: _nickname,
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
                  controller: _age,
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
                InstitutePicker(
                  authService: _authService,
                  selectedId: _instituteId,
                  label: tr(context, 'ආයතනය', ta: 'நிறுவனம்', en: 'Institute'),
                  onChanged: (id) => setState(() => _instituteId = id),
                ),
                // Shown only when an institute is chosen: the parent must enter
                // the student ID the institute issued so the backend can verify
                // the child against the teacher's uploaded roster.
                if (_instituteId != null) ...[
                  const SizedBox(height: 14),
                  KidTextField(
                    controller: _studentId,
                    label: tr(context, 'සිසු අංකය', ta: 'மாணவர் எண்', en: 'Student ID'),
                    icon: Icons.badge_rounded,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? tr(context, 'ආයතනය ලබා දුන් සිසු අංකය ඇතුළත් කරන්න', ta: 'நிறுவனம் வழங்கிய மாணவர் ஐடியை உள்ளிடவும்', en: 'Please enter student ID issued by institute')
                        : null,
                  ),
                ],
                const SizedBox(height: 26),
                KidButton(
                  label: tr(context, 'දරුවා එක් කරන්න', ta: 'குழந்தையைச் சேர்', en: 'Add child'),
                  icon: Icons.person_add_alt_1_rounded,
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
                    tr(context, 'අවලංගු කරන්න', ta: 'ரத்துசெய்', en: 'Cancel'),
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
