import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

class DeepawaliSortingDiyaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliSortingDiyaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliSortingDiyaGame> createState() =>
      _DeepawaliSortingDiyaGameState();
}

class _DeepawaliSortingDiyaGameState extends State<DeepawaliSortingDiyaGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final int _totalItems = 4;
  int _droppedCount = 0;

  // The draggables
  final List<String> _items = ['🪔', '🪔', '🪔', '🪔'];
  final List<bool> _isDropped = [false, false, false, false];

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/deepawali_sorting_diya_prompt.mp3');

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
    if (_droppedCount == _totalItems) {
      return 'නියමයි! ඔයා පහන් සරසන්න ඕනේ දේවල් විතරක් තෝරලා තැටියට දැම්මා.';
    }
    return 'පහන් ලස්සනට සරසන්න ඕනේ දේවල් විතරක් ම තෝරලා තැටියට දාමු!';
  }

  void _onItemDropped(int index) {
    if (!_isDropped[index]) {
      setState(() {
        _isDropped[index] = true;
        _droppedCount++;
      });

      if (_droppedCount == _totalItems) {
        ThemeSounds.play('audio/themes/deepawali_sorting_diya_completed.mp3');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        ThemeSounds.playCorrectVoice();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _droppedCount == _totalItems;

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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8338EC), // Purple
              Color(0xFFFFBE0B), // Deepawali Yellow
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
                        Border.all(color: const Color(0xFFFF006E), width: 3),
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
                        onTap: () {
                          if (isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_sorting_diya_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_sorting_diya_prompt.mp3');
                          }
                        },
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

              // --- Main Game Area (Target) ---
              Expanded(
                flex: 3,
                child: Center(
                  child: DragTarget<int>(
                    onWillAcceptWithDetails: (details) => true,
                    onAcceptWithDetails: (details) {
                      _onItemDropped(details.data);
                    },
                    builder: (context, candidateData, rejectedData) {
                      final isHovering = candidateData.isNotEmpty;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: isHovering ? Colors.white54 : Colors.white30,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isHovering
                                ? const Color(0xFFFF006E)
                                : Colors.white60,
                            width: isHovering ? 8 : 4,
                          ),
                          boxShadow: isHovering
                              ? const [
                                  BoxShadow(
                                      color: Colors.black26, blurRadius: 20)
                                ]
                              : [],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // The Box icon
                            const Text('📥', style: TextStyle(fontSize: 100)),

                            // Show how many items are in the box
                            if (_droppedCount > 0)
                              Positioned(
                                bottom: 20,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    _droppedCount,
                                    (index) => const Text('🪔',
                                        style: TextStyle(fontSize: 30)),
                                  ),
                                ),
                              ),

                            if (isCompleted)
                              ScaleTransition(
                                scale: _successAnim,
                                child: const Center(
                                  child: Text('🎉',
                                      style: TextStyle(fontSize: 120)),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // --- Draggables Area ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFFF006E), width: 3),
                  ),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_items.length, (index) {
                                if (_isDropped[index]) {
                                  return const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 16.0),
                                    child: SizedBox(width: 80, height: 80),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Draggable<int>(
                                    data: index,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text(_items[index],
                                          style: const TextStyle(fontSize: 80)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(_items[index],
                                          style: const TextStyle(fontSize: 60)),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 4,
                                              offset: Offset(0, 2))
                                        ],
                                      ),
                                      child: Text(_items[index],
                                          style: const TextStyle(fontSize: 60)),
                                    ),
                                  ),
                                );
                              }),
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
