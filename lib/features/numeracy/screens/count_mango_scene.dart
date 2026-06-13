import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../widgets/background_music.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/wooden_button.dart';
import '../widgets/tap_count_bubble.dart';
import '../widgets/game_motion.dart';
import 'match_number_basket_scene.dart';

class CountMangoScene extends StatefulWidget {
  const CountMangoScene({super.key});

  @override
  State<CountMangoScene> createState() => _CountMangoSceneState();
}

class _CountMangoSceneState extends State<CountMangoScene> with TickerProviderStateMixin {
  final int _correctCount = 7;
  String _subtitle = 'අඹ ගණන් කරමු. අඹ කීයක් තියෙනවාද?';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';
  bool _completed = false;

  final Stopwatch _stopwatch = Stopwatch()..start();
  late final CountAttempt _attempt;
  final List<bool> _tappedMangoes = List.generate(7, (_) => false);
  final List<int?> _countBubble = List.generate(7, (_) => null);
  int _tapCount = 0;

  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;

  @override
  void initState() {
    super.initState();
    BackgroundMusic.start();
    _attempt = CountAttempt(
      activityId: 'NUM_45_COUNT_MANGO_001',
      ageBand: '4-5',
      zone: 'counting_garden',
      concept: 'counting_1_to_10',
      correctAnswer: _correctCount,
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    BackgroundMusic.stop();
    super.dispose();
  }

  void _onMangoTapped(int index) {
    if (_completed) return;
    if (_tappedMangoes[index]) return;
    _tapCount++;
    GameSounds.tap();
    setState(() {
      _tappedMangoes[index] = true;
      _countBubble[index] = _tapCount;
      _subtitle = 'හරි! $_tapCount ක් ගණන් කළා. දිගටම කරමු!';
    });
    _attempt.recordTap();
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) setState(() => _countBubble[index] = null);
    });
  }

  void _onAnswerSelected(int answer) {
    if (_completed) return;
    
    _attempt.recordAnswer(answer);

    if (answer == _correctCount) {
      GameSounds.correct();
      setState(() {
        _completed = true;
        _subtitle = 'හරිම හොඳයි! අඹ හතයි.';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward();
    } else {
      GameSounds.wrong();
      setState(() {
        _subtitle = 'තව වරක් ගණන් කරමු.';
      });
    }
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
            errorBuilder: (_, __, ___) => Container(color: Colors.lightGreen[100]),
          ),
          Container(color: Colors.black.withOpacity(0.1)),
          SafeArea(
            child: OrientationBuilder(
              builder: (context, orientation) {
                return Column(
                  children: [
                    const SizedBox(height: 16),
                    Flexible(
                      child: MascotGuide(
                        text: _subtitle,
                        imageAsset: _mascotAsset,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      flex: 3,
                      child: Center(
                        child: _buildMangoTreeArea(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildAnswerButtons(),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ),
          if (_completed)
            Positioned(
              bottom: 24,
              right: 24,
              child: ScaleTransition(
                scale: _successAnim,
                child: SharedNextButton(
                  onPressed: () async {
                    // Snapshot this scene's own result before pushing the next
                    // scene in the chain, then merge the two so the level's
                    // analytics include both halves' wrong attempts and time.
                    final own = _attempt.toResult(_stopwatch.elapsed.inSeconds);
                    final result = await Navigator.of(context)
                        .push<MathActivityResult?>(
                      MaterialPageRoute(builder: (_) => const MatchNumberBasketScene()),
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pop(own.merge(result));
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMangoTreeArea() {
    // We position 7 mangoes semi-randomly but bounded
    // A simple grid or Wrap can also work. Wrap looks organic enough if styled well.
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 24,
        children: List.generate(_correctCount, (index) {
          return _InteractiveMango(
            isTapped: _tappedMangoes[index],
            bubbleCount: _countBubble[index],
            hoverDelay: Duration(milliseconds: index * 180),
            onTap: () => _onMangoTapped(index),
          );
        }),
      ),
    );
  }

  Widget _buildAnswerButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildOption(5),
        const SizedBox(width: 24),
        _buildOption(7),
        const SizedBox(width: 24),
        _buildOption(9),
      ],
    );
  }

  Widget _buildOption(int value) {
    return IgnorePointer(
      ignoring: _completed,
      child: Opacity(
        opacity: _completed && value != _correctCount ? 0.3 : 1.0,
        child: WoodenButton(
          text: value.toString(),
          width: 80,
          fontSize: 36,
          onTap: () => _onAnswerSelected(value),
        ),
      ),
    );
  }


}

class _InteractiveMango extends StatefulWidget {
  final bool isTapped;
  final int? bubbleCount;
  final Duration hoverDelay;
  final VoidCallback onTap;

  const _InteractiveMango({
    required this.isTapped,
    required this.onTap,
    this.bubbleCount,
    this.hoverDelay = Duration.zero,
  });

  @override
  State<_InteractiveMango> createState() => _InteractiveMangoState();
}

class _InteractiveMangoState extends State<_InteractiveMango> with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant _InteractiveMango oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isTapped && !oldWidget.isTapped) {
      _bounceCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _bounceAnim,
        builder: (context, child) {
          return Transform.scale(
            scale: _bounceAnim.value,
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            HoverFloat(
              delay: widget.hoverDelay,
              amplitude: widget.isTapped ? 0 : 4,
              child: Image.asset(
                'assets/images/math-func/mango.png',
                width: 80,
                height: 80,
                fit: BoxFit.contain,
              ),
            ),
            if (widget.bubbleCount != null)
              Positioned(
                top: -34,
                child: TapCountBubble(
                  key: ValueKey('mango-bubble-${widget.bubbleCount}'),
                  count: widget.bubbleCount!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
