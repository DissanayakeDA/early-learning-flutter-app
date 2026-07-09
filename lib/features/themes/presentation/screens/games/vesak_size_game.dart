import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';

import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class VesakSizeGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakSizeGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakSizeGame> createState() => _VesakSizeGameState();
}

class _VesakSizeGameState extends State<VesakSizeGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The 3 sizes of the item (small to big)
  final List<double> _sizes = [50.0, 90.0, 140.0];

  // The shuffled draggables we still need to place
  List<double> _itemsToPlace = [];

  // The currently placed items in order (0=small, 1=medium, 2=big)
  List<double?> _placedItems = [null, null, null];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    _itemsToPlace = List.from(_sizes)..shuffle();
    // Handled by dynamic pointer logic in build
    ThemeSounds.play('audio/themes/vesak_size_prompt.mp3');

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
    if (_placedItems.every((item) => item != null)) {
      return ThemeLocalizer.translate('vesak_size_completed', 'හරිම ලස්සනයි! ඔයා නෙළුම් මල් පිළිවෙළට හැදුවා.');
    }
    return widget.activity.voicePrompt;
  }

  void _onItemDropped(double sizeData, int targetIndex) {
    if (_sizes[targetIndex] == sizeData) {
      setState(() {
        _itemsToPlace.remove(sizeData);
        _placedItems[targetIndex] = sizeData;
      });

      if (_placedItems.every((item) => item != null)) {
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

  Widget _buildDropZone(int index) {
    final placedSize = _placedItems[index];

    return DragTarget<double>(
      onWillAcceptWithDetails: (details) => placedSize == null,
      onAcceptWithDetails: (details) => _onItemDropped(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return Container(
          width: 140, // max width to accommodate the biggest diya
          height: 180,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: isHovering ? Colors.white54 : Colors.transparent,
            border: Border(
                bottom: BorderSide(
                    color: const Color(0xFFFFBE0B), width: isHovering ? 5 : 2)),
          ),
          child: placedSize != null
              ? Text('🪷', style: TextStyle(fontSize: placedSize))
              : const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: Icon(Icons.arrow_downward,
                      color: Colors.white54, size: 40),
                ),
        );
      },
    );
  }

  Widget _buildGuideOverlay() {
    if (_placedItems.every((item) => item != null)) return const SizedBox.shrink();
    
    double targetSize = 0;
    int targetIndex = 0;
    for (int i=0; i<3; i++) {
       if (_placedItems[i] == null) {
          targetSize = _sizes[i];
          targetIndex = i;
          break;
       }
    }
    
    final fromIndex = _itemsToPlace.indexOf(targetSize);
    final startX = (fromIndex - (_itemsToPlace.length - 1)/2.0) * 0.6; 
    final endX = (targetIndex - 1.0) * 0.45;
    
    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(targetSize),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.70),
        end: Alignment(endX, -0.22),
        targets: [
          Alignment(startX, 0.70),
          Alignment(endX, -0.22),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.every((item) => item != null);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: "", // Textless
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: Stack(
        children: [
          const Positioned.fill(
            child: VesakMagicalBackground(),
          ),
          SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
              // --- Instruction Card Removed ---

              // --- Drop Zones ---
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildDropZone(0), // Small
                          _buildDropZone(1), // Medium
                          _buildDropZone(2), // Big
                        ],
                      ),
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
                        Border.all(color: const Color(0xFFFFB703), width: 5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFFD49702),
                        offset: Offset(0, 5),
                        blurRadius: 0,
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
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: _itemsToPlace.map((sizeData) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Draggable<double>(
                                    data: sizeData,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text('🪷',
                                          style: TextStyle(fontSize: sizeData)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text('🪷',
                                          style: TextStyle(fontSize: sizeData)),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFF2EC4B6),
                                          width: 4,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xFF1B8278),
                                            offset: Offset(0, 4),
                                            blurRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: Text('🪷',
                                          style: TextStyle(fontSize: sizeData)),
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
              _buildGuideOverlay(),
            ],
          ),
        ),
      ],
      )),
    );
  }
}
