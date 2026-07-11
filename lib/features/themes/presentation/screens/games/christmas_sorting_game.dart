import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/christmas_game_kit.dart';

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
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _targetMap = {
    '⭐': 'Top',
    '🔔': 'Left',
    '🍬': 'Right',
    '🎁': 'Bottom',
  };

  final List<String> _itemsToPlace = ['⭐', '🔔', '🍬', '🎁'];
  final Map<String, String?> _placedItems = {
    'Top': null,
    'Left': null,
    'Right': null,
    'Bottom': null,
  };

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _itemsToPlace.shuffle();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_sorting_prompt.mp3');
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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _successCtrl.dispose();
    super.dispose();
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
        final accentColor = isHovering ? kChristmasTeal : kChristmasGold;

        return ChristmasPulseGlow(
          active: isHovering,
          color: accentColor,
          borderRadius: 40,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isHovering
                  ? Colors.white.withOpacity(0.3)
                  : Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: accentColor,
                width: isHovering ? 5.0 : 3.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.25),
                  offset: const Offset(0, 3),
                  blurRadius: 0,
                )
              ],
            ),
            child: Center(
              child: placed != null
                  ? TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: child,
                        );
                      },
                      child: Text(placed, style: const TextStyle(fontSize: 46)),
                    )
                  : Icon(
                      Icons.add_circle_outline_rounded,
                      color: accentColor.withOpacity(0.8),
                      size: 32,
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGuideOverlay() {
    if (_itemsToPlace.isEmpty) return const SizedBox.shrink();

    final nextItem = _itemsToPlace.first;
    final correctTarget = _targetMap[nextItem];

    Alignment endAlign = const Alignment(0.0, -0.18);
    if (correctTarget == 'Top') {
      endAlign = const Alignment(0.0, -0.45);
    } else if (correctTarget == 'Left') {
      endAlign = const Alignment(-0.45, -0.15);
    } else if (correctTarget == 'Right') {
      endAlign = const Alignment(0.45, -0.15);
    } else if (correctTarget == 'Bottom') {
      endAlign = const Alignment(0.0, 0.15);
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
    final placedCount = 4 - _itemsToPlace.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: ChristmasBackground(
          child: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    // ── Progress Bar ───────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 8.0),
                      child: ChristmasProgressBar(
                        total: 4,
                        filled: placedCount,
                      ),
                    ),

                    // ── Tree & Drop Zones ──────────────────────────
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Large Tree Emoji in center
                            const Opacity(
                              opacity: 0.95,
                              child: Text('🎄',
                                  style: TextStyle(fontSize: 240)),
                            ),

                            // Drop zones positioned on the tree
                            Positioned(top: 15, child: _buildDropZone('Top')),
                            Positioned(
                                left: 70,
                                top: 150,
                                child: _buildDropZone('Left')),
                            Positioned(
                                right: 70,
                                top: 150,
                                child: _buildDropZone('Right')),
                            Positioned(
                                bottom: 20, child: _buildDropZone('Bottom')),

                            if (isCompleted)
                              const Positioned.fill(
                                child: ChristmasCompletionBurst(),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // ── Bottom Tray (Draggable Items) ──────────────
                    Expanded(
                      flex: 1,
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: isCompleted
                            ? Stack(
                                children: [
                                  AutoNavigateOverlay(
                                    activity: widget.activity,
                                    module: widget.module,
                                  ),
                                  ScaleTransition(
                                    scale: _successAnim,
                                    child: ChristmasNextButton(
                                      onTap: () {
                                        final nav = Navigator.of(context);
                                        Future.delayed(
                                            const Duration(seconds: 4), () {
                                          if (mounted) {
                                            nav.pushReplacement(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AvuruduCompletionScreen(
                                                  completedActivity:
                                                      widget.activity,
                                                  module: widget.module,
                                                ),
                                              ),
                                            );
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              )
                            : christmasGlassCard(
                                borderColor: kChristmasGreen,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Center(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: _itemsToPlace.map((item) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16.0),
                                          child: Draggable<String>(
                                            data: item,
                                            feedback: ChristmasDragLift(
                                              child: Text(item,
                                                  style: const TextStyle(
                                                      fontSize: 70)),
                                            ),
                                            childWhenDragging: Opacity(
                                              opacity: 0.25,
                                              child: Text(item,
                                                  style: const TextStyle(
                                                      fontSize: 55)),
                                            ),
                                            child: ChristmasHoverFloat(
                                              amplitude: 3,
                                              delay: Duration(
                                                  milliseconds:
                                                      _itemsToPlace
                                                              .indexOf(item) *
                                                          200),
                                              child: ChristmasGlassOption(
                                                accent: kChristmasRed,
                                                radius: 20,
                                                padding: EdgeInsets.zero,
                                                child: SizedBox(
                                                  width: 76,
                                                  height: 76,
                                                  child: Center(
                                                    child: Text(item,
                                                        style: const TextStyle(
                                                            fontSize: 44)),
                                                  ),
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
                    ),
                  ],
                ),
                _buildGuideOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
