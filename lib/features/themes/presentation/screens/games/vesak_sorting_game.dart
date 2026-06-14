import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

class VesakSortingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakSortingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakSortingGame> createState() => _VesakSortingGameState();
}

class _VesakSortingGameState extends State<VesakSortingGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _targetMap = {
    '🏮': 'කූඩු වැල',
    '🌸': 'මල් වට්ටිය',
    '🚩': 'කොඩි වැල',
    '🍃': 'පන්සල් තණතලය',
    '📖': 'පන්සල් තණතලය',
    '🍚': 'පන්සල් තණතලය',
  };

  final Map<String, String> _itemNames = {
    '🏮': 'වෙසක් කූඩුව',
    '🌸': 'මල්',
    '🚩': 'බෞද්ධ කොඩිය',
    '🍃': 'බෝ පත්ර සැරසිල්ල',
    '📖': 'පිරිත් පොත',
    '🍚': 'දන්සල් කෝප්පය',
  };

  List<String> _itemsToPlace = ['🏮', '🌸', '🚩', '🍃', '📖', '🍚'];
  Map<String, List<String>> _placedItems = {
    'කූඩු වැල': [],
    'මල් වට්ටිය': [],
    'කොඩි වැල': [],
    'පන්සල් තණතලය': [],
  };

  @override
  void initState() {
    super.initState();
    _itemsToPlace.shuffle();
    TtsHelper.speak(_speechText);

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_itemsToPlace.isEmpty) {
      return 'හරිම හොඳයි! ඔයා වෙසක් සිරි සම්පූර්ණ කළා.';
    }
    return 'වෙසක් දේවල් හරි තැනට අදිමු.';
  }

  void _onItemDropped(String item, String target) {
    if (_targetMap[item] == target) {
      setState(() {
        _itemsToPlace.remove(item);
        _placedItems[target]!.add(item);
      });
      if (_itemsToPlace.isEmpty) {
        TtsHelper.speak('හරිම හොඳයි! ඔයා වෙසක් සිරි සම්පූර්ණ කළා.');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        TtsHelper.speak('සුපිරි! ඒක හරි තැන.');
      }
    } else {
      TtsHelper.speak('නැවත බලමු.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _itemsToPlace.isEmpty;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2C3E73),
              Color(0xFF5A4E9B),
              Color(0xFFF4C95D),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4E2F14),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFF4C95D), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => TtsHelper.speak(_speechText),
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFF8E7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Drop Zones ---
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: _placedItems.keys.map((targetName) {
                      return DragTarget<String>(
                        onWillAcceptWithDetails: (details) => true,
                        onAcceptWithDetails: (details) {
                          _onItemDropped(details.data, targetName);
                        },
                        builder: (context, candidateData, rejectedData) {
                          final isHovering = candidateData.isNotEmpty;
                          final placed = _placedItems[targetName]!;

                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF6E4B2A),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isHovering
                                    ? const Color(0xFFFFD66B)
                                    : const Color(0xFFD9A441),
                                width: isHovering ? 4 : 2,
                              ),
                              boxShadow: isHovering
                                  ? [
                                      const BoxShadow(
                                          color: Color(0xFFFFD66B),
                                          blurRadius: 10,
                                          spreadRadius: 2)
                                    ]
                                  : [],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3E2712),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    targetName,
                                    style: const TextStyle(
                                        color: Color(0xFFFFF8E7),
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (placed.isEmpty)
                                  const Icon(Icons.arrow_downward_rounded,
                                      color: Colors.white38, size: 32)
                                else
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 4,
                                    children: placed
                                        .map((item) => Text(item,
                                            style:
                                                const TextStyle(fontSize: 32)))
                                        .toList(),
                                  ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),

              // --- Bottom Tray (Draggable Items) ---
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3D6),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFD9A441), width: 3),
                  ),
                  child: isCompleted
                      ? Center(
                          child: ScaleTransition(
                            scale: _successAnim,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AvuruduCompletionScreen(
                                        completedActivity: widget.activity,
                                        module: widget.module,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.star_rounded, size: 24),
                                label: const Text('ඊළඟට',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4C95D),
                                  foregroundColor: const Color(0xFF4E2F14),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 40, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                  elevation: 8,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: _itemsToPlace.map((item) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Draggable<String>(
                                    data: item,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: _buildItemCircle(item,
                                          isDragging: true),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: _buildItemCircle(item),
                                    ),
                                    child: _buildItemCircle(item),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemCircle(String emoji, {bool isDragging = false}) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD9A441), width: 2),
        boxShadow: isDragging
            ? [
                const BoxShadow(
                    color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))
              ]
            : [],
      ),
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: isDragging ? 48 : 36)),
      ),
    );
  }
}
