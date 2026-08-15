import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../models/sort_item.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_sort_item.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/math_theme.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/sorting_basket.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';

const Color _kThemeColor = Color(0xFF26A69A);

// ── Localized strings ─────────────────────────────────────────────────────
const _kInstructionText = LocalizedText(
  'පලතුරු එක කූඩයකට, එළවළු තවත් කූඩයකට දාමු.',
  ta: 'பழங்களை ஒரு கூடையிலும், காய்கறிகளை மற்றொரு கூடையிலும் வையுங்கள்.',
  en: 'Put fruits in one basket and vegetables in another.',
);
const _kGoodContinueText = LocalizedText(
  'හොඳයි! දිගටම කරමු.',
  ta: 'நன்று! தொடர்வோம்.',
  en: 'Good! Keep going.',
);
const _kSuccessText = LocalizedText(
  'හරිම හොඳයි! පලතුරු සහ එළවළු හරි ලෙස වෙන් කළා.',
  ta: 'மிகவும் நன்று! பழங்களையும் காய்கறிகளையும் சரியாகப் பிரித்தீர்கள்.',
  en: 'Very good! You sorted fruits and vegetables correctly.',
);
const _kTryAgainText = LocalizedText(
  'තව වරක් උත්සාහ කරමු. මේක යන්නේ වෙන කූඩයට.',
  ta: 'மீண்டும் முயற்சிப்போம். இது வேறு கூடைக்கு போகும்.',
  en: "Let's try again. This goes in another basket.",
);
const _kHeaderText = LocalizedText(
  '🍎 පලතුරු - එළවළු',
  ta: '🍎 பழங்கள் - காய்கறிகள்',
  en: '🍎 Fruits - Vegetables',
);

const List<SortItem> _allItems = [
  SortItem(
      id: 'apple',
      imagePath: 'assets/images/math-func/apple.png',
      category: SortCategory.fruit),
  SortItem(
      id: 'banana',
      imagePath: 'assets/images/math-func/banana.png',
      category: SortCategory.fruit),
  SortItem(
      id: 'mango',
      imagePath: 'assets/images/math-func/mango.png',
      category: SortCategory.fruit),
  SortItem(
      id: 'carrot',
      imagePath: 'assets/images/math-func/carrot.png',
      category: SortCategory.vegetable),
  SortItem(
      id: 'eggplant',
      imagePath: 'assets/images/math-func/eggplant.png',
      category: SortCategory.vegetable),
  SortItem(
      id: 'leafy',
      imagePath: 'assets/images/math-func/leafy.png',
      category: SortCategory.vegetable),
  SortItem(
      id: 'pumpkin',
      imagePath: 'assets/images/math-func/pumpkin.png',
      category: SortCategory.vegetable),
];

class FruitVegetableSortScene extends StatefulWidget {
  const FruitVegetableSortScene({super.key, this.onWrongAttempt});

  /// Reports a wrong answer up to the level list so it can be logged against
  /// the child's progress (drives the parent "struggling" flag).
  final VoidCallback? onWrongAttempt;

  @override
  State<FruitVegetableSortScene> createState() =>
      _FruitVegetableSortSceneState();
}

class _FruitVegetableSortSceneState extends State<FruitVegetableSortScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  /// True from the moment the quiz question starts until the sequential
  /// per-item blink-and-name intro has fully finished — the drag hint waits
  /// for this to go false so it never overlaps the intro sequence.
  bool _introSequenceActive = false;

  final Set<String> _sortedIds = {};
  final Set<String> _removingIds = {};
  final GlobalKey _firstItemKey = GlobalKey();
  final GlobalKey _fruitBasketKey = GlobalKey();
  final List<SortItem> _fruitBasket = [];
  final List<SortItem> _vegBasket = [];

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

  /// Id of the item currently being introduced in the sequential
  /// blink-and-voice sweep that plays once after the quiz question ends.
  String? _voicedItemId;

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = SortingAttempt(
      activityId: 'NUM_SORT_FRUIT_VEG_001',
      ageBand: '3-4',
      concept: 'sorting_classification',
      itemsTotal: _allItems.length,
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    // Items slide in from BELOW their own height (Offset(0,1) = 1× own height below)
    // ClipRect in build() hides them until they slide into view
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
    setState(() => _introSequenceActive = true);
    Future.delayed(const Duration(milliseconds: 1000), () async {
      if (!mounted) return;
      await MathDub.fruitVegQuizAndWait();
      await _introduceItemsInOrder();
      if (mounted) setState(() => _introSequenceActive = false);
    });
  }

  /// After the quiz question finishes, blink + voice each item in turn —
  /// waiting for one item's voice to finish before moving to the next —
  /// so the child hears every fruit/vegetable name introduced in sequence.
  Future<void> _introduceItemsInOrder() async {
    for (final item in _allItems) {
      if (!mounted || _sortedIds.contains(item.id)) continue;
      setState(() => _voicedItemId = item.id);
      await MathDub.playItemVoiceAndWait(item.id);
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (mounted) setState(() => _voicedItemId = null);
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _entranceCtrl.dispose();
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
      _sortedIds.clear();
      _removingIds.clear();
      _fruitBasket.clear();
      _vegBasket.clear();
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

  void _onCorrectDrop(SortItem item) {
    if (_sortedIds.contains(item.id) || _removingIds.contains(item.id)) return;
    _attempt.correctDrops++;
    GameSounds.correct();
    if (_attempt.correctDrops == _allItems.length) {
      MathDub.veryGoodEnd();
    } else {
      MathDub.goodContinue();
    setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
    }
    if (item.category == SortCategory.fruit) {
      _fruitBasket.add(item);
    } else {
      _vegBasket.add(item);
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
    widget.onWrongAttempt?.call();
  }

  void _onWrongDrop(SortItem item) {
    if (_completed) return;
    _attempt.wrongDrops++;
    GameSounds.wrong();
    MathDub.wrongFruitSmall();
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
    final bool voiceActive =
        !_introVoiceEnded || MathDub.isQuizSpeaking.value || _introSequenceActive;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg4.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Proportional heights so portrait AND landscape both fit exactly
                  final double h = constraints.maxHeight;
                  final double itemsH = (h * 0.26).clamp(84.0, 160.0);
                  const double topPad = 10;
                  const double gap1 = 8;
                  const double gap2 = 10;
                  const double botPad = 10;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      MathHeaderBar(isDisabled: voiceActive || _completed,
                        title: _kHeaderText.current,
                        accentColor: _kThemeColor,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(height: topPad),
                      MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                      SizedBox(height: gap1),
                      Expanded(child: _buildBasketRow()),
                      SizedBox(height: gap2),
                      if (!_completed)
                        SizedBox(height: itemsH, child: _buildItemsArea()),
                      SizedBox(height: botPad),
                    ],
                  );
                },
              ),
            )),
            DragPathHint(
              fromKey: _firstItemKey,
              toKey: _fruitBasketKey,
              visible: !_completed &&
                  !_introSequenceActive &&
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

  Widget _buildBasketRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        onReplayVoice: () => MathDub.fruitVegQuiz(),
        child: Row(
          children: [
            Expanded(
              child: SortingBasket(
                key: _fruitBasketKey,
                category: SortCategory.fruit,
                imageAsset: 'assets/images/math-func/fruit-basket.jpg',
                droppedItems: _fruitBasket,
                onCorrectDrop: _onCorrectDrop,
                onWrongDrop: _onWrongDrop,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SortingBasket(
                category: SortCategory.vegetable,
                imageAsset: 'assets/images/math-func/veg-basket.jpg',
                droppedItems: _vegBasket,
                onCorrectDrop: _onCorrectDrop,
                onWrongDrop: _onWrongDrop,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsArea() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final double availW = constraints.maxWidth - 24; // horizontal padding
        final double availH = constraints.maxHeight;
        // In landscape the area is short and wide → 1 row of 8.
        // In portrait it's tall enough for 2 rows of 4.
        final bool oneRow = availH < availW * 0.35;
        final int cols = oneRow ? 8 : 4;
        final int rows = oneRow ? 1 : 2;
        final double cellW = (availW - (cols - 1) * 6) / cols;
        final double cellH = (availH - (rows - 1) * 6) / rows;
        final double imgSz = (cellW.clamp(0, cellH) * 0.88).clamp(24.0, 68.0);
        final double ratio = (cellW / cellH).clamp(0.4, 3.0);

        return ClipRect(
          child: SlideTransition(
            position: _entranceSlide,
            child: FadeTransition(
              opacity: _entranceFade,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.count(
                  crossAxisCount: cols,
                  childAspectRatio: ratio,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: _allItems.map((item) {
                    final isSorted = _sortedIds.contains(item.id);
                    final isRemoving = _removingIds.contains(item.id);
                    final isFirst = item.id == _allItems.first.id;
                    return AnimatedOpacity(
                      duration: const Duration(milliseconds: 260),
                      opacity: (isSorted || isRemoving) ? 0.0 : 1.0,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 260),
                        scale: (isSorted || isRemoving) ? 0.2 : 1.0,
                        curve: Curves.easeIn,
                        child: isSorted
                            ? const SizedBox.shrink()
                            : DraggableSortItem(
                                key: isFirst ? _firstItemKey : ValueKey(item.id),
                                item: item,
                                size: imgSz,
                                onDragCanceled: _onDragCanceled,
                                highlighted: _voicedItemId == item.id,
                              ),
                      ),
                    );
                  }).toList(),
                ),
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
              _StarParticle(top: 0.12, left: 0.06, emoji: '⭐'),
              _StarParticle(top: 0.08, left: 0.76, emoji: '🌟'),
              _StarParticle(top: 0.20, left: 0.46, emoji: '✨'),
              _StarParticle(top: 0.30, left: 0.16, emoji: '⭐'),
              _StarParticle(top: 0.26, left: 0.70, emoji: '🌟'),
              _StarParticle(top: 0.36, left: 0.58, emoji: '⭐'),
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
