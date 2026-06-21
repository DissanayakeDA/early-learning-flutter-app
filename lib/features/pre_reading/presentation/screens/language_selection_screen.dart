import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/part_selection_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  Future<void> _select(BuildContext context, AppLanguage language) async {
    await EvidenceService.instance.setLanguage(language);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PartSelectionScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .08,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const MascotHeader(
            title: 'Language / භාෂාව / மொழி',
            subtitle: 'Choose the language for the child activities',
            asset: ImgAssets.uiPandaWave,
          ),
          const SizedBox(height: 18),
          _LanguageCard(
            language: AppLanguage.sinhala,
            image: ImgAssets.uiRabbit,
            title: 'සිංහල',
            subtitle: 'සිංහල හඬ, රූප, කතාව සහ අකුරු',
            color: AppColors.berry,
            onTap: () => _select(context, AppLanguage.sinhala),
          ),
          const SizedBox(height: 16),
          _LanguageCard(
            language: AppLanguage.tamil,
            image: ImgAssets.uiElephant,
            title: 'தமிழ்',
            subtitle: 'தமிழ் ஒலி, படம், கதை மற்றும் எழுத்து',
            color: AppColors.grape,
            onTap: () => _select(context, AppLanguage.tamil),
          ),
          const SizedBox(height: 22),
          FrostedCard(
            child: Text(
              L.pick(
                'පළමුව භාෂාව තෝරන්න. ඊට පස්සේ දරුවාගේ වයස් මට්ටම තෝරන්න.',
                'முதலில் மொழியைத் தேர்வு செய்க. அதன் பிறகு குழந்தையின் வயது நிலையைத் தேர்வு செய்க.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final AppLanguage language;
  final String image;
  final String title;
  final String subtitle;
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
          border: Border.all(color: color, width: 4),
          boxShadow: [BoxShadow(color: color.withOpacity(.25), blurRadius: 16, offset: const Offset(0, 7))],
        ),
        child: Row(
          children: [
            Image.asset(image, width: 96, height: 96, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color)),
                  const SizedBox(height: 6),
                  Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink)),
                ],
              ),
            ),
            Icon(Icons.play_circle_fill_rounded, color: color, size: 44),
          ],
        ),
      ),
    );
  }
}
