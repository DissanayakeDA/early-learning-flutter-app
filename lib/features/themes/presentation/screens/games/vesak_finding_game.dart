import 'dart:ui';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../../../../core/assets/app_assets.dart';

class HiddenItem {
  final String emoji;
  final String name;
  final Offset position;
  bool isFound;

  HiddenItem({
    required this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class VesakFindingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakFindingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakFindingGame> createState() => _VesakFindingGameState();
}

class _VesakFindingGameState extends State<VesakFindingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
      await _audioPlayer.play(AppAssets.audioSource(path));
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
    }
  }

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _twinkleCtrl;

  List<HiddenItem> _items = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = MediaQuery.of(context).size;
      _initPositions(size);

      List<Alignment> alignments = [];
      for (var item in _items) {
        double px = item.position.dx * (size.width - 100) + 20;
        double py = item.position.dy * (size.height * 0.5) + 20;
        double ax = (px - (size.width / 2)) / (size.width / 2);
        double ay = (py - (size.height / 2)) / (size.height / 2);
        alignments.add(Alignment(ax, ay));
      }

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.magnifyingGlass,
        start: alignments.isNotEmpty ? alignments[0] : Alignment.center,
        end: alignments.isNotEmpty ? alignments.last : Alignment.center,
        targets: alignments,
      );
    });
    _playAudio('audio/themes/vesak_finding_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _twinkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;
    _items = [
      HiddenItem(emoji: '🌸', name: 'මල්', position: const Offset(0.15, 0.25)),
      HiddenItem(emoji: '🕯️', name: 'පහන', position: const Offset(0.70, 0.35)),
      HiddenItem(
          emoji: '📿', name: 'නවගුණවැල', position: const Offset(0.28, 0.65)),
      HiddenItem(
          emoji: '📖', name: 'පිරිත් පොත', position: const Offset(0.75, 0.72)),
    ];
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _successCtrl.dispose();
    _twinkleCtrl.dispose();
    super.dispose();
  }

  void _onItemTap(HiddenItem item) {
    if (item.isFound) return;
    setState(() => item.isFound = true);

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      _playAudio('audio/themes/vesak_finding_correct.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      _playAudio('audio/themes/vesak_finding_correct.mp3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _items.every((i) => i.isFound);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(title: widget.activity.title, themeColor: const Color(0xFFE85D04)),
      body: IgnorePointer(
        ignoring: _isNarrating,
        child: Stack(
          children: [
            const Positioned.fill(child: VesakMagicalBackground()),
            SafeArea(
              child: Column(
                children: [
                  // ── Target Thumbnail Row ───────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 10.0),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(kVesakCardRadius),
                      child: BackdropFilter(
                        filter:
                            ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: vesakCardDecoration(
                              borderColor: kVesakGold),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceEvenly,
                            children: _items.map((item) {
                              return AnimatedScale(
                                scale: item.isFound ? 1.2 : 1.0,
                                duration:
                                    const Duration(milliseconds: 350),
                                curve: Curves.elasticOut,
                                child: Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                    border: Border.all(
                                      color: item.isFound
                                          ? kVesakTeal
                                          : Colors.white24,
                                      width: 3,
                                    ),
                                    color: item.isFound
                                        ? kVesakTeal.withValues(alpha: 0.2)
                                        : Colors.white10,
                                    boxShadow: item.isFound
                                        ? [
                                            BoxShadow(
                                              color: kVesakTeal.withValues(
                                                  alpha: 0.5),
                                              blurRadius: 10,
                                              spreadRadius: 2,
                                            )
                                          ]
                                        : [],
                                  ),
                                  child: Center(
                                    child: Opacity(
                                      opacity: item.isFound ? 1.0 : 0.35,
                                      child: Text(item.emoji,
                                          style: const TextStyle(
                                              fontSize: 30)),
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

                  // ── Game Scene ─────────────────────────────────────
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(kVesakCardRadius),
                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            decoration: vesakCardDecoration(
                                borderColor: kVesakGold),
                            child: SizedBox.expand(
                              child: Stack(
                                children: [
                                  // Decorative silhouette trees
                                  Positioned(
                                    left: -20,
                                    bottom: 0,
                                    child: Opacity(
                                      opacity: 0.18,
                                      child: Text('🌳',
                                          style: TextStyle(
                                              fontSize: 160,
                                              color: Colors.black)),
                                    ),
                                  ),
                                  Positioned(
                                    right: -30,
                                    bottom: 30,
                                    child: Opacity(
                                      opacity: 0.18,
                                      child: Text('🌲',
                                          style: TextStyle(
                                              fontSize: 130,
                                              color: Colors.black)),
                                    ),
                                  ),
                                  Positioned(
                                    left: size.width * 0.35,
                                    bottom: 0,
                                    child: Opacity(
                                      opacity: 0.12,
                                      child: Text('🌿',
                                          style: TextStyle(
                                              fontSize: 100,
                                              color: Colors.black)),
                                    ),
                                  ),

                                  // Glowing moon
                                  Positioned(
                                    top: 16,
                                    right: 24,
                                    child: AnimatedBuilder(
                                      animation: _twinkleCtrl,
                                      builder: (context, child) {
                                        final glow = 0.5 +
                                            0.5 *
                                                sin(_twinkleCtrl.value *
                                                    2 *
                                                    pi);
                                        return Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(
                                                        0xFFFFF176)
                                                    .withValues(
                                                        alpha:
                                                            0.4 +
                                                                0.3 *
                                                                    glow),
                                                blurRadius: 18 + 8 * glow,
                                                spreadRadius:
                                                    2 + 4 * glow,
                                              ),
                                            ],
                                          ),
                                          child: const Text('🌕',
                                              style: TextStyle(
                                                  fontSize: 48)),
                                        );
                                      },
                                    ),
                                  ),

                                  // Twinkling sparkles bg
                                  ...List.generate(12, (i) {
                                    final rand = Random(i + 10);
                                    return Positioned(
                                      left: rand.nextDouble() *
                                          (size.width - 60),
                                      top: rand.nextDouble() *
                                          (size.height * 0.4),
                                      child: AnimatedBuilder(
                                        animation: _twinkleCtrl,
                                        builder: (context, _) {
                                          final op = 0.15 +
                                              0.45 *
                                                  (0.5 +
                                                      0.5 *
                                                          sin(
                                                              _twinkleCtrl
                                                                      .value *
                                                                  2 *
                                                                  pi +
                                                              rand.nextDouble() *
                                                                  pi *
                                                                  2));
                                          return Opacity(
                                            opacity: op,
                                            child: const Text('✨',
                                                style:
                                                    TextStyle(fontSize: 10)),
                                          );
                                        },
                                      ),
                                    );
                                  }),

                                  // Hidden Items
                                  ..._items.map((item) {
                                    return Positioned(
                                      left: item.position.dx *
                                          (size.width - 130),
                                      top: item.position.dy *
                                          (size.height * 0.45),
                                      child: GestureDetector(
                                        onTap: () => _onItemTap(item),
                                        child: item.isFound
                                            ? _FoundItemBurst(
                                                emoji: item.emoji)
                                            : VesakHoverFloat(
                                                amplitude: 5,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                    color: Colors.black
                                                        .withValues(alpha: 0.35),
                                                    border: Border.all(
                                                      color: Colors.white24,
                                                      width: 2,
                                                    ),
                                                  ),
                                                  child: Opacity(
                                                    opacity: 0.6,
                                                    child: Text(
                                                      item.emoji,
                                                      style: const TextStyle(
                                                          fontSize: 42),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ),
                                    );
                                  }).toList(),

                                  // Completion burst
                                  if (isCompleted)
                                    const Positioned.fill(
                                        child: VesakCompletionBurst()),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Bottom Action ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: isCompleted
                        ? Stack(
                            children: [
                              AutoNavigateOverlay(
                                  activity: widget.activity,
                                  module: widget.module),
                              ScaleTransition(
                                scale: _successAnim,
                                child: VesakNextButton(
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
                        : Center(
                            child: GestureDetector(
                              onTap: () => _playAudio(
                                  'audio/themes/vesak_finding_prompt.mp3'),
                              child: VesakHoverFloat(
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: kVesakTeal,
                                    border: Border.all(
                                        color: Colors.white, width: 3),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: kVesakTealDeep,
                                          blurRadius: 0,
                                          offset: Offset(0, 4))
                                    ],
                                  ),
                                  child: const Icon(Icons.volume_up_rounded,
                                      color: Colors.white, size: 28),
                                ),
                              ),
                            ),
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

// ── Found item with sparkle burst ───────────────────────────────────────────
class _FoundItemBurst extends StatefulWidget {
  const _FoundItemBurst({required this.emoji});

  final String emoji;

  @override
  State<_FoundItemBurst> createState() => _FoundItemBurstState();
}

class _FoundItemBurstState extends State<_FoundItemBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _scale =
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: kVesakTeal.withValues(alpha: 0.25),
          border: Border.all(color: kVesakTeal, width: 3),
          boxShadow: [
            BoxShadow(
              color: kVesakTeal.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Text(widget.emoji,
            style: const TextStyle(fontSize: 48)),
      ),
    );
  }
}
