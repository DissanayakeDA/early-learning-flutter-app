import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Length of every PIN in the app.
const int kPinLength = 4;

/// A row of [kPinLength] dots showing how many digits have been entered.
/// Turns red when [error] is set so a wrong PIN reads clearly.
class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.filled,
    this.length = kPinLength,
    this.error = false,
    this.color = const Color(0xFF0D5C49),
  });

  final int filled;
  final int length;
  final bool error;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final active = error ? const Color(0xFFD9480F) : color;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            margin: const EdgeInsets.symmetric(horizontal: 9),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? active : Colors.transparent,
              border: Border.all(color: active, width: 2),
            ),
          ),
      ],
    );
  }
}

/// A chunky numeric keypad (1–9, 0 and backspace). Emits a single digit via
/// [onDigit] and deletions via [onBackspace]; the caller owns the entered value.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.color = const Color(0xFF0D5C49),
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['', '0', '⌫'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final key in row) _key(key),
              ],
            ),
        ],
      ),
    );
  }

  Widget _key(String key) {
    if (key.isEmpty) return const SizedBox(width: 84, height: 84);
    final isBackspace = key == '⌫';
    return Padding(
      padding: const EdgeInsets.all(7),
      child: Material(
        color: isBackspace ? Colors.transparent : Colors.white,
        shape: const CircleBorder(),
        elevation: isBackspace ? 0 : 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            HapticFeedback.selectionClick();
            if (isBackspace) {
              onBackspace();
            } else {
              onDigit(key);
            }
          },
          child: SizedBox(
            width: 70,
            height: 70,
            child: Center(
              child: isBackspace
                  ? Icon(Icons.backspace_rounded, color: color, size: 26)
                  : Text(
                      key,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
