import 'dart:ui';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';
import '../../widgets/vesak_game_kit.dart';

import 'dart:math';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';
import '../../../../../core/localization/localized_text.dart';

class MemoryCard {
  final String emoji;
  bool isFlipped;
  bool isMatched;
  bool isError;

  MemoryCard({
    required this.emoji,
    this.isFlipped = false,
    this.isMatched = false,
    this.isError = false,
  });
}

class VesakMemoryGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakMemoryGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakMemoryGame> createState() => _VesakMemoryGameState();
}

class _VesakMemoryGameState extends State<VesakMemoryGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<MemoryCard> _cards = [];
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🏮', '🪷', '🌕', '☸️', '🚩', '🙏'];

  // Per-card flip animation controllers
  List<AnimationController> _flipCtrls = [];
  List<Animation<double>> _flipAnims = [];

  @override
  void initState() {
    super.initState();
    
    _initCards();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/vesak_memory_prompt.mp3');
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

  void _initCards() {
    final List<String> deck = [..._emojis, ..._emojis];
    deck.shuffle();
    _cards = deck.map((e) => MemoryCard(emoji: e)).toList();

    // Create per-card flip controllers
    for (final ctrl in _flipCtrls) {
      ctrl.dispose();
    }
    _flipCtrls = List.generate(
      _cards.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 350),
      ),
    );
    _flipAnims = _flipCtrls
        .map((ctrl) => Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(parent: ctrl, curve: Curves.easeInOut),
            ))
        .toList();

    _runTutorial();
  }

  void _runTutorial() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final index1 = _cards.indexWhere((c) => c.emoji == _emojis[0]);
    final index2 = _cards.lastIndexWhere((c) => c.emoji == _emojis[0]);

    Offset getAlignment(int idx) {
      int r = idx ~/ 3;
      int c = idx % 3;
      double ax = (c - 1) * 0.6;
      double ay = (r - 1.5) * 0.45;
      return Offset(ax, ay);
    }

    final p1 = getAlignment(index1);
    final p2 = getAlignment(index2);
    showAvuruduTeacherGuide(
      context,
      guideType: TeacherGuideType.pointer,
      start: Alignment(p1.dx, p1.dy),
      end: Alignment(p2.dx, p2.dy),
      action: AvuruduGuideAction.tap,
      targets: [Alignment(p1.dx, p1.dy), Alignment(p2.dx, p2.dy)],
    );
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    _onCardTap(index1);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _onCardTap(index2);
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    for (final ctrl in _flipCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _playFeedbackAndLock(bool isCorrect, {VoidCallback? onComplete}) async {
    setState(() => _isNarrating = true);
    final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
    final path = isCorrect
        ? 'audio/themes/vesak_sorting_correct.mp3'
        : (isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) {
        setState(() => _isNarrating = false);
        if (onComplete != null) onComplete();
      }
    });
  }

  void _onCardTap(int index) async {
    if (_isProcessing ||
        _cards[index].isFlipped ||
        _cards[index].isMatched ||
        _isNarrating) {
      return;
    }

    setState(() => _cards[index].isFlipped = true);
    _flipCtrls[index].forward();

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      _isProcessing = true;
      final firstIndex = _firstSelectedIndex!;

      if (_cards[firstIndex].emoji == _cards[index].emoji) {
        // Match!
        _playFeedbackAndLock(true, onComplete: () {
          if (mounted) {
            setState(() {
              _cards[firstIndex].isMatched = true;
              _cards[index].isMatched = true;
            });
          }

          if (_cards.every((c) => c.isMatched)) {
            widget.activity.isCompleted = true;
            _successCtrl.forward();
            _playFeedbackAndLock(true);
          }

          _firstSelectedIndex = null;
          _isProcessing = false;
        });
      } else {
        // No match — shake & flip back
        if (mounted) {
          setState(() {
            _cards[firstIndex].isError = true;
            _cards[index].isError = true;
          });
        }
        _playFeedbackAndLock(false, onComplete: () {
          if (mounted) {
            setState(() {
              _cards[firstIndex].isError = false;
              _cards[index].isError = false;
              _cards[firstIndex].isFlipped = false;
              _cards[index].isFlipped = false;
            });
            _flipCtrls[firstIndex].reverse();
            _flipCtrls[index].reverse();
            _firstSelectedIndex = null;
            _isProcessing = false;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _cards.every((c) => c.isMatched);
    final matchedCount = _cards.where((c) => c.isMatched).length ~/ 2;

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
                  // ── Progress Pill ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 10.0),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(kVesakCardRadius),
                      child: BackdropFilter(
                        filter:
                            ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: vesakCardDecoration(
                              borderColor: kVesakTeal),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: kVesakGold, size: 28),
                              const SizedBox(width: 8),
                              Text(
                                '$matchedCount / ${_emojis.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.star_rounded,
                                  color: kVesakGold, size: 28),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Card Grid ──────────────────────────────────────
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0),
                        child: vesakGlassCard(
                          borderColor: kVesakGold,
                          padding: const EdgeInsets.all(14),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.0,
                            ),
                            itemCount: _cards.length,
                            itemBuilder: (context, index) {
                              final card = _cards[index];
                              return _MemoryCardWidget(
                                card: card,
                                flipAnim: _flipAnims[index],
                                onTap: () => _onCardTap(index),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Completion ─────────────────────────────────────
                  if (isCompleted)
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Stack(
                        children: [
                          const Positioned.fill(
                              child: VesakCompletionBurst()),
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
    );
  }
}

// ── Individual Card Widget ───────────────────────────────────────────────────
class _MemoryCardWidget extends StatelessWidget {
  const _MemoryCardWidget({
    required this.card,
    required this.flipAnim,
    required this.onTap,
  });

  final MemoryCard card;
  final Animation<double> flipAnim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: flipAnim,
      builder: (context, child) {
        // Use a cross-fade at the midpoint instead of Matrix4 to avoid mirror
        final showFront = flipAnim.value > 0.5;

        Color accent;
        if (card.isMatched) {
          accent = kVesakTeal;
        } else if (card.isError) {
          accent = kVesakCoral;
        } else if (showFront) {
          accent = kVesakGold;
        } else {
          accent = kVesakGold;
        }

        return AnimatedScale(
          scale: card.isMatched ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: VesakGlassOption(
            accent: accent,
            selected: card.isError,
            onTap: card.isMatched ? null : onTap,
            padding: EdgeInsets.zero,
            radius: kVesakOptionRadius,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: showFront || card.isMatched
                  ? Center(
                      key: ValueKey('front_${card.emoji}_${card.hashCode}'),
                      child: Text(
                        card.emoji,
                        style: TextStyle(
                          fontSize: card.isMatched ? 42 : 46,
                        ),
                      ),
                    )
                  : Center(
                      key: ValueKey('back_${card.hashCode}'),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              kVesakGold.withValues(alpha: 0.9),
                              kVesakGoldDeep,
                            ],
                          ),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.6),
                              width: 2),
                        ),
                        child: const Center(
                          child: Text('🪷',
                              style: TextStyle(fontSize: 24)),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
