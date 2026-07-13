import 'package:flutter/material.dart';

// class AppTheme {
//   static ThemeData get theme {
//     final base = ThemeData(
//       useMaterial3: true,
//       brightness: Brightness.light,
//       fontFamilyFallback: const ['Noto Sans Sinhala', 'Noto Sans'],
//       scaffoldBackgroundColor: const Color(0xFFFFF8E7),
//       colorScheme: ColorScheme.fromSeed(
//         seedColor: const Color(0xFF1E9BE3),
//         primary: const Color(0xFF1E9BE3),
//         secondary: const Color(0xFFFF9E1B),
//         surface: const Color(0xFFFFF8E7),
//       ),
//     );

//     return base.copyWith(
//       textTheme: base.textTheme.apply(
//         bodyColor: const Color(0xFF4A3B2A),
//         displayColor: const Color(0xFF4A3B2A),
//       ),
//       appBarTheme: const AppBarTheme(
//         centerTitle: true,
//         iconTheme: IconThemeData(color: Color(0xFF4A3B2A)),
//         titleTextStyle: TextStyle(color: Color(0xFF4A3B2A), fontSize: 21, fontWeight: FontWeight.w900),
//       ),
//       cardTheme: CardThemeData(
//         elevation: 8,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//         clipBehavior: Clip.antiAlias,
//       ),
//       filledButtonTheme: FilledButtonThemeData(
//         style: FilledButton.styleFrom(
//           minimumSize: const Size(112, 58),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
//           textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
//         ),
//       ),
//     );
//   }
// }

// class SoftGradients {
//   static const sunrise = [Color(0xFFFFF3B0), Color(0xFFFFCFDF), Color(0xFFCDE7FF)];
//   static const forest = [Color(0xFFE4F9D8), Color(0xFFB5F3FF), Color(0xFFFFF1B8)];
//   static const sky = [Color(0xFFDAF3FF), Color(0xFFFFE5F4), Color(0xFFFFF7C7)];
// }











class AppTheme {
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamilyFallback: const ['Noto Sans Sinhala', 'Noto Sans'],
      scaffoldBackgroundColor: const Color(0xFFFFF8E7),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1E9BE3),
        primary: const Color(0xFF1E9BE3),
        secondary: const Color(0xFFFF9E1B),
        surface: const Color(0xFFFFF8E7),
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: const Color(0xFF4A3B2A),
        displayColor: const Color(0xFF4A3B2A),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        iconTheme: IconThemeData(color: Color(0xFF4A3B2A)),
        titleTextStyle: TextStyle(color: Color(0xFF4A3B2A), fontSize: 21, fontWeight: FontWeight.w900),
      ),
      cardTheme: CardThemeData(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(112, 58),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
      ),
    );
  }
}

class SoftGradients {
  static const sunrise = [Color(0xFFFFF3B0), Color(0xFFFFCFDF), Color(0xFFCDE7FF)];
  static const forest = [Color(0xFFE4F9D8), Color(0xFFB5F3FF), Color(0xFFFFF1B8)];
  static const sky = [Color(0xFFDAF3FF), Color(0xFFFFE5F4), Color(0xFFFFF7C7)];
}
