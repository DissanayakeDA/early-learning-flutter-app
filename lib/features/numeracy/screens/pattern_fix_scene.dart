import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/wooden_button.dart';
import '../widgets/game_motion.dart';
import 'pattern_create_scene.dart';

class PatternFixScene extends StatefulWidget {
  const PatternFixScene({super.key});

  @override
  State<PatternFixScene> createState() => _PatternFixSceneState();
}

class _PatternFixSceneState extends State<PatternFixScene> with TickerProviderStateMixin {
  late final PatternFixAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  String _subtitle = 'කැඩුණු රටාවට අඩු දේ හරි තැනට දාමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';
  bool _showSparkle = false;

  final String _circlePath = 'assets/images/math-func/round1.png';
  final String _squarePath = 'assets/images/math-func/square1.png';
  final String _trianglePath = 'assets/images/math-func/triangle1.png';

  @override
  void initState() {
    super.initState();
    _attempt = PatternFixAttempt(
      activityId: 'NUM_45_PATTERN_FIX_001',
      ageBand: '4-5',
      zone: 'pattern_path',
      concept: 'pattern_fix',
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
    if (data == _squarePath) {
      _attempt.recordAction(true);
      setState(() {
        _completed = true;
        _subtitle = 'නියමයි! කැඩුණු රටාව හරි කළා. 🎉';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        _showSparkle = true;
      });
      _sparkleCtrl.forward(from: 0);
      _successCtrl.forward(from: 0);
      
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _showSparkle = false);
      });
    } else {
      _attempt.recordAction(false);
      setState(() {
        _subtitle = 'එකම රටාව දිගටම යන්න හරි හැඩය තෝරමු. 🤔';
      });
    }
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
                  'දැන් ඔයාගේම රටාවක් හදමු.',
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
                      MaterialPageRoute(builder: (_) => const PatternCreateScene()),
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
          GameAsset(
            'assets/images/math-func/flower-garden.svg', // Or .jpg
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.lightBlue[100]),
          ),
          Container(color: Colors.black.withOpacity(0.15)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                const Spacer(flex: 2),
                
                // Pattern Area
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.blueAccent, width: 4),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPatternItem(_circlePath),
                      _buildPatternItem(_squarePath),
                      _buildPatternItem(_circlePath),
                      _buildDropTarget(),
                      _buildPatternItem(_circlePath),
                      _buildPatternItem(_squarePath),
                    ],
                  ),
                ),
                
                const Spacer(flex: 1),
                
                // Draggable Options Area
                if (!_completed)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDraggableOption(_squarePath),
                      const SizedBox(width: 20),
                      _buildDraggableOption(_trianglePath),
                      const SizedBox(width: 20),
                      _buildDraggableOption(_circlePath),
                    ],
                  ),
                  
                const Spacer(flex: 2),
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

  Widget _buildPatternItem(String assetPath) {
    return Image.asset(
      assetPath,
      width: 50,
      height: 50,
      fit: BoxFit.contain,
    );
  }

  Widget _buildDropTarget() {
    return DragTarget<String>(
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: _completed ? Colors.transparent : (isHovering ? Colors.blue[100] : Colors.grey[200]),
            border: _completed 
                ? null 
                : Border.all(color: isHovering ? Colors.blue : Colors.grey, width: 2, style: BorderStyle.solid),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (_completed)
                _buildPatternItem(_squarePath)
              else if (!isHovering)
                const Text('?', style: TextStyle(fontSize: 24, color: Colors.black54)),
              
              if (_showSparkle)
                AnimatedBuilder(
                  animation: _sparkleCtrl,
                  builder: (context, child) {
                    return Positioned(
                      top: -20 * (1 - _sparkleCtrl.value),
                      child: Opacity(
                        opacity: 1 - _sparkleCtrl.value,
                        child: const Icon(Icons.star_rounded, color: Colors.amber, size: 40),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) => _onAccept(details.data),
    );
  }

  Widget _buildDraggableOption(String assetPath) {
    final image = Image.asset(
      assetPath,
      width: 70,
      height: 70,
      fit: BoxFit.contain,
    );
    
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.brown.withOpacity(0.5), width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: image,
    );

    return Draggable<String>(
      data: assetPath,
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      child: HoverFloat(amplitude: 3, child: card),
    );
  }
}
