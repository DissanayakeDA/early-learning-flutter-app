import 'package:flutter/material.dart';

/// Big rounded "listen" button with a speaker/pause icon — children tap
/// it to hear a word or sentence read aloud.
class AudioButton extends StatelessWidget {
  const AudioButton({
    required this.label,
    required this.onTap,
    this.isPlaying = false,
    this.color = const Color(0xFF0D8B6F),
    this.activeColor = const Color(0xFFFF8F00),
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool isPlaying;
  final Color color;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final background = isPlaying ? activeColor : color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: background.withValues(alpha: 0.40),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying
                  ? Icons.pause_circle_filled_rounded
                  : Icons.volume_up_rounded,
              color: Colors.white,
              size: 26,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
