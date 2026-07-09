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

class ChristmasShadowGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasShadowGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasShadowGame> createState() => _ChristmasShadowGameState();
}

class _ChristmasShadowGameState extends State<ChristmasShadowGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _items = {
    '🎄': 'නත්තල් ගස',
    '⭐': 'තරුව',
    '🎁': 'තෑග්ග',
    '🍬': 'කැන්ඩි',
    '🔔': 'සීනුව',
  };

  List<String> _shuffledDraggables = [];
  List<String> _shuffledTargets = [];
  final Map<String, bool> _matched = {};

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

    _shuffledDraggables = _items.keys.toList()..shuffle();
    _shuffledTargets = _items.keys.toList()..shuffle();

    for (var key in _items.keys) {
      _matched[key] = false;
    }

    
    ThemeSounds.play('audio/themes/christmas_shadow_prompt.mp3');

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
    if (_matched.values.every((m) => m)) {
      return 'සුපිරි! ඔයා හැම සෙවණැල්ලක්ම ගැළපුවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onMatch(String item) {
    setState(() {
      _matched[item] = true;
    });

    if (_matched.values.every((m) => m)) {
      ThemeSounds.play('audio/themes/christmas_shadow_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.playCorrectVoice();
    }
  }

    Widget _buildGuideOverlay() {
    if (_matched.values.every((m) => m)) return const SizedBox.shrink();

    final unmatchedItem = _shuffledDraggables.firstWhere((item) => !_matched[item]!);
    final fromIndex = _shuffledDraggables.indexOf(unmatchedItem);
    final toIndex = _shuffledTargets.indexOf(unmatchedItem);

    // spaceEvenly distributes 5 items into 6 gaps: 1/6, 2/6, 3/6, 4/6, 5/6
    final startY = ((fromIndex + 1) / 6.0) * 2.0 - 1.0;
    final endY = ((toIndex + 1) / 6.0) * 2.0 - 1.0;

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(unmatchedItem),
        action: AvuruduGuideAction.drag,
        start: Alignment(-0.5, startY),
        end: Alignment(0.5, endY),
        targets: [
          Alignment(-0.5, startY),
          Alignment(0.5, endY),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _matched.values.every((m) => m);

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
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_shadow_prompt.mp3'),
                child: Text(
                  _speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // Draggables (Colored items)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _shuffledDraggables.map((item) {
                            if (_matched[item]!) {
                              return const SizedBox(height: 74, width: 74); // Empty space if matched
                            }
                            return Draggable<String>(
                              data: item,
                              onDraggableCanceled: (_, __) => ThemeSounds.playWrongVoice(),
                              feedback: Material(
                                color: Colors.transparent,
                                child: Text(item, style: const TextStyle(fontSize: 80)),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.2,
                                child: Text(item, style: const TextStyle(fontSize: 60)),
                              ),
                              child: Option3DCard(
                                borderAccent: const Color(0xFFE53935), // Berry Red for items
                                borderRadius: 20,
                                width: 74,
                                height: 74,
                                child: Center(
                                  child: Text(item, style: const TextStyle(fontSize: 44)),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      // DragTargets (Shadows)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _shuffledTargets.map((item) {
                            final isMatched = _matched[item]!;
                            return DragTarget<String>(
                              onWillAcceptWithDetails: (details) => details.data == item,
                              onAcceptWithDetails: (details) => _onMatch(item),
                              builder: (context, candidateData, rejectedData) {
                                final isHovering = candidateData.isNotEmpty;
                                final accentColor = isMatched
                                    ? const Color(0xFF2F9E44) // Forest Green when matched
                                    : (isHovering ? const Color(0xFF2EC4B6) : const Color(0xFF4361EE)); // Snowy Teal vs Snowy Blue
                                
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 74,
                                  height: 74,
                                  decoration: BoxDecoration(
                                    color: isMatched
                                        ? const Color(0xFFE8F5E9) // soft green back
                                        : Colors.black.withOpacity(isHovering ? 0.3 : 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: accentColor,
                                      width: isMatched || isHovering ? 4.0 : 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accentColor.withOpacity(0.35),
                                        offset: const Offset(0, 4),
                                        blurRadius: 0,
                                      )
                                    ],
                                  ),
                                  child: Center(
                                    child: isMatched
                                        ? Text(item, style: const TextStyle(fontSize: 44))
                                        : ColorFiltered(
                                            colorFilter: const ColorFilter.mode(
                                              Colors.black,
                                              BlendMode.srcIn,
                                            ),
                                            child: Text(item, style: const TextStyle(fontSize: 44)),
                                          ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isCompleted) _buildGuideOverlay(),
              if (isCompleted)
                ScaleTransition(
                  scale: _successAnim,
                  child: AutoNavigateOverlay(
                    activity: widget.activity,
                    module: widget.module,
                  ),
                ),
            ],
          ),
        ),
      )),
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
