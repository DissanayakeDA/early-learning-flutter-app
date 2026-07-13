// import 'package:flutter/material.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/home_meadow_screen.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/language_selection_screen.dart';

// class LevelSelectScreen extends StatefulWidget {
//   const LevelSelectScreen({super.key});

//   @override
//   State<LevelSelectScreen> createState() => _LevelSelectScreenState();
// }

// class _LevelSelectScreenState extends State<LevelSelectScreen> {
//   Future<void> _openLevel(AgeLevel level) async {
//     await EvidenceService.instance.setChild('', level);

//     if (!mounted) return;

//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(
//         builder: (_) => HomeMeadowScreen(level: level),
//       ),
//     );
//   }

//   Future<void> _backToLanguage() async {
//     await EvidenceService.instance.resetOnboarding();

//     if (!mounted) return;

//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(
//         builder: (_) => const LanguageSelectionScreen(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final lockedLevel = EvidenceService.instance.selectedLevel;

//     return GradientScaffold(
//       backgroundAsset: ImgAssets.uiMeadowOpen,
//       darkScrim: .10,
//       child: Stack(
//         children: [
//           ListView(
//             padding: const EdgeInsets.fromLTRB(18, 62, 18, 18),
//             children: [
//               MascotHeader(
//                 title: L.pick(
//                   'මට්ටම තෝරමු',
//                   'நிலையைத் தேர்ந்தெடுக்கவும்',
//                   'Choose a level',
//                 ),
//                 subtitle: '',
//                 asset: ImgAssets.uiPandaWave,
//               ),
//               const SizedBox(height: 18),
//               _LevelCard(
//                 level: AgeLevel.nursery,
//                 image: ImgAssets.uiRabbit,
//                 enabled: lockedLevel == null || lockedLevel == AgeLevel.nursery,
//                 onTap: () => _openLevel(AgeLevel.nursery),
//               ),
//               const SizedBox(height: 14),
//               _LevelCard(
//                 level: AgeLevel.schoolReadiness,
//                 image: ImgAssets.uiElephant,
//                 enabled: lockedLevel == null || lockedLevel == AgeLevel.schoolReadiness,
//                 onTap: () => _openLevel(AgeLevel.schoolReadiness),
//               ),
//             ],
//           ),
//           Positioned(
//             top: 6,
//             left: 10,
//             child: CircleIconButton(
//               icon: Icons.arrow_back_rounded,
//               color: AppColors.berry,
//               onTap: _backToLanguage,
//               size: 52,
//               tooltip: 'Back',
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _LevelCard extends StatelessWidget {
//   const _LevelCard({
//     required this.level,
//     required this.image,
//     required this.onTap,
//     this.enabled = true,
//   });

//   final AgeLevel level;
//   final String image;
//   final VoidCallback onTap;
//   final bool enabled;

//   String _levelTitle() {
//     if (level == AgeLevel.nursery) {
//       return L.pick('මට්ටම 01', 'நிலை 01', 'Level 01');
//     }
//     return L.pick('මට්ටම 02', 'நிலை 02', 'Level 02');
//   }

//   @override
//   Widget build(BuildContext context) {
//     final color = level == AgeLevel.nursery ? AppColors.mint : AppColors.grape;

//     return GestureDetector(
//       onTap: enabled ? onTap : null,
//       child: AnimatedOpacity(
//         opacity: enabled ? 1.0 : .42,
//         duration: const Duration(milliseconds: 200),
//         child: AnimatedContainer(
//         duration: const Duration(milliseconds: 220),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(.94),
//           borderRadius: BorderRadius.circular(34),
//           border: Border.all(color: color, width: 4),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(.28),
//               blurRadius: 18,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Image.asset(image, width: 104, height: 104, fit: BoxFit.contain),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Text(
//                 _levelTitle(),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: color),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Icon(enabled ? Icons.touch_app_rounded : Icons.lock_rounded, color: color, size: 40),
//           ],
//         ),
//       ),
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/home_meadow_screen.dart';

// class LevelSelectScreen extends StatefulWidget {
//   const LevelSelectScreen({super.key});

//   @override
//   State<LevelSelectScreen> createState() => _LevelSelectScreenState();
// }

// class _LevelSelectScreenState extends State<LevelSelectScreen> {
//   Future<void> _openLevel(AgeLevel level) async {
//     await EvidenceService.instance.setChild('', level);

//     if (!mounted) return;

//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => HomeMeadowScreen(level: level),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GradientScaffold(
//       backgroundAsset: ImgAssets.uiMeadowOpen,
//       darkScrim: .10,
//       child: Stack(
//         children: [
//           ListView(
//             padding: const EdgeInsets.fromLTRB(18, 62, 18, 18),
//             children: [
//               MascotHeader(
//                 title: L.pick(
//                   'මට්ටම තෝරමු',
//                   'நிலையைத் தேர்ந்தெடுக்கவும்',
//                   'Choose a level',
//                 ),
//                 subtitle: '',
//                 asset: ImgAssets.uiPandaWave,
//               ),
//               const SizedBox(height: 18),
//               _LevelCard(
//                 level: AgeLevel.nursery,
//                 image: ImgAssets.uiRabbit,
//                 enabled: true,
//                 onTap: () => _openLevel(AgeLevel.nursery),
//               ),
//               const SizedBox(height: 14),
//               _LevelCard(
//                 level: AgeLevel.schoolReadiness,
//                 image: ImgAssets.uiElephant,
//                 enabled: true,
//                 onTap: () => _openLevel(AgeLevel.schoolReadiness),
//               ),
//             ],
//           ),
//           Positioned(
//             top: 6,
//             left: 10,
//             child: CircleIconButton(
//               icon: Icons.arrow_back_rounded,
//               color: AppColors.berry,
//               onTap: () => Navigator.of(context).maybePop(),
//               size: 52,
//               tooltip: 'Back',
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _LevelCard extends StatelessWidget {
//   const _LevelCard({
//     required this.level,
//     required this.image,
//     required this.onTap,
//     this.enabled = true,
//   });

//   final AgeLevel level;
//   final String image;
//   final VoidCallback onTap;
//   final bool enabled;

//   String _levelTitle() {
//     if (level == AgeLevel.nursery) {
//       return L.pick('මට්ටම 01', 'நிலை 01', 'Level 01');
//     }
//     return L.pick('මට්ටම 02', 'நிலை 02', 'Level 02');
//   }

//   @override
//   Widget build(BuildContext context) {
//     final color = level == AgeLevel.nursery ? AppColors.mint : AppColors.grape;

//     return GestureDetector(
//       onTap: enabled ? onTap : null,
//       child: AnimatedOpacity(
//         opacity: enabled ? 1.0 : .42,
//         duration: const Duration(milliseconds: 200),
//         child: AnimatedContainer(
//         duration: const Duration(milliseconds: 220),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(.94),
//           borderRadius: BorderRadius.circular(34),
//           border: Border.all(color: color, width: 4),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(.28),
//               blurRadius: 18,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Image(image: AppAssets.image(image), width: 104, height: 104, fit: BoxFit.contain),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Text(
//                 _levelTitle(),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: color),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Icon(enabled ? Icons.touch_app_rounded : Icons.lock_rounded, color: color, size: 40),
//           ],
//         ),
//       ),
//       ),
//     );
//   }
// }










import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/home_meadow_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  Future<void> _openLevel(AgeLevel level) async {
    await EvidenceService.instance.setChild('', level);

    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HomeMeadowScreen(level: level),
      ),
    );
  }

  void _back() {
    // Return to the app's home page — the launch pad rendered by the root
    // AuthGate route. Language is chosen in Settings now, so there's no
    // in-module language picker to go back to.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .10,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(
              18,
              62,
              18,
              18,
            ),
            children: [
              MascotHeader(
                title: L.pick(
                  'මට්ටම තෝරමු',
                  'நிலையைத் தேர்ந்தெடுக்கவும்',
                  'Choose a level',
                ),
                subtitle: '',
                asset: ImgAssets.uiPandaWave,
              ),
              const SizedBox(height: 18),
              _LevelCard(
                level: AgeLevel.nursery,
                image: ImgAssets.uiRabbit,
                enabled: true,
                onTap: () => _openLevel(
                  AgeLevel.nursery,
                ),
              ),
              const SizedBox(height: 14),
              _LevelCard(
                level: AgeLevel.schoolReadiness,
                image: ImgAssets.uiElephant,
                enabled: true,
                onTap: () => _openLevel(
                  AgeLevel.schoolReadiness,
                ),
              ),
            ],
          ),
          Positioned(
            top: 6,
            left: 10,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              color: AppColors.berry,
              onTap: _back,
              size: 52,
              tooltip: 'Back',
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.image,
    required this.onTap,
    this.enabled = true,
  });

  final AgeLevel level;
  final String image;
  final VoidCallback onTap;
  final bool enabled;

  String _levelTitle() {
    if (level == AgeLevel.nursery) {
      return L.pick(
        'මට්ටම 01',
        'நிலை 01',
        'Level 01',
      );
    }

    return L.pick(
      'මට්ටම 02',
      'நிலை 02',
      'Level 02',
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = level == AgeLevel.nursery
        ? AppColors.mint
        : AppColors.grape;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : .42,
        duration: const Duration(
          milliseconds: 200,
        ),
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 220,
          ),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.94),
            borderRadius: BorderRadius.circular(34),
            border: Border.all(
              color: color,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(.28),
                blurRadius: 18,
                offset: const Offset(
                  0,
                  8,
                ),
              ),
            ],
          ),
          child: Row(
            children: [
              Image(
                image: AppAssets.image(image),
                width: 104,
                height: 104,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  _levelTitle(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                enabled
                    ? Icons.touch_app_rounded
                    : Icons.lock_rounded,
                color: color,
                size: 40,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

