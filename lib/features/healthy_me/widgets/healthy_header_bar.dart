import 'package:flutter/material.dart';

/// A custom, highly polished, cute header bar for the Healthy Habits (සුවෙන් සිටිමු)
/// section, styled to match the numeracy theme and screenshot guidelines.
class HealthyHeaderBar extends StatelessWidget {
  final String title;
  final Color themeColor;
  final VoidCallback? onBack;

  const HealthyHeaderBar({
    required this.title,
    required this.themeColor,
    this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cute Green Circle Back Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF689F38).withOpacity(0.45),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Title Banner
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _deepen(themeColor, 0.05),
                        _deepen(themeColor, 0.20),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withOpacity(0.55),
                        blurRadius: 0,
                        offset: const Offset(0, 4),
                      ),
                      const BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 10,
                        offset: Offset(0, 7),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🌼', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('🌼', style: TextStyle(fontSize: 18)),
                      ],
                    ),
                  ),
                ),
                // Decorative flower icons at the corners
                const Positioned(
                  left: -6,
                  top: -10,
                  child: Text('🌸', style: TextStyle(fontSize: 22)),
                ),
                const Positioned(
                  right: -6,
                  top: -10,
                  child: Text('🌸', style: TextStyle(fontSize: 22)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _deepen(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.25, 1.0))
        .withSaturation((hsl.saturation + 0.15).clamp(0.0, 1.0))
        .toColor();
  }
}
