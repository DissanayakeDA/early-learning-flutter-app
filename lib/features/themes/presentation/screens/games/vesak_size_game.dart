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
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../../../core/localization/localized_text.dart';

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

  final List<double> _sizes = [50.0, 90.0, 140.0];
  final List<String> _labels = ['කුඩා', 'මධ්‍යම', 'විශාල'];
  List<double> _itemsToPlace = [];
  List<double?> _placedItems = [null, null, null];

  @override
  void initState() {
    super.initState();
    
    _itemsToPlace = List.from(_sizes)..shuffle();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_size_prompt.mp3');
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

  void _onItemDropped(double sizeData, int targetIndex) {
    if (_sizes[targetIndex] == sizeData) {
      setState(() {
        _itemsToPlace.remove(sizeData);
        _placedItems[targetIndex] = sizeData;
      });
      if (_placedItems.every((item) => item != null)) {
        _playFeedbackAndLock(true);
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        _playFeedbackAndLock(true);
      }
    } else {
      _playFeedbackAndLock(false);
    }
  }

  Widget _buildGuideOverlay() {
    if (_placedItems.every((item) => item != null)) {
      return const SizedBox.shrink();
    }
    double targetSize = 0;
    int targetIndex = 0;
    for (int i = 0; i < 3; i++) {
      if (_placedItems[i] == null) {
        targetSize = _sizes[i];
        targetIndex = i;
        break;
      }
    }
    final fromIndex = _itemsToPlace.indexOf(targetSize);
    final startX = (fromIndex - (_itemsToPlace.length - 1) / 2.0) * 0.6;
    final endX = (targetIndex - 1.0) * 0.45;
    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(targetSize),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.72),
        end: Alignment(endX, -0.22),
        targets: [Alignment(startX, 0.72), Alignment(endX, -0.22)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.every((item) => item != null);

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
                        // ── Progress ───────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24.0, vertical: 10.0),
                          child: VesakProgressBar(
                            total: _sizes.length,
                            filled: _placedItems
                                .where((e) => e != null)
                                .length,
                          ),
                        ),

                        // ── Drop Pedestals ─────────────────────────
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16.0),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                  children: List.generate(3, (index) {
                                    return _buildPedestal(index);
                                  }),
                                ),
                                if (isCompleted)
                                  Center(
                                    child: ScaleTransition(
                                      scale: _successAnim,
                                      child: const Text('✨',
                                          style:
                                              TextStyle(fontSize: 140)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // ── Draggable Tray ─────────────────────────
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: vesakGlassCard(
                              borderColor: kVesakGold,
                              padding: EdgeInsets.zero,
                              child: isCompleted
                                  ? Stack(
                                      children: [
                                        const Positioned.fill(
                                            child: VesakCompletionBurst()),
                                        AutoNavigateOverlay(
                                            activity: widget.activity,
                                            module: widget.module),
                                      ],
                                    )
                                  : Center(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 20),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: _itemsToPlace
                                              .map((sizeData) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12.0),
                                              child: Draggable<double>(
                                                data: sizeData,
                                                feedback: VesakDragLift(
                                                  child: Text('🪷',
                                                      style: TextStyle(
                                                          fontSize:
                                                              sizeData)),
                                                ),
                                                childWhenDragging: Opacity(
                                                  opacity: 0.25,
                                                  child: Text('🪷',
                                                      style: TextStyle(
                                                          fontSize:
                                                              sizeData)),
                                                ),
                                                child: VesakHoverFloat(
                                                  amplitude: 4,
                                                  delay: Duration(
                                                      milliseconds:
                                                          _itemsToPlace
                                                                  .indexOf(
                                                                      sizeData) *
                                                              300),
                                                  child: VesakGlassOption(
                                                    accent: kVesakGold,
                                                    radius: 16,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    child: Text('🪷',
                                                        style: TextStyle(
                                                            fontSize:
                                                                sizeData)),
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
                  _buildGuideOverlay(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPedestal(int index) {
    final placedSize = _placedItems[index];
    // Pedestal heights: small=80, medium=120, large=160
    final pedestalHeights = [80.0, 120.0, 160.0];
    final pedestalH = pedestalHeights[index];

    return DragTarget<double>(
      onWillAcceptWithDetails: (details) => placedSize == null,
      onAcceptWithDetails: (details) =>
          _onItemDropped(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Lotus on top
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              height: placedSize != null ? _sizes[index] + 20 : 60,
              child: placedSize != null
                  ? ScaleTransition(
                      scale: _successAnim,
                      child: VesakHoverFloat(
                        amplitude: 3,
                        child: Text('🪷',
                            style: TextStyle(
                                fontSize: _sizes[index])),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: isHovering
                            ? kVesakGold
                            : Colors.white38,
                        size: 32,
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            // Label
            Text(
              _labels[index],
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            // Pedestal
            VesakPulseGlow(
              active: isHovering,
              color: kVesakGold,
              borderRadius: 16,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 110,
                height: pedestalH,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: placedSize != null
                        ? kVesakTeal
                        : isHovering
                            ? kVesakGold
                            : Colors.white24,
                    width: 4,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: placedSize != null
                        ? [
                            kVesakTeal.withValues(alpha: 0.4),
                            kVesakTealDeep.withValues(alpha: 0.6),
                          ]
                        : isHovering
                            ? [
                                kVesakGold.withValues(alpha: 0.3),
                                kVesakGoldDeep.withValues(alpha: 0.4),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.08),
                                Colors.white.withValues(alpha: 0.04),
                              ],
                  ),
                  boxShadow: placedSize != null
                      ? [
                          BoxShadow(
                            color: kVesakTeal.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
