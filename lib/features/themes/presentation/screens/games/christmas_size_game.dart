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

class ChristmasSizeGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasSizeGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasSizeGame> createState() => _ChristmasSizeGameState();
}

class _ChristmasSizeGameState extends State<ChristmasSizeGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The 3 sizes of the item (small to big)
  final List<double> _sizes = [50.0, 90.0, 140.0];
  final List<String> _labels = ['කුඩා', 'මධ්‍යම', 'විශාල'];

  // The shuffled draggables we still need to place
  List<double> _itemsToPlace = [];

  // The currently placed items in order (0=small, 1=medium, 2=big)
  final List<double?> _placedItems = [null, null, null];

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _itemsToPlace = List.from(_sizes)..shuffle();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_size_prompt.mp3');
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

  void _onItemDropped(double sizeData, int targetIndex) {
    if (_sizes[targetIndex] == sizeData) {
      setState(() {
        _itemsToPlace.remove(sizeData);
        _placedItems[targetIndex] = sizeData;
      });

      if (_placedItems.every((item) => item != null)) {
        ThemeSounds.play('audio/themes/christmas_size_completed.mp3');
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
    final pedestalHeights = [80.0, 120.0, 160.0];
    final pedestalH = pedestalHeights[index];

    return DragTarget<double>(
      onWillAcceptWithDetails: (details) => placedSize == null,
      onAcceptWithDetails: (details) => _onItemDropped(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final accentColor = placedSize != null
            ? kChristmasGreen
            : isHovering
                ? kChristmasGold
                : Colors.white24;

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Placed Item
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              height: placedSize != null ? _sizes[index] * 0.7 + 20 : 60,
              child: placedSize != null
                  ? ScaleTransition(
                      scale: _successAnim,
                      child: ChristmasHoverFloat(
                        amplitude: 3,
                        child: Text('🎁',
                            style: TextStyle(fontSize: _sizes[index] * 0.7)),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: isHovering ? kChristmasGold : Colors.white38,
                        size: 32,
                      ),
                    ),
            ),
            const SizedBox(height: 6),

            // Size labels
            Text(
              _labels[index],
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),

            // 3D Pedestal pillar
            ChristmasPulseGlow(
              active: isHovering,
              color: kChristmasGold,
              borderRadius: 16,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 110,
                height: pedestalH,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: accentColor,
                    width: placedSize != null || isHovering ? 4.0 : 2.5,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: placedSize != null
                        ? [
                            kChristmasGreen.withOpacity(0.4),
                            kChristmasGreenDeep.withOpacity(0.6),
                          ]
                        : isHovering
                            ? [
                                kChristmasGold.withOpacity(0.3),
                                kChristmasGoldDeep.withOpacity(0.4),
                              ]
                            : [
                                Colors.white.withOpacity(0.08),
                                Colors.white.withOpacity(0.04),
                              ],
                  ),
                  boxShadow: placedSize != null
                      ? [
                          BoxShadow(
                            color: kChristmasGreen.withOpacity(0.4),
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

  Widget _buildGuideOverlay() {
    if (_placedItems.every((item) => item != null))
      return const SizedBox.shrink();

    double targetSize = 0;
    int targetIndex = -1;
    for (int i = 0; i < 3; i++) {
      if (_placedItems[i] == null) {
        targetSize = _sizes[i];
        targetIndex = i;
        break;
      }
    }

    if (targetIndex == -1) return const SizedBox.shrink();

    final fromIndex = _itemsToPlace.indexOf(targetSize);
    final startX = (fromIndex - (_itemsToPlace.length - 1) / 2.0) * 0.6;
    final endX = (targetIndex - 1.0) * 0.45;

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(targetSize),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.70),
        end: Alignment(endX, -0.12),
        targets: [
          Alignment(startX, 0.70),
          Alignment(endX, -0.12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.every((item) => item != null);
    final placedCount = _placedItems.where((e) => e != null).length;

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
                        total: _sizes.length,
                        filled: placedCount,
                      ),
                    ),

                    // ── Drop Pedestals ─────────────────────────────
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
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
                                  child: const Text('✨',
                                      style: TextStyle(fontSize: 140)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // ── Draggable Tray ─────────────────────────────
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Container(
                          width: double.infinity,
                          child: isCompleted
                              ? Stack(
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
                                  borderColor: kChristmasGold,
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: _itemsToPlace.map((sizeData) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16.0),
                                            child: Draggable<double>(
                                              data: sizeData,
                                              feedback: ChristmasDragLift(
                                                child: Text('🎁',
                                                    style: TextStyle(
                                                        fontSize:
                                                            sizeData * 0.9)),
                                              ),
                                              childWhenDragging: Opacity(
                                                opacity: 0.25,
                                                child: Text('🎁',
                                                    style: TextStyle(
                                                        fontSize:
                                                            sizeData * 0.7)),
                                              ),
                                              child: ChristmasHoverFloat(
                                                amplitude: 4,
                                                delay: Duration(
                                                    milliseconds: _itemsToPlace
                                                            .indexOf(sizeData) *
                                                        250),
                                                child: ChristmasGlassOption(
                                                  accent: kChristmasRed,
                                                  radius: 20,
                                                  padding:
                                                      const EdgeInsets.all(10),
                                                  child: Text('🎁',
                                                      style: TextStyle(
                                                          fontSize:
                                                              sizeData * 0.7)),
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
