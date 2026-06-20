import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/asset_gallery_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/age_level_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/module_menu_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.level});
  final AgeLevel level;

  @override
  Widget build(BuildContext context) {
    final name = EvidenceService.instance.childName;
    final modules = AppContent.modules.where((m) => m.activities.any((a) => a.supports(level))).toList();
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .10,
      child: Column(
        children: [
          _TopBar(level: level, name: name),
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
              itemBuilder: (context, index) => _ModuleCard(module: modules[index], level: level, index: index),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.level, required this.name});
  final AgeLevel level;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Row(
        children: [
          Hero(tag: 'mascot', child: Image.asset(ImgAssets.uiPandaWave, height: 58, fit: BoxFit.contain)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              L.v('සිංහල පෙර කියවීම'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
              ),
            ),
          ),
          _StarPill(count: EvidenceService.instance.events.where((e) => e.correct).length),
          const SizedBox(width: 6),
          CircleIconButton(
            icon: Icons.child_care_rounded,
            color: AppColors.tangerine,
            tooltip: L.v('මට්ටම'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AgeLevelScreen())),
          ),
          const SizedBox(width: 6),
          CircleIconButton(
            icon: Icons.image_rounded,
            color: AppColors.skyDeep,
            tooltip: L.v('Assets'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AssetGalleryScreen())),
          ),
        ],
      ),
    );
  }
}

class _StarPill extends StatelessWidget {
  const _StarPill({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(22)),
      child: Row(children: [Image.asset(ImgAssets.uiStar, height: 26), const SizedBox(width: 4), Text('$count', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink))]),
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
          const Icon(Icons.child_friendly_rounded, color: AppColors.sunDeep, size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              level.title(L.language),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module, required this.level, required this.index});
  final LearningModule module;
  final AgeLevel level;
  final int index;

  @override
  Widget build(BuildContext context) {
    final available = module.activities.where((a) => a.supports(level)).length;
    final color = AppColors.playful[index % AppColors.playful.length];
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ModuleMenuScreen(module: module, level: level))),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: color, width: 4),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 5))],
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
                    Padding(padding: const EdgeInsets.all(8), child: Hero(tag: module.id, child: Image.asset(module.heroAsset, fit: BoxFit.contain))),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(.95), borderRadius: BorderRadius.circular(16)),
                        child: Text(L.pick('$available ක්‍රීඩා', '$available விளையாட்டுகள்'), style: const TextStyle(color: AppColors.ink, fontSize: 11, fontWeight: FontWeight.w900)),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: CircleAvatar(radius: 19, backgroundColor: Colors.white, child: Text('${module.number}', style: TextStyle(color: color, fontWeight: FontWeight.w900))),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: color,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Column(
                children: [
                  Text(L.v(module.titleSi), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                  Dots(count: 5, active: (available / 2).clamp(1, 5).round()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
