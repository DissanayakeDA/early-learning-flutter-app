import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/home_meadow_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  final _name = TextEditingController();
  AgeLevel _selected = AgeLevel.nursery;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    await EvidenceService.instance.setChild(_name.text, _selected);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HomeMeadowScreen(level: _selected)));
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      backgroundAsset: ImgAssets.uiMeadowOpen,
      darkScrim: .10,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          MascotHeader(title: L.v('සිංහල පෙර කියවීම'), subtitle: L.v('හඬ • රූප • කතාව • පොත • අකුරු'), asset: ImgAssets.uiPandaWave),
          const SizedBox(height: 10),
          FrostedCard(
            child: TextField(
              controller: _name,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(.92),
                labelText: L.v('දරුවාගේ නම'),
                hintText: L.v('උදා: නිමල්'),
                prefixIcon: const Icon(Icons.child_care_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _LevelCard(
            level: AgeLevel.nursery,
            image: ImgAssets.uiRabbit,
            selected: _selected == AgeLevel.nursery,
            onTap: () => setState(() => _selected = AgeLevel.nursery),
          ),
          const SizedBox(height: 14),
          _LevelCard(
            level: AgeLevel.schoolReadiness,
            image: ImgAssets.uiElephant,
            selected: _selected == AgeLevel.schoolReadiness,
            onTap: () => setState(() => _selected = AgeLevel.schoolReadiness),
          ),
          const SizedBox(height: 22),
          BigRoundButton(label: L.v('ආරම්භ කරමු'), icon: Icons.play_arrow_rounded, onTap: _start, color: AppColors.berry),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level, required this.image, required this.selected, required this.onTap});
  final AgeLevel level;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = level == AgeLevel.nursery ? AppColors.mint : AppColors.grape;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.94),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? color : Colors.white, width: selected ? 5 : 3),
          boxShadow: [BoxShadow(color: color.withOpacity(.25), blurRadius: 15, offset: const Offset(0, 7))],
        ),
        child: Row(children: [
          Image.asset(image, width: 92, height: 92, fit: BoxFit.contain),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(level.title(L.language), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
            Text(level.subtitle(L.language), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
          ])),
          if (selected) Icon(Icons.check_circle_rounded, color: color, size: 36),
        ]),
      ),
    );
  }
}
