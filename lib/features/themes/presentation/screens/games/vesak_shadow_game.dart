import 'dart:ui';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../../../core/localization/localized_text.dart';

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
    
    _shuffledDraggables = _items.keys.toList()..shuffle();
    _shuffledTargets = _items.keys.toList()..shuffle();
    for (var key in _items.keys) {
      _matched[key] = false;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_shadow_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  Future<void> _playFeedbackAndLock(bool isCorrect) async {
    setState(() => _isNarrating = true);
    final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
    final path = isCorrect
        ? 'audio/themes/vesak_sorting_correct.mp3'
        : (isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onMatch(String item) {
    setState(() => _matched[item] = true);
    if (_matched.values.every((m) => m)) {
      _playFeedbackAndLock(true);
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      _playFeedbackAndLock(true);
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
        targets: [Alignment(-0.6, startY), Alignment(0.6, endY)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _matched.values.every((m) => m);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(title: widget.activity.title, themeColor: const Color(0xFFE85D04)),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: Stack(
          children: [
            const Positioned.fill(child: VesakMagicalBackground()),
            SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      children: [
                        // ── Match Progress ─────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 10.0),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(kVesakCardRadius),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                  sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: vesakCardDecoration(
                                    borderColor: kVesakGold),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: _items.keys.map((k) {
                                    final matched = _matched[k]!;
                                    return AnimatedScale(
                                      scale: matched ? 1.15 : 1.0,
                                      duration: const Duration(
                                          milliseconds: 300),
                                      curve: Curves.elasticOut,
                                      child: Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: matched
                                                ? kVesakTeal
                                                : Colors.white24,
                                            width: 3,
                                          ),
                                          color: matched
                                              ? kVesakTeal.withValues(
                                                  alpha: 0.2)
                                              : Colors.white10,
                                          boxShadow: matched
                                              ? [
                                                  BoxShadow(
                                                    color:
                                                        kVesakTeal.withValues(
                                                            alpha: 0.45),
                                                    blurRadius: 10,
                                                    spreadRadius: 2,
                                                  )
                                                ]
                                              : [],
                                        ),
                                        child: Center(
                                          child: Opacity(
                                            opacity:
                                                matched ? 1.0 : 0.3,
                                            child: Text(k,
                                                style: const TextStyle(
                                                    fontSize: 26)),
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

                        // ── Main drag area ─────────────────────────
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Stack(
                              children: [
                                Row(
                                  children: [
                                // Left: colored draggables
                                Expanded(
                                  child: vesakGlassCard(
                                    borderColor: kVesakGold,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 8),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: _shuffledDraggables
                                          .map((item) {
                                        if (_matched[item]!) {
                                          return const SizedBox(
                                              height: 80, width: 80);
                                        }
                                        return Draggable<String>(
                                          data: item,
                                          feedback: VesakDragLift(
                                            child: Text(item,
                                                style: const TextStyle(
                                                    fontSize: 64)),
                                          ),
                                          childWhenDragging: Opacity(
                                            opacity: 0.25,
                                            child: Text(item,
                                                style: const TextStyle(
                                                    fontSize: 50)),
                                          ),
                                          child: VesakHoverFloat(
                                            amplitude: 3,
                                            delay: Duration(
                                                milliseconds:
                                                    _shuffledDraggables
                                                            .indexOf(
                                                                item) *
                                                        200),
                                            child: VesakGlassOption(
                                              accent: kVesakGold,
                                              radius: 18,
                                              padding:
                                                  const EdgeInsets.all(8),
                                              child: SizedBox(
                                                width: 70,
                                                height: 70,
                                                child: Center(
                                                  child: Text(item,
                                                      style:
                                                          const TextStyle(
                                                              fontSize:
                                                                  44)),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // Divider
                                Container(
                                  width: 3,
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        kVesakGold.withValues(alpha: 0.6),
                                        kVesakGold,
                                        kVesakGold.withValues(alpha: 0.6),
                                        Colors.transparent,
                                      ],
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(2),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // Right: shadow targets
                                Expanded(
                                  child: vesakGlassCard(
                                    borderColor: kVesakGold,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 8),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: _shuffledTargets
                                          .map((item) {
                                        final isMatchedItem =
                                            _matched[item]!;
                                        return DragTarget<String>(
                                          onWillAcceptWithDetails: (d) =>
                                              d.data == item,
                                          onAcceptWithDetails: (d) =>
                                              _onMatch(d.data),
                                          builder: (context, candidateData,
                                              rejectedData) {
                                            final isHovering =
                                                candidateData.isNotEmpty;
                                            return VesakPulseGlow(
                                              active: isHovering,
                                              color: kVesakTeal,
                                              borderRadius: 22,
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                    milliseconds: 300),
                                                width: 80,
                                                height: 80,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          22),
                                                  border: Border.all(
                                                    color: isMatchedItem
                                                        ? kVesakTeal
                                                        : isHovering
                                                            ? kVesakGold
                                                            : Colors.white24,
                                                    width: isMatchedItem
                                                        ? 4
                                                        : 3,
                                                  ),
                                                  color: isMatchedItem
                                                      ? Colors.white
                                                          .withValues(
                                                              alpha: 0.3)
                                                      : kVesakPurple
                                                          .withValues(
                                                              alpha: 0.45),
                                                  boxShadow: isMatchedItem
                                                      ? [
                                                          BoxShadow(
                                                            color: kVesakTeal
                                                                .withValues(
                                                                    alpha:
                                                                        0.45),
                                                            blurRadius: 14,
                                                            spreadRadius: 3,
                                                          )
                                                        ]
                                                      : [],
                                                ),
                                                child: Center(
                                                  child: isMatchedItem
                                                      ? Text(item,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize:
                                                                      44))
                                                      : ColorFiltered(
                                                          colorFilter:
                                                              const ColorFilter
                                                                  .mode(
                                                            Colors.black87,
                                                            BlendMode.srcIn,
                                                          ),
                                                          child: Text(item,
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          44)),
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
                                _buildGuideOverlay(),
                              ],
                            ),
                          ),
                        ),

                        if (isCompleted)
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Stack(
                              children: [
                                AutoNavigateOverlay(
                                    activity: widget.activity,
                                    module: widget.module),
                                ScaleTransition(
                                  scale: _successAnim,
                                  child: VesakNextButton(
                                    onTap: () {
                                      Future.delayed(
                                          const Duration(seconds: 4), () {
                                        if (mounted) {
                                          Navigator.pushReplacement(
                                            context,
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
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
