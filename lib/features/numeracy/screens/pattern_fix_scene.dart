import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/game_motion.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import 'pattern_create_scene.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFF7B68AE);

const _kInstructionText = LocalizedText(
  'කැඩුණු රටාවට අඩු දේ හරි තැනට දාමු.',
  ta: 'உடைந்த வடிவமைப்பில் விடுபட்டதை சரியான இடத்தில் வையுங்கள்.',
  en: 'Put the missing piece in the right place in the broken pattern.',
);
const _kSuccessText = LocalizedText(
  'නියමයි! කැඩුණු රටාව හරි කළා.',
  ta: 'அருமை! உடைந்த வடிவமைப்பை சரிசெய்தீர்கள்.',
  en: 'Great! You fixed the broken pattern.',
);
const _kWrongText = LocalizedText(
  'එකම රටාව දිගටම යන්න හරි හැඩය තෝරමු.',
  ta: 'வடிவமைப்பு தொடர சரியான வடிவத்தைத் தேர்ந்தெடுப்போம்.',
  en: 'Choose the right shape for the pattern to continue.',
);
const _kHeaderTitle = LocalizedText(
  '🧩 රටාව හරි කරමු',
  ta: '🧩 வடிவமைப்பை சரிசெய்வோம்',
  en: '🧩 Fix Pattern',
);

class PatternFixScene extends StatefulWidget {
  const PatternFixScene({super.key});

  @override
  State<PatternFixScene> createState() => _PatternFixSceneState();
}

class _PatternFixSceneState extends State<PatternFixScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  late final PatternFixAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  bool _hasInteracted = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _showSparkle = false;
  final GlobalKey _correctOptionKey = GlobalKey();
  final GlobalKey _dropTargetKey = GlobalKey();

  final String _circlePath = 'assets/images/math-func/round1.png';
  final String _squarePath = 'assets/images/math-func/square1.png';
  final String _trianglePath = 'assets/images/math-func/triangle1.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = PatternFixAttempt(
      activityId: 'NUM_45_PATTERN_FIX_001',
      ageBand: '4-5',
      zone: 'pattern_path',
      concept: 'pattern_fix',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.patternFixQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAccept(String data) {
    _hasInteracted = true;
    if (data == _squarePath) {
      _attempt.recordAction(true);
      GameSounds.correct();
      setState(() {
        _completed = true;
        _subtitle = _kSuccessText.current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        _showSparkle = true;
      });
      _sparkleCtrl.forward(from: 0);
      _successCtrl.forward(from: 0);
      MathDub.patternFixEnd();

      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _showSparkle = false);
      });
      _autoShowCompletion();
    } else {
      _attempt.recordAction(false);
      GameSounds.wrong();
      setState(() {
        _subtitle = _kWrongText.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.patternFixWrong();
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
      _hasInteracted = false;
      
      _showSparkle = false;
      _attempt.attempts = 0;
      _attempt.correctActions = 0;
      _attempt.wrongActions = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _sparkleCtrl.reset();
  }

  Future<void> _goToNextSubLevel() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PatternCreateScene()),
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
        asset: 'assets/images/math-func/picnic-background.svg',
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
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: mathGlassCard(
                      borderColor: _kThemeColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 24, horizontal: 16),
                      onReplayVoice: () => MathDub.patternFixQuiz(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Flexible(child: _buildPatternItem(_circlePath)),
                          Flexible(child: _buildPatternItem(_squarePath)),
                          Flexible(child: _buildPatternItem(_circlePath)),
                          Flexible(child: _buildDropTarget()),
                          Flexible(child: _buildPatternItem(_circlePath)),
                          Flexible(child: _buildPatternItem(_squarePath)),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Draggable Options Area
                  if (!_completed)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Flexible(
                              child: _buildDraggableOption(_squarePath,
                                  key: _correctOptionKey),
                            ),
                            Flexible(child: _buildDraggableOption(_trianglePath)),
                            Flexible(child: _buildDraggableOption(_circlePath)),
                          ],
                        ),
                      ),
                    ),

                  const Spacer(flex: 2),
                ],
              ),
            )),
            
            DragPathHint(
              fromKey: _correctOptionKey,
              toKey: _dropTargetKey,
              visible: !_completed &&
                  _introVoiceEnded &&
                  !MathDub.isQuizSpeaking.value &&
                  !_hasInteracted,
            ),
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
        width: 50,
        height: 50,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildDropTarget() {
    return DragTarget<String>(
      key: _dropTargetKey,
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: _completed
                ? Colors.transparent
                : (isHovering ? Colors.blue[100] : Colors.grey[200]),
            border: _completed
                ? null
                : Border.all(
                    color: isHovering ? Colors.blue : Colors.grey,
                    width: 2,
                    style: BorderStyle.solid),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (_completed)
                _buildPatternItem(_squarePath)
              else if (!isHovering)
                const Text('?',
                    style: TextStyle(fontSize: 24, color: Colors.black54)),
              if (_showSparkle)
                AnimatedBuilder(
                  animation: _sparkleCtrl,
                  builder: (context, child) {
                    return Positioned(
                      top: -20 * (1 - _sparkleCtrl.value),
                      child: Opacity(
                        opacity: 1 - _sparkleCtrl.value,
                        child: const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 40),
                      ),
                    );
                  },
                ),
            ],
          ),
          ),
        );
      },
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) => _onAccept(details.data),
    );
  }

  Widget _buildDraggableOption(String assetPath, {Key? key}) {
    final image = Image(
      image: AppAssets.image(assetPath),
      width: 70,
      height: 70,
      fit: BoxFit.contain,
    );

    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: image,
    );

    return Draggable<String>(
      key: key,
      data: assetPath,
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: HoverFloat(amplitude: 3, child: card),
      ),
    );
  }
}
