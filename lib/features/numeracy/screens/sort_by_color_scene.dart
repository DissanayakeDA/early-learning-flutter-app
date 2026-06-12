import 'package:flutter/material.dart';
import '../widgets/game_background.dart';

import '../models/activity_attempt.dart';
import '../models/sort_item.dart';
import '../widgets/background_music.dart';
import '../widgets/draggable_sort_item.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/shared_next_button.dart';
import 'sort_by_shape_scene.dart';

const List<SortItem> _allItems = [
  SortItem(
      id: 'red1',
      imagePath: 'assets/images/math-func/redf1.jpg',
      category: SortCategory.colorRed),
  SortItem(
      id: 'red2',
      imagePath: 'assets/images/math-func/redf2.jpg',
      category: SortCategory.colorRed),
  SortItem(
      id: 'yellow1',
      imagePath: 'assets/images/math-func/yellowf1.jpg',
      category: SortCategory.colorYellow),
  SortItem(
      id: 'yellow2',
      imagePath: 'assets/images/math-func/yellowf2.jpg',
      category: SortCategory.colorYellow),
  SortItem(
      id: 'green1',
      imagePath: 'assets/images/math-func/greenf1.jpg',
      category: SortCategory.colorGreen),
  SortItem(
      id: 'green2',
      imagePath: 'assets/images/math-func/greenf2.jpg',
      category: SortCategory.colorGreen),
];

class SortByColorScene extends StatefulWidget {
  const SortByColorScene({super.key});

  @override
  State<SortByColorScene> createState() => _SortByColorSceneState();
}

class _SortByColorSceneState extends State<SortByColorScene>
    with TickerProviderStateMixin {
  final Set<String> _sortedIds = {};
  final Set<String> _removingIds = {};

  final List<SortItem> _redBasket = [];
  final List<SortItem> _yellowBasket = [];
  final List<SortItem> _greenBasket = [];

  late final SortColorAttempt _attempt;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;

  bool _completed = false;
  String _subtitle = 'රතු, කහ, කොළ පාට දේවල් හරි රවුමට දාමු.';
  String _mascotAsset = 'assets/images/math-func/bunny.jpg';

  @override
  void initState() {
    super.initState();
    BackgroundMusic.start();
    _attempt = SortColorAttempt(
      activityId: 'NUM_45_SORT_COLOR_001',
      ageBand: '4-5',
      zone: 'sorting_market_plus',
      concept: 'color_sorting',
      itemsTotal: _allItems.length,
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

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
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    BackgroundMusic.stop();
    super.dispose();
  }

  void _onCorrectDrop(SortItem item) {
    if (_sortedIds.contains(item.id) || _removingIds.contains(item.id)) return;

    _attempt.recordDrop(true);
    GameSounds.correct();

    if (item.category == SortCategory.colorRed) {
      _redBasket.add(item);
    } else if (item.category == SortCategory.colorYellow) {
      _yellowBasket.add(item);
    } else {
      _greenBasket.add(item);
    }

    setState(() {
      _removingIds.add(item.id);
      _subtitle = 'හොඳයි! දිගටම කරමු.';
    });

    Future.delayed(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      setState(() {
        _removingIds.remove(item.id);
        _sortedIds.add(item.id);
      });
      if (_sortedIds.length == _allItems.length) {
        setState(() {
          _completed = true;
          _subtitle = 'හරිම හොඳයි! ඔයා පාට අනුව හරි ලෙස වෙන් කළා.';
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
      }
    });
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.recordDrop(false);
    GameSounds.wrong();
    setState(() {
      _subtitle = 'තව වරක් බලමු. මේකේ පාට මොකක්ද?';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameAsset(
            'assets/images/math-func/market.svg', // Or market.jpg
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Image.asset(
                'assets/images/math-func/market.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: Colors.blue[100])),
          ),
          Container(color: Colors.black.withOpacity(0.16)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double h = constraints.maxHeight;
                final double itemsH = (h * 0.26).clamp(84.0, 160.0);
                const double topPad = 10;
                const double gap1 = 8;
                const double gap2 = 10;
                const double botPad = 10;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: topPad),
                    MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                    const SizedBox(height: gap1),
                    Expanded(child: _buildBasketRow()),
                    const SizedBox(height: gap2),
                    if (!_completed)
                      SizedBox(
                        height: itemsH,
                        child: _buildDraggableItemsBox(),
                      ),
                    const SizedBox(height: botPad),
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
                child: SharedNextButton(onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const SortByShapeScene()),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBasketRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: _ColorSortingBasket(
            category: SortCategory.colorRed,
            color: Colors.red,
            droppedItems: _redBasket,
            onCorrectDrop: _onCorrectDrop,
          ),
        ),
        Expanded(
          child: _ColorSortingBasket(
            category: SortCategory.colorYellow,
            color: Colors.yellow,
            droppedItems: _yellowBasket,
            onCorrectDrop: _onCorrectDrop,
          ),
        ),
        Expanded(
          child: _ColorSortingBasket(
            category: SortCategory.colorGreen,
            color: Colors.green,
            droppedItems: _greenBasket,
            onCorrectDrop: _onCorrectDrop,
          ),
        ),
      ],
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
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -4)),
              ],
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: availableItems.map((item) {
                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _removingIds.contains(item.id) ? 0.0 : 1.0,
                  child: DraggableSortItem(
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

class _ColorSortingBasket extends StatefulWidget {
  final SortCategory category;
  final Color color;
  final List<SortItem> droppedItems;
  final void Function(SortItem item) onCorrectDrop;

  const _ColorSortingBasket({
    required this.category,
    required this.color,
    required this.droppedItems,
    required this.onCorrectDrop,
  });

  @override
  State<_ColorSortingBasket> createState() => _ColorSortingBasketState();
}

class _ColorSortingBasketState extends State<_ColorSortingBasket>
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
            color: Colors.white.withOpacity(isHovering ? 0.9 : 0.75),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isHovering ? widget.color : widget.color.withOpacity(0.5),
              width: isHovering ? 6 : 4,
            ),
            boxShadow: isHovering
                ? [
                    BoxShadow(
                        color: widget.color.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 5)
                  ]
                : [],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Visual Icon for Color
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.color, width: 3),
                ),
              ),
              // Dropped items
              if (widget.droppedItems.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.droppedItems.map((item) {
                      return Image.asset(
                        item.imagePath,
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
