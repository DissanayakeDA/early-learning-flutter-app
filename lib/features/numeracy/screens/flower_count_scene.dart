import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/answer_button.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/tap_count_bubble.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/game_motion.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/assets/app_assets.dart';

/// This activity's theme color — drives the header pill, content card
/// border and background tint so each activity reads as a distinct color.
const Color _kThemeColor = Color(0xFFF5A623);

// ── Localized strings ─────────────────────────────────────────────────────
const _kInstructionText = LocalizedText(
  'මල් ගණන් කරමු. මල් කීයක් තියෙනවාද?',
  ta: 'பூக்களை எண்ணுவோம். எத்தனை பூக்கள் இருக்கின்றன?',
  en: "Let's count the flowers. How many flowers are there?",
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! මල් තුනයි!',
  ta: 'மிகவும் நன்று! மூன்று பூக்கள்!',
  en: 'Very good! Three flowers!',
);
const _kTryAgainText = LocalizedText(
  'තව වරක් උත්සාහ කරමු. මල් ගණන් කරමු!',
  ta: 'மீண்டும் முயற்சிப்போம். பூக்களை எண்ணுவோம்!',
  en: "Let's try again. Let's count the flowers!",
);
const _kHeaderText = LocalizedText(
  '🌸 මල් ගණන් කරමු',
  ta: '🌸 பூக்களை எண்ணுவோம்',
  en: '🌸 Count Flowers',
);

String _countingProgressText(int count) => LocalizedText(
      'හරි! $count ක් ගණන් කළා. දිගටම කරමු!',
      ta: 'சரி! $count ஐ எண்ணினோம். தொடர்வோம்!',
      en: 'Right! Counted $count. Keep going!',
    ).current;

class FlowerCountScene extends StatefulWidget {
  const FlowerCountScene({super.key, this.onWrongAttempt, this.onReplay});

  /// Reports a wrong answer up to the level list so it can be logged against
  /// the child's progress (drives the parent "struggling" alerts).
  final VoidCallback? onWrongAttempt;

  /// Reports a replay from the completion popup, which starts a fresh attempt.
  /// The level list already counts the first play when it opens the scene.
  final VoidCallback? onReplay;

  @override
  State<FlowerCountScene> createState() => _FlowerCountSceneState();
}

class _FlowerCountSceneState extends State<FlowerCountScene>
    with TickerProviderStateMixin {
  static const int _flowerCount = 3;
  static const int _correctAnswer = 3;

  final List<bool> _isAwake = List.filled(_flowerCount, false);
  final List<bool> _showSparkle = List.filled(_flowerCount, false);
  final List<int?> _countBubble = List.filled(_flowerCount, null);
  int _tapCount = 0;

  late final List<AnimationController> _bounceControllers;
  late final List<Animation<double>> _bounceAnims;
  late final AnimationController _successController;
  late final AnimationController _celebrationCtrl;

  late final ActivityAttempt _attempt;

  bool _answered = false;
  bool _correct = false;
  bool _celebrating = false;
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  @override
  void initState() {
    super.initState();

    _attempt = ActivityAttempt(
      activityId: 'NUM_COUNT_FLOWER_001',
      ageBand: '3-4',
      concept: 'counting',
      correctAnswer: _correctAnswer,
    );

    _bounceControllers = List.generate(
      _flowerCount,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 350),
      ),
    );

    _bounceAnims = _bounceControllers.map((c) {
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.35, end: 0.9), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 1),
      ]).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut));
    }).toList();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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
      if (mounted) MathDub.flowerQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    for (final c in _bounceControllers) {
      c.dispose();
    }
    _successController.dispose();
    _celebrationCtrl.dispose();
    super.dispose();
  }

  void _autoShowCompletion() async {
    if (mounted) {
      setState(() {
        _celebrating = true;
      });
      _celebrationCtrl.forward(from: 0);
    }
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _celebrating = false);
    });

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
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
      },
    );
  }

  void _onReplay() {
    Navigator.of(context).pop();
    widget.onReplay?.call();
    setState(() {
      for (var i = 0; i < _flowerCount; i++) {
        _isAwake[i] = false;
        _showSparkle[i] = false;
        _countBubble[i] = null;
      }
      _tapCount = 0;
      _answered = false;
      _correct = false;
      _celebrating = false;
      _introVoiceEnded = false;
      _voiceStarted = false;
      _attempt.attempts = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successController.reset();
    for (final c in _bounceControllers) {
      c.reset();
    }
    _playIntroThenQuiz();
  }

  void _tapFlower(int index) {
    if (_answered && _correct) return;
    if (_isAwake[index]) return; // already counted
    _tapCount++;
    GameSounds.tap();
    MathDub.goodContinue();
    setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
    setState(() {
      _isAwake[index] = true;
      _showSparkle[index] = true;
      _countBubble[index] = _tapCount;
      _subtitle = _countingProgressText(_tapCount);
    });
    _bounceControllers[index].forward(from: 0);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle[index] = false);
    });
    Future.delayed(const Duration(milliseconds: 950), () {
      if (mounted) setState(() => _countBubble[index] = null);
    });
    if (_isAwake.every((awake) => awake)) {
      MathDub.countContinue();
    }
  }

  void _onAnswer(int answer) {
    if (_answered && _correct) return;
    _attempt.recordAnswer(answer);

    if (answer == _correctAnswer) {
      GameSounds.correct();
      MathDub.flowerEnd();
      setState(() {
        _answered = true;
        _correct = true;
        _subtitle = _kSuccessText.current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successController.forward(from: 0);
      _autoShowCompletion();
    } else {
      GameSounds.wrong();
      MathDub.tryAgain();
      widget.onWrongAttempt?.call();
      setState(() {
        _subtitle = _kTryAgainText.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
    }
  }

  int get nextUnclickedIndex {
    for (int idx = 0; idx < _flowerCount; idx++) {
      if (!_isAwake[idx]) return idx;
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
                      title: _kHeaderText.current,
                      accentColor: _kThemeColor,
                      isDisabled: voiceActive || (_answered && _correct),
                    ),
                    const SizedBox(height: 8),
                    MascotGuide(
                      text: _subtitle,
                      imageAsset: _mascotAsset,
                      maxWidth: 620,
                    ),
                    const Spacer(),
                    _buildFlowerRow(),
                    const Spacer(),
                    if (!(_answered && _correct)) _buildAnswerButtons(),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
            if (_celebrating) _buildSuccessOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowerRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
        onReplayVoice: () => MathDub.flowerQuiz(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_flowerCount, (i) {
            return Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: GestureDetector(
                  onTap: () => _tapFlower(i),
                  child: AnimatedBuilder(
                    animation: _bounceAnims[i],
                    builder: (context, child) => Transform.scale(
                      scale: _bounceAnims[i].value,
                      child: child,
                    ),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.none,
                      children: [
                        HoverFloat(
                          delay: Duration(milliseconds: i * 220),
                          duration: const Duration(milliseconds: 1200),
                          amplitude: _isAwake[i] ? 0 : 8,
                          child: Stack(
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Image(
                                  image: AppAssets.image(_isAwake[i]
                                      ? 'assets/images/math-func/flower-awake.jpg'
                                      : 'assets/images/math-func/flower-sleep.png'),
                                  key: ValueKey(_isAwake[i]),
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              if (_isAwake[i])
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
                        if (_showSparkle[i])
                          Positioned(top: 0, right: 6, child: _SparkleOverlay()),
                        if (_countBubble[i] != null)
                          Positioned(
                            top: -34,
                            child: TapCountBubble(
                                key: ValueKey('bubble-$i-${_countBubble[i]}'),
                                count: _countBubble[i]!),
                          ),
                        Positioned(
                          top: -36,
                          child: BlackTapHintArrow(
                            visible: _introVoiceEnded && !MathDub.isQuizSpeaking.value && nextUnclickedIndex == i,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildAnswerButtons() {
    final bool allClicked = _isAwake.every((awake) => awake);
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    final bool enabled = allClicked && !voiceActive;
    // Grey out only while counting isn't finished — once all flowers are
    // tapped, keep the normal colors even while a voice is playing; just
    // block the tap (via `enabled`) until it ends.
    final bool dimmed = !allClicked;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 10, 28, 0),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            height: 110,
            decoration: mathCardDecoration(borderColor: dimmed ? Colors.grey : _kThemeColor),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [1, 2, 3]
                .map((n) => Flexible(
                      child: AnswerButton(
                        number: n,
                        onTap: () => _onAnswer(n),
                        enabled: enabled,
                        dimmed: dimmed,
                      ),
                    ))
                .toList(),
          ),
          Positioned(
            top: -36,
            child: BlackTapHintArrow(visible: enabled),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _celebrationCtrl,
        builder: (context, _) {
          final t = _celebrationCtrl.value;
          return Opacity(
            opacity: (t < 0.6 ? t / 0.6 : (1 - t) / 0.4).clamp(0.0, 1.0),
            child: Stack(
              children: const [
                _StarParticle(top: 0.15, left: 0.1, emoji: '⭐'),
                _StarParticle(top: 0.12, left: 0.8, emoji: '🌟'),
                _StarParticle(top: 0.25, left: 0.5, emoji: '✨'),
                _StarParticle(top: 0.35, left: 0.2, emoji: '⭐'),
                _StarParticle(top: 0.3, left: 0.75, emoji: '🌟'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SparkleOverlay extends StatefulWidget {
  @override
  State<_SparkleOverlay> createState() => _SparkleOverlayState();
}

class _SparkleOverlayState extends State<_SparkleOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) => Opacity(
        opacity: (1 - _anim.value).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -20 * _anim.value),
          child: const Text('✨', style: TextStyle(fontSize: 24)),
        ),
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
