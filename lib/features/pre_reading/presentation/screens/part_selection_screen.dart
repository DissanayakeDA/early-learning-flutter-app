import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/age_level_screen.dart' as pre_age;
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/fine_motor/data/repositories/progress_repository.dart' as fine_repo;
import 'package:early_learning_flutter_app/features/fine_motor/domain/entities/enums.dart' as fine_enums;
import 'package:early_learning_flutter_app/features/fine_motor/presentation/screens/age_level_screen.dart' as fine_age;

class PartSelectionScreen extends StatelessWidget {
  const PartSelectionScreen({super.key});

  Future<void> _openPreReading(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const pre_age.AgeLevelScreen()),
    );
  }

  Future<void> _openFineMotor(BuildContext context) async {
    final selected = EvidenceService.instance.selectedLanguage ?? AppLanguage.sinhala;
    final fineLanguage = selected == AppLanguage.tamil
        ? fine_enums.AppLanguage.tamil
        : fine_enums.AppLanguage.sinhala;
    await fine_repo.ProgressRepository.instance.setLanguage(fineLanguage);

    if (context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const fine_age.AgeLevelScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = EvidenceService.instance.selectedLanguage ?? AppLanguage.sinhala;
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .10,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                child: MascotHeader(
                  title: 'BrightSteps',
                  subtitle: L.pick(
                    'පළමුව කොටස තෝරන්න. ඊට පස්සේ ඒ කොටසට වයස් මට්ටම තෝරන්න.',
                    'முதலில் பகுதியைத் தேர்வு செய்க. பிறகு அந்தப் பகுதிக்கான வயது நிலையைத் தேர்வு செய்க.',
                  ),
                  asset: ImgAssets.uiPandaWave,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FrostedCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.translate_rounded, color: AppColors.berry),
                const SizedBox(width: 8),
                Text(
                  language == AppLanguage.tamil ? 'தமிழ்' : 'සිංහල',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: () => EvidenceService.instance.resetOnboarding(),
                  icon: const Icon(Icons.edit_rounded),
                  label: Text(L.pick('වෙනස් කරන්න', 'மாற்றவும்')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _PartCard(
            title: L.pick('පෙර කියවීම', 'முன் வாசிப்பு'),
            subtitle: L.pick('හඬ, රූප, කතාව, පොත් සහ අකුරු ක්‍රීඩා', 'ஒலி, படம், கதை, புத்தகம் மற்றும் எழுத்து விளையாட்டுகள்'),
            image: ImgAssets.uiRabbit,
            color: AppColors.skyDeep,
            icon: Icons.menu_book_rounded,
            onTap: () => _openPreReading(context),
          ),
          const SizedBox(height: 18),
          _PartCard(
            title: L.pick('අත හුරු කරමු', 'கைகளை பழகுவோம்'),
            subtitle: L.pick('ඇඟිලි, රේඛා, හැඩතල, රටා, පාට සහ ප්‍රහේලිකා ක්‍රීඩා', 'விரல், கோடு, வடிவம், முறை, நிறம் மற்றும் புதிர் விளையாட்டுகள்'),
            image: ImgAssets.uiElephant,
            color: AppColors.grape,
            icon: Icons.touch_app_rounded,
            onTap: () => _openFineMotor(context),
          ),
        ],
      ),
    );
  }
}

class _PartCard extends StatelessWidget {
  const _PartCard({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.95),
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: color, width: 4),
          boxShadow: [BoxShadow(color: color.withOpacity(.25), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Image.asset(image, width: 96, height: 96, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: color, size: 28),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w800, color: AppColors.ink),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: color, size: 38),
          ],
        ),
      ),
    );
  }
}
