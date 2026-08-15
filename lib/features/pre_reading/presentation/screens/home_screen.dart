import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/age_level_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/level_select_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/module_menu_screen.dart';

// class LanguageSelectionScreen extends StatelessWidget {
//   const LanguageSelectionScreen({super.key});

//   Future<void> _select(BuildContext context, AppLanguage language) async {
//     await EvidenceService.instance.setLanguage(language);

//     if (!context.mounted) return;

//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(
//         builder: (_) => const AgeLevelScreen(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GradientScaffold(
//       backgroundAsset: ImgAssets.uiMeadowOpen,
//       darkScrim: .08,
//       child: Stack(
//         children: [
//           ListView(
//             padding: const EdgeInsets.fromLTRB(18, 105, 18, 18),
//             children: [
//               _LanguageCard(
//                 image: ImgAssets.uiRabbit,
//                 title: 'සිංහල',
//                 color: AppColors.berry,
//                 onTap: () => _select(context, AppLanguage.sinhala),
//               ),

//               const SizedBox(height: 16),

//               _LanguageCard(
//                 image: ImgAssets.uiPandaWave,
//                 title: 'English',
//                 color: AppColors.skyDeep,
//                 onTap: () => _select(context, AppLanguage.english),
//               ),

//               const SizedBox(height: 16),

//               _LanguageCard(
//                 image: ImgAssets.uiElephant,
//                 title: 'தமிழ்',
//                 color: AppColors.grape,
//                 onTap: () => _select(context, AppLanguage.tamil),
//               ),

//               const SizedBox(height: 22),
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

// class _LanguageCard extends StatelessWidget {
//   const _LanguageCard({
//     required this.image,
//     required this.title,
//     required this.color,
//     required this.onTap,
//   });

//   final String image;
//   final String title;
//   final Color color;
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(.94),
//           borderRadius: BorderRadius.circular(32),
//           border: Border.all(
//             color: color,
//             width: 4,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(.25),
//               blurRadius: 16,
//               offset: const Offset(0, 7),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Image(
//               image: AppAssets.image(image),
//               width: 96,
//               height: 96,
//               fit: BoxFit.contain,
//             ),

//             const SizedBox(width: 16),

//             Expanded(
//               child: Text(
//                 title,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.w900,
//                   color: color,
//                 ),
//               ),
//             ),

//             Icon(
//               Icons.play_circle_fill_rounded,
//               color: color,
//               size: 44,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }










class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.level});

  final AgeLevel level;

  @override
  Widget build(BuildContext context) {
    final modules = AppContent.modules
        .where((m) => m.id != 'book_explore') // "පොත බලමු" card hidden for both Level 1 and Level 2.
        .where((m) => m.activities.any((a) => a.supports(level)))
        .toList();

    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .10,
      child: Column(
        children: [
          _TopBar(level: level),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: _LevelPill(level: level),
          ),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                childAspectRatio: .82,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: modules.length,
              itemBuilder: (context, index) => _ModuleCard(
                module: modules[index],
                level: level,
                index: index,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.level});

  final AgeLevel level;

  void _backToLevelScreen(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const LevelSelectScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 4),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.arrow_back_rounded,
            color: AppColors.berry,
            onTap: () => _backToLevelScreen(context),
            size: 48,
            tooltip: 'Back',
          ),

          const SizedBox(width: 6),

          Hero(
            tag: 'mascot',
            child: Image(
              image: AppAssets.image(ImgAssets.uiPandaWave),
              height: 58,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(width: 8),

          const Spacer(),

          const _StarPill(),
        ],
      ),
    );
  }
}

class _StarPill extends StatelessWidget {
  const _StarPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.92),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Image(
        image: AppAssets.image(ImgAssets.uiStar),
        height: 26,
      ),
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.level});

  final AgeLevel level;

  @override
  Widget build(BuildContext context) {
    return FrostedCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.child_friendly_rounded,
            color: AppColors.sunDeep,
            size: 22,
          ),

          const SizedBox(width: 8),

          Flexible(
            child: Text(
              level.title(L.language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.level,
    required this.index,
  });

  final LearningModule module;
  final AgeLevel level;
  final int index;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.playful[index % AppColors.playful.length];

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ModuleMenuScreen(
            module: module,
            level: level,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: color,
            width: 4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: color.withOpacity(.16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Hero(
                        tag: module.id,
                        child: Image(
                          image: AppAssets.image(module.heroAsset),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              width: double.infinity,
              color: color,
              padding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    L.v(module.titleSi),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

