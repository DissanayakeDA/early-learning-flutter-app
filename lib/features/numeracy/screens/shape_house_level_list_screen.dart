import 'package:flutter/material.dart';
import '../../../core/localization/localized_text.dart';
import '../widgets/game_background.dart';

import '../widgets/level_card.dart';
import 'shape_three_sides_scene.dart';

class ShapeHouseLevelListScreen extends StatelessWidget {
  const ShapeHouseLevelListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          LocalizedText('හැඩ ගෙදර', ta: 'வடிவ வீடு', en: 'Shape House').current,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameAsset(
            'assets/images/math-func/shape-house.svg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => GameAsset(
              'assets/images/math-func/list-background.svg',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.transparent,
                  Colors.black.withOpacity(0.2),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      LocalizedText('හැඩ හොඳින් බලලා සෙල්ලම් කරමු', ta: 'வடிவங்களை நன்கு பார்த்து விளையாடுவோம்', en: 'Look at shapes carefully and play').current,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                      ),
                    ),
                  ),
                  LevelCard(
                    title: LocalizedText('පැති තුනේ හැඩය', ta: 'மூன்று பக்க வடிவம்', en: 'Three-sided shape').current,
                    subtitle: LocalizedText('පැති තුනක් තියෙන හැඩය හොයමු', ta: 'மூன்று பக்கங்கள் உள்ள வடிவத்தைக் கண்டுபிடிப்போம்', en: 'Find the shape with three sides').current,
                    levelNumber: 1,
                    onStart: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          settings: const RouteSettings(name: '/level_list'),
                          builder: (_) => const ShapeThreeSidesScene(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  LevelCard(
                    title: LocalizedText('හැඩ වලින් ක්‍රීඩා පිටියක් හදමු', ta: 'வடிவங்களால் விளையாட்டு மைதானம் உருவாக்குவோம்', en: 'Build a playground with shapes').current,
                    subtitle: LocalizedText('හැඩ හරි තැනට දාලා ක්‍රීඩා පිටිය හදමු', ta: 'வடிவங்களை சரியான இடத்தில் வைத்து விளையாட்டு மைதானம் உருவாக்குவோம்', en: 'Put shapes in the right place to build a playground').current,
                    levelNumber: 2,
                    onStart: () {},
                  ),
                  const SizedBox(height: 16),
                  LevelCard(
                    title: LocalizedText('හැඩ හොයමු', ta: 'வடிவங்களைக் கண்டுபிடிப்போம்', en: 'Find shapes').current,
                    subtitle: LocalizedText('පින්තූරයේ රවුම් 3ක් හොයා තෝරන්න', ta: 'படத்தில் 3 வட்டங்களைக் கண்டுபிடித்துத் தேர்ந்தெடுங்கள்', en: 'Find and select 3 circles in the picture').current,
                    levelNumber: 3,
                    onStart: () {},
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
