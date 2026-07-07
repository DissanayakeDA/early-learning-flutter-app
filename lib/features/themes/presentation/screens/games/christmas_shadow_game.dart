import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'dart:math';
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
    _shuffledDraggables = _items.keys.toList()..shuffle();
    _shuffledTargets = _items.keys.toList()..shuffle();

    for (var key in _items.keys) {
      _matched[key] = false;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(-0.45, -0.08),
        end: const Alignment(0.45, 0.48),
        targets: const [
          Alignment(-0.45, -0.08),
          Alignment(0.45, 0.48),
        ],
      );
    });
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

  @override
  Widget build(BuildContext context) {
    final isCompleted = _matched.values.every((m) => m);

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
                              return const SizedBox(height: 70, width: 70); // Empty space if matched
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
                              child: Container(
                                width: 74,
                                height: 74,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFFFD166),
                                    width: 2.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: Offset(0, 4))
                                  ],
                                ),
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
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 74,
                                  height: 74,
                                  decoration: BoxDecoration(
                                    color: isMatched
                                        ? Colors.white
                                        : Colors.black.withValues(alpha: isHovering ? 0.65 : 0.4),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isMatched
                                          ? const Color(0xFFFFD166)
                                          : (isHovering ? Colors.white : Colors.white30),
                                      width: isMatched || isHovering ? 3.5 : 2,
                                    ),
                                    boxShadow: isMatched
                                        ? [
                                            BoxShadow(
                                                color: const Color(0xFFFFD166).withValues(alpha: 0.6),
                                                blurRadius: 12,
                                                spreadRadius: 1)
                                          ]
                                        : [],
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
              if (isCompleted)
                AutoNavigateOverlay(
                  activity: widget.activity,
                  module: widget.module,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
