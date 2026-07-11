import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/activity_visuals.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/audio/audio_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/activity_launcher.dart';

// class ModuleScreen extends StatelessWidget {
//   const ModuleScreen({super.key, required this.module, required this.level});
//   final LearningModule module;
//   final AgeLevel level;

//   @override
//   Widget build(BuildContext context) {
//     final activities = module.activities.where((a) => a.supports(level)).toList();
//     return GradientScaffold(
//       backgroundAsset: module.backgroundAsset,
//       darkScrim: .30,
//       child: Stack(
//         children: [
//           Column(
//             children: [
//               _Header(module: module),
//               Expanded(
//                 child: GridView.builder(
//                   padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
//                   gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
//                     maxCrossAxisExtent: 210,
//                     childAspectRatio: .86,
//                     crossAxisSpacing: 14,
//                     mainAxisSpacing: 14,
//                   ),
//                   itemCount: activities.length,
//                   itemBuilder: (context, i) => _ActivityCard(
//                     activity: activities[i],
//                     module: module,
//                     index: i,
//                     onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ActivityLauncher(module: module, activity: activities[i], level: level))),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           Positioned(
//             top: 6,
//             left: 10,
//             child: CircleIconButton(icon: Icons.arrow_back_rounded, color: AppColors.berry, onTap: () => Navigator.of(context).maybePop(), size: 52),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _Header extends StatelessWidget {
//   const _Header({required this.module});
//   final LearningModule module;

//   @override
//   Widget build(BuildContext context) {
//     final hideHeaderSoundIcons = module.id == 'listen_sounds';
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(70, 10, 16, 4),
//       child: Row(
//         children: [
//           Expanded(
//             child: Container(
//               height: 56,
//               alignment: Alignment.center,
//               padding: const EdgeInsets.symmetric(horizontal: 14),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(colors: [module.color, module.color.withOpacity(.70)]),
//                 borderRadius: BorderRadius.circular(30),
//                 border: Border.all(color: Colors.white, width: 3),
//                 boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (!hideHeaderSoundIcons) ...[
//                     Icon(module.icon, color: Colors.white, size: 26),
//                     const SizedBox(width: 8),
//                   ],
//                   Flexible(child: Text(L.v(module.titleSi), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900))),
//                 ],
//               ),
//             ),
//           ),
//           if (!hideHeaderSoundIcons) ...[
//             const SizedBox(width: 10),
//             BlinkingSpeakerButton(
//               color: AppColors.mint,
//               size: 52,
//               onTap: () => AudioService.instance.playAsset(AudioAssets.tap),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// class _ActivityCard extends StatelessWidget {
//   const _ActivityCard({required this.activity, required this.module, required this.index, required this.onTap});
//   final LearningActivity activity;
//   final LearningModule module;
//   final int index;
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     final accent = AppColors.playful[index % AppColors.playful.length];
//     final activityImage = ActivityVisuals.imageForActivity(activity.id, fallback: module.heroAsset);
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: accent, width: 4), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4))]),
//         clipBehavior: Clip.antiAlias,
//         child: Column(
//           children: [
//             Expanded(child: Container(width: double.infinity, color: accent.withOpacity(.16), child: Padding(padding: const EdgeInsets.all(10), child: Image(image: AppAssets.image(activityImage), fit: BoxFit.contain)))),
//             Container(
//               width: double.infinity,
//               color: accent,
//               padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
//               child: Column(
//                 children: [
//                   Text(L.v(activity.titleSi), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
//                   const SizedBox(height: 4),
//                   Dots(count: 5, active: (index % 5) + 1),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }







class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.module, required this.level});
  final LearningModule module;
  final AgeLevel level;

  @override
  Widget build(BuildContext context) {
    final activities = module.activities.where((a) => a.supports(level)).toList();
    return GradientScaffold(
      backgroundAsset: module.backgroundAsset,
      darkScrim: .30,
      child: Stack(
        children: [
          Column(
            children: [
              _Header(module: module),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    childAspectRatio: .86,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: activities.length,
                  itemBuilder: (context, i) => _ActivityCard(
                    activity: activities[i],
                    module: module,
                    index: i,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ActivityLauncher(module: module, activity: activities[i], level: level))),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 6,
            left: 10,
            child: CircleIconButton(icon: Icons.arrow_back_rounded, color: AppColors.berry, onTap: () => Navigator.of(context).maybePop(), size: 52),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.module});
  final LearningModule module;

  @override
  Widget build(BuildContext context) {
    final hideHeaderSoundIcons = module.id == 'listen_sounds';
    return Padding(
      padding: const EdgeInsets.fromLTRB(70, 10, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 56,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [module.color, module.color.withOpacity(.70)]),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hideHeaderSoundIcons) ...[
                    Icon(module.icon, color: Colors.white, size: 26),
                    const SizedBox(width: 8),
                  ],
                  Flexible(child: Text(L.v(module.titleSi), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900))),
                ],
              ),
            ),
          ),
          if (!hideHeaderSoundIcons) ...[
            const SizedBox(width: 10),
            BlinkingSpeakerButton(
              color: AppColors.mint,
              size: 52,
              onTap: () => AudioService.instance.playAsset(AudioAssets.tap),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity, required this.module, required this.index, required this.onTap});
  final LearningActivity activity;
  final LearningModule module;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.playful[index % AppColors.playful.length];
    final activityImage = ActivityVisuals.imageForActivity(activity.id, fallback: module.heroAsset);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: accent, width: 4), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4))]),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(child: Container(width: double.infinity, color: accent.withOpacity(.16), child: Padding(padding: const EdgeInsets.all(10), child: Image(image: AppAssets.image(activityImage), fit: BoxFit.contain)))),
            Container(
              width: double.infinity,
              color: accent,
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
              child: Column(
                children: [
                  Text(L.v(activity.titleSi), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Dots(count: 5, active: (index % 5) + 1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
