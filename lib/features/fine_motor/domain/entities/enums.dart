import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_strings_si.dart';


/// Child-facing app language.
enum AppLanguage { sinhala, tamil, english }

extension AppLanguageX on AppLanguage {
  String get code => switch (this) {
        AppLanguage.sinhala => 'si',
        AppLanguage.tamil => 'ta',
        AppLanguage.english => 'en',
      };

  String get localeCode => switch (this) {
        AppLanguage.sinhala => 'si_LK',
        AppLanguage.tamil => 'ta_IN',
        AppLanguage.english => 'en_US',
      };

  String get displayNameNative => switch (this) {
        AppLanguage.sinhala => 'සිංහල',
        AppLanguage.tamil => 'தமிழ்',
        AppLanguage.english => 'English',
      };
}

/// Formative progress scale from the spec (section 9).
enum ProgressLevel { emerging, developing, achieved, extending }

extension ProgressLevelX on ProgressLevel {
  String get labelSi => switch (this) {
        ProgressLevel.emerging => Str.emerging,
        ProgressLevel.developing => Str.developing,
        ProgressLevel.achieved => Str.achieved,
        ProgressLevel.extending => Str.extending,
      };

  Color get color => switch (this) {
        ProgressLevel.emerging => AppColors.emerging,
        ProgressLevel.developing => AppColors.developing,
        ProgressLevel.achieved => AppColors.achieved,
        ProgressLevel.extending => AppColors.extending,
      };

  /// Move one step up the scale after a successful attempt.
  ProgressLevel get next => switch (this) {
        ProgressLevel.emerging => ProgressLevel.developing,
        ProgressLevel.developing => ProgressLevel.achieved,
        ProgressLevel.achieved => ProgressLevel.extending,
        ProgressLevel.extending => ProgressLevel.extending,
      };
}

/// Age levels from the spec (section 5).
enum AgeBand { nursery, schoolReadiness } // 3-4, 4-5

extension AgeBandX on AgeBand {
  String get code => switch (this) {
        AgeBand.nursery => '3-4',
        AgeBand.schoolReadiness => '4-5',
      };
}

/// Fine-motor & pre-writing skills tracked on the teacher dashboard (sections 7 & 13).
enum FineMotorSkill {
  fingerControl,
  eyeHandCoordination,
  pencilCrayonControl,
  shapeCopying,
  colouringControl,
  patternReproduction,
  puzzleCompletion,
  cuttingReadiness,
  visualExpression,
}

extension FineMotorSkillX on FineMotorSkill {
  String get labelSi => switch (this) {
        FineMotorSkill.fingerControl => 'ඇඟිලි පාලනය',
        FineMotorSkill.eyeHandCoordination => 'ඇස්-අත් සම්බන්ධතාව',
        FineMotorSkill.pencilCrayonControl => 'පැන්සල්/ක්‍රෙයෝන් පාලනය',
        FineMotorSkill.shapeCopying => 'හැඩතල පිටපත් කිරීම',
        FineMotorSkill.colouringControl => 'පාට කිරීමේ පාලනය',
        FineMotorSkill.patternReproduction => 'රටා නැවත නිර්මාණය',
        FineMotorSkill.puzzleCompletion => 'ප්‍රහේලිකා සම්පූර්ණ කිරීම',
        FineMotorSkill.cuttingReadiness => 'කැපීමට සූදානම',
        FineMotorSkill.visualExpression => 'දෘශ්‍ය ප්‍රකාශනය',
      };
}

/// Pre-writing stroke vocabulary (spec section 4.3 & 6).
enum StrokeType { vertical, horizontal, slant, curve, circle, wave, zigzag, spiral, loop, cross }
