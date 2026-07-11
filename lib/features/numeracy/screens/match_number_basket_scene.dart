import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/game_motion.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFFE8A735);

/// Distinct background tint per basket row so each of the 3 answer zones
/// reads as a separate option even without the divider lines.
const List<Color> _kZoneColors = [
  Color(0xFFFFE8C2),
  Color(0xFFD9F0E3),
  Color(0xFFE3E0FF),
];

const _kIntroSubtitle = LocalizedText(
  'අංක 5 ගැලපෙන කූඩයට දාමු.',
  ta: 'எண் 5 பொருந்தும் கூடையில் வையுங்கள்.',
  en: 'Put in the basket matching number 5.',
);
const _kHeaderTitle = LocalizedText(
  '🍌 අංකයට ගැලපෙමු',
  ta: '🍌 எண்ணுடன் பொருத்துவோம்',
  en: '🍌 Match the Number',
);

class MatchNumberBasketScene extends StatefulWidget {
  const MatchNumberBasketScene({super.key});

  @override
  State<MatchNumberBasketScene> createState() => _MatchNumberBasketSceneState();
}

class _MatchNumberBasketSceneState extends State<MatchNumberBasketScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  final int _targetNumber = 5;
  final List<int> _basketCounts = [3, 5, 7];

  String _subtitle = _kIntroSubtitle.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _completed = false;
  bool _hasInteracted = false;
  

  late final MatchNumberAttempt _attempt;

  late final AnimationController _successCtrl;
  final GlobalKey _numberCardKey = GlobalKey();
  final GlobalKey _correctBasketKey = GlobalKey();

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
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

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.matchNumberQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    super.dispose();
  }

  void _onBasketAccept(int basketCount) {
    if (_completed) return;

    _hasInteracted = true;
    _attempt.recordDrop(basketCount);

    if (basketCount == _targetNumber) {
      GameSounds.correct();
      setState(() {
        _completed = true;
        _subtitle = LocalizedText(
          'හරිම හොඳයි! අංක $_targetNumber කෙසෙල් ${_targetNumber}කට ගැලපෙනවා.',
          ta: 'மிகவும் நன்று! எண் $_targetNumber ${_targetNumber} வாழைப்பழங்களுடன் பொருந்துகிறது.',
          en: 'Very good! Number $_targetNumber matches $_targetNumber bananas.',
        ).current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward();
      MathDub.matchNumberEnd();
      _autoShowCompletion();
    } else {
      GameSounds.wrong();
      setState(() {
        _subtitle = LocalizedText(
          'තව වරක් ගණන් කරමු. කෙසෙල් $_targetNumber තියෙන කූඩය තෝරන්න.',
          ta: 'மீண்டும் எண்ணுவோம். $_targetNumber வாழைப்பழங்கள் உள்ள கூடையைத் தேர்ந்தெடுங்கள்.',
          en: "Let's count again. Choose the basket with $_targetNumber.",
        ).current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.matchNumberWrong();
    }
  }

  void _showCompletionPopup() {
    
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
      },
    );
  }

  void _onReplay() {
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _completed = false;
      _hasInteracted = false;
      
      _attempt.attempts = 0;
      _attempt.wrongDrops = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kIntroSubtitle.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
  }

  @override
  
  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _autoShowCompletion() async {
    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _showCompletionPopup();
    }
  }
Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg4.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(isDisabled: voiceActive || _completed,
                    title: _kHeaderTitle.current,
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
                          key: _numberCardKey,
                          data: _targetNumber,
                          feedback: DragLiftFeedback(
                              child: _buildNumberCard(isDragging: true)),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: _buildNumberCard(),
                          ),
                          child: HoverFloat(
                              amplitude: 4, child: _buildNumberCard()),
                        ),
                      ),
                    ),
                  if (_completed)
                    const SizedBox(
                        height: 140), // Placeholder to keep layout stable

                  const SizedBox(height: 40),
                  // Baskets area
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 12),
                        onReplayVoice: () => MathDub.matchNumberQuiz(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < _basketCounts.length; i++) ...[
                              if (i > 0)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 12),
                                  child: Divider(
                                    color: _kThemeColor.withOpacity(0.35),
                                    thickness: 2,
                                    height: 2,
                                  ),
                                ),
                              _buildBananaBasket(_basketCounts[i], i),
                            ],
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  const SizedBox(height: 24),
                ],
              ),
            )),
            
            DragPathHint(
              fromKey: _numberCardKey,
              toKey: _correctBasketKey,
              visible: !_completed &&
                  _introVoiceEnded &&
                  !MathDub.isQuizSpeaking.value &&
                  !_hasInteracted,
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

  Widget _buildBananaBasket(int bananaCount, int index) {
    return DragTarget<int>(
      key: bananaCount == _targetNumber ? _correctBasketKey : null,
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
          zoneColor: _kZoneColors[index % _kZoneColors.length],
        );
      },
    );
  }
}

class _AnimatedBasket extends StatefulWidget {
  final int bananaCount;
  final bool isHovering;
  final bool isMatched;
  final Color zoneColor;

  const _AnimatedBasket({
    required this.bananaCount,
    required this.isHovering,
    required this.isMatched,
    required this.zoneColor,
  });

  @override
  State<_AnimatedBasket> createState() => _AnimatedBasketState();
}

class _AnimatedBasketState extends State<_AnimatedBasket>
    with SingleTickerProviderStateMixin {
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
    const double basketW = 90.0;
    final double bananaSz = widget.bananaCount > 5 ? 40.0 : 48.0;

    return AnimatedBuilder(
      animation: _bounceAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isHovering ? 1.1 : _bounceAnim.value,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: widget.isHovering
              ? Colors.yellow.withOpacity(0.4)
              : widget.zoneColor.withOpacity(0.55),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isHovering
                ? Colors.amber
                : widget.zoneColor.withOpacity(0.9),
            width: widget.isHovering ? 2.5 : 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Image(image: AppAssets.image(
                  'assets/images/math-func/basket.png'),
                  width: basketW,
                  height: basketW * 0.7,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    width: basketW,
                    height: basketW * 0.6,
                    color: Colors.orange[200],
                    alignment: Alignment.center,
                    child: const Text('Basket',
                        style: TextStyle(color: Colors.brown)),
                  ),
                ),
                if (widget.isMatched)
                  const Positioned(
                    top: -20,
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.greenAccent,
                      size: 36,
                      shadows: [Shadow(color: Colors.black26, blurRadius: 8)],
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: -bananaSz * 0.25,
                runSpacing: -bananaSz * 0.1,
                children: List.generate(widget.bananaCount, (index) {
                  return Image(image: AppAssets.image(
                    'assets/images/math-func/banana.png'),
                    width: bananaSz,
                    height: bananaSz,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.star, color: Colors.yellow),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
