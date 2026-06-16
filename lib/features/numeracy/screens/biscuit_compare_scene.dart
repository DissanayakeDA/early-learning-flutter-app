import 'package:flutter/material.dart';

import '../models/activity_attempt.dart';
import '../widgets/biscuit_plate.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/math_header_bar.dart';

const Color _kThemeColor = Color(0xFFCE93D8);

class BiscuitCompareScene extends StatefulWidget {
  const BiscuitCompareScene({super.key});

  @override
  State<BiscuitCompareScene> createState() => _BiscuitCompareSceneState();
}

class _BiscuitCompareSceneState extends State<BiscuitCompareScene> {
  late final ActivityAttempt _attempt;

  bool _answered = false;
  bool _correct = false;
  bool _showNextArrow = false;
  int? _choice;
  String _subtitle = 'වැඩි බිස්කට් තියෙන තැටිය තෝරන්න.';
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    super.initState();
    _attempt = ActivityAttempt(
      activityId: 'NUM_MORE_BISCUITS_001',
      ageBand: '3-4',
      concept: 'more_less_comparison',
      correctAnswer:
          4, // Let's use the count as the answer, or right_plate. Let's stick to int 4 for simplicity.
    );
    _playIntroThenQuiz();
  }

  void _playIntroThenQuiz() {
    MathDub.biscuitCompareIntro();
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) MathDub.biscuitQuiz();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onPlateTap(int count) {
    if (_answered && _correct) return;

    _attempt.recordAnswer(count);

    if (count == 4) {
      GameSounds.correct();
      MathDub.biscuitEnd();
      setState(() {
        _answered = true;
        _correct = true;
        _choice = count;
        _subtitle = 'හරිම හොඳයි! මේ තැටියේ බිස්කට් වැඩියි.';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      Future.delayed(const Duration(milliseconds: 2200), () {
        if (!mounted) return;
        setState(() => _showNextArrow = true);
      });
    } else {
      GameSounds.wrong();
      MathDub.wrongBiscuit();
      setState(() {
        _subtitle = 'තව වරක් බලමු. වැඩි බිස්කට් තියෙන්නේ කොහෙද?';
      });
    }
  }

  void _showCompletionPopup() {
    setState(() => _showNextArrow = false);
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
      },
    );
  }

  void _onReplay() {
    Navigator.of(context).pop();
    setState(() {
      _answered = false;
      _correct = false;
      _showNextArrow = false;
      _choice = null;
      _attempt.attempts = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = 'වැඩි බිස්කට් තියෙන තැටිය තෝරන්න.';
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _playIntroThenQuiz();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg3.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(
                    title: '🍪 වැඩි බිස්කට්',
                    accentColor: _kThemeColor,
                  ),
                  const SizedBox(height: 8),
                  MascotGuide(
                    text: _subtitle,
                    imageAsset: _mascotAsset,
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: mathGlassCard(
                      borderColor: _kThemeColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          BiscuitPlate(
                            biscuitCount: 2,
                            onTap: () => _onPlateTap(2),
                            isCorrect: _answered && _correct && _choice == 2,
                          ),
                          BiscuitPlate(
                            biscuitCount: 4,
                            onTap: () => _onPlateTap(4),
                            isCorrect: _answered && _correct && _choice == 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            if (_showNextArrow) NextArrowButton(onTap: _showCompletionPopup),
          ],
        ),
      ),
    );
  }
}
