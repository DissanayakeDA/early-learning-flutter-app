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
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _shuffledDraggables = _items.keys.toList()..shuffle();
    _shuffledTargets = _items.keys.toList()..shuffle();

    for (var key in _items.keys) {
      _matched[key] = false;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_shadow_prompt.mp3');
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

    final unmatchedItem =
        _shuffledDraggables.firstWhere((item) => !_matched[item]!);
    final fromIndex = _shuffledDraggables.indexOf(unmatchedItem);
    final toIndex = _shuffledTargets.indexOf(unmatchedItem);

    // Map the full vertical range [-1.0, 1.0] to the board game area [-0.45, 0.85]
    double mapY(double normY) {
      return -0.45 + (normY + 1.0) / 2.0 * 1.30;
    }

    final startY = mapY(((fromIndex + 1) / 6.0) * 2.0 - 1.0);
    final endY = mapY(((toIndex + 1) / 6.0) * 2.0 - 1.0);

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(unmatchedItem),
        action: AvuruduGuideAction.drag,
        start: Alignment(-0.6, startY),
        end: Alignment(0.6, endY),
        targets: [
          Alignment(-0.6, startY),
          Alignment(0.6, endY),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _matched.values.every((m) => m);
    final matchedCount = _matched.values.where((m) => m).length;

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
                    // ── Match Progress indicator ─────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 10.0),
                      child: ChristmasProgressBar(
                        total: _items.length,
                        filled: matchedCount,
                      ),
                    ),

                    // ── Game Body area ────────────────────────────────
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Stack(
                          children: [
                            Row(
                              children: [
                            // Left list (Items)
                            Expanded(
                              child: christmasGlassCard(
                                borderColor: kChristmasGold,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 8),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: _shuffledDraggables.map((item) {
                                    if (_matched[item]!) {
                                      return const SizedBox(
                                          height: 76, width: 76);
                                    }
                                    return Draggable<String>(
                                      data: item,
                                      onDraggableCanceled: (_, __) =>
                                          ThemeSounds.playWrongVoice(),
                                      feedback: ChristmasDragLift(
                                        child: Text(item,
                                            style: const TextStyle(
                                                fontSize: 74)),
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
                                            milliseconds: _shuffledDraggables
                                                    .indexOf(item) *
                                                180),
                                        child: ChristmasGlassOption(
                                          accent: kChristmasRed,
                                          radius: 18,
                                          padding: const EdgeInsets.all(8),
                                          child: SizedBox(
                                            width: 60,
                                            height: 60,
                                            child: Center(
                                              child: Text(item,
                                                  style: const TextStyle(
                                                      fontSize: 40)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),

                            // Red/Gold gradient line divider
                            Container(
                              width: 3.5,
                              margin: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    kChristmasRed.withOpacity(0.6),
                                    kChristmasGold,
                                    kChristmasRed.withOpacity(0.6),
                                    Colors.transparent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),

                            // Right list (Shadows)
                            Expanded(
                              child: christmasGlassCard(
                                borderColor: kChristmasGreen,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 8),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: _shuffledTargets.map((item) {
                                    final isMatchedItem = _matched[item]!;
                                    return DragTarget<String>(
                                      onWillAcceptWithDetails: (details) =>
                                          details.data == item,
                                      onAcceptWithDetails: (details) =>
                                          _onMatch(item),
                                      builder: (context, candidateData,
                                          rejectedData) {
                                        final isHovering =
                                            candidateData.isNotEmpty;
                                        final accentColor = isMatchedItem
                                            ? kChristmasTeal
                                            : isHovering
                                                ? kChristmasGold
                                                : Colors.white24;

                                        return ChristmasPulseGlow(
                                          active: isHovering,
                                          color: accentColor,
                                          borderRadius: 20,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            width: 76,
                                            height: 76,
                                            decoration: BoxDecoration(
                                              color: isMatchedItem
                                                  ? Colors.white.withOpacity(0.3)
                                                  : Colors.black.withOpacity(
                                                      isHovering ? 0.3 : 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: accentColor,
                                                width: isMatchedItem ||
                                                        isHovering
                                                    ? 4.0
                                                    : 2.5,
                                              ),
                                              boxShadow: isMatchedItem
                                                  ? [
                                                      BoxShadow(
                                                        color: kChristmasTeal
                                                            .withOpacity(0.4),
                                                        blurRadius: 12,
                                                        spreadRadius: 2,
                                                      )
                                                    ]
                                                  : [],
                                            ),
                                            child: Center(
                                              child: isMatchedItem
                                                  ? TweenAnimationBuilder<
                                                      double>(
                                                      tween: Tween(
                                                          begin: 0.0, end: 1.0),
                                                      duration: const Duration(
                                                          milliseconds: 400),
                                                      curve: Curves.elasticOut,
                                                      builder:
                                                          (context, val, child) {
                                                        return Transform.scale(
                                                          scale: val,
                                                          child: child,
                                                        );
                                                      },
                                                      child: Text(item,
                                                          style: const TextStyle(
                                                              fontSize: 44)),
                                                    )
                                                  : ColorFiltered(
                                                      colorFilter:
                                                          const ColorFilter
                                                              .mode(
                                                        Colors.black87,
                                                        BlendMode.srcIn,
                                                      ),
                                                      child: Text(item,
                                                          style: const TextStyle(
                                                              fontSize: 44)),
                                                    ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                              ],
                            ),
                            if (!isCompleted) _buildGuideOverlay(),
                          ],
                        ),
                      ),
                    ),

                    // ── Completion Next button ──────────────────────
                    if (isCompleted)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Stack(
                          children: [
                            const Positioned.fill(
                              child: ChristmasCompletionBurst(),
                            ),
                            AutoNavigateOverlay(
                              activity: widget.activity,
                              module: widget.module,
                            ),
                            ScaleTransition(
                              scale: _successAnim,
                              child: ChristmasNextButton(
                                onTap: () {
                                  final nav = Navigator.of(context);
                                  Future.delayed(const Duration(seconds: 4),
                                      () {
                                    if (mounted) {
                                      nav.pushReplacement(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AvuruduCompletionScreen(
                                            completedActivity: widget.activity,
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
                        ),
                      ),
                  ],
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
