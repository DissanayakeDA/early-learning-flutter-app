import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/bird_target.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_seed.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';

const Color _kThemeColor = Color(0xFF4DB6AC);

// ── Localized strings ─────────────────────────────────────────────────────
const _kInstructionText = LocalizedText(
  'එක් කුරුල්ලෙකුට එක් කෑමක් දෙමු.',
  ta: 'ஒவ்வொரு பறவைக்கும் ஒரு உணவு கொடுப்போம்.',
  en: 'Give one food to each bird.',
);
const _kGoodContinueText = LocalizedText(
  'හොඳයි! දිගටම කරමු.',
  ta: 'நன்று! தொடர்வோம்.',
  en: 'Good! Keep going.',
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! කුරුල්ලන් තුන්දෙනාටම කෑම ලැබුණා.',
  ta: 'மிகவும் நன்று! மூன்று பறவைகளுக்கும் உணவு கிடைத்தது.',
  en: 'Very good! All three birds got their food.',
);
const _kWrongDropText = LocalizedText(
  'කෑම කුරුල්ලා ළඟට දාමු.',
  ta: 'உணவை பறவையிடம் வையுங்கள்.',
  en: 'Drop the food near the bird.',
);
const _kHeaderText = LocalizedText(
  '🐦 කුරුල්ලන්ට කවමු',
  ta: '🐦 பறவைகளுக்கு உணவு கொடுப்போம்',
  en: '🐦 Feed the Birds',
);

class BirdFeedingScene extends StatefulWidget {
  const BirdFeedingScene({super.key, this.onWrongAttempt});

  /// Reports a wrong answer up to the level list so it can be logged against
  /// the child's progress (drives the parent "struggling" flag).
  final VoidCallback? onWrongAttempt;

  @override
  State<BirdFeedingScene> createState() => _BirdFeedingSceneState();
}

class _BirdFeedingSceneState extends State<BirdFeedingScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  static const int _count = 3;

  final List<bool> _birdFed = List.filled(_count, false);
  final List<bool> _seedPlaced = List.filled(_count, false);
  final GlobalKey _firstSeedKey = GlobalKey();
  final GlobalKey _firstBirdKey = GlobalKey();

  late final BirdFeedingAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _celebrationCtrl;

  bool _completed = false;
  bool _celebrating = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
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
    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _playIntroThenQuiz();
  }

  void _playIntroThenQuiz() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.birdFeedQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _celebrationCtrl.dispose();
    super.dispose();
  }

  void _onNextPressed() async {
    if (_celebrating) return;
    setState(() => _celebrating = true);
    _celebrationCtrl.forward(from: 0);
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
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      for (var i = 0; i < _count; i++) {
        _birdFed[i] = false;
        _seedPlaced[i] = false;
      }
      _completed = false;
      _celebrating = false;
      
      _attempt.correctDrops = 0;
      _attempt.wrongDrops = 0;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _playIntroThenQuiz();
  }

  void _onBirdFed(int birdIndex, int seedIndex) {
    if (_birdFed[birdIndex] || _seedPlaced[seedIndex]) return;
    GameSounds.correct();
    setState(() {
      _birdFed[birdIndex] = true;
      _seedPlaced[seedIndex] = true;
      _attempt.correctDrops++;
      _subtitle = _kGoodContinueText.current;
    });

    if (_attempt.correctDrops == _count) {
      _attempt.recordCompletion();
      MathDub.birdFeedEnd();
      setState(() {
        _completed = true;
        _subtitle = _kSuccessText.current;
        _mascotAsset = 'assets/images/math-func/bunny-smile.png';
      });
      _successCtrl.forward(from: 0);
      _onNextPressed();
    } else {
      MathDub.goodContinue();
    setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
    }
  }

  void _onSeedDropFailed() {
    if (_completed) return;
    _attempt.wrongDrops++;
    GameSounds.wrong();
    MathDub.tryAgain();
    widget.onWrongAttempt?.call();
    setState(() {
      _subtitle = _kWrongDropText.current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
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
        asset: 'assets/images/math-func/bg2.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  MathHeaderBar(isDisabled: voiceActive || _completed,
                    title: _kHeaderText.current,
                    accentColor: _kThemeColor,
                  ),
                  const SizedBox(height: 8),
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
            )),
            if (_celebrating) _buildSuccessOverlay(),

            DragPathHint(
              fromKey: _firstSeedKey,
              toKey: _firstBirdKey,
              visible: !_completed &&
                  _introVoiceEnded &&
                  !MathDub.isQuizSpeaking.value &&
                  _attempt.correctDrops == 0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchWithBirds() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        onReplayVoice: () => MathDub.birdFeedQuiz(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
              _count,
              (i) => Flexible(
                    child: BirdTarget(
                      key: i == 0 ? _firstBirdKey : null,
                      birdIndex: i,
                      isFed: _birdFed[i],
                      onFed: _onBirdFed,
                    ),
                  )),
        ),
      ),
    );
  }

  Widget _buildSeedRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_count, (i) {
            if (_seedPlaced[i]) {
              return const Flexible(child: SizedBox(width: 72, height: 72));
            }
            return Flexible(
              child: DraggableSeed(
                key: i == 0 ? _firstSeedKey : ValueKey('seed_$i'),
                seedIndex: i,
                onDragFailed: _onSeedDropFailed,
              ),
            );
          }),
        ),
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
