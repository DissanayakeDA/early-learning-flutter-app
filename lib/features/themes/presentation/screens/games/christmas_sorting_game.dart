import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.70),
        end: const Alignment(0.0, -0.18),
        targets: const [
          Alignment(0.0, 0.70),
          Alignment(-0.45, -0.18),
          Alignment(0.45, -0.18),
        ],
      );
    });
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
        ThemeSounds.play('audio/themes/christmas_sorting_completed.mp3');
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

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: isHovering
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: isHovering ? const Color(0xFFFFD166) : Colors.white54,
              width: isHovering ? 4 : 2.5,
            ),
            boxShadow: isHovering
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFD166).withValues(alpha: 0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: Center(
            child: placed != null
                ? Text(placed, style: const TextStyle(fontSize: 44))
                : Icon(Icons.add_circle_outline_rounded,
                    color: isHovering ? const Color(0xFFFFD166) : Colors.white38,
                    size: 30),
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
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_sorting_prompt.mp3'),
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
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
                      const Opacity(
                        opacity: 0.9,
                        child: Text('🎄', style: TextStyle(fontSize: 250)),
                      ),

                      // Drop zones positioned on the tree
                      Positioned(top: 30, child: _buildDropZone('Top')),
                      Positioned(
                          left: 60, top: 170, child: _buildDropZone('Left')),
                      Positioned(
                          right: 60, top: 170, child: _buildDropZone('Right')),
                      Positioned(bottom: 25, child: _buildDropZone('Bottom')),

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
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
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
                                          style: const TextStyle(fontSize: 75)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 55)),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFFFFD166).withValues(alpha: 0.6),
                                          width: 2,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 6,
                                              offset: Offset(0, 3))
                                        ],
                                      ),
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 48)),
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
