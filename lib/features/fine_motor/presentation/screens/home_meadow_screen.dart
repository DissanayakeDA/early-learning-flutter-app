import 'package:flutter/material.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/activity_catalog.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import 'activity_launcher.dart';
import 'age_level_screen.dart';
import 'module_menu_screen.dart';

/// Main dashboard after language + age level selection.
/// Only the activities that match the selected age level are shown.
class HomeMeadowScreen extends StatelessWidget {
  const HomeMeadowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProgressRepository.instance,
      builder: (context, _) {
        final repo = ProgressRepository.instance;
        final ageBand = repo.selectedAgeBand;
        final modules = ageBand == null
            ? ActivityCatalog.modules
            : ActivityCatalog.modulesForAge(ageBand);

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  Assets.meadowOpen,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.sky),
                ),
              ),
              Positioned.fill(child: Container(color: Colors.black.withOpacity(0.10))),
              SafeArea(
                child: Column(
                  children: [
                    _TopBar(ageBand: ageBand),
                    if (ageBand != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: _LevelPill(ageBand: ageBand),
                      ),
                    Expanded(
                      child: modules.isEmpty
                          ? Center(child: Text(AppLocalizer.noActivitiesForLevel))
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 230,
                                childAspectRatio: 0.82,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                              ),
                              itemCount: modules.length,
                              itemBuilder: (context, i) => _ModuleCard(module: modules[i], index: i),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.ageBand});
  final AgeBand? ageBand;

  @override
  Widget build(BuildContext context) {
    final repo = ProgressRepository.instance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Row(
        children: [
          Image.asset(Assets.pandaWave, height: 56),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'අත හුරු කරමු'.l10n,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: repo,
            builder: (_, __) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Image.asset(Assets.star, height: 26),
                  const SizedBox(width: 4),
                  Text(
                    '${repo.stars}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          _RoleButton(
            icon: Icons.translate_rounded,
            color: AppColors.berry,
            onTap: () => repo.clearLanguageAndAge(),
          ),
          const SizedBox(width: 6),
          _RoleButton(
            icon: Icons.child_care_rounded,
            color: AppColors.tangerine,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgeLevelScreen())),
          ),
        ],
      ),
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.ageBand});
  final AgeBand ageBand;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.sun, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.child_friendly_rounded, color: AppColors.sunDeep, size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              AppLocalizer.ageLevelTitle(ageBand),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _RoleButton({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white, size: 23)),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final StudioModule module;
  final int index;

  const _ModuleCard({required this.module, required this.index});

  Color get cardColor => AppColors.playful[index % AppColors.playful.length];

  @override
  Widget build(BuildContext context) {
    final color = cardColor;
    final completed = ProgressRepository.instance.portfolio
        .where((item) => module.activities.any((activity) => activity.id == item.activityId))
        .length;

    return GestureDetector(
      onTap: () {
        AudioService.instance.say(module.titleSi);
        if (module.id == 'letter_practice' && module.activities.isNotEmpty) {
          openActivity(context, module.activities.first);
          return;
        }
        Navigator.push(context, MaterialPageRoute(builder: (_) => ModuleMenuScreen(module: module)));
      },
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
                color: color.withOpacity(0.16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(module.heroAsset, fit: BoxFit.contain),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          AppLocalizer.completeCount(completed, module.activities.length),
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              color: color,
              child: Column(
                children: [
                  Text(
                    module.titleSi.l10n,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${module.activities.length} ${'සෙල්ලමක් තෝරන්න'.l10n}',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.92),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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
