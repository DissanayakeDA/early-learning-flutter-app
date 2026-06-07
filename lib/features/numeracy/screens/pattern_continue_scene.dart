import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/wooden_button.dart';
import 'pattern_fix_scene.dart';

class PatternContinueScene extends StatefulWidget {
  const PatternContinueScene({super.key});

  @override
  State<PatternContinueScene> createState() => _PatternContinueSceneState();
}

class _PatternContinueSceneState extends State<PatternContinueScene> with TickerProviderStateMixin {
  late final PatternContinueAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _bounceCtrl;

  bool _completed = false;
  String _subtitle = 'රටාව බලලා ඊළඟට එන දේ තෝරන්න.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';

  // AB pattern: leaf, flower, leaf, flower, leaf.
  final String _leafPath = 'assets/images/math-func/leafy.png';
  final String _flowerPath = 'assets/images/math-func/flower-awake.jpg';
  final String _starPath = 'assets/images/math-func/seed.jpg'; // Using seed as the "star/other" option

  @override
  void initState() {
    super.initState();
    _attempt = PatternContinueAttempt(
      activityId: 'NUM_45_PATTERN_CONTINUE_001',
      ageBand: '4-5',
      zone: 'pattern_path',
      concept: 'pattern_continue',
    );
    _successCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
    
    _bounceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  void _onOptionSelected(String optionPath) {
    if (_completed) return;
    
    if (optionPath == _leafPath) {
      _attempt.recordAction(true);
      setState(() {
        _completed = true;
        _subtitle = 'හරිම හොඳයි! රටාව සම්පූර්ණයි. 🎉';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward(from: 0);
      _bounceCtrl.forward(from: 0);
    } else {
      _attempt.recordAction(false);
      setState(() {
        _subtitle = 'තව වරක් බලමු. රටාව නැවත බලන්න. 🤔';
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
                  'දැන් කැඩුණු රටාව හදමු.',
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
                      MaterialPageRoute(builder: (_) => const PatternFixScene()),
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
            errorBuilder: (_, __, ___) => Container(color: Colors.lightGreen[100]),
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
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.green, width: 4),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPatternItem(_leafPath),
                      _buildPatternItem(_flowerPath),
                      _buildPatternItem(_leafPath),
                      _buildPatternItem(_flowerPath),
                      if (_completed)
                        AnimatedBuilder(
                          animation: _bounceCtrl,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, -20 * (1 - _bounceCtrl.value)),
                              child: _buildPatternItem(_leafPath),
                            );
                          },
                        )
                      else
                        _buildEmptySlot(),
                    ],
                  ),
                ),
                
                const Spacer(flex: 1),
                
                // Options Area
                if (!_completed)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildOption(_leafPath),
                      const SizedBox(width: 24),
                      _buildOption(_flowerPath),
                      const SizedBox(width: 24),
                      _buildOption(_starPath),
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
      width: 60,
      height: 60,
      fit: BoxFit.contain,
    );
  }

  Widget _buildEmptySlot() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey, width: 2, style: BorderStyle.solid),
      ),
      child: const Center(
        child: Text('?', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black54)),
      ),
    );
  }

  Widget _buildOption(String assetPath) {
    return GestureDetector(
      onTap: () => _onOptionSelected(assetPath),
      child: Container(
        width: 90,
        height: 90,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.brown.withOpacity(0.5), width: 3),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
