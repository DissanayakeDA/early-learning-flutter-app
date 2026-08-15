import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/activity_catalog.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import '../../expansion/expansion_activity.dart';
import '../../expansion/expansion_activity_screen.dart';
import '../../expansion/expansion_catalog.dart';
import '../../expansion/expansion_unlock_service.dart';
import 'activity_launcher.dart';
import 'age_level_screen.dart';
import 'module_menu_screen.dart';
import 'parent_home_screen.dart';
import 'portfolio_screen.dart';
import 'teacher_dashboard_screen.dart';
import '../widgets/app_background.dart';
import '../widgets/blinking_button.dart';

/// Main dashboard after language + age level selection.
/// Only the activities that match the selected age level are shown.
class HomeMeadowScreen extends StatefulWidget {
  const HomeMeadowScreen({super.key});

  @override
  State<HomeMeadowScreen> createState() => _HomeMeadowScreenState();
}

class _HomeMeadowScreenState extends State<HomeMeadowScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ExpansionUnlockService.instance.markFirstLoginIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        ProgressRepository.instance,
        ExpansionUnlockService.instance,
      ]),
      builder: (context, _) {
        final repo = ProgressRepository.instance;
        final ageBand = repo.selectedAgeBand;
        final modules = ageBand == null
            ? ActivityCatalog.modules
            : ActivityCatalog.modulesForAge(ageBand);
        final expansionUnlocked = ExpansionUnlockService.instance.isUnlocked;
        final expansionActivities = ageBand == null
            ? const <ExpansionActivity>[]
            : ExpansionCatalog.forAge(ageBand);

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: AppBackground(
            child: Stack(
              children: [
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
                        child: expansionUnlocked
                            ? (expansionActivities.isEmpty
                                ? Center(
                                    child: Text(AppLocalizer.noActivitiesForLevel),
                                  )
                                : GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 230,
                                      childAspectRatio: 0.82,
                                      crossAxisSpacing: 14,
                                      mainAxisSpacing: 14,
                                    ),
                                    itemCount: expansionActivities.length,
                                    itemBuilder: (context, i) {
                                      final activity = expansionActivities[i];
                                      final next = i + 1 < expansionActivities.length
                                          ? expansionActivities[i + 1]
                                          : null;
                                      return _ExpansionActivityHomeCard(
                                        activity: activity,
                                        next: next,
                                        index: i,
                                      );
                                    },
                                  ))
                            : (modules.isEmpty
                                ? Center(
                                    child: Text(AppLocalizer.noActivitiesForLevel),
                                  )
                                : GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 230,
                                      childAspectRatio: 0.82,
                                      crossAxisSpacing: 14,
                                      mainAxisSpacing: 14,
                                    ),
                                    itemCount: modules.length,
                                    itemBuilder: (context, i) {
                                      return _ModuleCard(
                                        module: modules[i],
                                        index: i,
                                      );
                                    },
                                  )),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
          Image.asset(
            Assets.pandaWave,
            height: 56,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              'අත හුරු කරමු'.l10n,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),

          AnimatedBuilder(
            animation: repo,
            builder: (_, __) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Image.asset(
                    Assets.star,
                    height: 26,
                  ),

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
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AgeLevelScreen(),
              ),
            ),
          ),

          const SizedBox(width: 6),

          _RoleButton(
            icon: Icons.insights_rounded,
            color: AppColors.grape,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TeacherDashboardScreen(),
              ),
            ),
          ),

          const SizedBox(width: 6),

          _RoleButton(
            icon: Icons.home_filled,
            color: AppColors.mintDeep,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ParentHomeScreen(),
              ),
            ),
          ),

          const SizedBox(width: 6),

          _RoleButton(
            icon: Icons.collections_bookmark_rounded,
            color: AppColors.skyDeep,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PortfolioScreen(),
              ),
            ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.sun,
          width: 2,
        ),
      ),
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
  const _RoleButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlinkingButton(
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              color: Colors.white,
              size: 23,
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.index,
  });

  final StudioModule module;
  final int index;

  Color get cardColor => AppColors.playful[index % AppColors.playful.length];

  @override
  Widget build(BuildContext context) {
    final color = cardColor;

    return BlinkingButton(
      child: GestureDetector(
        onTap: () {
          AudioService.instance.say(module.titleSi.l10n);

          if (module.id == 'letter_practice' && module.activities.isNotEmpty) {
            openActivity(context, module.activities.first);
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ModuleMenuScreen(module: module),
            ),
          );
        },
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
                  color: color.withOpacity(0.16),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      module.heroAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 8,
                ),
                color: color,
                child: Text(
                  module.titleSi.l10n,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// Individual new activity card shown after the original 14-day period expires.
class _ExpansionActivityHomeCard extends StatelessWidget {
  const _ExpansionActivityHomeCard({
    required this.activity,
    required this.next,
    required this.index,
  });

  final ExpansionActivity activity;
  final ExpansionActivity? next;
  final int index;

  String? get imageAsset => switch (activity.id) {
        'FM_EXP_FEED_FISH_001' => 'assets/images/FM_EXP_FEED_FISH_001.png',
        'FM_EXP_PICK_SEEDS_002' => 'assets/images/FM_EXP_PICK_SEEDS_002.png',
        'FM_EXP_PINCH_GROW_003' => 'assets/images/FM_EXP_PINCH_GROW_003.png',
        'FM_EXP_BEADS_006' => 'assets/images/FM_EXP_BEADS_006.png',
        'FM_EXP_POUR_007' => 'assets/images/FM_EXP_POUR_007.png',
        'FM_EXP_SPOON_008' => 'assets/images/FM_EXP_SPOON_008.png',
        'FM_EXP_MEMORY_011' => 'assets/images/FM_EXP_MEMORY_011.png',
        'FM_EXP_SHADOW_012' => 'assets/images/FM_EXP_SHADOW_012.png',
        'FM_EXP_CLEAN_013' => 'assets/images/FM_EXP_CLEAN_013.png',
        'FM_EXP_CONTAINER_014' => 'assets/images/FM_EXP_CONTAINER_014.png',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final repo = ProgressRepository.instance;
    final language = repo.selectedLanguage ?? AppLanguage.sinhala;
    final color = AppColors.playful[index % AppColors.playful.length];
    final title = activity.title(language);

    return BlinkingButton(
      child: GestureDetector(
        onTap: () {
          AudioService.instance.say(title);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ExpansionActivityScreen(
                activity: activity,
                next: next,
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: color, width: 4),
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
                  color: Colors.white,
                  child: imageAsset == null
                      ? Center(
                          child: Icon(
                            activity.icon,
                            color: color,
                            size: 96,
                          ),
                        )
                      : Image.asset(
                          imageAsset!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                activity.icon,
                                color: color,
                                size: 96,
                              ),
                            );
                          },
                        ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 8,
                ),
                color: color,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
