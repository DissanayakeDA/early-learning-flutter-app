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

class DeepawaliSweetTrayGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliSweetTrayGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliSweetTrayGame> createState() => _DeepawaliSweetTrayGameState();
}

class _DeepawaliSweetTrayGameState extends State<DeepawaliSweetTrayGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final int _totalItems = 3;
  int _droppedCount = 0;

  final List<String> _items = ['🥮', '🍡', '🥟'];
  final List<bool> _isDropped = [false, false, false];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.10),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.10),
        ],
      );
    });
    ThemeSounds.play('audio/themes/deepawali_sweet_tray_prompt.mp3');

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
    if (_droppedCount == _totalItems) {
      return 'නියමයි! ඔයා දීපාවලි රසකැවිලි තැටිය සාර්ථකව සූදානම් කළා.';
    }
    return 'දීපාවලි මේසයට ලඩ්ඩු සහ රසකැවිලි එකතු කරලා තැටිය සම්පූර්ණ කරමු.';
  }

  void _onItemDropped(int index) {
    if (!_isDropped[index]) {
      setState(() {
        _isDropped[index] = true;
        _droppedCount++;
      });

      if (_droppedCount == _totalItems) {
        ThemeSounds.play('audio/themes/deepawali_sweet_tray_completed.mp3');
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
                    ThemeSounds.play('audio/themes/deepawali_sweet_tray_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_sweet_tray_prompt.mp3');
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

              // --- Main Game Area (Target) ---
              Expanded(
                flex: 3,
                child: Center(
                  child: DragTarget<int>(
                    onWillAcceptWithDetails: (details) => !_isDropped[details.data],
                    onAcceptWithDetails: (details) {
                      _onItemDropped(details.data);
                    },
                    builder: (context, candidateData, rejectedData) {
                      final isHovering = candidateData.isNotEmpty;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          color: isHovering 
                              ? const Color(0xFFFFF3CD).withValues(alpha: 0.9)
                              : const Color(0xFFFFFDF0).withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isHovering
                                ? const Color(0xFFFB5607)
                                : const Color(0xFFFFB703),
                            width: isHovering ? 8 : 6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFB703).withValues(alpha: 0.4),
                              blurRadius: isHovering ? 25 : 15,
                              spreadRadius: isHovering ? 4 : 2,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_droppedCount == 0)
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '🏵️',
                                      style: TextStyle(
                                        fontSize: 80,
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'රසකැවිලි තැටිය',
                                      style: TextStyle(
                                        color: const Color(0xFF7A1F2B).withValues(alpha: 0.7),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Show items in the tray
                            if (_droppedCount > 0)
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                alignment: WrapAlignment.center,
                                children: List.generate(_items.length, (index) {
                                  if (_isDropped[index]) {
                                    return Container(
                                      width: 70,
                                      height: 70,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFFFD166),
                                          width: 2,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 4,
                                            offset: Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: Text(
                                        _items[index],
                                        style: const TextStyle(
                                          fontSize: 42,
                                          fontFamily: 'Roboto',
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox(width: 70, height: 70);
                                }),
                              ),

                            if (isCompleted)
                              ScaleTransition(
                                scale: _successAnim,
                                child: const Center(
                                  child: Text(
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
                              children: List.generate(_items.length, (index) {
                                if (_isDropped[index]) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                                    child: SizedBox(width: 80, height: 80),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                  ),
                                  child: Draggable<int>(
                                    data: index,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Container(
                                        width: 80,
                                        height: 80,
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
                                          _items[index],
                                          style: const TextStyle(
                                            fontSize: 50,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Container(
                                        width: 85,
                                        height: 85,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          _items[index],
                                          style: const TextStyle(
                                            fontSize: 50,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: Container(
                                      width: 85,
                                      height: 85,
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
                                        _items[index],
                                        style: const TextStyle(
                                          fontSize: 50,
                                          fontFamily: 'Roboto',
                                        ),
                                      ),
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
