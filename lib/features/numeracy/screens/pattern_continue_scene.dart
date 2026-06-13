import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/background_music.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import 'pattern_fix_scene.dart';

class PatternContinueScene extends StatefulWidget {
  const PatternContinueScene({super.key});

  @override
  State<PatternContinueScene> createState() => _PatternContinueSceneState();
}

class _PatternContinueSceneState extends State<PatternContinueScene> with TickerProviderStateMixin {
  final Stopwatch _stopwatch = Stopwatch()..start();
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
    BackgroundMusic.start();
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
    BackgroundMusic.stop();
    super.dispose();
  }

  void _onOptionSelected(String optionPath) {
    if (_completed) return;
    
    if (optionPath == _leafPath) {
      _attempt.recordAction(true);
      GameSounds.correct();
      setState(() {
        _completed = true;
        _subtitle = 'හරිම හොඳයි! රටාව සම්පූර්ණයි.';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward(from: 0);
      _bounceCtrl.forward(from: 0);
    } else {
      _attempt.recordAction(false);
      GameSounds.wrong();
      setState(() {
        _subtitle = 'තව වරක් බලමු. රටාව නැවත බලන්න.';
      });
    }
  }

  Future<void> _goToNextSubLevel() async {
    // Merge this sub-level's result with the rest of the pattern chain.
    final own = _attempt.toResult(_stopwatch.elapsed.inSeconds);
    final result = await Navigator.of(context).push<MathActivityResult?>(
      MaterialPageRoute(builder: (_) => const PatternFixScene()),
    );
    if (!context.mounted) return;
    Navigator.of(context).pop(own.merge(result));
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
                child: SharedNextButton(onPressed: _goToNextSubLevel),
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
