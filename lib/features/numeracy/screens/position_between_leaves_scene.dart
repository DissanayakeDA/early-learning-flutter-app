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
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFFAB7EC6);

const _kInstructionText = LocalizedText(
  'මල කොළ දෙක අතරට දාන්න.',
  ta: 'பூவை இரண்டு இலைகளுக்கு இடையில் வையுங்கள்.',
  en: 'Put the flower between the two leaves.',
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! මල කොළ දෙක අතරයි.',
  ta: 'மிகவும் நன்று! பூ இரண்டு இலைகளுக்கு இடையில் உள்ளது.',
  en: 'Very good! The flower is between the two leaves.',
);
const _kWrongText = LocalizedText(
  'තව වරක් බලමු. මල කොළ දෙක අතරට දාමු.',
  ta: 'மீண்டும் பாருங்கள். பூவை இரண்டு இலைகளுக்கு இடையில் வையுங்கள்.',
  en: "Let's look again. Put the flower between the two leaves.",
);
const _kHeaderTitle = LocalizedText(
  '🍃 අතරට දාමු',
  ta: '🍃 இடையில் வைப்போம்',
  en: '🍃 Put Between',
);
const _kDropHintLabel = LocalizedText(
  'අතර',
  ta: 'இடையில்',
  en: 'Between',
);

class PositionBetweenLeavesScene extends StatefulWidget {
  const PositionBetweenLeavesScene({super.key});

  @override
  State<PositionBetweenLeavesScene> createState() =>
      _PositionBetweenLeavesSceneState();
}

class _PositionBetweenLeavesSceneState extends State<PositionBetweenLeavesScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  late final PositionAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  bool _hasInteracted = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _showSparkle = false;
  final GlobalKey _flowerKey = GlobalKey();
  final GlobalKey _dropTargetKey = GlobalKey();

  final String _flowerPath =
      'assets/images/math-func/flower-awake.jpg'; // or .png
  final String _leafPath = 'assets/images/math-func/leafy.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = PositionAttempt(
      activityId: 'NUM_45_POS_BETWEEN_001',
      ageBand: '4-5',
      zone: 'position_direction',
      concept: 'spatial_awareness',
      targetPosition: 'between',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.positionBetweenQuiz();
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
    _attempt.recordDrop(true);
    GameSounds.correct();
    MathDub.positionBetweenEnd();
    setState(() {
      _completed = true;
      _subtitle = _kSuccessText.current;
      _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      _showSparkle = true;
    });
    _sparkleCtrl.forward(from: 0);
    _successCtrl.forward(from: 0);

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle = false);
    });
    _autoShowCompletion();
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
      _completed = false;
      _hasInteracted = false;
      
      _showSparkle = false;
      _attempt.attempts = 0;
      _attempt.correctDrops = 0;
      _attempt.wrongDrops = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _sparkleCtrl.reset();
  }

  void _onDragCanceled() {
    if (_completed) return;
    _hasInteracted = true;
    _attempt.recordDrop(false);
    GameSounds.wrong();
    setState(() {
      _subtitle = _kWrongText.current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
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
        asset: 'assets/images/math-func/bg1.svg',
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
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 28),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        onReplayVoice: () => MathDub.positionBetweenQuiz(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Draggable Flower above the leaves
                            if (!_completed) _buildDraggableFlower(),
                            if (!_completed) const SizedBox(height: 16),

                            // Leaves with the drop target between them
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Left Leaf
                                Flexible(
                                  child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 500),
                                  decoration: BoxDecoration(
                                    boxShadow: _completed
                                        ? [
                                            const BoxShadow(
                                                color: Colors.greenAccent,
                                                blurRadius: 20)
                                          ]
                                        : [],
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: _buildLeafImage(),
                                  ),
                                ),

                                // Drop Target (Between the leaves)
                                Flexible(
                                  child: DragTarget<String>(
                                  key: _dropTargetKey,
                                  builder:
                                      (context, candidateData, rejectedData) {
                                    final bool isHovering =
                                        candidateData.isNotEmpty;
                                    return FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Container(
                                      width: 120,
                                      height: 120,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      decoration: BoxDecoration(
                                        color: _completed
                                            ? Colors.transparent
                                            : (isHovering
                                                ? Colors.pink.withOpacity(0.2)
                                                : Colors.transparent),
                                        border: _completed
                                            ? null
                                            : Border.all(
                                                color: isHovering
                                                    ? Colors.pink
                                                    : Colors.pink
                                                        .withOpacity(0.3),
                                                width: 4,
                                                style: BorderStyle.solid),
                                        borderRadius: BorderRadius.circular(60),
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        clipBehavior: Clip.none,
                                        children: [
                                          if (_completed)
                                            _buildFlowerImage()
                                          else if (!isHovering)
                                            Text(_kDropHintLabel.current,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black38,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          if (_showSparkle)
                                            AnimatedBuilder(
                                              animation: _sparkleCtrl,
                                              builder: (context, child) {
                                                return Positioned(
                                                  top: -20 *
                                                      (1 - _sparkleCtrl.value),
                                                  child: Opacity(
                                                    opacity:
                                                        1 - _sparkleCtrl.value,
                                                    child: const Icon(
                                                        Icons.star_rounded,
                                                        color: Colors.amber,
                                                        size: 60),
                                                  ),
                                                );
                                              },
                                            ),
                                        ],
                                      ),
                                      ),
                                    );
                                  },
                                  onWillAcceptWithDetails: (details) =>
                                      !_completed,
                                  onAcceptWithDetails: (details) =>
                                      _onAccept(details.data),
                                  ),
                                ),

                                // Right Leaf
                                Flexible(
                                  child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 500),
                                  decoration: BoxDecoration(
                                    boxShadow: _completed
                                        ? [
                                            const BoxShadow(
                                                color: Colors.greenAccent,
                                                blurRadius: 20)
                                          ]
                                        : [],
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Transform.scale(
                                    scaleX: -1, // flip horizontally
                                    child: _buildLeafImage(),
                                  ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )),
            
            DragPathHint(
              fromKey: _flowerKey,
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

  Widget _buildLeafImage() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Image(
        image: AppAssets.image(_leafPath),
        width: 100,
        height: 100,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.eco, size: 90, color: Colors.green);
        },
      ),
    );
  }

  Widget _buildFlowerImage() {
    return Image(image: AppAssets.image(
      _flowerPath),
      width: 100,
      height: 100,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.local_florist,
            size: 100, color: Colors.pinkAccent);
      },
    );
  }

  Widget _buildDraggableFlower() {
    final image = _buildFlowerImage();

    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: image,
    );

    return Draggable<String>(
      key: _flowerKey,
      data: 'flower',
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      onDraggableCanceled: (_, __) => _onDragCanceled(),
      child: HoverFloat(amplitude: 4, child: card),
    );
  }
}
