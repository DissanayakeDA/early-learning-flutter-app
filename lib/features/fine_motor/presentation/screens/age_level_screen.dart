import 'package:flutter/material.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import 'home_meadow_screen.dart';

class AgeLevelScreen extends StatelessWidget {
  const AgeLevelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              Assets.meadow1,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.cream),
            ),
          ),
          Positioned.fill(child: Container(color: Colors.white.withOpacity(0.24))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _TopButtons(),
                  const SizedBox(height: 12),
                  Image.asset(Assets.panda, height: 112),
                  const SizedBox(height: 10),
                  Text(
                    'වයස් මට්ටම තෝරන්න'.l10n,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ළමයාගේ වයසට ගැලපෙන සෙල්ලම් පමණක් පෙන්වමු.'.l10n,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView(
                      children: const [
                        _AgeCard(
                          ageBand: AgeBand.nursery,
                          color: AppColors.mintDeep,
                          icon: Icons.filter_1_rounded,
                          titleSi: 'වයස 3 - 4',
                          subtitleSi: 'සරල ඇඟිලි, රේඛා, හැඩතල සහ චිත්‍ර සෙල්ලම්.',
                        ),
                        SizedBox(height: 18),
                        _AgeCard(
                          ageBand: AgeBand.schoolReadiness,
                          color: AppColors.grape,
                          icon: Icons.filter_2_rounded,
                          titleSi: 'වයස 4 - 5',
                          subtitleSi: 'තව ටිකක් අභියෝගාත්මක රේඛා, රටා, අකුරු සහ ප්‍රහේලිකා.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopButtons extends StatelessWidget {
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
    required this.icon,
    required this.titleSi,
    required this.subtitleSi,
  });

  final AgeBand ageBand;
  final Color color;
  final IconData icon;
  final String titleSi;
  final String subtitleSi;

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
          if (context.mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeMeadowScreen()),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: color, width: 4),
          ),
          child: Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icon, color: Colors.white, size: 46),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizer.ageLevelTitle(ageBand),
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitleSi.l10n,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_arrow_rounded, color: color, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.color, required this.onTap});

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
        child: SizedBox(width: 50, height: 50, child: Icon(icon, color: Colors.white, size: 26)),
      ),
    );
  }
}
