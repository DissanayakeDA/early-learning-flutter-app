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
import 'position_between_leaves_scene.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFFAB7EC6);

const List<LocalizedText> _kInstructions = [
  LocalizedText(
    'පූසා මේසය යටට දාන්න.',
    ta: 'பூனையை மேசைக்கு அடியில் வையுங்கள்.',
    en: 'Put the cat under the table.',
  ),
  LocalizedText(
    'පූසා මේසය උඩට දාන්න.',
    ta: 'பூனையை மேசைக்கு மேலே வையுங்கள்.',
    en: 'Put the cat on the table.',
  ),
  LocalizedText(
    'පූසා මේසයේ දකුණු පැත්තට දාන්න.',
    ta: 'பூனையை மேசையின் வலது பக்கத்தில் வையுங்கள்.',
    en: 'Put the cat to the right side of the table.',
  ),
  LocalizedText(
    'පූසා මේසයේ වම් පැත්තට දාන්න.',
    ta: 'பூனையை மேசையின் இடது பக்கத்தில் வையுங்கள்.',
    en: 'Put the cat to the left side of the table.',
  ),
];

const List<LocalizedText> _kDropLabels = [
  LocalizedText('යට', ta: 'அடியில்', en: 'Under'),
  LocalizedText('උඩ', ta: 'மேலே', en: 'On'),
  LocalizedText('දකුණ', ta: 'வலது', en: 'Right'),
  LocalizedText('වම', ta: 'இடது', en: 'Left'),
];

const _kHeaderTitle = LocalizedText(
  '🐱 මේසය සහ පූසා',
  ta: '🐱 மேசையும் பூனையும்',
  en: '🐱 Table & Cat',
);

class PositionUnderTableScene extends StatefulWidget {
  const PositionUnderTableScene({super.key});

  @override
  State<PositionUnderTableScene> createState() =>
      _PositionUnderTableSceneState();
}

class _PositionUnderTableSceneState extends State<PositionUnderTableScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  late final PositionAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _sparkleCtrl;

  int _currentStep = 0; // 0 = under, 1 = on (up), 2 = right, 3 = left
  bool _stepCompleted = false;
  bool _completed = false;
  bool _hasInteracted = false;
  
  String _subtitle = _kInstructions[0].current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _showSparkle = false;
  final GlobalKey _catKey = GlobalKey();
  final GlobalKey _dropTargetKey = GlobalKey();

  final String _catPath = 'assets/images/math-func/cat.jpg';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = PositionAttempt(
      activityId: 'NUM_45_POS_UNDER_001',
      ageBand: '4-5',
      zone: 'position_direction',
      concept: 'spatial_awareness',
      targetPosition: 'under',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));

    _playStepQuiz();
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _playStepQuiz() {
    setState(() {
      _introVoiceEnded = false;
      _voiceStarted = false;
      _subtitle = _kInstructions[_currentStep].current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      MathDub.isQuizSpeaking.value = true;
      switch (_currentStep) {
        case 0:
          MathDub.positionUnderQuiz();
          break;
        case 1:
          MathDub.playNewVoice('cat_up.mp4');
          break;
        case 2:
          MathDub.playNewVoice('cat_right.mp4');
          break;
        case 3:
          MathDub.playNewVoice('cat_left.mp4');
          break;
      }
    });
  }

  void _replayStepQuizDirect() {
    setState(() {
      _introVoiceEnded = false;
      _voiceStarted = false;
    });
    MathDub.isQuizSpeaking.value = true;
    switch (_currentStep) {
      case 0:
        MathDub.positionUnderQuiz();
        break;
      case 1:
        MathDub.playNewVoice('cat_up.mp4');
        break;
      case 2:
        MathDub.playNewVoice('cat_right.mp4');
        break;
      case 3:
        MathDub.playNewVoice('cat_left.mp4');
        break;
    }
  }

  void _onAccept(String data) async {
    if (_completed || _stepCompleted) return;
    _hasInteracted = true;
    _attempt.recordDrop(true);
    GameSounds.correct();
    setState(() {
      _stepCompleted = true;
      _subtitle = LocalizedText(
        'ඉතාමත් හොඳයි!',
        ta: 'மிகவும் நன்று!',
        en: 'Very good!',
      ).current;
      _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      _showSparkle = true;
    });
    _sparkleCtrl.forward(from: 0);
    _successCtrl.forward(from: 0);
    MathDub.roundShapeEnd();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle = false);
    });

    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));

    if (_currentStep < 3) {
      if (mounted) {
        setState(() {
          _currentStep++;
          _stepCompleted = false;
          _hasInteracted = false;
        });
        _playStepQuiz();
      }
    } else {
      if (mounted) {
        setState(() {
          _completed = true;
        });
        _showCompletionPopup();
      }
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
    Navigator.of(context).pop();
    setState(() {
      _completed = false;
      _stepCompleted = false;
      _currentStep = 0;
      _hasInteracted = false;
      _showSparkle = false;
      _introVoiceEnded = false;
      _voiceStarted = false;
      _attempt.attempts = 0;
      _attempt.correctDrops = 0;
      _attempt.wrongDrops = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
    });
    _successCtrl.reset();
    _sparkleCtrl.reset();
    _playStepQuiz();
  }

  void _onDragCanceled() {
    if (_completed || _stepCompleted) return;
    _hasInteracted = true;
    _attempt.recordDrop(false);
    GameSounds.wrong();
    setState(() {
      _subtitle = LocalizedText(
        'නැවත උත්සාහ කරමු!',
        ta: 'மீண்டும் முயற்சிப்போம்!',
        en: "Let's try again!",
      ).current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
    if (_currentStep == 0) {
      MathDub.positionUnderWrong();
    } else {
      MathDub.tryAgain();
    }
  }

  Future<void> _goToNextSubLevel() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PositionBetweenLeavesScene()),
    );
    if (!context.mounted) return;
    Navigator.of(context).pop(result);
  }

  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg5.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(isDisabled: voiceActive, 
                      title: _kHeaderTitle.current, accentColor: _kThemeColor),
                  const SizedBox(height: 8),
                  MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 28),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        onReplayVoice: () => _replayStepQuizDirect(),
                        child: (_currentStep == 2 || _currentStep == 3)
                            ? Center(child: _buildCenterArea())
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 3,
                                    child: Center(
                                      child: _buildCenterArea(),
                                    ),
                                  ),
                                  if (!_stepCompleted)
                                    Expanded(
                                      flex: 2,
                                      child:
                                          Center(child: _buildDraggableCat()),
                                    )
                                  else
                                    const Expanded(
                                      flex: 2,
                                      child: SizedBox.shrink(),
                                    ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            )),
            if (!_completed && !_stepCompleted)
              DragPathHint(
                fromKey: _catKey,
                toKey: _dropTargetKey,
                visible: _introVoiceEnded &&
                    !MathDub.isQuizSpeaking.value &&
                    !_hasInteracted,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterArea() {
    final bool isSideStep = _currentStep == 2 || _currentStep == 3;
    final Widget tableImage = FittedBox(
      fit: BoxFit.scaleDown,
      child: Image(
        image: AppAssets.image('assets/images/math-func/table.jpg'),
        width: isSideStep ? 210 : 200,
        height: isSideStep ? 105 : 100,
        fit: BoxFit.contain,
      ),
    );

    final Widget dropTarget = SizedBox(
      width: isSideStep ? 110 : 90,
      height: isSideStep ? 85 : 70,
      child: DragTarget<String>(
        key: _dropTargetKey,
        onWillAcceptWithDetails: (details) => !_stepCompleted,
        onAcceptWithDetails: (details) => _onAccept(details.data),
        builder: (context, candidateData, rejectedData) {
          final bool isHovering = candidateData.isNotEmpty;
          return Container(
            decoration: BoxDecoration(
              color: _stepCompleted
                  ? Colors.transparent
                  : (isHovering ? Colors.blue.withOpacity(0.3) : Colors.transparent),
              border: _stepCompleted
                  ? null
                  : Border.all(
                      color: isHovering ? Colors.blue : Colors.blue.withOpacity(0.3),
                      width: 4,
                      style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (_stepCompleted)
                  _buildCatImage()
                else if (!isHovering)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Text(
                        _kDropLabels[_currentStep].current,
                        style: const TextStyle(
                            fontSize: 20,
                            color: Colors.black38,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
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
          );
        },
      ),
    );

    if (_currentStep == 0) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          tableImage,
          const SizedBox(height: 8),
          dropTarget,
        ],
      );
    } else if (_currentStep == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          dropTarget,
          const SizedBox(height: 8),
          tableImage,
        ],
      );
    } else if (_currentStep == 2) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(child: tableImage),
              const SizedBox(width: 12),
              dropTarget,
            ],
          ),
          const SizedBox(height: 8),
          if (!_stepCompleted)
            _buildDraggableCat()
          else
            const SizedBox(width: 90, height: 90),
        ],
      );
    } else {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              dropTarget,
              const SizedBox(width: 12),
              Flexible(child: tableImage),
            ],
          ),
          const SizedBox(height: 8),
          if (!_stepCompleted)
            _buildDraggableCat()
          else
            const SizedBox(width: 90, height: 90),
        ],
      );
    }
  }

  Widget _buildCatImage({double size = 100}) {
    return Image(image: AppAssets.image(
      _catPath),
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: size * 0.9,
          height: size * 0.9,
          decoration: const BoxDecoration(
            color: Colors.orangeAccent,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.pets, size: size * 0.5, color: Colors.white),
        );
      },
    );
  }

  Widget _buildDraggableCat() {
    final bool isSideStep = _currentStep == 2 || _currentStep == 3;
    final image = _buildCatImage(size: isSideStep ? 88 : 100);
    final card = Padding(
      padding: EdgeInsets.all(isSideStep ? 8 : 12),
      child: image,
    );

    return Draggable<String>(
      key: _catKey,
      data: 'cat',
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      onDraggableCanceled: (_, __) => _onDragCanceled(),
      child: HoverFloat(amplitude: 4, child: card),
    );
  }
}
