import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';

import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class VesakShadowGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakShadowGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakShadowGame> createState() => _VesakShadowGameState();
}

class _VesakShadowGameState extends State<VesakShadowGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _items = {
    '🏮': 'වෙසක් කූඩුව',
    '🪷': 'නෙළුම් මල',
    '🌕': 'හඳ',
    '☸️': 'ධර්ම චක්‍රය',
    '🚩': 'බෞද්ධ කොඩිය',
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
    _shuffledDraggables = _items.keys.toList()..shuffle();
    _shuffledTargets = _items.keys.toList()..shuffle();

    for (var key in _items.keys) {
      _matched[key] = false;
    }

    // Removed hardcoded teacher guide; replaced with dynamic overlay.
    ThemeSounds.play('audio/themes/vesak_shadow_prompt.mp3');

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
      ThemeSounds.playCorrectVoice();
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
                                return const SizedBox(
                                    height: 80,
                                    width: 80); // Empty space if matched
                              }
                              return Draggable<String>(
                                data: item,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: Text(item,
                                      style: const TextStyle(fontSize: 80)),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: Text(item,
                                      style: const TextStyle(fontSize: 70)),
                                ),
                                  child: Container(
                                    width: 80,
                                    height: 80,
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
                                  child: Center(
                                    child: Text(item,
                                        style: const TextStyle(fontSize: 50)),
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
                                onWillAcceptWithDetails: (details) =>
                                    details.data == item,
                                onAcceptWithDetails: (details) {
                                  _onMatch(details.data);
                                },
                                builder:
                                    (context, candidateData, rejectedData) {
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: isMatched
                                          ? Colors.white
                                          : Colors.black.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isMatched
                                            ? const Color(0xFFFFB703)
                                            : (candidateData.isNotEmpty
                                                ? const Color(0xFF2EC4B6)
                                                : Colors.white24),
                                        width: 5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isMatched
                                              ? const Color(0xFFD49702)
                                              : (candidateData.isNotEmpty
                                                  ? const Color(0xFF1B8278)
                                                  : Colors.black38),
                                          offset: const Offset(0, 5),
                                          blurRadius: 0,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: isMatched
                                          ? Text(item,
                                              style:
                                                  const TextStyle(fontSize: 50))
                                          // Display the shadow by making the text black or using color filter
                                          : ColorFiltered(
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                Colors.black,
                                                BlendMode.srcIn,
                                              ),
                                              child: Text(item,
                                                  style: const TextStyle(
                                                      fontSize: 50)),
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
              _buildGuideOverlay(),
            ],
          ),
        ),
      ],
      )),
    );
  }
}
