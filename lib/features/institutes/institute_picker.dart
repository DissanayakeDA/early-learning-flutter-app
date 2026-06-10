import 'package:flutter/material.dart';

import '../auth/data/models/auth_models.dart';
import '../auth/data/services/auth_service.dart';

/// Self-loading dropdown for choosing an [Institute]. Used wherever a child or
/// teacher needs to be linked to one.
///
/// When [optional] is true a "No institute" entry is offered and a null value is
/// valid; otherwise a selection is required (a validation message is returned).
class InstitutePicker extends StatefulWidget {
  const InstitutePicker({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.authService,
    this.optional = true,
    this.label = 'Institute',
  });

  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final AuthService? authService;
  final bool optional;
  final String label;

  @override
  State<InstitutePicker> createState() => _InstitutePickerState();
}

class _InstitutePickerState extends State<InstitutePicker> {
  late final AuthService _authService = widget.authService ?? AuthService();

  List<Institute>? _institutes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final institutes = await _authService.listInstitutes();
      if (!mounted) return;
      setState(() => _institutes = institutes);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF0D8B6F);

    if (_error != null) {
      return _Frame(
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Color(0xFFE57373), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Couldn\'t load institutes',
                style: TextStyle(color: Colors.black.withValues(alpha: 0.6)),
              ),
            ),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_institutes == null) {
      return _Frame(
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(accent)),
            ),
            const SizedBox(width: 12),
            Text(
              'Loading institutes…',
              style: TextStyle(color: Colors.black.withValues(alpha: 0.6)),
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String?>(
      initialValue: widget.selectedId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: widget.optional ? '${widget.label} (optional)' : widget.label,
        filled: true,
        fillColor: const Color(0xFFF4FBF8),
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFD9F2EA),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.school_rounded, color: accent, size: 22),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFD9F2EA), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: accent, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE57373), width: 2),
        ),
      ),
      items: [
        if (widget.optional)
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('No institute'),
          ),
        for (final institute in _institutes!)
          DropdownMenuItem<String?>(
            value: institute.id,
            child: Text(institute.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      validator: widget.optional
          ? null
          : (v) => v == null ? 'Please select an institute' : null,
      onChanged: widget.onChanged,
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBF8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD9F2EA), width: 2),
      ),
      child: child,
    );
  }
}
