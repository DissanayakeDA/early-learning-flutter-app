import 'package:flutter/material.dart';

import '../models/activity_attempt.dart';
import '../widgets/background_music.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/game_motion.dart';
import 'position_between_leaves_scene.dart';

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
  late final Animation<double> _successAnim;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  String _subtitle = 'පූසා මේසය යටට දාන්න.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';
  bool _showSparkle = false;

  final String _catPath =
      'assets/images/math-func/cat.jpg'; // Or bunny if missing

  @override
  void initState() {
    super.initState();
    BackgroundMusic.start();
    _attempt = PositionAttempt(
      activityId: 'NUM_45_POS_UNDER_001',
      ageBand: '4-5',
      zone: 'position_direction',
      concept: 'spatial_awareness',
      targetPosition: 'under',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    BackgroundMusic.stop();
    super.dispose();
  }

  void _onAccept(String data) {
    _attempt.recordDrop(true);
    GameSounds.correct();
    setState(() {
      _completed = true;
      _subtitle = 'හරිම හොඳයි! පූසා මේසය යටයි.';
      _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      _showSparkle = true;
    });
    _sparkleCtrl.forward(from: 0);
    _successCtrl.forward(from: 0);

    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle = false);
    });
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.recordDrop(false);
    GameSounds.wrong();
    setState(() {
      _subtitle = 'තව වරක් උත්සාහ කරමු. යට කියන්නේ මේසයට පහළින්.';
    });
  }

  void _goToNextSubLevel() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PositionBetweenLeavesScene()),
    );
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
            errorBuilder: (_, __, ___) =>
                Container(color: Colors.lightGreen[200]),
          ),
          Container(color: Colors.white.withOpacity(0.3)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                Expanded(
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
                              Container(
                                width: 220,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: Colors.brown[600],
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        offset: Offset(0, 5))
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                            width: 20,
                                            height: 80,
                                            color: Colors.brown[800]),
                                        Container(
                                            width: 20,
                                            height: 80,
                                            color: Colors.brown[800]),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Drop Target (directly under the table)
                              DragTarget<String>(
                                builder:
                                    (context, candidateData, rejectedData) {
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
                                              ? Colors.blue.withOpacity(0.3)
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
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      clipBehavior: Clip.none,
                                      children: [
                                        if (_completed)
                                          _buildCatImage()
                                        else if (!isHovering)
                                          const Text('යට',
                                              style: TextStyle(
                                                  fontSize: 24,
                                                  color: Colors.black38,
                                                  fontWeight: FontWeight.bold)),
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
                          child: Center(child: _buildDraggableCat()),
                        ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_completed)
            Positioned(
              bottom: 24,
              right: 24,
              child: ScaleTransition(
                scale: _successAnim,
                child: SharedNextButton(onPressed: _goToNextSubLevel),
              ),
            ),
        ],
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
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.orange.withOpacity(0.5), width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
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
