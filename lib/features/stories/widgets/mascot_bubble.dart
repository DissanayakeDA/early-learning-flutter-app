import 'package:flutter/material.dart';
import '../../../core/assets/app_assets.dart';

/// A cute panda mascot face paired with a speech-bubble message —
/// used to give children friendly hints and encouragement.
class MascotBubble extends StatelessWidget {
  const MascotBubble({
    required this.message,
    this.imagePath,
    this.size = 64,
    this.bubbleColor = const Color(0xFFFFFDE7),
    this.borderColor = const Color(0xFFFFD54F),
    super.key,
  });

  final String message;
  final String? imagePath;
  final double size;
  final Color bubbleColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _MascotFace(imagePath: imagePath, size: size),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4E342E),
                height: 1.45,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MascotFace extends StatelessWidget {
  const _MascotFace({required this.imagePath, required this.size});

  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFE8F5E9),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: imagePath != null
            ? Image(image: AppAssets.image(
                imagePath!),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _PandaFallback(size: size),
              )
            : _PandaFallback(size: size),
      ),
    );
  }
}

class _PandaFallback extends StatelessWidget {
  const _PandaFallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('🐼', style: TextStyle(fontSize: size * 0.55)),
    );
  }
}
