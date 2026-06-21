import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../widgets/app_background.dart';

class AgeLevelScreen extends StatelessWidget {
  const AgeLevelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const _TopButtons(),
                const SizedBox(height: 12),
                Image.asset(
                  Assets.panda,
                  height: 112,
                ),
                const SizedBox(height: 10),
                const SizedBox(height: 28),
                Expanded(
                  child: ListView(
                    children: const [
                      _AgeCard(
                        ageBand: AgeBand.nursery,
                        color: AppColors.mintDeep,
                        mainIcon: Icons.toys_rounded,
                        numberIcon: Icons.looks_one_rounded,
                        titleSi: 'මට්ටම 01',
                      ),
                      SizedBox(height: 18),
                      _AgeCard(
                        ageBand: AgeBand.schoolReadiness,
                        color: AppColors.grape,
                        mainIcon: Icons.school_rounded,
                        numberIcon: Icons.looks_two_rounded,
                        titleSi: 'මට්ටම 02',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopButtons extends StatelessWidget {
  const _TopButtons();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleButton(
          icon: Icons.translate_rounded,
          color: AppColors.berry,
          onTap: () async {
            await ProgressRepository.instance.clearLanguageAndAge();

            if (context.mounted && Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
        ),

        const Spacer(),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            ProgressRepository.instance.selectedLanguage?.displayNameNative ?? '',
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _AgeCard extends StatelessWidget {
  const _AgeCard({
    required this.ageBand,
    required this.color,
    required this.mainIcon,
    required this.numberIcon,
    required this.titleSi,
  });

  final AgeBand ageBand;
  final Color color;
  final IconData mainIcon;
  final IconData numberIcon;
  final String titleSi;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      elevation: 7,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () async {
          await ProgressRepository.instance.setAgeBand(ageBand);

          if (context.mounted && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          height: 126,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: color,
              width: 4,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      mainIcon,
                      color: Colors.white,
                      size: 46,
                    ),

                    Positioned(
                      right: 10,
                      bottom: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          numberIcon,
                          color: AppColors.ink,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Text(
                  AppLocalizer.ageLevelShort(ageBand),
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 28,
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(
            icon,
            color: Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }
}



