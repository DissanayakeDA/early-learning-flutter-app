import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../widgets/app_background.dart';
import 'age_level_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const SizedBox(height: 18),
                Image.asset(
                  Assets.pandaWave,
                  height: 130,
                ),
                const Spacer(),
                _LanguageCard(
                  color: AppColors.mintDeep,
                  iconText: 'අ',
                  title: 'සිංහල',
                  subtitle: 'ආයුබෝවන්',
                  onTap: () async {
                    await ProgressRepository.instance.setLanguage(
                      AppLanguage.sinhala,
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const AgeLevelScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                _LanguageCard(
                  color: AppColors.grape,
                  iconText: 'த',
                  title: 'தமிழ்',
                  subtitle: 'வணக்கம்',
                  onTap: () async {
                    await ProgressRepository.instance.setLanguage(
                      AppLanguage.tamil,
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const AgeLevelScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                _LanguageCard(
                  color: AppColors.sunDeep,
                  iconText: 'A',
                  title: 'English',
                  subtitle: 'Hello',
                  onTap: () async {
                    await ProgressRepository.instance.setLanguage(
                      AppLanguage.english,
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const AgeLevelScreen(),
                      ),
                    );
                  },
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.color,
    required this.iconText,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final String iconText;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      elevation: 8,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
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
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  iconText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: color,
                size: 34,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
