import 'package:flutter/material.dart';

import '../models/activity_attempt.dart';
import '../widgets/background_music.dart';
import '../widgets/biscuit_plate.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';

class BiscuitCompareScene extends StatefulWidget {
  const BiscuitCompareScene({super.key});

  @override
  State<BiscuitCompareScene> createState() => _BiscuitCompareSceneState();
}

class _BiscuitCompareSceneState extends State<BiscuitCompareScene> {
  late final ActivityAttempt _attempt;

  bool _answered = false;
  bool _correct = false;
  String _subtitle = 'වැඩි බිස්කට් තියෙන තැටිය තෝරන්න.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';

  @override
  void initState() {
    super.initState();
    BackgroundMusic.start();
    _attempt = ActivityAttempt(
      activityId: 'NUM_MORE_BISCUITS_001',
      ageBand: '3-4',
      concept: 'more_less_comparison',
      correctAnswer:
          4, // Let's use the count as the answer, or right_plate. Let's stick to int 4 for simplicity.
    );
  }

  @override
  void dispose() {
    BackgroundMusic.stop();
    super.dispose();
  }

  void _onPlateTap(int count) {
    if (_answered && _correct) return;

    _attempt.recordAnswer(count);

    if (count == 4) {
      GameSounds.correct();
      setState(() {
        _answered = true;
        _correct = true;
        _subtitle = 'හරිම හොඳයි! මේ තැටියේ බිස්කට් වැඩියි.';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
    } else {
      GameSounds.wrong();
      setState(() {
        _subtitle = 'තව වරක් බලමු. වැඩි බිස්කට් තියෙන්නේ කොහෙද?';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Image.asset(
            'assets/images/math-func/picnic-background.svg',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withOpacity(0.1)),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                MascotGuide(
                  text: _subtitle,
                  imageAsset: _mascotAsset,
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    BiscuitPlate(
                      biscuitCount: 2,
                      onTap: () => _onPlateTap(2),
                    ),
                    BiscuitPlate(
                      biscuitCount: 4,
                      onTap: () => _onPlateTap(4),
                    ),
                  ],
                ),
                const Spacer(),
                // Back button or placeholder
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 32),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_answered && _correct)
            Positioned(
              bottom: 24,
              right: 24,
              child: SharedNextButton(
                  onPressed: () => Navigator.of(context).pop()),
            ),
        ],
      ),
    );
  }
}
