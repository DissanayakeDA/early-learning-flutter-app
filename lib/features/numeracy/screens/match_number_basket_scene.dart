import 'package:flutter/material.dart';

import '../models/activity_attempt.dart';
import '../widgets/background_music.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import '../widgets/game_motion.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';

const Color _kThemeColor = Color(0xFFCE93D8);

class MatchNumberBasketScene extends StatefulWidget {
  const MatchNumberBasketScene({super.key});

  @override
  State<MatchNumberBasketScene> createState() => _MatchNumberBasketSceneState();
}

class _MatchNumberBasketSceneState extends State<MatchNumberBasketScene> with TickerProviderStateMixin {
  final int _targetNumber = 5;
  final List<int> _basketCounts = [3, 5, 7];
  
  String _subtitle = 'අංක 5 ගැලපෙන කූඩයට දාමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _completed = false;

  late final MatchNumberAttempt _attempt;

  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;

  @override
  void initState() {
    super.initState();
    BackgroundMusic.start();
    _attempt = MatchNumberAttempt(
      activityId: 'NUM_45_MATCH_NUMBER_BASKET_001',
      previousActivityId: 'NUM_45_COUNT_MANGO_001',
      ageBand: '4-5',
      zone: 'counting_garden',
      concept: 'number_quantity_matching',
      numberCard: _targetNumber,
      basketCounts: _basketCounts,
      correctBasketCount: _targetNumber,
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

  void _onBasketAccept(int basketCount) {
    if (_completed) return;
    
    _attempt.recordDrop(basketCount);

    if (basketCount == _targetNumber) {
      GameSounds.correct();
      setState(() {
        _completed = true;
        _subtitle = 'හරිම හොඳයි! අංක $_targetNumber කෙසෙල් ${_targetNumber}කට ගැලපෙනවා.';
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward();
    } else {
      GameSounds.wrong();
      setState(() {
        _subtitle = 'තව වරක් ගණන් කරමු. කෙසෙල් $_targetNumber තියෙන කූඩය තෝරන්න.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg4.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(
                    title: '🍌 අංකයට ගැලපෙමු',
                    accentColor: _kThemeColor,
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: MascotGuide(
                      text: _subtitle,
                      imageAsset: _mascotAsset,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Draggable card area
                  if (!_completed)
                    SizedBox(
                      height: 140,
                      child: Center(
                        child: Draggable<int>(
                          data: _targetNumber,
                          feedback: DragLiftFeedback(child: _buildNumberCard(isDragging: true)),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: _buildNumberCard(),
                          ),
                          child: HoverFloat(amplitude: 4, child: _buildNumberCard()),
                        ),
                      ),
                    ),
                  if (_completed) const SizedBox(height: 140), // Placeholder to keep layout stable

                  const SizedBox(height: 40),
                  // Baskets area
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: _basketCounts.map((count) {
                            return _buildBananaBasket(count);
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            if (_completed)
              Positioned(
                bottom: 24,
                right: 24,
                child: ScaleTransition(
                  scale: _successAnim,
                  child: SharedNextButton(onPressed: () => Navigator.of(context).pop(true)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberCard({bool isDragging = false}) {
    return Material(
      color: Colors.transparent,
      child: Transform.rotate(
        angle: isDragging ? 0.05 : 0.0,
        child: Container(
          width: 100,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF4A2F1D), width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDragging ? 0.3 : 0.15),
                blurRadius: isDragging ? 16 : 8,
                offset: Offset(0, isDragging ? 8 : 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '$_targetNumber',
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A2F1D),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBananaBasket(int bananaCount) {
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data == _targetNumber,
      onAcceptWithDetails: (details) {
        _onBasketAccept(bananaCount);
      },
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        final bool isMatched = _completed && bananaCount == _targetNumber;

        return _AnimatedBasket(
          bananaCount: bananaCount,
          isHovering: isHovering,
          isMatched: isMatched,
        );
      },
    );
  }
}

class _AnimatedBasket extends StatefulWidget {
  final int bananaCount;
  final bool isHovering;
  final bool isMatched;

  const _AnimatedBasket({
    required this.bananaCount,
    required this.isHovering,
    required this.isMatched,
  });

  @override
  State<_AnimatedBasket> createState() => _AnimatedBasketState();
}

class _AnimatedBasketState extends State<_AnimatedBasket> with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bounceAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant _AnimatedBasket oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isMatched && widget.isMatched) {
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
    return AnimatedBuilder(
      animation: _bounceAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isHovering ? 1.1 : _bounceAnim.value,
          child: child,
        );
      },
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // The basket container
          Container(
            width: 140,
            height: 120,
            decoration: BoxDecoration(
              color: widget.isHovering ? Colors.yellow.withOpacity(0.3) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // Basket image
                Image.asset(
                  'assets/images/math-func/basket.png',
                  width: 140,
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    width: 140, height: 80, color: Colors.orange[200],
                    alignment: Alignment.center,
                    child: const Text('Basket', style: TextStyle(color: Colors.brown)),
                  ),
                ),
                // Bananas stacked inside/above basket
                Positioned(
                  bottom: 40,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: -10, // overlap slightly
                    children: List.generate(widget.bananaCount, (index) {
                      return Image.asset(
                        'assets/images/math-func/banana.png',
                        width: 40,
                        height: 40,
                        errorBuilder: (_, __, ___) => const Icon(Icons.star, color: Colors.yellow),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          if (widget.isMatched)
            const Positioned(
              top: -20,
              child: Icon(
                Icons.check_circle,
                color: Colors.greenAccent,
                size: 48,
                shadows: [Shadow(color: Colors.black26, blurRadius: 8)],
              ),
            ),
        ],
      ),
    );
  }
}
