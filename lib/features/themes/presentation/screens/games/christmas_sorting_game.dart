import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

class ChristmasSortingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasSortingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasSortingGame> createState() => _ChristmasSortingGameState();
}

class _ChristmasSortingGameState extends State<ChristmasSortingGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _targetMap = {
    '⭐': 'Top',
    '🔔': 'Left',
    '🍬': 'Right',
    '🎁': 'Bottom',
  };

  List<String> _itemsToPlace = ['⭐', '🔔', '🍬', '🎁'];
  Map<String, String?> _placedItems = {
    'Top': null,
    'Left': null,
    'Right': null,
    'Bottom': null,
  };

  @override
  void initState() {
    super.initState();
    _itemsToPlace.shuffle();
    ThemeSounds.play('audio/themes/christmas_sorting_prompt.mp3');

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
      return 'හරිම ලස්සනයි! නත්තල් ගස ලස්සනට හැඩ කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemDropped(String item, String target) {
    if (_targetMap[item] == target) {
      setState(() {
        _itemsToPlace.remove(item);
        _placedItems[target] = item;
      });
      if (_itemsToPlace.isEmpty) {
        ThemeSounds.playCorrectVoice();
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        ThemeSounds.playCorrectVoice();
      }
    } else {
      ThemeSounds.playWrongVoice();
    }
  }

  Widget _buildDropZone(String targetName) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => _placedItems[targetName] == null,
      onAcceptWithDetails: (details) {
        _onItemDropped(details.data, targetName);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final placed = _placedItems[targetName];

        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: isHovering ? Colors.white54 : Colors.white24,
            shape: BoxShape.circle,
            border: Border.all(
              color: isHovering ? const Color(0xFFFFD166) : Colors.white60,
              width: 3,
            ),
          ),
          child: Center(
            child: placed != null
                ? Text(placed, style: const TextStyle(fontSize: 50))
                : const Icon(Icons.arrow_downward,
                    color: Colors.white, size: 30),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _itemsToPlace.isEmpty;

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
              Color(0xFF1D3557), // Night Blue
              Color(0xFF2A9D8F), // Pine Green
              Color(0xFFE63946), // Christmas Red Base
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
                        Border.all(color: const Color(0xFFFFD166), width: 3),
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
                        onTap: () => ThemeSounds.play('audio/themes/christmas_sorting_prompt.mp3'),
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

              // --- Tree & Drop Zones ---
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Large Tree Emoji in center
                      const Text('🎄', style: TextStyle(fontSize: 250)),

                      // Drop zones
                      Positioned(top: 20, child: _buildDropZone('Top')),
                      Positioned(
                          left: 40, top: 180, child: _buildDropZone('Left')),
                      Positioned(
                          right: 40, top: 180, child: _buildDropZone('Right')),
                      Positioned(bottom: 20, child: _buildDropZone('Bottom')),

                      if (isCompleted)
                        Center(
                          child: ScaleTransition(
                            scale: _successAnim,
                            child: const Text('✨',
                                style: TextStyle(fontSize: 150)),
                          ),
                        ),
                    ],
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
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFFFD166), width: 3),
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
                              children: _itemsToPlace.map((item) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0),
                                  child: Draggable<String>(
                                    data: item,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 80)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 60)),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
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
                                      child: Text(item,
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
