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

class ChristmasMemoryGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasMemoryGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasMemoryGame> createState() => _ChristmasMemoryGameState();
}

class _ChristmasMemoryGameState extends State<ChristmasMemoryGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<MemoryCard> _cards = [];
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🎄', '⭐', '🎁', '🍬'];

  List<AnimationController> _flipCtrls = [];
  List<Animation<double>> _flipAnims = [];

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    _initCards();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _runTutorial();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_memory_prompt.mp3');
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

  void _initCards() {
    final List<String> deck = [..._emojis, ..._emojis];
    deck.shuffle();
    _cards = deck.map((e) => MemoryCard(emoji: e)).toList();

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
  }

  void _runTutorial() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final index1 = _cards.indexWhere((c) => c.emoji == _emojis[0]);
    final index2 = _cards.lastIndexWhere((c) => c.emoji == _emojis[0]);

    Offset getAlignment(int idx) {
      int r = idx ~/ 4;
      int c = idx % 4;
      double ax = (c - 1.5) * 0.55;
      double ay = (r - 1.0) * 0.40 + 0.2;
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
      targets: [
        Alignment(p1.dx, p1.dy),
        Alignment(p2.dx, p2.dy),
      ],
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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    for (final ctrl in _flipCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onCardTap(int index) async {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched) {
      return;
    }

    setState(() {
      _cards[index].isFlipped = true;
    });
    _flipCtrls[index].forward();

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      _isProcessing = true;
      final firstIndex = _firstSelectedIndex!;

      if (_cards[firstIndex].emoji == _cards[index].emoji) {
        // Match!
        ThemeSounds.playCorrectVoice();
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) {
          setState(() {
            _cards[firstIndex].isMatched = true;
            _cards[index].isMatched = true;
          });
        }

        if (_cards.every((c) => c.isMatched)) {
          ThemeSounds.play('audio/themes/christmas_memory_completed.mp3');
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        }

        _firstSelectedIndex = null;
        _isProcessing = false;
      } else {
        // No match - shake and flip back
        ThemeSounds.playWrongVoice();
        if (mounted) {
          setState(() {
            _cards[firstIndex].isError = true;
            _cards[index].isError = true;
          });
        }
        await Future.delayed(const Duration(milliseconds: 900));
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
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _cards.every((c) => c.isMatched);
    final matchedPairCount = _cards.where((c) => c.isMatched).length ~/ 2;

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
            child: Column(
              children: [
                // ── Match Progress indicator ─────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 10.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(kChristmasCardRadius),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration:
                            christmasCardDecoration(borderColor: kChristmasTeal),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🎁', style: TextStyle(fontSize: 22)),
                            const SizedBox(width: 8),
                            Text(
                              '$matchedPairCount / ${_emojis.length}',
                              style: const TextStyle(
                                color: kChristmasDarkText,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('🎁', style: TextStyle(fontSize: 22)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Card Grid Area ─────────────────────────────────
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: christmasGlassCard(
                        borderColor: kChristmasGold,
                        padding: const EdgeInsets.all(14),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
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

                // ── Completion Burst next action ──────────────────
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
                              Future.delayed(const Duration(seconds: 4), () {
                                if (mounted) {
                                  nav.pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => AvuruduCompletionScreen(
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
          ),
        ),
      ),
    );
  }
}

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
        final showFront = flipAnim.value > 0.5;

        Color accent;
        if (card.isMatched) {
          accent = kChristmasTeal;
        } else if (card.isError) {
          accent = kChristmasRed;
        } else {
          accent = kChristmasGold;
        }

        return AnimatedScale(
          scale: card.isMatched ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: ChristmasGlassOption(
            accent: accent,
            selected: card.isError,
            onTap: card.isMatched ? null : onTap,
            padding: EdgeInsets.zero,
            radius: kChristmasOptionRadius,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: showFront || card.isMatched
                  ? Center(
                      key: ValueKey('front_${card.emoji}_${card.hashCode}'),
                      child: Text(
                        card.emoji,
                        style: TextStyle(fontSize: card.isMatched ? 40 : 44),
                      ),
                    )
                  : Center(
                      key: ValueKey('back_${card.hashCode}'),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              kChristmasRed.withOpacity(0.9),
                              kChristmasRedDeep,
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6),
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: Text('❄️',
                              style: TextStyle(
                                  fontSize: 22, color: Colors.white)),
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
