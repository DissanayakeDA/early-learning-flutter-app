import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/wooden_button.dart';
import '../widgets/game_motion.dart';
import 'position_between_leaves_scene.dart';

class PositionUnderTableScene extends StatefulWidget {
  const PositionUnderTableScene({super.key});

  @override
  State<PositionUnderTableScene> createState() => _PositionUnderTableSceneState();
}

class _PositionUnderTableSceneState extends State<PositionUnderTableScene> with TickerProviderStateMixin {
  late final PositionAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  String _subtitle = 'පූසා මේසය යටට දාන්න.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';
  bool _showSparkle = false;

  final String _catPath = 'assets/images/math-func/cat.jpg'; // Or bunny if missing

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
    _successCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
    _sparkleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAccept(String data) {
    _attempt.recordDrop(true);
    setState(() {
      _completed = true;
      _subtitle = 'හරිම හොඳයි! පූසා මේසය යටයි. 🎉';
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
    setState(() {
      _subtitle = 'තව වරක් උත්සාහ කරමු. යට කියන්නේ මේසයට පහළින්. 🤔';
    });
  }

  void _showTransitionPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars_rounded, color: Colors.amber, size: 80),
                const SizedBox(height: 16),
                const Text(
                  'නියමයි!',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4A2F1D),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'දැන් මල කොළ දෙක අතරට දාමු.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF795548),
                  ),
                ),
                const SizedBox(height: 32),
                WoodenButton(
                  text: 'ආරම්භ කරමු',
                  fontSize: 28,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const PositionBetweenLeavesScene()),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          GameAsset(
            'assets/images/math-func/flower-garden.svg', // Or classroom
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.lightGreen[100]),
          ),
          Container(color: Colors.white.withOpacity(0.4)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // The Table
                      Align(
                        alignment: const Alignment(0, -0.6), // Upper part of the stack
                        child: Container(
                          width: 250,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.brown[600],
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(width: 20, height: 80, color: Colors.brown[800]),
                                  Container(width: 20, height: 80, color: Colors.brown[800]),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                      
                      // Drop Target (Under the table)
                      Align(
                        alignment: const Alignment(0, 0.5), // Lower part of the stack, under the table visual
                        child: DragTarget<String>(
                          builder: (context, candidateData, rejectedData) {
                            final bool isHovering = candidateData.isNotEmpty;
                            return Container(
                              width: 180,
                              height: 100,
                              decoration: BoxDecoration(
                                color: _completed ? Colors.transparent : (isHovering ? Colors.blue.withOpacity(0.3) : Colors.transparent),
                                border: _completed 
                                    ? null 
                                    : Border.all(color: isHovering ? Colors.blue : Colors.blue.withOpacity(0.3), width: 4, style: BorderStyle.solid),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  if (_completed)
                                    _buildCatImage()
                                  else if (!isHovering)
                                    const Text('යට', style: TextStyle(fontSize: 24, color: Colors.black38, fontWeight: FontWeight.bold)),
                                  
                                  if (_showSparkle)
                                    AnimatedBuilder(
                                      animation: _sparkleCtrl,
                                      builder: (context, child) {
                                        return Positioned(
                                          top: -20 * (1 - _sparkleCtrl.value),
                                          child: Opacity(
                                            opacity: 1 - _sparkleCtrl.value,
                                            child: const Icon(Icons.star_rounded, color: Colors.amber, size: 60),
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            );
                          },
                          onWillAcceptWithDetails: (details) => !_completed,
                          onAcceptWithDetails: (details) => _onAccept(details.data),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Draggable Cat at the bottom
                if (!_completed)
                  Container(
                    margin: const EdgeInsets.only(bottom: 40),
                    child: _buildDraggableCat(),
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
                child: SharedNextButton(onPressed: _showTransitionPopup),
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
