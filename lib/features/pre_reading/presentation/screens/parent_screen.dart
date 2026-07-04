import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import '../../../../core/assets/app_assets.dart';

class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(L.pick('ගෙදර ක්‍රියාකාරකම්', 'பெற்றோர் வீட்டு செயல்கள்', 'Parent Home Activities'), style: const TextStyle(fontWeight: FontWeight.w900))),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MascotHeader(title: L.pick('ගෙදර කෙටි ක්‍රියාකාරකම්', 'வீட்டில் சிறிய செயல்கள்', 'Short Home Activities'), subtitle: L.pick('විනාඩි 1 - 3ක් පමණක්. පීඩනයක් නැතිව, සතුටින්.', '1 - 3 நிமிடங்கள் மட்டும். அழுத்தமில்லாமல் மகிழ்ச்சியாக.', 'Only 1 - 3 minutes. Pressure-free, with joy.'),),
          ...AppContent.modules.map((module) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Image(image: AppAssets.image(module.heroAsset), width: 70, height: 70, fit: BoxFit.contain),
                  title: Text(L.v(module.titleSi), style: TextStyle(fontWeight: FontWeight.w900, color: module.color, fontSize: 20)),
                  subtitle: Text(L.v(module.parentHomeTaskSi), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              )),
        ],
      ),
    );
  }
}
