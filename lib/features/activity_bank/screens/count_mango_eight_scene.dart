import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/models/activity_attempt.dart';
import '../../numeracy/widgets/completion_popup.dart';
import '../../numeracy/widgets/game_sounds.dart';
import '../../numeracy/widgets/math_dub.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/tap_count_bubble.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../../numeracy/widgets/game_motion.dart';
import '../../numeracy/widgets/math_header_bar.dart';
import '../../numeracy/screens/match_number_basket_scene.dart';
import '../../numeracy/widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFFEF7B45);

const _kIntroSubtitle = LocalizedText(
  'අඹ ගණන් කරමු. අඹ කීයක් තියෙනවාද?',
  ta: 'மாம்பழங்களை எண்ணுவோம். எத்தனை மாம்பழங்கள் இருக்கின்றன?',
  en: "Let's count the mangoes. How many mangoes are there?",
);
const _kSuccessSubtitle = LocalizedText(
  'හරිම හොඳයි! අඹ අටයි.',
  ta: 'மிகவும் நன்று! எட்டு மாம்பழங்கள்.',
  en: 'Very good! Eight mangoes.',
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

class CountMangoEightScene extends StatefulWidget {
  const CountMangoEightScene({
    super.key,
    this.onWrongAttempt,
    this.onReplay,
    this.chainToMatchNumber = false,
  });

  /// When true, finishing the count leads into the match-number activity —
  /// the counting garden zone is a two-part flow. Set by the zone list on
  /// whichever mango scene is the zone's main path, so the adaptive fallback
  /// stays a single short activity.
  final bool chainToMatchNumber;

  /// Reports a wrong answer up to the zone list so it can be logged against
  /// the child's progress (drives the parent "struggling" alerts).
  final VoidCallback? onWrongAttempt;

  /// Reports a replay from the completion popup, which starts a fresh attempt.
  /// The zone list already counts the first play when it opens the scene.
  final VoidCallback? onReplay;

  @override
  State<CountMangoEightScene> createState() => _CountMangoEightSceneState();
}

class _CountMangoEightSceneState extends State<CountMangoEightScene>
    with TickerProviderStateMixin {
  final int _correctCount = 8;
  String _subtitle = _kIntroSubtitle.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _completed = false;

  late final CountAttempt _attempt;
  final List<bool> _tappedMangoes = List.generate(8, (_) => false);
  final List<int?> _countBubble = List.generate(8, (_) => null);
  int _tapCount = 0;

  late final AnimationController _successCtrl;

  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  @override
  void initState() {
    super.initState();
    _attempt = CountAttempt(
      activityId: 'NUM_45_COUNT_MANGO_EIGHT_001',
      ageBand: '4-5',
      zone: 'counting_garden',
      concept: 'counting_1_to_10',
      correctAnswer: _correctCount,
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    _playIntroThenQuiz();
  }

  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _playIntroThenQuiz() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.countMangoQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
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
    if (_tappedMangoes.every((tapped) => tapped)) {
      MathDub.countContinue();
    }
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
      MathDub.genericVeryGood();
      _autoShowCompletion();
    } else {
      GameSounds.wrong();
      widget.onWrongAttempt?.call();
      setState(() {
        _subtitle = _kRetrySubtitle.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.countMangoWrong();
    }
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

  void _showCompletionPopup() {
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: widget.chainToMatchNumber ? _goToMatchNumber : _finish,
    );
  }

  void _finish() {
    Navigator.of(context).pop();
    Navigator.of(context).pop(true);
  }

  Future<void> _goToMatchNumber() async {
    Navigator.of(context).pop();
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const MatchNumberBasketScene()),
    );
    if (!mounted) return;
    Navigator.of(context).pop(result);
  }

  void _onReplay() {
    Navigator.of(context).pop();
    widget.onReplay?.call();
    setState(() {
      for (var i = 0; i < _correctCount; i++) {
        _tappedMangoes[i] = false;
        _countBubble[i] = null;
      }
      _tapCount = 0;
      _completed = false;
      _introVoiceEnded = false;
      _voiceStarted = false;
      _attempt.attempts = 0;
      _attempt.tappedCount = 0;
      _attempt.wrongAnswers = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = _kIntroSubtitle.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _playIntroThenQuiz();
  }

  int get nextUnclickedIndex {
    for (int idx = 0; idx < _correctCount; idx++) {
      if (!_tappedMangoes[idx]) return idx;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg1.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: IgnorePointer(
                ignoring: voiceActive,
                child: Column(
                  children: [
                    const SizedBox(height: 4),
                    MathHeaderBar(
                      title: _kHeaderTitle.current,
                      accentColor: _kThemeColor,
                      isDisabled: voiceActive || _completed,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMangoTreeArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        radius: 32,
        padding: const EdgeInsets.all(16),
        onReplayVoice: () => MathDub.countMangoQuiz(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const perRow = 4;
            const spacing = 12.0;
            final widthBudget =
                (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
            final heightBudget = (constraints.maxHeight - spacing) / 2;
            final mangoSize =
                widthBudget.clamp(40.0, heightBudget.clamp(40.0, 80.0));

            return Wrap(
              alignment: WrapAlignment.center,
              spacing: spacing,
              runSpacing: spacing,
              children: List.generate(_correctCount, (index) {
                return _InteractiveMango(
                  size: mangoSize,
                  isTapped: _tappedMangoes[index],
                  bubbleCount: _countBubble[index],
                  hoverDelay: Duration(milliseconds: index * 180),
                  onTap: () => _onMangoTapped(index),
                  showHint: _introVoiceEnded && !MathDub.isQuizSpeaking.value && nextUnclickedIndex == index,
                );
              }),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnswerButtons() {
    final bool allClicked = _tappedMangoes.every((tapped) => tapped);
    final bool enabled = allClicked && _introVoiceEnded && !MathDub.isQuizSpeaking.value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          mathGlassCard(
            borderColor: enabled ? _kThemeColor : Colors.grey,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildOption(6, enabled),
                const SizedBox(width: 24),
                _buildOption(8, enabled),
                const SizedBox(width: 24),
                _buildOption(10, enabled),
              ],
            ),
          ),
          Positioned(
            top: -36,
            child: BlackTapHintArrow(visible: enabled),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(int value, bool enabled) {
    final bool isOptionEnabled = enabled && !_completed;
    return IgnorePointer(
      ignoring: !isOptionEnabled,
      child: Opacity(
        opacity: (_completed && value != _correctCount) || !isOptionEnabled ? 0.3 : 1.0,
        child: GestureDetector(
          onTap: () => _onAnswerSelected(value),
          child: SizedBox(
            width: 64,
            height: 64,
            child: mathGlassOption(
              accent: isOptionEnabled ? _kThemeColor : Colors.grey,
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
  final double size;
  final bool isTapped;
  final int? bubbleCount;
  final Duration hoverDelay;
  final VoidCallback onTap;
  final bool showHint;

  const _InteractiveMango({
    required this.size,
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
                  Image(
                    image: AppAssets.image('assets/images/math-func/mango.png'),
                    width: widget.size,
                    height: widget.size,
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
                top: -36,
                child: BlackTapHintArrow(visible: widget.showHint),
              ),
          ],
        ),
      ),
    );
  }
}
