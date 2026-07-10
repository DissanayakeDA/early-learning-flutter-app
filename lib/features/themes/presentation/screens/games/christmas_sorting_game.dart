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
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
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
        final accentColor = isHovering ? const Color(0xFF2EC4B6) : const Color(0xFF4361EE); // Snowy Teal vs Snowy Blue

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: isHovering
                ? Colors.white.withOpacity(0.3)
                : Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor,
              width: isHovering ? 5.0 : 3.0,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                offset: const Offset(0, 3),
                blurRadius: 0,
              )
            ],
          ),
          child: Center(
            child: placed != null
                ? Text(placed, style: const TextStyle(fontSize: 44))
                : Icon(
                    Icons.add_circle_outline_rounded,
                    color: accentColor,
                    size: 32,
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

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: ChristmasBackground(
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
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity,
                          module: widget.module,
                        )
                      : Display3DContainer(
                          borderAccent: const Color(0xFF2F9E44), // Forest Green
                          backgroundColor: Colors.white.withOpacity(0.9),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Center(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: _itemsToPlace.map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                    child: Draggable<String>(
                                      data: item,
                                      feedback: Material(
                                        color: Colors.transparent,
                                        child: Text(item, style: const TextStyle(fontSize: 75)),
                                      ),
                                      childWhenDragging: Opacity(
                                        opacity: 0.3,
                                        child: Text(item, style: const TextStyle(fontSize: 55)),
                                      ),
                                      child: Option3DCard(
                                        borderAccent: const Color(0xFFE53935), // Berry Red
                                        borderRadius: 20,
                                        width: 80,
                                        height: 80,
                                        child: Center(
                                          child: Text(item, style: const TextStyle(fontSize: 48)),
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
        ),
      )),
    );
  }
}

class Display3DContainer extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;

  const Display3DContainer({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width,
    this.height,
    this.borderRadius = 28,
    this.backgroundColor = Colors.white,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class Option3DCard extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;

  const Option3DCard({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: EdgeInsets.zero,
        child: child,
      ),
    );
  }
}
