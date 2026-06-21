import 'package:flutter/material.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sky,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              Assets.meadowOpen,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.sky),
            ),
          ),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.12))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Image.asset(Assets.pandaWave, height: 120),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizer.tr('මුලින්ම භාෂාව තෝරමු', language: AppLanguage.sinhala),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 2))],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'முதலில் மொழியைத் தேர்வோம்',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 2))],
                    ),
                  ),
                  const Spacer(),
                  _LanguageCard(
                    color: AppColors.mintDeep,
                    iconText: 'අ',
                    title: 'සිංහල',
                    subtitle: 'ආයුබෝවන්',
                    onTap: () => ProgressRepository.instance.setLanguage(AppLanguage.sinhala),
                  ),
                  const SizedBox(height: 18),
                  _LanguageCard(
                    color: AppColors.grape,
                    iconText: 'த',
                    title: 'தமிழ்',
                    subtitle: 'வணக்கம்',
                    onTap: () => ProgressRepository.instance.setLanguage(AppLanguage.tamil),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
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
            border: Border.all(color: color, width: 4),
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
              Icon(Icons.arrow_forward_rounded, color: color, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}
