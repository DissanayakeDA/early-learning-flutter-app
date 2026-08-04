import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/biscuit_plate.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/math_header_bar.dart';


const Color _kThemeColor = Color(0xFF7B68AE);

// ── Localized strings ─────────────────────────────────────────────────────
const _kInstructionText = LocalizedText(
  'වැඩි බිස්කට් තියෙන තැටිය තෝරන්න.',
  ta: 'அதிக பிஸ்கட் உள்ள தட்டைத் தேர்ந்தெடுங்கள்.',
  en: 'Pick the plate with more biscuits.',
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! මේ තැටියේ බිස්කට් වැඩියි.',
  ta: 'மிகவும் நன்று! இந்தத் தட்டில் அதிக பிஸ்கட் உள்ளன.',
  en: 'Very good! This plate has more biscuits.',
);
const _kTryAgainText = LocalizedText(
  'තව වරක් බලමු. වැඩි බිස්කට් තියෙන්නේ කොහෙද?',
  ta: 'மீண்டும் பாருங்கள். அதிக பிஸ்கட் எங்கே உள்ளன?',
  en: "Let's look again. Where are more biscuits?",
);
const _kHeaderText = LocalizedText(
  '🍪 වැඩි බිස්කට්',
  ta: '🍪 அதிக பிஸ்கட்',
  en: '🍪 Biscuit Comparison',
);

class BiscuitCompareScene extends StatefulWidget {
  const BiscuitCompareScene({super.key, this.onWrongAttempt});

  /// Reports a wrong answer up to the level list so it can be logged against
  /// the child's progress (drives the parent "struggling" flag).
  final VoidCallback? onWrongAttempt;

  @override
  State<BiscuitCompareScene> createState() => _BiscuitCompareSceneState();
}

class _BiscuitCompareSceneState extends State<BiscuitCompareScene> {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  late final ActivityAttempt _attempt;

  bool _answered = false;
  bool _correct = false;
  
  int? _choice;
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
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
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.biscuitQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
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
        _subtitle = _kSuccessText.current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _autoShowCompletion();
    } else {
      GameSounds.wrong();
      MathDub.wrongBiscuit();
      widget.onWrongAttempt?.call();
      setState(() {
        _subtitle = _kTryAgainText.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
    }
  }

  void _showCompletionPopup() {
    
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
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _answered = false;
      _correct = false;
      
      _choice = null;
      _attempt.attempts = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _playIntroThenQuiz();
  }

  @override
  
  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _autoShowCompletion() async {
    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _showCompletionPopup();
    }
  }
Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg3.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(isDisabled: voiceActive || (_answered && _correct),
                    title: _kHeaderText.current,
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
                      onReplayVoice: () => MathDub.biscuitQuiz(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Flexible(
                            child: BiscuitPlate(
                              biscuitCount: 2,
                              onTap: () => _onPlateTap(2),
                              isCorrect: _answered && _correct && _choice == 2,
                            ),
                          ),
                          Flexible(
                            child: BiscuitPlate(
                              biscuitCount: 4,
                              onTap: () => _onPlateTap(4),
                              isCorrect: _answered && _correct && _choice == 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            )),
            
          ],
        ),
      ),
    );
  }
}
