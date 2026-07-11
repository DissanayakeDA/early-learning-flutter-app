import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/assets/app_assets.dart';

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
  bool _isNarrating = true;
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
      await _audioPlayer.play(AppAssets.audioSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
  }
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
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_sorting_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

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
    _audioPlayer.dispose();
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
        _playAudio('audio/themes/vesak_sorting_complete.mp3');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        _playAudio('audio/themes/vesak_sorting_correct.mp3');
      }
    } else {
      _playAudio('audio/themes/vesak_sorting_wrong.mp3');
    }
  }

    Widget _buildGuideOverlay() {
    if (_itemsToPlace.isEmpty) return const SizedBox.shrink();

    final nextItem = _itemsToPlace.first;
    final correctTarget = _targetMap[nextItem];
    
    final targetKeys = _placedItems.keys.toList();
    final targetIndex = targetKeys.indexOf(correctTarget!);

    Alignment endAlign = const Alignment(0.0, -0.18);
    if (targetIndex == 0) {
      endAlign = const Alignment(-0.45, -0.36);
    } else if (targetIndex == 1) {
      endAlign = const Alignment(0.45, -0.36);
    } else if (targetIndex == 2) {
      endAlign = const Alignment(-0.45, 0.08);
    } else if (targetIndex == 3) {
      endAlign = const Alignment(0.45, 0.08);
    }

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(nextItem),
        action: AvuruduGuideAction.drag,
        guideType: TeacherGuideType.hand,
        start: const Alignment(0.0, 0.70),
        end: endAlign,
        targets: [
          const Alignment(0.0, 0.70),
          endAlign,
        ],
      ),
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
      body: IgnorePointer(ignoring: _isNarrating, child: Stack(
        children: [
          const Positioned.fill(
            child: VesakMagicalBackground(),
          ),
          SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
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
                        onTap: () => _playAudio('audio/themes/vesak_sorting_prompt.mp3'),
                        child: Image(image: AppAssets.image('assets/images/items_and_objects/fairy_guide.png'),
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
_speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isHovering
                                    ? const Color(0xFFFFD166)
                                    : Colors.white.withValues(alpha: 0.2),
                                width: isHovering ? 3 : 1.5,
                              ),
                              boxShadow: isHovering
                                  ? [
                                      BoxShadow(
                                          color: const Color(0xFFFFD166).withValues(alpha: 0.3),
                                          blurRadius: 15,
                                          spreadRadius: 2)
                                    ]
                                  : [
                                      const BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 8,
                                          offset: Offset(0, 4))
                                    ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    targetName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (placed.isEmpty)
                                  Icon(Icons.arrow_downward_rounded,
                                      color: Colors.white.withValues(alpha: 0.4), size: 32)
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
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: isCompleted
                      ? Stack(
                          children: [
                            AutoNavigateOverlay(
                                activity: widget.activity, module: widget.module),
                            Center(
                              child: ScaleTransition(
                                scale: _successAnim,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Future.delayed(const Duration(seconds: 4), () {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AvuruduCompletionScreen(
                      completedActivity: widget.activity,
                      module: widget.module,
                    ),
                  ),
                );
              }
            });
                                    },
                                    icon: const Icon(Icons.star_rounded, size: 24),
                                    label: const Text('ඊළඟට',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFD166),
                                      foregroundColor: const Color(0xFF1E3A8A),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 40, vertical: 16),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20)),
                                      elevation: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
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
        ],
      )),
    );
  }

  Widget _buildItemCircle(String emoji, {bool isDragging = false}) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFD166), width: 2),
        boxShadow: isDragging
            ? [
                const BoxShadow(
                    color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))
              ]
            : [
                const BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
      ),
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: isDragging ? 48 : 36)),
      ),
    );
  }
}
