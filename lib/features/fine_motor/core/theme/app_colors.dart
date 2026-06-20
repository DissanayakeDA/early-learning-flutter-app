import 'package:flutter/material.dart';

/// Central, bright child-friendly palette.
/// Colours are picked to sit on top of the illustrated meadow / forest assets
/// with strong contrast and a soft, candy feel (NECECF: bright & engaging).
class AppColors {
  AppColors._();

  static const Color skyBlue = Color(0xFF87CEEB);

  // Brand / sky
  static const Color sky = Color(0xFF6EC6FF);
  static const Color skyDeep = Color(0xFF1E9BE3);
  static const Color meadow = Color(0xFF7CC243);
  static const Color meadowDeep = Color(0xFF4E9A2E);

  // Candy accents (used for module cards, buttons, stars)
  static const Color sun = Color(0xFFFFC83D);
  static const Color sunDeep = Color(0xFFFF9E1B);
  static const Color berry = Color(0xFFFF6B8B);
  static const Color berryDeep = Color(0xFFE84D6F);
  static const Color grape = Color(0xFF9B6DFF);
  static const Color grapeDeep = Color(0xFF7C4DE0);
  static const Color mint = Color(0xFF35D0BA);
  static const Color mintDeep = Color(0xFF18AE99);
  static const Color tangerine = Color(0xFFFF8A3D);

  // Surfaces
  static const Color cream = Color(0xFFFFF8E7);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF4A3B2A); // warm brown for text on cream
  static const Color inkSoft = Color(0xFF8A7A66);

  // Progress level colours (Emerging / Developing / Achieved / Extending)
  static const Color emerging = Color(0xFFFFB24D);
  static const Color developing = Color(0xFF5AB1FF);
  static const Color achieved = Color(0xFF54C36B);
  static const Color extending = Color(0xFF9B6DFF);

  // Sand tray
  static const Color sand = Color(0xFFE7C98B);
  static const Color sandDark = Color(0xFFC9A567);

  /// A pleasant rotating set used for pegs, beads, palette dots, etc.
  static const List<Color> playful = [
    berry,
    sun,
    sky,
    mint,
    grape,
    tangerine,
    meadow,
  ];
}
