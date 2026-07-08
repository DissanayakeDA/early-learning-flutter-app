import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/age_level_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  Future<void> _select(BuildContext context, AppLanguage language) async {
    await EvidenceService.instance.setLanguage(language);

    if (!context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const AgeLevelScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .08,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(18, 105, 18, 18),
            children: [
              _LanguageCard(
                image: ImgAssets.uiRabbit,
                title: 'සිංහල',
                color: AppColors.berry,
                onTap: () => _select(context, AppLanguage.sinhala),
              ),

              const SizedBox(height: 16),

              _LanguageCard(
                image: ImgAssets.uiPandaWave,
                title: 'English',
                color: AppColors.skyDeep,
                onTap: () => _select(context, AppLanguage.english),
              ),

              const SizedBox(height: 16),

              _LanguageCard(
                image: ImgAssets.uiElephant,
                title: 'தமிழ்',
                color: AppColors.grape,
                onTap: () => _select(context, AppLanguage.tamil),
              ),

              const SizedBox(height: 22),
            ],
          ),

          Positioned(
            top: 6,
            left: 10,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              color: AppColors.berry,
              onTap: () => Navigator.of(context).maybePop(),
              size: 52,
              tooltip: 'Back',
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.image,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final String image;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.94),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: color,
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(.25),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Image(
              image: AppAssets.image(image),
              width: 96,
              height: 96,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),

            Icon(
              Icons.play_circle_fill_rounded,
              color: color,
              size: 44,
            ),
          ],
        ),
      ),
    );
  }
}

