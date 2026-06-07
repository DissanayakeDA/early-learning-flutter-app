import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/wooden_button.dart';
import '../widgets/game_motion.dart';

class PatternCreateScene extends StatefulWidget {
  const PatternCreateScene({super.key});

  @override
  State<PatternCreateScene> createState() => _PatternCreateSceneState();
}

class _PatternCreateSceneState extends State<PatternCreateScene> with TickerProviderStateMixin {
  late final PatternCreateAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  String _subtitle = 'දේවල් තෝරලා ඔයාගේම රටාවක් හදමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';
  bool _showSparkle = false;
  int _mistakes = 0;

  final String _mangoPath = 'assets/images/math-func/mango.png';
  final String _bananaPath = 'assets/images/math-func/banana.png';

  final List<String?> _slots = [null, null, null, null];

  @override
  void initState() {
    super.initState();
    _attempt = PatternCreateAttempt(
      activityId: 'NUM_45_PATTERN_CREATE_001',
      ageBand: '4-5',
      zone: 'pattern_path',
      concept: 'pattern_create',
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

  void _onAccept(int index, String data) {
    if (_completed) return;

    setState(() {
      _slots[index] = data;
    });

    _checkPattern();
  }
  
  void _removeSlot(int index) {
    if (_completed) return;
    setState(() {
      _slots[index] = null;
    });
  }

  void _checkPattern() {
    // If all 4 slots are filled
    if (_slots.every((slot) => slot != null)) {
      // Check if it's an AB pattern
      bool isAB1 = _slots[0] == _mangoPath && _slots[1] == _bananaPath && _slots[2] == _mangoPath && _slots[3] == _bananaPath;
      bool isAB2 = _slots[0] == _bananaPath && _slots[1] == _mangoPath && _slots[2] == _bananaPath && _slots[3] == _mangoPath;

      if (isAB1 || isAB2) {
        _attempt.recordCompletion(_mistakes);
        setState(() {
          _completed = true;
          _subtitle = 'හරිම හොඳයි! ඔයා ලස්සන රටාවක් හැදුවා. 🎉';
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
          _showSparkle = true;
        });
        _sparkleCtrl.forward(from: 0);
        _successCtrl.forward(from: 0);
        
        Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted) setState(() => _showSparkle = false);
        });
      } else {
        _mistakes++;
        setState(() {
          _subtitle = 'මේක රටාවක් නෙවෙයි. එකක් ඇර එකක් තියමු. 🤔';
        });
      }
    } else {
      // Not full yet
      setState(() {
        _subtitle = 'ඉතුරු තැන්වලටත් දේවල් දාමු.';
      });
    }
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
                    const Icon(Icons.shield, color: Colors.blueAccent, size: 100),
                    const Icon(Icons.star, color: Colors.amber, size: 50),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pattern Builder!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4A2F1D),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'නියමයි! ඔයා රටා මාවත සම්පූර්ණ කළා.',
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
          GameAsset(
            'assets/images/math-func/flower-garden.svg', // Or .jpg
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.orange[100]),
          ),
          Container(color: Colors.black.withOpacity(0.15)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                const Spacer(flex: 2),
                
                // Slots Area
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.orangeAccent, width: 4),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(4, (index) => _buildDropSlot(index)),
                  ),
                ),
                
                const Spacer(flex: 1),
                
                // Draggable Options Area
                if (!_completed)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDraggableSource(_mangoPath),
                      const SizedBox(width: 40),
                      _buildDraggableSource(_bananaPath),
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
                child: SharedNextButton(onPressed: _showCompletionPopup),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropSlot(int index) {
    final slotContent = _slots[index];

    return DragTarget<String>(
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return GestureDetector(
          onTap: () => _removeSlot(index), // Tap to remove if they made a mistake
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: slotContent != null ? Colors.transparent : (isHovering ? Colors.orange[100] : Colors.grey[200]),
              border: slotContent != null 
                  ? null 
                  : Border.all(color: isHovering ? Colors.orange : Colors.grey, width: 2, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (slotContent != null)
                  Image.asset(slotContent, width: 60, height: 60, fit: BoxFit.contain)
                else if (!isHovering)
                  const Text('+', style: TextStyle(fontSize: 32, color: Colors.black38)),
                
                if (_showSparkle && slotContent != null)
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
          ),
        );
      },
      onWillAcceptWithDetails: (details) => !_completed,
      onAcceptWithDetails: (details) => _onAccept(index, details.data),
    );
  }

  Widget _buildDraggableSource(String assetPath) {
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
      childWhenDragging: Opacity(opacity: 0.5, child: card),
      child: HoverFloat(amplitude: 3, child: card),
    );
  }
}
