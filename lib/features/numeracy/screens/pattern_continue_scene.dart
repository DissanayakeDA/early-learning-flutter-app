import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import 'pattern_fix_scene.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFFF5A623);

const _kInstructionText = LocalizedText(
  'රටාව බලලා ඊළඟට එන දේ තෝරන්න.',
  ta: 'வடிவமைப்பைப் பார்த்து அடுத்து வருவதைத் தேர்ந்தெடுங்கள்.',
  en: 'Look at the pattern and choose what comes next.',
);
const _kCompletedText = LocalizedText(
  'හරිම හොඳයි! රටාව සම්පූර්ණයි.',
  ta: 'மிகவும் நன்று! வடிவமைப்பு நிறைவானது.',
  en: 'Very good! Pattern is complete.',
);
const _kWrongText = LocalizedText(
  'තව වරක් බලමු. රටාව නැවත බලන්න.',
  ta: 'மீண்டும் பாருங்கள். வடிவமைப்பை மீண்டும் பாருங்கள்.',
  en: "Let's look again. Check the pattern.",
);
const _kHeaderTitle = LocalizedText(
  '🔁 රටාව දිගටම',
  ta: '🔁 வடிவமைப்பை தொடர்வோம்',
  en: '🔁 Continue Pattern',
);

class PatternContinueScene extends StatefulWidget {
  const PatternContinueScene({super.key});

  @override
  State<PatternContinueScene> createState() => _PatternContinueSceneState();
}

class _PatternContinueSceneState extends State<PatternContinueScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  late final PatternContinueAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _bounceCtrl;

  bool _completed = false;
  bool _hasInteracted = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  // AB pattern: leaf, flower, leaf, flower, leaf.
  final String _leafPath = 'assets/images/math-func/leafy.png';
  final String _flowerPath = 'assets/images/math-func/flower-awake.jpg';
  final String _starPath =
      'assets/images/math-func/seed.jpg'; // Using seed as the "star/other" option

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = PatternContinueAttempt(
      activityId: 'NUM_45_PATTERN_CONTINUE_001',
      ageBand: '4-5',
      zone: 'pattern_path',
      concept: 'pattern_continue',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.patternContinueQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  void _onOptionSelected(String optionPath) {
    if (_completed) return;
    _hasInteracted = true;

    if (optionPath == _leafPath) {
      _attempt.recordAction(true);
      GameSounds.correct();
      setState(() {
        _completed = true;
        _subtitle = _kCompletedText.current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward(from: 0);
      _bounceCtrl.forward(from: 0);
      MathDub.patternContinueCorrect();
      _autoShowCompletion();
    } else {
      _attempt.recordAction(false);
      GameSounds.wrong();
      setState(() {
        _subtitle = _kWrongText.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.patternContinueWrong();
    }
  }

  void _showCompletionPopup() {
    
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () async {
        Navigator.of(context).pop();
        await _goToNextSubLevel();
      },
    );
  }

  void _onReplay() {
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _completed = false;
      
      _attempt.attempts = 0;
      _attempt.correctActions = 0;
      _attempt.wrongActions = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _bounceCtrl.reset();
  }

  Future<void> _goToNextSubLevel() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PatternFixScene()),
    );
    if (!context.mounted) return;
    Navigator.of(context).pop(result);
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
        asset: 'assets/images/math-func/bg4.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(isDisabled: voiceActive || _completed,
                      title: _kHeaderTitle.current, accentColor: _kThemeColor),
                  const SizedBox(height: 8),
                  MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                  const Spacer(flex: 2),

                  // Pattern Area
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: mathGlassCard(
                      borderColor: _kThemeColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 12),
                      onReplayVoice: () => MathDub.patternContinueQuiz(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Flexible(child: _buildPatternItem(_leafPath)),
                          Flexible(child: _buildPatternItem(_flowerPath)),
                          Flexible(child: _buildPatternItem(_leafPath)),
                          Flexible(child: _buildPatternItem(_flowerPath)),
                          Flexible(
                            child: _completed
                                ? AnimatedBuilder(
                                    animation: _bounceCtrl,
                                    builder: (context, child) {
                                      return Transform.translate(
                                        offset: Offset(
                                            0, -20 * (1 - _bounceCtrl.value)),
                                        child: _buildPatternItem(_leafPath),
                                      );
                                    },
                                  )
                                : _buildEmptySlot(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Options Area
                  if (!_completed)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Flexible(
                              child: _buildOption(_leafPath,
                                  showHint: !_hasInteracted),
                            ),
                            Flexible(child: _buildOption(_flowerPath)),
                            Flexible(child: _buildOption(_starPath)),
                          ],
                        ),
                      ),
                    ),

                  const Spacer(flex: 2),
                ],
              ),
            )),
            
          ],
        ),
      ),
    );
  }

  Widget _buildPatternItem(String assetPath) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Image(
        image: AppAssets.image(assetPath),
        width: 60,
        height: 60,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildEmptySlot() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          shape: BoxShape.circle,
          border: Border.all(
              color: Colors.grey, width: 2, style: BorderStyle.solid),
        ),
        child: const Center(
          child: Text('?',
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54)),
        ),
      ),
    );
  }

  Widget _buildOption(String assetPath, {bool showHint = false}) {
    return GestureDetector(
      onTap: () => _onOptionSelected(assetPath),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 90,
          height: 90,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Image(
                image: AppAssets.image(assetPath),
                fit: BoxFit.contain,
              ),
              if (showHint)
                Positioned(
                  top: -36,
                  child: BlackTapHintArrow(visible: showHint),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
