import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../widgets/auto_navigate_overlay.dart';

class PlacedDecoration {
  final String emoji;
  final Offset position;

  PlacedDecoration({required this.emoji, required this.position});
}

class DeepawaliDecorateDiyaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliDecorateDiyaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliDecorateDiyaGame> createState() =>
      _DeepawaliDecorateDiyaGameState();
}

class _DeepawaliDecorateDiyaGameState extends State<DeepawaliDecorateDiyaGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final List<String> _decorations = ['✨', '🌺', '🎨', '🌟', '🏵️'];
  final List<PlacedDecoration> _placedItems = [];

  @override
  void initState() {
    super.initState();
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
    if (_placedItems.length >= 5) {
      return 'හරිම ලස්සනයි! ඔයාගේ පහන නියමයි.';
    }
    return widget.activity.voicePrompt;
  }

  void _onAcceptDecoration(String emoji, Offset localPosition) {
    setState(() {
      _placedItems.add(PlacedDecoration(emoji: emoji, position: localPosition));
    });

    if (_placedItems.length == 5) {
      TtsHelper.speak('හරිම ලස්සනයි! ඔයාගේ පහන නියමයි.');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.length >= 5;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF3A0CA3), // Deep Purple
              Color(0xFFF72585), // Bright Pink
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
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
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
                            color: Color(0xFF7A1F2B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Main Game Area (The Diya) ---
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: DragTarget<String>(
                    onWillAcceptWithDetails: (details) => !isCompleted,
                    onAcceptWithDetails: (details) {
                      RenderBox box = context.findRenderObject() as RenderBox;
                      final localPos = box.globalToLocal(details.offset);
                      // Adjust offset relative to the drag target visually
                      _onAcceptDecoration(details.data,
                          Offset(localPos.dx - 40, localPos.dy - 180));
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Base Diya Emoji (huge)
                          Container(
                            decoration: BoxDecoration(
                              color: candidateData.isNotEmpty
                                  ? Colors.white24
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: const Text('🪔',
                                style: TextStyle(fontSize: 250)),
                          ),

                          // Placed Decorations
                          ..._placedItems.map((item) {
                            return Positioned(
                              left: item.position.dx,
                              top: item.position.dy,
                              child: Text(item.emoji,
                                  style: const TextStyle(fontSize: 40)),
                            );
                          }),

                          // Success Overlay
                          if (isCompleted)
                            Center(
                              child: ScaleTransition(
                                scale: _successAnim,
                                child: Container(
                                  padding: const EdgeInsets.all(30),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        color: const Color(0xFFFFB703),
                                        width: 5),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 20,
                                          offset: Offset(0, 10))
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🎉',
                                          style: TextStyle(fontSize: 80)),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'ලස්සනයි!',
                                        style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFF72585)),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AvuruduCompletionScreen(
                                              completedActivity:
                                                  widget.activity,
                                              module: widget.module,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(Icons.star,
                                            color: Colors.white),
                                        label: const Text('ඉදිරියට',
                                            style: TextStyle(fontSize: 20)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFFFB703),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 30, vertical: 15),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // --- Draggable Decorations Area ---
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
                  ),
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _decorations.map((emoji) {
                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Draggable<String>(
                              data: emoji,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 60)),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 50)),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2))
                                  ],
                                ),
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 50)),
                              ),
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
}
