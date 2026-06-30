import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/tap_count_bubble.dart';
import '../widgets/tap_hint_arrow.dart';
import '../widgets/game_motion.dart';
import '../widgets/next_arrow_button.dart';
import 'match_number_basket_scene.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';

const Color _kThemeColor = Color(0xFFEF7B45);

const _kIntroSubtitle = LocalizedText(
  'අඹ ගණන් කරමු. අඹ කීයක් තියෙනවාද?',
  ta: 'மாம்பழங்களை எண்ணுவோம். எத்தனை மாம்பழங்கள் இருக்கின்றன?',
  en: "Let's count the mangoes. How many mangoes are there?",
);
const _kSuccessSubtitle = LocalizedText(
  'හරිම හොඳයි! අඹ හතයි.',
  ta: 'மிகவும் நன்று! ஏழு மாம்பழங்கள்.',
  en: 'Very good! Seven mangoes.',
);
const _kRetrySubtitle = LocalizedText(
  'තව වරක් ගණන් කරමු.',
  ta: 'மீண்டும் எண்ணுவோம்.',
  en: "Let's count again.",
);
const _kHeaderTitle = LocalizedText(
  '🥭 අඹ ගණන් කරමු',
  ta: '🥭 மாம்பழங்களை எண்ணுவோம்',
  en: '🥭 Count Mangoes',
);

class CountMangoScene extends StatefulWidget {
  const CountMangoScene({super.key});

  @override
  State<CountMangoScene> createState() => _CountMangoSceneState();
}

class _CountMangoSceneState extends State<CountMangoScene>
    with TickerProviderStateMixin {
  final int _correctCount = 7;
  String _subtitle = _kIntroSubtitle.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _completed = false;
  bool _showNextArrow = false;

  late final CountAttempt _attempt;
  final List<bool> _tappedMangoes = List.generate(7, (_) => false);
  final List<int?> _countBubble = List.generate(7, (_) => null);
  int _tapCount = 0;

  late final AnimationController _successCtrl;

  @override
  void initState() {
    super.initState();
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

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.countMangoQuiz();
    });
  }

  @override
  void dispose() {
    _successCtrl.dispose();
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
      _subtitle = LocalizedText(
        'හරි! $_tapCount ක් ගණන් කළා. දිගටම කරමු!',
        ta: 'சரி! $_tapCount ஐ எண்ணினோம். தொடர்வோம்!',
        en: 'Right! Counted $_tapCount. Keep going!',
      ).current;
    });
    MathDub.partialCorrect();
    setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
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
        _subtitle = _kSuccessSubtitle.current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward();
      MathDub.countMangoEnd();
      Future.delayed(const Duration(milliseconds: 2200), () {
        if (!mounted) return;
        setState(() => _showNextArrow = true);
      });
    } else {
      GameSounds.wrong();
      setState(() {
        _subtitle = _kRetrySubtitle.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.countMangoWrong();
    }
  }

  void _showCompletionPopup() {
    setState(() => _showNextArrow = false);
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () async {
        Navigator.of(context).pop();
        final result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const MatchNumberBasketScene()),
        );
        if (!context.mounted) return;
        Navigator.of(context).pop(result);
      },
    );
  }

  void _onReplay() {
    Navigator.of(context).pop();
    setState(() {
      for (var i = 0; i < _correctCount; i++) {
        _tappedMangoes[i] = false;
        _countBubble[i] = null;
      }
      _tapCount = 0;
      _completed = false;
      _showNextArrow = false;
      _attempt.attempts = 0;
      _attempt.tappedCount = 0;
      _attempt.wrongAnswers = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = _kIntroSubtitle.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg1.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(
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
              ),
            ),
            if (_showNextArrow) NextArrowButton(onTap: _showCompletionPopup),
          ],
        ),
      ),
    );
  }

  Widget _buildMangoTreeArea() {
    // We position 7 mangoes semi-randomly but bounded
    // A simple grid or Wrap can also work. Wrap looks organic enough if styled well.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        radius: 32,
        padding: const EdgeInsets.all(24),
        onReplayVoice: () => MathDub.countMangoQuiz(),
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
              showHint: index == 0 && _tapCount == 0,
            );
          }),
        ),
      ),
    );
  }

  Widget _buildAnswerButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildOption(5),
            const SizedBox(width: 24),
            _buildOption(7),
            const SizedBox(width: 24),
            _buildOption(9),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(int value) {
    return IgnorePointer(
      ignoring: _completed,
      child: Opacity(
        opacity: _completed && value != _correctCount ? 0.3 : 1.0,
        child: GestureDetector(
          onTap: () => _onAnswerSelected(value),
          child: SizedBox(
            width: 64,
            height: 64,
            child: mathGlassOption(
              accent: _kThemeColor,
              padding: EdgeInsets.zero,
              child: Center(
                child: Text(
                  value.toString(),
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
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
  final bool showHint;

  const _InteractiveMango({
    required this.isTapped,
    required this.onTap,
    this.bubbleCount,
    this.hoverDelay = Duration.zero,
    this.showHint = false,
  });

  @override
  State<_InteractiveMango> createState() => _InteractiveMangoState();
}

class _InteractiveMangoState extends State<_InteractiveMango>
    with SingleTickerProviderStateMixin {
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
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/math-func/mango.png',
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  if (widget.isTapped)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 20),
                      ),
                    ),
                ],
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
            if (widget.showHint)
              Positioned(
                top: -58,
                child: BlackTapHintArrow(visible: widget.showHint),
              ),
          ],
        ),
      ),
    );
  }
}
