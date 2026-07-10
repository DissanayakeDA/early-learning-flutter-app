import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import '../../widgets/vesak_magical_background.dart';

import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'dart:math';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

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

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    _initCards();
    // Removed static guide; now dynamically initiated by _runTutorial.
    ThemeSounds.play('audio/themes/vesak_memory_prompt.mp3');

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
       start: Alignment(p1.dx, p1.dy),
       end: Alignment(p2.dx, p2.dy),
       action: AvuruduGuideAction.tap,
       targets: [
         Alignment(p1.dx, p1.dy),
         Alignment(p2.dx, p2.dy),
       ]
     );
     
     await Future.delayed(const Duration(milliseconds: 1000));
     if(!mounted) return;
     _onCardTap(index1);
     await Future.delayed(const Duration(milliseconds: 1200));
     if(!mounted) return;
     _onCardTap(index2);
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_cards.every((c) => c.isMatched)) {
      return 'හරිම දක්ෂයි! ඔයා ඔක්කොම කාඩ් ගැළපුවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onCardTap(int index) async {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched) {
      return;
    }

    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      _isProcessing = true;
      final firstIndex = _firstSelectedIndex!;

      if (_cards[firstIndex].emoji == _cards[index].emoji) {
        // Match!
        ThemeSounds.playCorrectVoice();
        setState(() {
          _cards[firstIndex].isMatched = true;
          _cards[index].isMatched = true;
        });

        if (_cards.every((c) => c.isMatched)) {
          widget.activity.isCompleted = true;
          _successCtrl.forward();
          ThemeSounds.playCorrectVoice();
        }

        _firstSelectedIndex = null;
        _isProcessing = false;
      } else {
        // No match
        ThemeSounds.playWrongVoice();
        setState(() {
          _cards[firstIndex].isError = true;
          _cards[index].isError = true;
        });
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          setState(() {
            _cards[firstIndex].isError = false;
            _cards[index].isError = false;
            _cards[firstIndex].isFlipped = false;
            _cards[index].isFlipped = false;
            _firstSelectedIndex = null;
            _isProcessing = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _cards.every((c) => c.isMatched);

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
          child: Column(
            children: [
              // --- Instruction Card Removed ---

              Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8F0),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFFFFB703),
                            width: 5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFFD49702),
                              offset: Offset(0, 5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 1.0,
                          ),
                          itemCount: _cards.length,
                          itemBuilder: (context, index) {
                            final card = _cards[index];
                            final transform = Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(card.isFlipped ? pi : 0);

                            Color bg;
                            Color borderCol;
                            Color shadowCol;

                            if (card.isFlipped) {
                              if (card.isError) {
                                bg = const Color(0xFFFFECEF);
                                borderCol = const Color(0xFFF72585);
                                shadowCol = const Color(0xFFC01F62);
                              } else {
                                bg = Colors.white;
                                borderCol = const Color(0xFF2EC4B6);
                                shadowCol = const Color(0xFF1B8278);
                              }
                            } else {
                              bg = const Color(0xFFFFB703);
                              borderCol = const Color(0xFF2EC4B6);
                              shadowCol = const Color(0xFF1B8278);
                            }

                            return _Vesak3DCard(
                              onTap: () => _onCardTap(index),
                              backgroundColor: bg,
                              borderColor: borderCol,
                              shadowColor: shadowCol,
                              isMatched: card.isMatched,
                              transform: transform,
                              child: Center(
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..rotateY(card.isFlipped ? pi : 0),
                                  child: card.isFlipped || card.isMatched
                                      ? Text(card.emoji,
                                          style: const TextStyle(fontSize: 50))
                                      : const Icon(Icons.question_mark,
                                          size: 40, color: Colors.white),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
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
      ],
      )),
    );
  }
}

class _Vesak3DCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final bool isMatched;
  final Matrix4 transform;
  final double borderRadius;

  const _Vesak3DCard({
    required this.child,
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
    required this.shadowColor,
    required this.isMatched,
    required this.transform,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    if (isMatched) {
      return Container(
        transform: transform,
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: Colors.white54, width: 2),
        ),
        child: child,
      );
    }

    return Transform(
      transform: transform,
      alignment: Alignment.center,
      child: GlossyThemeOptionCard(
        accentColor: borderColor,
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      ),
    );
  }
}


