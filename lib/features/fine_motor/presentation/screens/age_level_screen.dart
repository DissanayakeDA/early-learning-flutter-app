import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../../../core/assets/app_assets.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../widgets/app_background.dart';
import '../widgets/blinking_button.dart';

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

                Image(
                  image: AppAssets.image(Assets.panda),
                  height: 112,
                ),

                const SizedBox(height: 34),

                Expanded(
                  child: ListView(
                    children: const [
                      _AgeCard(
                        ageBand: AgeBand.nursery,
                        color: AppColors.mintDeep,
                        levelNumber: '1',
                      ),
                      SizedBox(height: 20),
                      _AgeCard(
                        ageBand: AgeBand.schoolReadiness,
                        color: AppColors.grape,
                        levelNumber: '2',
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
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.94),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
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
    required this.levelNumber,
  });

  final AgeBand ageBand;
  final Color color;
  final String levelNumber;

  @override
  Widget build(BuildContext context) {
    return BlinkingButton(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(34),
          child: InkWell(
            borderRadius: BorderRadius.circular(34),
            onTap: () async {
              await ProgressRepository.instance.setAgeBand(ageBand);

              if (context.mounted && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color,
                    color.withOpacity(0.55),
                    color,
                  ],
                ),
              ),
              child: Container(
                height: 122,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(31),
                  color: Colors.white.withOpacity(0.97),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: color.withOpacity(0.22),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          levelNumber,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 46,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),

                      const SizedBox(width: 22),

                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.45),
                              blurRadius: 16,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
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
    return BlinkingButton(
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 5,
        shadowColor: color.withOpacity(0.35),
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
      ),
    );
  }
}
