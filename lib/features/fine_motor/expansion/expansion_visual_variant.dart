import 'package:flutter/material.dart';

class ExpansionVisualVariant {
  const ExpansionVisualVariant({
    required this.nameSi,
    required this.nameTa,
    required this.nameEn,
    required this.colors,
    required this.accent,
    required this.icon,
    required this.reverse,
    required this.layoutStyle,
  });

  final String nameSi;
  final String nameTa;
  final String nameEn;
  final List<Color> colors;
  final Color accent;
  final IconData icon;
  final bool reverse;
  final int layoutStyle;

  static ExpansionVisualVariant forCycle(int cycle) {
    final variants = <ExpansionVisualVariant>[
      const ExpansionVisualVariant(
        nameSi: 'මුහුදු ලෝකය',
        nameTa: 'கடல் உலகம்',
        nameEn: 'Ocean World',
        colors: [Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
        accent: Color(0xFF0288D1),
        icon: Icons.waves_rounded,
        reverse: false,
        layoutStyle: 0,
      ),
      const ExpansionVisualVariant(
        nameSi: 'මල් උයන',
        nameTa: 'மலர் தோட்டம்',
        nameEn: 'Flower Garden',
        colors: [Color(0xFFC8E6C9), Color(0xFFFFF9C4)],
        accent: Color(0xFF43A047),
        icon: Icons.local_florist_rounded,
        reverse: true,
        layoutStyle: 1,
      ),
      const ExpansionVisualVariant(
        nameSi: 'අහස් ගමන',
        nameTa: 'விண்வெளிப் பயணம்',
        nameEn: 'Space Journey',
        colors: [Color(0xFFD1C4E9), Color(0xFFB3E5FC)],
        accent: Color(0xFF7E57C2),
        icon: Icons.rocket_launch_rounded,
        reverse: false,
        layoutStyle: 2,
      ),
      const ExpansionVisualVariant(
        nameSi: 'උත්සව පාට',
        nameTa: 'விழா நிறங்கள்',
        nameEn: 'Festival Colours',
        colors: [Color(0xFFFFE0B2), Color(0xFFF8BBD0)],
        accent: Color(0xFFF57C00),
        icon: Icons.celebration_rounded,
        reverse: true,
        layoutStyle: 3,
      ),
      const ExpansionVisualVariant(
        nameSi: 'වනාන්තර මිතුරෝ',
        nameTa: 'காட்டு நண்பர்கள்',
        nameEn: 'Forest Friends',
        colors: [Color(0xFFDCEDC8), Color(0xFFD7CCC8)],
        accent: Color(0xFF689F38),
        icon: Icons.park_rounded,
        reverse: false,
        layoutStyle: 4,
      ),
      const ExpansionVisualVariant(
        nameSi: 'දේදුනු ලෝකය',
        nameTa: 'வானவில் உலகம்',
        nameEn: 'Rainbow World',
        colors: [Color(0xFFF8BBD0), Color(0xFFB2DFDB)],
        accent: Color(0xFFEC407A),
        icon: Icons.auto_awesome_rounded,
        reverse: true,
        layoutStyle: 5,
      ),
    ];

    final safeCycle = cycle <= 0 ? 1 : cycle;
    return variants[(safeCycle - 1) % variants.length];
  }
}
