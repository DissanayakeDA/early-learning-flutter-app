import 'dart:ui';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'vesak_grand_finale_screen.dart';
import 'dart:math';
import '../../../../../core/assets/app_assets.dart';
import '../../../../../core/localization/localized_text.dart';

class VesakSharingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakSharingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakSharingGame> createState() => _VesakSharingGameState();
}

class _VesakSharingGameState extends State<VesakSharingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _friendCtrl;

  final List<Map<String, dynamic>> _itemsToShare = [
    {'id': 'rice', 'emoji': '🍚', 'label': 'බත්'},
    {'id': 'drink', 'emoji': '🥤', 'label': 'බීම'},
    {'id': 'icecream', 'emoji': '🍦', 'label': 'අයිස්ක්‍රීම්'},
  ];

  final Set<String> _sharedItems = {};
  String? _lastSharedEmoji;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_sharing_prompt.mp3');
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

    _friendCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _friendCtrl.dispose();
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

  void _onItemShared(String id) {
    if (_sharedItems.contains(id)) return;
    final item = _itemsToShare.firstWhere((i) => i['id'] == id);

    setState(() {
      _sharedItems.add(id);
      _lastSharedEmoji = item['emoji'] as String;
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _lastSharedEmoji = null);
    });

    if (_sharedItems.length == _itemsToShare.length) {
      _playFeedbackAndLock(true);
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      _playFeedbackAndLock(true);
    }
  }

  Widget _buildGuideOverlay() {
    if (_sharedItems.length == _itemsToShare.length) {
      return const SizedBox.shrink();
    }
    String? targetId;
    int fromIndex = 0;
    for (int i = 0; i < _itemsToShare.length; i++) {
      if (!_sharedItems.contains(_itemsToShare[i]['id'])) {
        targetId = _itemsToShare[i]['id'] as String;
        fromIndex = i;
        break;
      }
    }
    if (targetId == null) return const SizedBox.shrink();

    final startX = (fromIndex - (_itemsToShare.length - 1) / 2.0) * 0.6;
    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(targetId),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.72),
        end: const Alignment(0.0, -0.08),
        targets: [
          Alignment(startX, 0.72),
          const Alignment(0.0, -0.08),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _sharedItems.length == _itemsToShare.length;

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
                            total: _itemsToShare.length,
                            filled: _sharedItems.length,
                          ),
                        ),

                        // ── Friend Zone ────────────────────────────
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: isCompleted
                                ? ScaleTransition(
                                    scale: _successAnim,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const VesakCompletionBurst(),
                                        vesakGlassCard(
                                          borderColor: kVesakTeal,
                                          padding: const EdgeInsets.all(28),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('👦🧒👧',
                                                  style: TextStyle(
                                                      fontSize: 60)),
                                              const SizedBox(height: 16),
                                              Text(
                                                'යාළුවොත් එක්ක සතුටින්! 💖',
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  color: kVesakDeepBlue,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : DragTarget<String>(
                                    onWillAcceptWithDetails: (d) =>
                                        !_sharedItems.contains(d.data),
                                    onAcceptWithDetails: (d) =>
                                        _onItemShared(d.data),
                                    builder:
                                        (context, candidateData, _) {
                                      final isHovering =
                                          candidateData.isNotEmpty;
                                      return VesakPulseGlow(
                                        active: isHovering,
                                        color: kVesakGold,
                                        borderRadius: 999,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            // Outer ring
                                            AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              width: isHovering ? 240 : 220,
                                              height: isHovering ? 240 : 220,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isHovering
                                                      ? kVesakGold
                                                      : Colors.white38,
                                                  width:
                                                      isHovering ? 6 : 4,
                                                ),
                                                gradient: RadialGradient(
                                                  colors: [
                                                    Colors.white
                                                        .withValues(alpha: 0.12),
                                                    Colors.white
                                                        .withValues(alpha: 0.04),
                                                  ],
                                                ),
                                                boxShadow: isHovering
                                                    ? [
                                                        BoxShadow(
                                                          color: kVesakGold
                                                              .withValues(
                                                                  alpha: 0.35),
                                                          blurRadius: 24,
                                                          spreadRadius: 6,
                                                        )
                                                      ]
                                                    : [],
                                              ),
                                            ),
                                            // Floating friends
                                            AnimatedBuilder(
                                              animation: _friendCtrl,
                                              builder: (context, child) {
                                                final dy = -4 *
                                                    _friendCtrl.value;
                                                return Transform.translate(
                                                  offset: Offset(0, dy),
                                                  child: child,
                                                );
                                              },
                                              child: const Text('🧒',
                                                  style: TextStyle(
                                                      fontSize: 100)),
                                            ),
                                            // Received item flies in
                                            if (_lastSharedEmoji != null)
                                              TweenAnimationBuilder<
                                                  double>(
                                                tween: Tween(
                                                    begin: 0.0, end: 1.0),
                                                duration: const Duration(
                                                    milliseconds: 600),
                                                curve:
                                                    Curves.easeOutBack,
                                                builder:
                                                    (context, t, child) {
                                                  return Transform.translate(
                                                    offset: Offset(
                                                        0,
                                                        -60 * t),
                                                    child: Opacity(
                                                      opacity: (1.0 - t)
                                                          .clamp(0.0, 1.0),
                                                      child: Text(
                                                        _lastSharedEmoji!,
                                                        style:
                                                            const TextStyle(
                                                                fontSize: 40),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            if (isHovering)
                                              const Positioned(
                                                top: 20,
                                                child: Text('❤️',
                                                    style: TextStyle(
                                                        fontSize: 36)),
                                              ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),

                        // ── Items Tray ─────────────────────────────
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: vesakGlassCard(
                              borderColor: kVesakGold,
                              padding: EdgeInsets.zero,
                              child: isCompleted
                                  ? AutoNavigateOverlay(
                                      activity: widget.activity,
                                      module: widget.module)
                                  : Center(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 20),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children:
                                              _itemsToShare.map((item) {
                                            final id =
                                                item['id'] as String;
                                            if (_sharedItems.contains(id)) {
                                              return const Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 16.0),
                                                child: SizedBox(
                                                    width: 90,
                                                    height: 90),
                                              );
                                            }
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12.0),
                                              child: Draggable<String>(
                                                data: id,
                                                feedback: VesakDragLift(
                                                  child: Text(
                                                      item['emoji'],
                                                      style:
                                                          const TextStyle(
                                                              fontSize:
                                                                  70)),
                                                ),
                                                childWhenDragging: Opacity(
                                                  opacity: 0.25,
                                                  child: Text(
                                                      item['emoji'],
                                                      style:
                                                          const TextStyle(
                                                              fontSize:
                                                                  50)),
                                                ),
                                                child: VesakHoverFloat(
                                                  amplitude: 4,
                                                  delay: Duration(
                                                      milliseconds:
                                                          _itemsToShare
                                                                  .indexOf(
                                                                      item) *
                                                              250),
                                                  child: VesakGlassOption(
                                                    accent: kVesakTeal,
                                                    radius: 18,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Text(
                                                          item['emoji'],
                                                          style:
                                                              const TextStyle(
                                                                  fontSize:
                                                                      48),
                                                        ),
                                                        const SizedBox(
                                                            height: 4),
                                                        Text(
                                                          item['label'],
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700,
                                                            color:
                                                                kVesakDeepBlue,
                                                          ),
                                                        ),
                                                      ],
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
}
