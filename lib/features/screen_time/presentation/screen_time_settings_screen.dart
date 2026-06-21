import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/models/auth_models.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/screen_time_controller.dart';
import 'widgets/pin_pad.dart';

const _bg = Color(0xFFFFF3D6);
const _ink = Color(0xFF0D5C49);
const _inkSoft = Color(0xFF1A6B57);
const _primary = Color(0xFF12B886);

/// Parent-facing screen-time controls, opened from the parent dashboard.
///
/// A PIN must exist before any child limit can be switched on — otherwise the
/// lock could be reached with no way to unlock it. Once set, each child gets an
/// on/off switch and a 15/30/45/60-minute daily allowance.
class ScreenTimeSettingsScreen extends ConsumerStatefulWidget {
  const ScreenTimeSettingsScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  ConsumerState<ScreenTimeSettingsScreen> createState() =>
      _ScreenTimeSettingsScreenState();
}

class _ScreenTimeSettingsScreenState
    extends ConsumerState<ScreenTimeSettingsScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();

  List<ChildProfile> _children = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await _authService.me();
    if (!mounted) return;
    setState(() {
      _children = user?.children ?? const [];
      _loading = false;
    });
  }

  ScreenTimeController get _controller =>
      ref.read(screenTimeControllerProvider.notifier);

  Future<void> _createPin() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const _PinCaptureScreen(requireCurrent: false),
      ),
    );
    if (ok == true && mounted) {
      setState(() {});
      _snack('PIN එක සාදන ලදී. (PIN created.)');
    }
  }

  Future<void> _changePin() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const _PinCaptureScreen(requireCurrent: true),
      ),
    );
    if (ok == true && mounted) {
      setState(() {});
      _snack('PIN එක වෙනස් කරන ලදී. (PIN changed.)');
    }
  }

  Future<void> _setEnabled(ChildProfile child, bool value) async {
    await _controller.setEnabled(child.id, value);
    if (mounted) setState(() {});
  }

  Future<void> _setLimit(ChildProfile child, int minutes) async {
    await _controller.setLimit(child.id, minutes);
    if (mounted) setState(() {});
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: _ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final hasPin =
        ref.watch(screenTimeControllerProvider.select((s) => s.hasPin));

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _ink,
        title: const Text(
          'තිර කාලය (Screen time)',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(_primary),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  _PinCard(
                    hasPin: hasPin,
                    onCreate: _createPin,
                    onChange: _changePin,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'දරුවන් (Children)',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900, color: _ink),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasPin
                        ? 'එක් දරුවෙකුට දිනකට සෙල්ලම් කළ හැකි කාලය තෝරන්න.'
                        : 'සීමා සක්‍රීය කිරීමට මුලින්ම PIN එකක් සාදන්න.\n(Create a PIN first to switch limits on.)',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: _inkSoft.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_children.isEmpty)
                    const _EmptyCard()
                  else
                    for (final child in _children) ...[
                      _ChildLimitCard(
                        name: child.nickname?.isNotEmpty == true
                            ? child.nickname!
                            : child.name,
                        enabled: _controller.isEnabledFor(child.id),
                        limitMinutes: _controller.limitFor(child.id),
                        canToggle: hasPin,
                        onToggle: (v) => _setEnabled(child, v),
                        onLimit: (m) => _setLimit(child, m),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
      ),
    );
  }
}

// ── PIN card ──────────────────────────────────────────────────────────────────

class _PinCard extends StatelessWidget {
  const _PinCard({
    required this.hasPin,
    required this.onCreate,
    required this.onChange,
  });

  final bool hasPin;
  final VoidCallback onCreate;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _primary.withValues(alpha: 0.22), width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock_rounded, color: _primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasPin ? 'PIN එක සකසා ඇත' : 'PIN එකක් සාදන්න',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800, color: _ink),
                ),
                const SizedBox(height: 2),
                Text(
                  hasPin
                      ? 'අගුළු ඇරීමට මෙම PIN එක භාවිතා වේ.'
                      : 'සීමාව ඉවරවුණු විට අගුළු ඇරීමට.',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: hasPin ? onChange : onCreate,
            style: FilledButton.styleFrom(
              backgroundColor: hasPin ? Colors.white : _primary,
              foregroundColor: hasPin ? _primary : Colors.white,
              side: hasPin ? const BorderSide(color: _primary, width: 1.5) : null,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              hasPin ? 'වෙනස් කරන්න' : 'සාදන්න',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Per-child limit card ───────────────────────────────────────────────────────

class _ChildLimitCard extends StatelessWidget {
  const _ChildLimitCard({
    required this.name,
    required this.enabled,
    required this.limitMinutes,
    required this.canToggle,
    required this.onToggle,
    required this.onLimit,
  });

  final String name;
  final bool enabled;
  final int limitMinutes;
  final bool canToggle;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onLimit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primary.withValues(alpha: 0.18), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🧒', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800, color: _ink),
                ),
              ),
              Switch(
                value: enabled,
                activeThumbColor: _primary,
                onChanged: canToggle ? onToggle : null,
              ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            crossFadeState: enabled
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'දිනකට කාලය (Daily limit)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkSoft.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in kScreenTimeLimitOptions)
                        ChoiceChip(
                          label: Text('මිනිත්තු $m'),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: limitMinutes == m ? Colors.white : _ink,
                          ),
                          selected: limitMinutes == m,
                          selectedColor: _primary,
                          backgroundColor: _bg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                                color: _primary.withValues(alpha: 0.3)),
                          ),
                          onSelected: (_) => onLimit(m),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primary.withValues(alpha: 0.18), width: 1.5),
      ),
      child: const Text(
        'දරුවන් නොමැත. (No children yet.)',
        textAlign: TextAlign.center,
        style: TextStyle(color: _inkSoft, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── PIN create / change flow ────────────────────────────────────────────────

/// Captures a new PIN. When [requireCurrent] is true it first verifies the
/// existing PIN (used by "Change PIN"); then it asks for a new PIN twice and
/// stores it. Pops `true` on success.
class _PinCaptureScreen extends ConsumerStatefulWidget {
  const _PinCaptureScreen({required this.requireCurrent});

  final bool requireCurrent;

  @override
  ConsumerState<_PinCaptureScreen> createState() => _PinCaptureScreenState();
}

enum _Step { verifyCurrent, enterNew, confirmNew }

class _PinCaptureScreenState extends ConsumerState<_PinCaptureScreen> {
  late _Step _step =
      widget.requireCurrent ? _Step.verifyCurrent : _Step.enterNew;
  String _entered = '';
  String _firstNew = '';
  bool _error = false;

  ScreenTimeController get _controller =>
      ref.read(screenTimeControllerProvider.notifier);

  void _onDigit(String d) {
    if (_entered.length >= kPinLength) return;
    setState(() {
      _error = false;
      _entered += d;
    });
    if (_entered.length == kPinLength) _advance();
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _error = false;
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  Future<void> _advance() async {
    switch (_step) {
      case _Step.verifyCurrent:
        if (_controller.verifyPin(_entered)) {
          setState(() {
            _step = _Step.enterNew;
            _entered = '';
          });
        } else {
          setState(() {
            _error = true;
            _entered = '';
          });
        }
      case _Step.enterNew:
        setState(() {
          _firstNew = _entered;
          _step = _Step.confirmNew;
          _entered = '';
        });
      case _Step.confirmNew:
        if (_entered == _firstNew) {
          await _controller.setPin(_firstNew);
          if (mounted) Navigator.of(context).pop(true);
        } else {
          setState(() {
            _error = true;
            _entered = '';
            _firstNew = '';
            _step = _Step.enterNew;
          });
        }
    }
  }

  ({String title, String hint, String? error}) get _copy {
    switch (_step) {
      case _Step.verifyCurrent:
        return (
          title: 'වර්තමාන PIN එක',
          hint: '(Enter your current PIN)',
          error: _error ? 'වැරදි PIN එකක්. (Wrong PIN.)' : null,
        );
      case _Step.enterNew:
        return (
          title: 'නව PIN එකක් සාදන්න',
          hint: '(Create a new 4-digit PIN)',
          error: _error ? 'PIN දෙක නොගැලපුණි. (PINs didn\'t match.)' : null,
        );
      case _Step.confirmNew:
        return (
          title: 'PIN එක නැවත ඇතුළු කරන්න',
          hint: '(Re-enter the new PIN)',
          error: null,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = _copy;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _ink,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  copy.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900, color: _ink),
                ),
                const SizedBox(height: 8),
                Text(
                  copy.hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: _inkSoft),
                ),
                const SizedBox(height: 28),
                PinDots(filled: _entered.length, error: _error),
                const SizedBox(height: 10),
                SizedBox(
                  height: 22,
                  child: copy.error != null
                      ? Text(
                          copy.error!,
                          style: const TextStyle(
                            color: Color(0xFFD9480F),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                PinKeypad(onDigit: _onDigit, onBackspace: _onBackspace),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
