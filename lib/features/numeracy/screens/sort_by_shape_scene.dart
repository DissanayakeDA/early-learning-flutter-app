import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../models/sort_item.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_sort_item.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFF26A69A);

const _kIntroSubtitle = LocalizedText(
  'හැඩ හොඳින් බලලා හරි පෙට්ටියට දාමු.',
  ta: 'வடிவங்களை நன்கு பார்த்து சரியான பெட்டியில் வையுங்கள்.',
  en: 'Look at shapes carefully and put in the right box.',
);
const _kPartialCorrectSubtitle = LocalizedText(
  'හොඳයි! දිගටම කරමු.',
  ta: 'நன்று! தொடர்வோம்.',
  en: 'Good! Keep going.',
);
const _kSuccessSubtitle = LocalizedText(
  'හරිම හොඳයි! හැඩ අනුව වෙන් කළා.',
  ta: 'மிகவும் நன்று! வடிவத்தின் படி பிரித்தீர்கள்.',
  en: 'Very good! Sorted by shape.',
);
const _kRetrySubtitle = LocalizedText(
  'තව වරක් උත්සාහ කරමු. එකම හැඩය හොයාගමු.',
  ta: 'மீண்டும் முயற்சிப்போம். அதே வடிவத்தைக் கண்டுபிடிப்போம்.',
  en: "Let's try again. Find the same shape.",
);
const _kHeaderTitle = LocalizedText(
  '🔷 හැඩ අනුව වෙන් කරමු',
  ta: '🔷 வடிவத்தின் படி பிரிப்போம்',
  en: '🔷 Sort by Shape',
);

const List<SortItem> _allItems = [
  SortItem(
      id: 'round1',
      imagePath: 'assets/images/math-func/round1.png',
      category: SortCategory.shapeCircle),
  SortItem(
      id: 'round2',
      imagePath: 'assets/images/math-func/round2.jpg',
      category: SortCategory.shapeCircle),
  SortItem(
      id: 'square1',
      imagePath: 'assets/images/math-func/square1.png',
      category: SortCategory.shapeSquare),
  SortItem(
      id: 'square2',
      imagePath: 'assets/images/math-func/square2.jpg',
      category: SortCategory.shapeSquare),
  SortItem(
      id: 'triangle1',
      imagePath: 'assets/images/math-func/triangle1.png',
      category: SortCategory.shapeTriangle),
  SortItem(
      id: 'triangle2',
      imagePath: 'assets/images/math-func/triangle2.jpg',
      category: SortCategory.shapeTriangle),
];

class SortByShapeScene extends StatefulWidget {
  const SortByShapeScene({super.key});

  @override
  State<SortByShapeScene> createState() => _SortByShapeSceneState();
}

class _SortByShapeSceneState extends State<SortByShapeScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  final Set<String> _sortedIds = {};
  final Set<String> _removingIds = {};
  final GlobalKey _firstItemKey = GlobalKey();
  final GlobalKey _circleBoxKey = GlobalKey();

  final List<SortItem> _circleBox = [];
  final List<SortItem> _squareBox = [];
  final List<SortItem> _triangleBox = [];

  late final SortShapeAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;

  bool _completed = false;
  
  String _subtitle = _kIntroSubtitle.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = SortShapeAttempt(
      activityId: 'NUM_45_SORT_SHAPE_001',
      ageBand: '4-5',
      zone: 'sorting_market_plus',
      concept: 'shape_sorting',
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
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.sortByShapeQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    super.dispose();
  }

  void _onCorrectDrop(SortItem item) {
    if (_sortedIds.contains(item.id) || _removingIds.contains(item.id)) return;

    _attempt.recordDrop(true);
    GameSounds.correct();
    MathDub.sortByShapePartialCorrect();

    if (item.category == SortCategory.shapeCircle) {
      _circleBox.add(item);
    } else if (item.category == SortCategory.shapeSquare) {
      _squareBox.add(item);
    } else {
      _triangleBox.add(item);
    }

    setState(() {
      _removingIds.add(item.id);
      _subtitle = _kPartialCorrectSubtitle.current;
    });

    Future.delayed(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      setState(() {
        _removingIds.remove(item.id);
        _sortedIds.add(item.id);
      });
      // Play half-way encouragement sound at exactly 3 correct sorts.
      if (_sortedIds.length == 3) {
        AudioPlayer()
          ..play(AppAssets.audioSource('images/math-func/audio/play-half.wav'))
          ..onPlayerComplete.first.then((_) => null);
      }
      if (_sortedIds.length == _allItems.length) {
        setState(() {
          _completed = true;
          _subtitle = _kSuccessSubtitle.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
        MathDub.sortByShapeEnd();
        _autoShowCompletion();
      }
    });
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
      _circleBox.clear();
      _squareBox.clear();
      _triangleBox.clear();
      _completed = false;
      
      _attempt.correctDrops = 0;
      _attempt.wrongDrops = 0;
      _attempt.attempts = 0;
      _attempt.status = AttemptStatus.emerging;
      _subtitle = _kIntroSubtitle.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _entranceCtrl.value = 0;
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.recordDrop(false);
    GameSounds.wrong();
    setState(() {
      _subtitle = _kRetrySubtitle.current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
    MathDub.sortByShapeWrong();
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
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      _showCompletionPopup();
    }
  }
Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/picnic-background.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double h = constraints.maxHeight;
                  final double basketAreaH = (h * 0.30).clamp(150.0, 220.0);
                  final double itemsH = (h * 0.30).clamp(110.0, 190.0);
                  const double topPad = 10;
                  const double gap1 = 8;
                  const double gap2 = 16;
                  const double botPad = 10;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      MathHeaderBar(isDisabled: voiceActive, 
                        title: _kHeaderTitle.current,
                        accentColor: _kThemeColor,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(height: topPad),
                      MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                      const SizedBox(height: gap1),
                      SizedBox(height: basketAreaH, child: _buildBoxRow()),
                      const SizedBox(height: gap2),
                      if (!_completed)
                        SizedBox(
                          height: itemsH,
                          child: _buildDraggableItemsBox(),
                        )
                      else
                        const Spacer(),
                      const SizedBox(height: botPad),
                    ],
                  );
                },
              ),
            )),
            
            if (!_completed)
              DragPathHint(
                fromKey: _firstItemKey,
                toKey: _circleBoxKey,
                visible: _introVoiceEnded && !MathDub.isQuizSpeaking.value && _sortedIds.isEmpty,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoxRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: mathGlassCard(
        borderColor: _kThemeColor,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        onReplayVoice: () => MathDub.sortByShapeQuiz(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: _ShapeSortingBox(
                key: _circleBoxKey,
                category: SortCategory.shapeCircle,
                iconData: Icons.circle_outlined,
                droppedItems: _circleBox,
                onCorrectDrop: _onCorrectDrop,
              ),
            ),
            Expanded(
              child: _ShapeSortingBox(
                category: SortCategory.shapeSquare,
                iconData: Icons.crop_square_outlined,
                droppedItems: _squareBox,
                onCorrectDrop: _onCorrectDrop,
              ),
            ),
            Expanded(
              child: _ShapeSortingBox(
                category: SortCategory.shapeTriangle,
                iconData: Icons.change_history_outlined,
                droppedItems: _triangleBox,
                onCorrectDrop: _onCorrectDrop,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraggableItemsBox() {
    final availableItems =
        _allItems.where((item) => !_sortedIds.contains(item.id)).toList();
    if (availableItems.isEmpty) return const SizedBox.shrink();

    return ClipRect(
      child: FadeTransition(
        opacity: _entranceFade,
        child: SlideTransition(
          position: _entranceSlide,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: mathCardDecoration(radius: 24),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: availableItems.map((item) {
                final isFirst = item.id == _allItems.first.id;
                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _removingIds.contains(item.id) ? 0.0 : 1.0,
                  child: DraggableSortItem(
                    key: isFirst ? _firstItemKey : null,
                    item: item,
                    onDragCanceled: _onDragCanceled,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapeSortingBox extends StatefulWidget {
  final SortCategory category;
  final IconData iconData;
  final List<SortItem> droppedItems;
  final void Function(SortItem item) onCorrectDrop;

  const _ShapeSortingBox({
    super.key,
    required this.category,
    required this.iconData,
    required this.droppedItems,
    required this.onCorrectDrop,
  });

  @override
  State<_ShapeSortingBox> createState() => _ShapeSortingBoxState();
}

class _ShapeSortingBoxState extends State<_ShapeSortingBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleCtrl;
  bool _showSparkle = false;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
  }

  @override
  void dispose() {
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _triggerSparkle() {
    setState(() => _showSparkle = true);
    _sparkleCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showSparkle = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<SortItem>(
      onWillAcceptWithDetails: (details) =>
          details.data.category == widget.category,
      onAcceptWithDetails: (details) {
        widget.onCorrectDrop(details.data);
        _triggerSparkle();
      },
      builder: (context, candidateData, _) {
        final bool isHovering = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color:
                isHovering ? Colors.blue[50] : Colors.white.withOpacity(0.85),
            borderRadius:
                BorderRadius.circular(16), // Box style, not fully rounded
            border: Border.all(
              color: isHovering
                  ? Colors.blueAccent
                  : Colors.brown.withOpacity(0.6),
              width: isHovering ? 6 : 4,
            ),
            boxShadow: isHovering
                ? [
                    const BoxShadow(
                        color: Colors.blueAccent,
                        blurRadius: 20,
                        spreadRadius: 5)
                  ]
                : [],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Visual Icon for Shape
              Icon(widget.iconData,
                  size: 80, color: Colors.brown.withOpacity(0.3)),
              // Dropped items
              if (widget.droppedItems.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.droppedItems.map((item) {
                      return Image(image: AppAssets.image(
                        item.imagePath),
                        width: 48,
                        height: 48,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.star, color: Colors.grey),
                      );
                    }).toList(),
                  ),
                ),
              if (_showSparkle)
                AnimatedBuilder(
                  animation: _sparkleCtrl,
                  builder: (context, child) {
                    return Positioned(
                      top: 10 + 20 * (1 - _sparkleCtrl.value),
                      child: Opacity(
                        opacity: 1 - _sparkleCtrl.value,
                        child: const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 48),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
