import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Theme tuned for 3-5 year olds:
///  - very large touch targets (NECECF accessibility: large targets)
///  - rounded everything, no sharp corners
///  - big, friendly text (most UI is image/icon driven, text is minimal)
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.skyDeep,
        primary: AppColors.skyDeep,
        secondary: AppColors.sunDeep,
        surface: AppColors.cream,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
        fontFamily: 'NotoSansSinhala', // falls back gracefully if not bundled
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(120, 64), // large target
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
