import 'package:flutter/material.dart';

import '../core/audio/audio_service.dart';
import '../core/constants/asset_paths.dart';
import '../core/theme/app_colors.dart';
import '../data/repositories/progress_repository.dart';
import '../domain/entities/enums.dart';
import '../presentation/widgets/app_background.dart';
import '../presentation/widgets/blinking_button.dart';
import 'expansion_activity.dart';
import 'expansion_activity_screen.dart';
import 'expansion_catalog.dart';
import 'expansion_unlock_service.dart';
import 'expansion_visual_variant.dart';

class ExpansionModuleScreen extends StatelessWidget {
  const ExpansionModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ProgressRepository.instance;
    final language = repo.selectedLanguage ?? AppLanguage.sinhala;
    final ageBand = repo.selectedAgeBand ?? AgeBand.nursery;
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final variant = ExpansionVisualVariant.forCycle(cycle);

    final baseActivities = ExpansionCatalog.forAge(ageBand);
    final activities = _orderedForCycle(baseActivities, cycle, variant.reverse);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              _ExpansionHeader(
                language: language,
                variant: variant,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    childAspectRatio: 0.82,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: activities.length,
                  itemBuilder: (context, index) {
                    final activity = activities[index];
                    final next = index + 1 < activities.length
                        ? activities[index + 1]
                        : null;
                    return _ExpansionActivityCard(
                      activity: activity,
                      language: language,
                      variant: variant,
                      index: index,
                      onTap: () {
                        AudioService.instance.say(activity.title(language));
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ExpansionActivityScreen(
                              activity: activity,
                              next: next,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<ExpansionActivity> _orderedForCycle(
    List<ExpansionActivity> source,
    int cycle,
    bool reverse,
  ) {
    if (source.isEmpty) return const [];
    final shift = cycle % source.length;
    final rotated = <ExpansionActivity>[
      ...source.skip(shift),
      ...source.take(shift),
    ];
    return reverse ? rotated.reversed.toList(growable: false) : rotated;
  }
}

class _ExpansionHeader extends StatelessWidget {
  const _ExpansionHeader({
    required this.language,
    required this.variant,
    required this.onBack,
  });

  final AppLanguage language;
  final ExpansionVisualVariant variant;
  final VoidCallback onBack;

  String get title => switch (language) {
        AppLanguage.sinhala => 'අලුත් අත්-හුරු ක්‍රීඩා',
        AppLanguage.tamil => 'புதிய கைத் திறன் விளையாட்டுகள்',
        AppLanguage.english => 'New Hand-Skill Games',
      };

  String get themeName => switch (language) {
        AppLanguage.sinhala => variant.nameSi,
        AppLanguage.tamil => variant.nameTa,
        AppLanguage.english => variant.nameEn,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 4),
      child: Row(
        children: [
          BlinkingButton(
            child: Material(
              color: AppColors.berry,
              shape: const CircleBorder(),
              elevation: 4,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: const SizedBox(
                  width: 50,
                  height: 50,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: variant.colors),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: variant.accent.withOpacity(0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(variant.icon, color: variant.accent, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          themeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: variant.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(Assets.pandaWave, height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpansionActivityCard extends StatelessWidget {
  const _ExpansionActivityCard({
    required this.activity,
    required this.language,
    required this.variant,
    required this.index,
    required this.onTap,
  });

  final ExpansionActivity activity;
  final AppLanguage language;
  final ExpansionVisualVariant variant;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = index.isEven
        ? variant.accent
        : AppColors.playful[(index + variant.layoutStyle) % AppColors.playful.length];

    return BlinkingButton(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: accent, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 9,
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
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: variant.reverse
                          ? Alignment.bottomRight
                          : Alignment.topLeft,
                      end: variant.reverse
                          ? Alignment.topLeft
                          : Alignment.bottomRight,
                      colors: variant.colors,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 10,
                        right: variant.reverse ? null : 10,
                        left: variant.reverse ? 10 : null,
                        child: Icon(
                          variant.icon,
                          color: accent.withOpacity(0.24),
                          size: 42,
                        ),
                      ),
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.90),
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(activity.icon, color: accent, size: 48),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                color: accent,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text(
                  activity.title(language),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.1,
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
