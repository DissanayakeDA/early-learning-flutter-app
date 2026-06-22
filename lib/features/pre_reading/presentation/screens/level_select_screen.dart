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
//   AgeLevel _selected = AgeLevel.nursery;

//   Future<void> _start() async {
//     await EvidenceService.instance.setChild('', _selected);

//     if (!mounted) return;

//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(
//         builder: (_) => HomeMeadowScreen(level: _selected),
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
//                 selected: _selected == AgeLevel.nursery,
//                 onTap: () {
//                   setState(() {
//                     _selected = AgeLevel.nursery;
//                   });
//                 },
//               ),

//               const SizedBox(height: 14),

//               _LevelCard(
//                 level: AgeLevel.schoolReadiness,
//                 image: ImgAssets.uiElephant,
//                 selected: _selected == AgeLevel.schoolReadiness,
//                 onTap: () {
//                   setState(() {
//                     _selected = AgeLevel.schoolReadiness;
//                   });
//                 },
//               ),

//               const SizedBox(height: 22),

//               GestureDetector(
//                 onTap: _start,
//                 child: Container(
//                   height: 58,
//                   decoration: BoxDecoration(
//                     color: AppColors.berry,
//                     borderRadius: BorderRadius.circular(30),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.berry.withOpacity(.28),
//                         blurRadius: 14,
//                         offset: const Offset(0, 7),
//                       ),
//                     ],
//                   ),
//                   child: const Center(
//                     child: Icon(
//                       Icons.play_arrow_rounded,
//                       color: Colors.white,
//                       size: 36,
//                     ),
//                   ),
//                 ),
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
//     required this.selected,
//     required this.onTap,
//   });

//   final AgeLevel level;
//   final String image;
//   final bool selected;
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     final color = level == AgeLevel.nursery
//         ? AppColors.mint
//         : AppColors.grape;

//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 220),
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(.94),
//           borderRadius: BorderRadius.circular(30),
//           border: Border.all(
//             color: selected ? color : Colors.white,
//             width: selected ? 5 : 3,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(.25),
//               blurRadius: 15,
//               offset: const Offset(0, 7),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Image.asset(
//               image,
//               width: 92,
//               height: 92,
//               fit: BoxFit.contain,
//             ),

//             const SizedBox(width: 14),

//             Expanded(
//               child: Text(
//                 level.title(L.language),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontSize: 21,
//                   fontWeight: FontWeight.w900,
//                   color: color,
//                 ),
//               ),
//             ),

//             const SizedBox(width: 8),

//             if (selected)
//               Icon(
//                 Icons.check_circle_rounded,
//                 color: color,
//                 size: 36,
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/home_meadow_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/language_selection_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  AgeLevel _selected = AgeLevel.nursery;

  Future<void> _start() async {
    await EvidenceService.instance.setChild('', _selected);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeMeadowScreen(level: _selected),
      ),
    );
  }

  Future<void> _backToLanguage() async {
    await EvidenceService.instance.resetOnboarding();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const LanguageSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .10,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(18, 62, 18, 18),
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
                selected: _selected == AgeLevel.nursery,
                onTap: () {
                  setState(() {
                    _selected = AgeLevel.nursery;
                  });
                },
              ),

              const SizedBox(height: 14),

              _LevelCard(
                level: AgeLevel.schoolReadiness,
                image: ImgAssets.uiElephant,
                selected: _selected == AgeLevel.schoolReadiness,
                onTap: () {
                  setState(() {
                    _selected = AgeLevel.schoolReadiness;
                  });
                },
              ),

              const SizedBox(height: 22),

              GestureDetector(
                onTap: _start,
                child: Container(
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.berry,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.berry.withOpacity(.28),
                        blurRadius: 14,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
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
              onTap: _backToLanguage,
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
    required this.selected,
    required this.onTap,
  });

  final AgeLevel level;
  final String image;
  final bool selected;
  final VoidCallback onTap;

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
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.94),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? color : Colors.white,
            width: selected ? 5 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(.25),
              blurRadius: 15,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              image,
              width: 92,
              height: 92,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Text(
                _levelTitle(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),

            const SizedBox(width: 8),

            if (selected)
              Icon(
                Icons.check_circle_rounded,
                color: color,
                size: 36,
              ),
          ],
        ),
      ),
    );
  }
}
