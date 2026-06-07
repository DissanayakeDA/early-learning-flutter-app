import 'package:flutter/material.dart';

import '../models/activity_attempt.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/wooden_button.dart';
import '../widgets/game_motion.dart';

class PositionBetweenLeavesScene extends StatefulWidget {
  const PositionBetweenLeavesScene({super.key});

  @override
  State<PositionBetweenLeavesScene> createState() => _PositionBetweenLeavesSceneState();
}

class _PositionBetweenLeavesSceneState extends State<PositionBetweenLeavesScene> with TickerProviderStateMixin {
  late final PositionAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  String _subtitle = 'මල කොළ දෙක අතරට දාන්න.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';
  bool _showSparkle = false;

  final String _flowerPath = 'assets/images/math-func/flower-awake.jpg'; // or .png
  final String _leafPath = 'assets/images/math-func/leafy.png';

  @override
  void initState() {
    super.initState();
    _attempt = PositionAttempt(
      activityId: 'NUM_45_POS_BETWEEN_001',
      ageBand: '4-5',
      zone: 'position_direction',
      concept: 'spatial_awareness',
      targetPosition: 'between',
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
      _subtitle = 'හරිම හොඳයි! මල කොළ දෙක අතරයි. 🎉';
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
      _subtitle = 'තව වරක් බලමු. මල කොළ දෙක අතරට දාමු. 🤔';
    });
  }

  void _showCompletionPopup() {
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
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.shield, color: Colors.green, size: 100),
                    const Icon(Icons.place, color: Colors.white, size: 50),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Place Finder!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4A2F1D),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'නියමයි! ඔයා තැන් හරිම හොඳින් හඳුනගත්තා.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF795548),
                  ),
                ),
                const SizedBox(height: 32),
                WoodenButton(
                  text: 'අවසන් කරමු',
                  fontSize: 28,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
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
          Image.asset(
            'assets/images/math-func/picnic-background.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.lightGreen[200]),
          ),
          Container(color: Colors.white.withOpacity(0.3)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Left Leaf
                      Positioned(
                        left: MediaQuery.of(context).size.width * 0.15,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          decoration: BoxDecoration(
                            boxShadow: _completed ? [const BoxShadow(color: Colors.greenAccent, blurRadius: 20)] : [],
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: _buildLeafImage(),
                        ),
                      ),
                      
                      // Right Leaf
                      Positioned(
                        right: MediaQuery.of(context).size.width * 0.15,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          decoration: BoxDecoration(
                            boxShadow: _completed ? [const BoxShadow(color: Colors.greenAccent, blurRadius: 20)] : [],
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Transform.scale(
                            scaleX: -1, // flip horizontally
                            child: _buildLeafImage(),
                          ),
                        ),
                      ),
                      
                      // Drop Target (Between the leaves)
                      Positioned(
                        child: DragTarget<String>(
                          builder: (context, candidateData, rejectedData) {
                            final bool isHovering = candidateData.isNotEmpty;
                            return Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                color: _completed ? Colors.transparent : (isHovering ? Colors.pink.withOpacity(0.2) : Colors.transparent),
                                border: _completed 
                                    ? null 
                                    : Border.all(color: isHovering ? Colors.pink : Colors.pink.withOpacity(0.3), width: 4, style: BorderStyle.solid),
                                borderRadius: BorderRadius.circular(70),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  if (_completed)
                                    _buildFlowerImage()
                                  else if (!isHovering)
                                    const Text('අතර', style: TextStyle(fontSize: 24, color: Colors.black38, fontWeight: FontWeight.bold)),
                                  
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
                
                // Draggable Flower at the bottom
                if (!_completed)
                  Container(
                    margin: const EdgeInsets.only(bottom: 40),
                    child: _buildDraggableFlower(),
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
                child: SharedNextButton(onPressed: _showCompletionPopup),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLeafImage() {
    return Image.asset(
      _leafPath,
      width: 150,
      height: 150,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.eco, size: 120, color: Colors.green);
      },
    );
  }

  Widget _buildFlowerImage() {
    return Image.asset(
      _flowerPath,
      width: 100,
      height: 100,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.local_florist, size: 100, color: Colors.pinkAccent);
      },
    );
  }

  Widget _buildDraggableFlower() {
    final image = _buildFlowerImage();
    
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.pink.withOpacity(0.5), width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: image,
    );

    return Draggable<String>(
      data: 'flower',
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      onDraggableCanceled: (_, __) => _onDragCanceled(),
      child: HoverFloat(amplitude: 4, child: card),
    );
  }
}
