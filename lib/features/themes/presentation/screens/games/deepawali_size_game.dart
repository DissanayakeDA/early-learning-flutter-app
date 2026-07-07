import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';

class DeepawaliSizeGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliSizeGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliSizeGame> createState() => _DeepawaliSizeGameState();
}

class _DeepawaliSizeGameState extends State<DeepawaliSizeGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The 3 sizes of the item (small to big)
  final List<double> _sizes = [50.0, 90.0, 140.0];

  // Labels for the sizes to help children
  final List<String> _sizeLabels = ['පොඩි', 'මැද', 'ලොකු'];

  // The shuffled draggables we still need to place
  List<double> _itemsToPlace = [];

  // The currently placed items in order (0=small, 1=medium, 2=big)
  List<double?> _placedItems = [null, null, null];

  @override
  void initState() {
    super.initState();
    _itemsToPlace = List.from(_sizes)..shuffle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.70),
        end: const Alignment(0.0, -0.12),
        targets: const [
          Alignment(-0.45, 0.70),
          Alignment(0.0, 0.70),
          Alignment(0.45, 0.70),
          Alignment(-0.45, -0.12),
          Alignment(0.0, -0.12),
          Alignment(0.45, -0.12),
        ],
      );
    });
    ThemeSounds.play('audio/themes/deepawali_size_prompt.mp3');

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
      return 'සුපිරි! ඔයා ප්‍රමාණය අනුව පිළිවෙළට තැබීම සාර්ථකව නිම කළා.';
    }
    return 'දීපාවලි පහන් කුඩාම එකේ සිට විශාලම එක දක්වා පිළිවෙළට තබන්න!';
  }

  void _onItemDropped(double sizeData, int targetIndex) {
    if (_sizes[targetIndex] == sizeData) {
      setState(() {
        _itemsToPlace.remove(sizeData);
        _placedItems[targetIndex] = sizeData;
      });

      if (_placedItems.every((item) => item != null)) {
        ThemeSounds.play('audio/themes/deepawali_size_completed.mp3');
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
    // Scale container size proportionally for visual cue
    final double zoneSize = 100.0 + (index * 30.0);

    return DragTarget<double>(
      onWillAcceptWithDetails: (details) => placedSize == null,
      onAcceptWithDetails: (details) => _onItemDropped(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: zoneSize,
              height: zoneSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isHovering 
                    ? const Color(0xFFFFB703).withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isHovering 
                      ? const Color(0xFFFB5607) 
                      : const Color(0xFFFFB703).withValues(alpha: 0.6),
                  width: isHovering ? 4 : 2,
                  style: placedSize != null ? BorderStyle.none : BorderStyle.solid,
                ),
                boxShadow: isHovering 
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFFB703).withValues(alpha: 0.5),
                          blurRadius: 12,
                          spreadRadius: 2,
                        )
                      ]
                    : [],
              ),
              child: placedSize != null
                  ? Center(
                      child: Text(
                        '🪔',
                        style: TextStyle(
                          fontSize: placedSize * 0.9, 
                          fontFamily: 'Roboto',
                        ),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 24 + (index * 6),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF3A0CA3).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFFB703).withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Text(
                _sizeLabels[index],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.every((item) => item != null);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_size_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_size_prompt.mp3');
                  }
                },
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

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
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                            child: const Text(
                              '✨',
                              style: TextStyle(
                                fontSize: 150,
                                fontFamily: 'Roboto',
                              ),
                            ),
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
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFFFB703).withValues(alpha: 0.6),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, 
                          module: widget.module,
                        )
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: _itemsToPlace.map((sizeData) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                  ),
                                  child: Draggable<double>(
                                    data: sizeData,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Container(
                                        width: sizeData + 20,
                                        height: sizeData + 20,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFE5D9).withValues(alpha: 0.9),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFFFFB703),
                                            width: 2,
                                          ),
                                        ),
                                        child: Text(
                                          '🪔',
                                          style: TextStyle(
                                            fontSize: sizeData * 0.8,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Container(
                                        width: sizeData + 20,
                                        height: sizeData + 20,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '🪔',
                                          style: TextStyle(
                                            fontSize: sizeData * 0.8,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: Container(
                                      width: sizeData + 20,
                                      height: sizeData + 20,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.95),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFFFB703),
                                          width: 3,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.1),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: Text(
                                        '🪔',
                                        style: TextStyle(
                                          fontSize: sizeData * 0.8,
                                          fontFamily: 'Roboto',
                                        ),
                                      ),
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
