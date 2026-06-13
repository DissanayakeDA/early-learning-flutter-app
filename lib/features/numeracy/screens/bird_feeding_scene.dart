import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/background_music.dart';
import '../widgets/bird_target.dart';
import '../widgets/draggable_seed.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';

class BirdFeedingScene extends StatefulWidget {
  const BirdFeedingScene({super.key});

  @override
  State<BirdFeedingScene> createState() => _BirdFeedingSceneState();
}

class _BirdFeedingSceneState extends State<BirdFeedingScene>
    with TickerProviderStateMixin {
  static const int _count = 3;

  final List<bool> _birdFed = List.filled(_count, false);
  final List<bool> _seedPlaced = List.filled(_count, false);

  late final BirdFeedingAttempt _attempt;
  final Stopwatch _stopwatch = Stopwatch();
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _celebrationCtrl;

  bool _completed = false;
  bool _celebrating = false;
  String _subtitle = 'එක් කුරුල්ලෙකුට එක් බීජයක් දෙමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';

  @override
  void initState() {
    super.initState();
    BackgroundMusic.start();
    _stopwatch.start();
    _attempt = BirdFeedingAttempt(
      activityId: 'NUM_FEED_BIRDS_001',
      ageBand: '3-4',
      concept: 'one_to_one_correspondence',
      totalBirds: _count,
      totalSeeds: _count,
    );
    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _celebrationCtrl.dispose();
    BackgroundMusic.stop();
    super.dispose();
  }

  MathActivityResult _buildResult() {
    if (_stopwatch.isRunning) _stopwatch.stop();
    // One "try" per wrong drop plus the successful completion; fails are the
    // wrong drops the child made before getting it right.
    return MathActivityResult(
      tries: _attempt.wrongDrops + 1,
      fails: _attempt.wrongDrops,
      durationSeconds: _stopwatch.elapsed.inSeconds,
      status: _attempt.status,
    );
  }

  void _onNextPressed() {
    if (_celebrating) return;
    setState(() => _celebrating = true);
    _celebrationCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) Navigator.of(context).pop(_buildResult());
    });
  }

  void _onBirdFed(int birdIndex, int seedIndex) {
    if (_birdFed[birdIndex] || _seedPlaced[seedIndex]) return;
    GameSounds.correct();
    setState(() {
      _birdFed[birdIndex] = true;
      _seedPlaced[seedIndex] = true;
      _attempt.correctDrops++;
      _subtitle = 'හොඳයි! දිගටම කරමු.';
    });

    if (_attempt.correctDrops == _count) {
      _attempt.recordCompletion();
      _stopwatch.stop();
      setState(() {
        _completed = true;
        _subtitle = 'හරිම හොඳයි! කුරුල්ලන් තුන්දෙනාටම බීජ ලැබුණා.';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward(from: 0);
    }
  }

  void _onSeedDropFailed() {
    if (_completed) return;
    _attempt.wrongDrops++;
    GameSounds.wrong();
    setState(() {
      _subtitle = 'බීජය කුරුල්ලා ළඟට දාමු.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameAsset(
            'assets/images/math-func/bird-garden.svg',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withOpacity(0.16)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                MascotGuide(
                  text: _subtitle,
                  imageAsset: _mascotAsset,
                ),
                const Spacer(),
                _buildBranchWithBirds(),
                const Spacer(),
                if (!_completed) _buildSeedRow(),
                const SizedBox(height: 28),
              ],
            ),
          ),
          if (_celebrating) _buildSuccessOverlay(),
          if (_completed)
            Positioned(
              bottom: 24,
              right: 24,
              child: ScaleTransition(
                scale: _successAnim,
                child: SharedNextButton(onPressed: _onNextPressed),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBranchWithBirds() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(_count, (i) => BirdTarget(
        birdIndex: i,
        isFed: _birdFed[i],
        onFed: _onBirdFed,
      )),
    );
  }

  Widget _buildSeedRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_count, (i) {
          if (_seedPlaced[i]) {
            return const SizedBox(width: 72, height: 72);
          }
          return DraggableSeed(
            key: ValueKey('seed_$i'),
            seedIndex: i,
            onDragFailed: _onSeedDropFailed,
          );
        }),
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _celebrationCtrl,
        builder: (context, _) {
          final t = _celebrationCtrl.value;
          final opacity =
              (t < 0.55 ? t / 0.55 : (1 - t) / 0.45).clamp(0.0, 1.0);
          return Opacity(
            opacity: opacity,
            child: Stack(
              children: const [
                _StarParticle(top: 0.14, left: 0.08, emoji: '⭐'),
                _StarParticle(top: 0.10, left: 0.78, emoji: '🌟'),
                _StarParticle(top: 0.22, left: 0.48, emoji: '✨'),
                _StarParticle(top: 0.32, left: 0.18, emoji: '⭐'),
                _StarParticle(top: 0.28, left: 0.72, emoji: '🌟'),
                _StarParticle(top: 0.18, left: 0.30, emoji: '✨'),
                _StarParticle(top: 0.38, left: 0.60, emoji: '⭐'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StarParticle extends StatelessWidget {
  const _StarParticle({
    required this.top,
    required this.left,
    required this.emoji,
  });

  final double top;
  final double left;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Positioned(
      top: size.height * top,
      left: size.width * left,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}
