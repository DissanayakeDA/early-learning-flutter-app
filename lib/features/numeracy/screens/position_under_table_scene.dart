import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/game_motion.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/tap_hint_arrow.dart';
import 'position_between_leaves_scene.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';

const Color _kThemeColor = Color(0xFFAB7EC6);

const _kInstructionText = LocalizedText(
  'පූසා මේසය යටට දාන්න.',
  ta: 'பூனையை மேசைக்கு அடியில் வையுங்கள்.',
  en: 'Put the cat under the table.',
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! පූසා මේසය යටයි.',
  ta: 'மிகவும் நன்று! பூனை மேசைக்கு அடியில் உள்ளது.',
  en: 'Very good! The cat is under the table.',
);
const _kWrongText = LocalizedText(
  'තව වරක් උත්සාහ කරමු. යට කියන්නේ මේසයට පහළින්.',
  ta: 'மீண்டும் முயற்சிப்போம். அடியில் என்றால் மேசைக்குக் கீழே.',
  en: "Let's try again. Under means below the table.",
);
const _kHeaderTitle = LocalizedText(
  '🐱 යටට දාමු',
  ta: '🐱 அடியில் வைப்போம்',
  en: '🐱 Put Under',
);
const _kDropHintLabel = LocalizedText(
  'යට',
  ta: 'அடியில்',
  en: 'Under',
);

class PositionUnderTableScene extends StatefulWidget {
  const PositionUnderTableScene({super.key});

  @override
  State<PositionUnderTableScene> createState() =>
      _PositionUnderTableSceneState();
}

class _PositionUnderTableSceneState extends State<PositionUnderTableScene>
    with TickerProviderStateMixin {
  late final PositionAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  bool _hasInteracted = false;
  bool _showNextArrow = false;
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _showSparkle = false;

  final String _catPath =
      'assets/images/math-func/cat.jpg'; // Or bunny if missing

  @override
  void initState() {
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

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.positionUnderQuiz();
    });
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAccept(String data) {
    _hasInteracted = true;
    _attempt.recordDrop(true);
    GameSounds.correct();
    setState(() {
      _completed = true;
      _subtitle = _kSuccessText.current;
      _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      _showSparkle = true;
    });
    _sparkleCtrl.forward(from: 0);
    _successCtrl.forward(from: 0);
    MathDub.positionUnderEnd();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle = false);
    });
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      setState(() => _showNextArrow = true);
    });
  }

  void _showCompletionPopup() {
    setState(() => _showNextArrow = false);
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
      _hasInteracted = false;
      _showNextArrow = false;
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
    MathDub.positionUnderWrong();
  }

  Future<void> _goToNextSubLevel() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PositionBetweenLeavesScene()),
    );
    if (!context.mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg5.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(
                      title: _kHeaderTitle.current, accentColor: _kThemeColor),
                  const SizedBox(height: 8),
                  MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 28),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        onReplayVoice: () => MathDub.positionUnderQuiz(),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(width: 12),
                            // The Table with the drop target nested directly beneath it
                            Expanded(
                              flex: 3,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // The Table
                                    Image.asset(
                                      'assets/images/math-func/table.jpg',
                                      width: 220,
                                      height: 110,
                                      fit: BoxFit.contain,
                                    ),
                                    // Drop Target (directly under the table)
                                    DragTarget<String>(
                                      builder: (context, candidateData,
                                          rejectedData) {
                                        final bool isHovering =
                                            candidateData.isNotEmpty;
                                        return Container(
                                          width: 140,
                                          height: 90,
                                          margin: const EdgeInsets.only(top: 4),
                                          decoration: BoxDecoration(
                                            color: _completed
                                                ? Colors.transparent
                                                : (isHovering
                                                    ? Colors.blue
                                                        .withOpacity(0.3)
                                                    : Colors.transparent),
                                            border: _completed
                                                ? null
                                                : Border.all(
                                                    color: isHovering
                                                        ? Colors.blue
                                                        : Colors.blue
                                                            .withOpacity(0.3),
                                                    width: 4,
                                                    style: BorderStyle.solid),
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            clipBehavior: Clip.none,
                                            children: [
                                              if (_completed)
                                                _buildCatImage()
                                              else if (!isHovering)
                                                Text(_kDropHintLabel.current,
                                                    style: const TextStyle(
                                                        fontSize: 24,
                                                        color: Colors.black38,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              if (_showSparkle)
                                                AnimatedBuilder(
                                                  animation: _sparkleCtrl,
                                                  builder: (context, child) {
                                                    return Positioned(
                                                      top: -20 *
                                                          (1 -
                                                              _sparkleCtrl
                                                                  .value),
                                                      child: Opacity(
                                                        opacity: 1 -
                                                            _sparkleCtrl.value,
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
                                        );
                                      },
                                      onWillAcceptWithDetails: (details) =>
                                          !_completed,
                                      onAcceptWithDetails: (details) =>
                                          _onAccept(details.data),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Draggable Cat on the other side
                            if (!_completed)
                              Expanded(
                                flex: 2,
                                child: Center(
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.topCenter,
                                    children: [
                                      _buildDraggableCat(),
                                      if (!_hasInteracted)
                                        Positioned(
                                          bottom: -58,
                                          child: DragHintArrow(
                                            visible: !_hasInteracted,
                                            pointDown: true,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showNextArrow) NextArrowButton(onTap: _showCompletionPopup),
          ],
        ),
      ),
    );
  }

  Widget _buildCatImage() {
    return Image.asset(
      _catPath,
      width: 100,
      height: 100,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 90,
          height: 90,
          decoration: const BoxDecoration(
            color: Colors.orangeAccent,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.pets, size: 50, color: Colors.white),
        );
      },
    );
  }

  Widget _buildDraggableCat() {
    final image = _buildCatImage();
    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: image,
    );

    return Draggable<String>(
      data: 'cat',
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      onDraggableCanceled: (_, __) => _onDragCanceled(),
      child: HoverFloat(amplitude: 4, child: card),
    );
  }
}
