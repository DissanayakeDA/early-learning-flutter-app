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

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<MemoryCard> _cards = [];
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🏮', '🪷', '🌕', '☸️', '🚩', '🙏'];

  @override
  void initState() {
    super.initState();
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
      body: Stack(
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
                          return GestureDetector(
                            onTap: () => _onCardTap(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOutBack,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(card.isFlipped ? pi : 0),
                              transformAlignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: card.isMatched
                                    ? Colors.transparent
                                    : (card.isFlipped
                                        ? (card.isError ? Colors.redAccent.shade100 : Colors.white)
                                        : const Color(0xFFFFB703)),
                                borderRadius: BorderRadius.circular(16),
                                border: card.isMatched
                                    ? Border.all(
                                        color: Colors.white54, width: 2)
                                    : Border.all(color: Colors.white, width: 3),
                                boxShadow: card.isMatched
                                    ? []
                                    : const [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(0, 4))
                                      ],
                              ),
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
                            ),
                          );
                        },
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
      ),
    );
  }
}
