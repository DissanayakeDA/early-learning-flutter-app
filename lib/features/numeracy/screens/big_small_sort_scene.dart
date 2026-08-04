import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../models/size_item.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_size_item.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/size_sorting_basket.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';

const Color _kThemeColor = Color(0xFFE8A735);

// ── Localized strings ─────────────────────────────────────────────────────
const _kInstructionText = LocalizedText(
  'ලොකු බෙයා, ලොකු පොල් ගෙඩිය ලොකු කූඩයටත්, පොඩි ලෙමන් ගෙඩිය පොඩි බෝලය පොඩි කූඩයටත් දාමු.',
  ta: 'பெரிய கரடி, பெரிய தேங்காயை பெரிய கூடையிலும், சிறிய எலுமிச்சை, சிறிய பந்தை சிறிய கூடையிலும் வையுங்கள்.',
  en: 'Put big bear and big coconut in the big basket, small lemon and small ball in the small basket.',
);
const _kGoodContinueText = LocalizedText(
  'හොඳයි! දිගටම කරමු.',
  ta: 'நன்று! தொடர்வோம்.',
  en: 'Good! Keep going.',
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! ලොකු සහ කුඩා දේවල් හරි ලෙස වෙන් කළා.',
  ta: 'மிகவும் நன்று! பெரிய சிறிய பொருட்களை சரியாகப் பிரித்தீர்கள்.',
  en: 'Very good! You sorted big and small things correctly.',
);
const _kTryAgainText = LocalizedText(
  'තව වරක් බලමු. මේක ලොකුද කුඩාද?',
  ta: 'மீண்டும் பாருங்கள். இது பெரியதா சிறியதா?',
  en: "Let's look again. Is this big or small?",
);
const _kHeaderText = LocalizedText(
  '📏 ලොකු - කුඩා',
  ta: '📏 பெரியது - சிறியது',
  en: '📏 Big - Small',
);

const List<SizeItem> _allItems = [
  SizeItem(
    id: 'big-coconut',
    imagePath: 'assets/images/math-func/big-coconut.png',
    category: SizeCategory.big,
  ),
  SizeItem(
    id: 'big-teddy',
    imagePath: 'assets/images/math-func/big-teddy.png',
    category: SizeCategory.big,
  ),
  SizeItem(
    id: 'lime',
    imagePath: 'assets/images/math-func/lime.png',
    category: SizeCategory.small,
  ),
  SizeItem(
    id: 'small-ball',
    imagePath: 'assets/images/math-func/small-ball.png',
    category: SizeCategory.small,
  ),
];

class BigSmallSortScene extends StatefulWidget {
  const BigSmallSortScene({super.key, this.onWrongAttempt});

  /// Reports a wrong answer up to the level list so it can be logged against
  /// the child's progress (drives the parent "struggling" flag).
  final VoidCallback? onWrongAttempt;

  @override
  State<BigSmallSortScene> createState() => _BigSmallSortSceneState();
}

class _BigSmallSortSceneState extends State<BigSmallSortScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  final Set<String> _sortedIds = {};
  final Set<String> _removingIds = {};
  final GlobalKey _firstItemKey = GlobalKey();
  final GlobalKey _bigBasketKey = GlobalKey();
  final List<SizeItem> _bigBasket = [];
  final List<SizeItem> _smallBasket = [];

  late final SortingAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;
  late final AnimationController _celebrationCtrl;

  bool _completed = false;
  bool _celebrating = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = SortingAttempt(
      activityId: 'NUM_BIG_SMALL_001',
      ageBand: '3-4',
      concept: 'big_small_comparison',
      itemsTotal: _allItems.length,
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeIn),
    );
    _celebrationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });
    _playIntroThenQuiz();
  }

  void _playIntroThenQuiz() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.bigSmallQuiz();
    });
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
      _sortedIds.clear();
      _removingIds.clear();
      _bigBasket.clear();
      _smallBasket.clear();
      _completed = false;
      _celebrating = false;
      
      _attempt.correctDrops = 0;
      _attempt.wrongDrops = 0;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _entranceCtrl.value = 0;
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });
    _playIntroThenQuiz();
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    _celebrationCtrl.dispose();
    super.dispose();
  }

  void _onCorrectDrop(SizeItem item) {
    if (_sortedIds.contains(item.id) || _removingIds.contains(item.id)) return;
    _attempt.correctDrops++;
    GameSounds.correct();
    if (_attempt.correctDrops == _allItems.length) {
      MathDub.bigSmallEnd();
    } else {
      MathDub.goodContinue();
    setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
    }
    if (item.category == SizeCategory.big) {
      _bigBasket.add(item);
    } else {
      _smallBasket.add(item);
    }
    setState(() {
      _removingIds.add(item.id);
      _subtitle = _kGoodContinueText.current;
    });
    Future.delayed(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      setState(() {
        _removingIds.remove(item.id);
        _sortedIds.add(item.id);
      });
      if (_sortedIds.length == _allItems.length) {
        _attempt.recordCompletion();
        setState(() {
          _completed = true;
          _subtitle = _kSuccessText.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
        _onNextPressed();
      }
    });
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.wrongDrops++;
    GameSounds.wrong();
    MathDub.wrongBigSmall();
    widget.onWrongAttempt?.call();
    setState(() {
      _subtitle = _kTryAgainText.current;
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
        asset: 'assets/images/math-func/bg5.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Proportional heights so portrait AND landscape both fit exactly
                  final double h = constraints.maxHeight;
                  final double basketAreaH = (h * 0.44).clamp(210.0, 270.0);
                  final double itemsH = (h * 0.24).clamp(100.0, 150.0);
                  const double gap1 = 6;
                  const double botPad = 8;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      MathHeaderBar(isDisabled: voiceActive || _completed,
                        title: _kHeaderText.current,
                        accentColor: _kThemeColor,
                      ),
                      const SizedBox(height: 6),
                      MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                      SizedBox(height: gap1),
                      SizedBox(
                          height: basketAreaH,
                          child: _buildBasketRow(basketAreaH)),
                      if (!_completed) const Spacer(),
                      if (!_completed)
                        SizedBox(height: itemsH, child: _buildItemsArea())
                      else
                        const Spacer(),
                      SizedBox(height: botPad),
                    ],
                  );
                },
              ),
            )),
            DragPathHint(
              fromKey: _firstItemKey,
              toKey: _bigBasketKey,
              visible: !_completed &&
                  _introVoiceEnded &&
                  !MathDub.isQuizSpeaking.value &&
                  _attempt.correctDrops == 0,
            ),
            if (_celebrating) _buildSuccessOverlay(),
            
          ],
        ),
      ),
    );
  }

  Widget _buildBasketRow(double basketAreaH) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        onReplayVoice: () => MathDub.bigSmallQuiz(),
        child: Row(
          // Bottom-align: baskets sit on the same "ground"
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: SizeSortingBasket(
                key: _bigBasketKey,
                category: SizeCategory.big,
                droppedItems: _bigBasket,
                onCorrectDrop: _onCorrectDrop,
                maxHeight: basketAreaH - 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizeSortingBasket(
                category: SizeCategory.small,
                droppedItems: _smallBasket,
                onCorrectDrop: _onCorrectDrop,
                maxHeight: basketAreaH - 30,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: _buildItemsContent(),
      ),
    );
  }

  Widget _buildItemsContent() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final double rowH = constraints.maxHeight / 2;
        // Item images scale with available row height; big items stay larger than small
        final double bigSz = (rowH * 0.78).clamp(48.0, 88.0);
        final double smallSz = (rowH * 0.62).clamp(34.0, 60.0);

        final bigItems =
            _allItems.where((i) => i.category == SizeCategory.big).toList();
        final smallItems =
            _allItems.where((i) => i.category == SizeCategory.small).toList();

        Widget buildRow(List<SizeItem> items, double sz, double rowHeight) {
          return SizedBox(
            height: rowHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: items.map((item) {
                final isSorted = _sortedIds.contains(item.id);
                final isRemoving = _removingIds.contains(item.id);
                final isFirst = item.id == _allItems.first.id;
                return SizedBox(
                  width: sz + 8,
                  height: rowHeight,
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 260),
                      opacity: (isSorted || isRemoving) ? 0.0 : 1.0,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 260),
                        scale: (isSorted || isRemoving) ? 0.2 : 1.0,
                        curve: Curves.easeIn,
                        child: isSorted
                            ? const SizedBox.shrink()
                            : DraggableSizeItem(
                                key: isFirst ? _firstItemKey : ValueKey(item.id),
                                item: item,
                                size: sz,
                                onDragCanceled: _onDragCanceled,
                              ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }

        return ClipRect(
          child: SlideTransition(
            position: _entranceSlide,
            child: FadeTransition(
              opacity: _entranceFade,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  buildRow(bigItems, bigSz, rowH),
                  buildRow(smallItems, smallSz, rowH),
                ],
              ),
            ),
          ),
        );
      },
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
            child: const Stack(children: [
              _StarParticle(top: 0.14, left: 0.08, emoji: '⭐'),
              _StarParticle(top: 0.10, left: 0.78, emoji: '🌟'),
              _StarParticle(top: 0.22, left: 0.48, emoji: '✨'),
              _StarParticle(top: 0.32, left: 0.18, emoji: '⭐'),
              _StarParticle(top: 0.28, left: 0.72, emoji: '🌟'),
              _StarParticle(top: 0.40, left: 0.38, emoji: '✨'),
            ]),
          );
        },
      ),
    );
  }
}

class _StarParticle extends StatelessWidget {
  const _StarParticle(
      {required this.top, required this.left, required this.emoji});
  final double top;
  final double left;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.of(context).size;
    return Positioned(
      top: s.height * top,
      left: s.width * left,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}
