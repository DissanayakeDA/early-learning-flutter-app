import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/module_menu_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/level_select_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.level});

  final AgeLevel level;

  @override
  Widget build(BuildContext context) {
    final modules = AppContent.modules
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
            child: Image.asset(
              ImgAssets.uiPandaWave,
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
      child: Image.asset(
        ImgAssets.uiStar,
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
    final available = module.activities.where((a) => a.supports(level)).length;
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
                        child: Image.asset(
                          module.heroAsset,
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

                  const SizedBox(height: 3),

                  Text(
                    L.pick(
                      '$available ක්‍රීඩා',
                      '$available விளையாட்டு',
                      '$available activities',
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(.92),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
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

