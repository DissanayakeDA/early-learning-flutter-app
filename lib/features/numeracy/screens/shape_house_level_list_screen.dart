import 'package:flutter/material.dart';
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
        title: const Text(
          'හැඩ ගෙදර',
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
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'හැඩ හොඳින් බලලා සෙල්ලම් කරමු',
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
                    title: 'පැති තුනේ හැඩය',
                    subtitle: 'පැති තුනක් තියෙන හැඩය හොයමු',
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
                    title: 'හැඩ වලින් ක්‍රීඩා පිටියක් හදමු',
                    subtitle: 'හැඩ හරි තැනට දාලා ක්‍රීඩා පිටිය හදමු',
                    levelNumber: 2,
                    onStart: () {},
                  ),
                  const SizedBox(height: 16),
                  LevelCard(
                    title: 'හැඩ හොයමු',
                    subtitle: 'පින්තූරයේ රවුම් 3ක් හොයා තෝරන්න',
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
